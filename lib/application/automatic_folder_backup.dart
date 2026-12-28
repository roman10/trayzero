import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/folder_backup.dart';
import '../data/providers.dart';
import 'backup_service.dart';
import 'sync/sync_providers.dart';

class FolderBackupState {
  const FolderBackupState({
    this.settings = const FolderBackupSettings(),
    this.busy = false,
    this.failed = false,
    this.historyWarning = false,
  });
  final FolderBackupSettings settings;
  final bool busy;
  final bool failed;
  final bool historyWarning;
}

const _verifyInterval = Duration(hours: 12);

/// Serializes configuration and writes. Only committed portable content is
/// observed; native calendar bookkeeping and appearance never trigger exports.
Future<bool> _heldNowhere(String handle) async => false;

class AutomaticFolderBackup extends StateNotifier<FolderBackupState> {
  AutomaticFolderBackup({
    required FolderBackupPreferences preferences,
    required FolderBackupFiles files,
    required Future<PendingBackup> Function() export,
    required Stream<void> changes,
    required Clock clock,
    SnapshotEncoder encode = encodeSnapshotInBackground,
    Future<bool> Function(String handle) heldElsewhere = _heldNowhere,
  }) : _preferences = preferences,
       _heldElsewhere = heldElsewhere,
       _files = files,
       _export = export,
       _encode = encode,
       _clock = clock,
       super(FolderBackupState(settings: preferences.load())) {
    _subscription = changes.listen((_) => _changed());
  }

  final FolderBackupPreferences _preferences;
  final FolderBackupFiles _files;
  final Future<PendingBackup> Function() _export;
  final SnapshotEncoder _encode;
  final Clock _clock;

  /// Whether something else, device sync, still reaches the folder with
  /// handle through the same grant, so giving up backups must keep it.
  final Future<bool> Function(String handle) _heldElsewhere;
  late final StreamSubscription<void> _subscription;
  Future<void> _tail = Future.value();
  void Function()? _cancelDebounce;
  void Function()? _cancelDeadline;
  bool _scheduled = false;
  bool _saveRequested = false;
  bool _active = true;
  int _revision = 0;
  // The change revision the backup folder was last confirmed to match, in
  // this process. Null until the first successful check after launch, so
  // edits committed before process death are still compared once.
  int? _checkedRevision;

  Future<void> _serial(Future<void> Function() action) {
    final next = _tail.then((_) async {
      if (!mounted) return;
      state = FolderBackupState(
        settings: state.settings,
        busy: true,
        failed: state.failed,
        historyWarning: state.historyWarning,
      );
      try {
        await action();
      } catch (_) {
        if (mounted) {
          state = FolderBackupState(settings: state.settings, failed: true);
        }
      } finally {
        if (mounted && state.busy) {
          state = FolderBackupState(
            settings: state.settings,
            failed: state.failed,
            historyWarning: state.historyWarning,
          );
        }
      }
    });
    _tail = next;
    return next;
  }

  Future<void> chooseFolder() => _serial(() async {
    final folder = await _files.chooseFolder();
    if (folder == null || !mounted) return;
    final old = state.settings.folder;
    final settings = FolderBackupSettings(folder: folder, enabled: true);
    try {
      await _preferences.save(settings);
    } catch (_) {
      if (folder.handle != old?.handle) await _release(folder);
      rethrow;
    }
    if (!mounted) return;
    state = FolderBackupState(settings: settings, busy: true);
    if (old != null && old.handle != folder.handle) await _release(old);
    await _save(force: true);
  });

  Future<void> _release(BackupFolder folder) async {
    try {
      if (await _heldElsewhere(folder.handle)) return;
      await _files.releaseFolder(folder);
    } catch (_) {
      // Retiring an obsolete grant must not undo a saved folder selection.
    }
  }

  Future<void> setEnabled(bool enabled) => _serial(() async {
    if (enabled && state.settings.folder == null) return;
    final settings = state.settings.withEnabled(enabled);
    await _preferences.save(settings);
    if (!mounted) return;
    state = FolderBackupState(settings: settings, busy: true);
    _cancelScheduled();
    if (enabled) await _save(force: true);
  });

  Future<void> backUpNow() => _serial(() => _save(force: true));

  /// Startup/resume also compares content: edits committed before process death
  /// are recovered without depending on an exit callback or a dirty preference.
  Future<void> resume() {
    _active = true;
    return _requestSave();
  }

  Future<void> pause() {
    _active = false;
    _cancelScheduled();
    return _requestSave();
  }

  void _changed() {
    _revision++;
    if (!state.settings.enabled || !_active) return;
    _cancelDebounce?.call();
    _cancelDebounce = _clock.scheduleAt(
      _clock.now().add(const Duration(seconds: 5)),
      () {
        _cancelScheduled();
        unawaited(_requestSave());
      },
    );
    _cancelDeadline ??= _clock.scheduleAt(
      _clock.now().add(const Duration(minutes: 1)),
      () {
        _cancelScheduled();
        unawaited(_requestSave());
      },
    );
  }

  Future<void> _requestSave() {
    if (!mounted || !state.settings.enabled) return _tail;
    if (_scheduled) {
      _saveRequested = true;
      return _tail;
    }
    _scheduled = true;
    return _serial(() async {
      try {
        do {
          _saveRequested = false;
          final revision = _revision;
          await _save();
          // Background edits cannot rely on foreground debounce timers.
          if (!_active && _revision != revision) _saveRequested = true;
        } while (_saveRequested && mounted && state.settings.enabled);
      } finally {
        _scheduled = false;
      }
    });
  }

  Future<void> _save({bool force = false}) async {
    final settings = state.settings;
    final folder = settings.folder;
    if (!settings.enabled || folder == null) return;
    final revision = _revision;
    // Every write to the backed-up tables bumps the revision, so an unchanged
    // revision means the folder still matches. Skip the export on routine
    // resume/pause, but still re-check at least every verification interval
    // to keep the health record fresh.
    final healthy = settings.lastHealthy;
    if (!force &&
        _checkedRevision == revision &&
        healthy != null &&
        _clock.now().difference(healthy) < _verifyInterval) {
      return;
    }
    _checkedRevision = null;
    final snapshot = await _export();
    // Hashing, reading attachment files and encoding happen off the UI
    // isolate; unchanged content reads no attachment bytes at all.
    final known = force ? null : settings.fingerprint;
    final encoded = await _encode(snapshot, known);
    final fingerprint = encoded.fingerprint;
    final json = encoded.json;
    if (json == null) {
      // Nothing to write: the newest snapshot already matches. Record that
      // check (at most every 12 hours) so an idle but healthy backup is not
      // reported as stale by the health indicator.
      final verified = settings.lastHealthy;
      var current = settings;
      if (verified == null ||
          _clock.now().difference(verified) >= _verifyInterval) {
        current = settings.withVerified(_clock.now());
        try {
          await _preferences.save(current);
        } catch (_) {
          current = settings; // Best effort; never fail a backup over this.
        }
      }
      if (!mounted) return;
      _checkedRevision = revision;
      state = FolderBackupState(
        settings: current,
        historyWarning: state.historyWarning,
      );
      return;
    }
    final pruned = await _files.writeSnapshot(folder, json);
    final saved = FolderBackupSettings(
      folder: folder,
      enabled: true,
      lastSuccess: _clock.now(),
      fingerprint: fingerprint,
    );
    await _preferences.save(saved);
    if (!mounted) return;
    _checkedRevision = revision;
    state = FolderBackupState(settings: saved, historyWarning: !pruned);
    // A concurrent edit must produce another snapshot, even after a slow write.
    if (_revision != revision) _changed();
  }

  void _cancelScheduled() {
    _cancelDebounce?.call();
    _cancelDeadline?.call();
    _cancelDebounce = null;
    _cancelDeadline = null;
  }

  @override
  void dispose() {
    _cancelScheduled();
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

typedef EncodedSnapshot = ({String fingerprint, String? json});
typedef SnapshotEncoder =
    Future<EncodedSnapshot> Function(PendingBackup snapshot, String? known);

/// [encodeSnapshot] on a background isolate. Top-level so the isolate
/// closure captures only its arguments, never the controller. Only the
/// snapshot's metadata is copied to the isolate; attachment files are read
/// there, so their bytes never reach the UI isolate.
Future<EncodedSnapshot> encodeSnapshotInBackground(
  PendingBackup snapshot,
  String? known,
) => Isolate.run(() => encodeSnapshot(snapshot, known));

/// Sorts [snapshot]'s lists by id in place and fingerprints its content
/// without reading attachment bytes ([PendingBackup.fingerprint]). Only when
/// the fingerprint differs from [known] are the attachment files read and
/// the complete backup encoded.
///
/// The fingerprint is compared only with the one this controller stored
/// after its last write; a fingerprint stored by an older app version (which
/// hashed attachment bytes) mismatches once and costs one extra snapshot.
Future<EncodedSnapshot> encodeSnapshot(
  PendingBackup snapshot,
  String? known,
) async {
  snapshot.sortById();
  final fingerprint = await snapshot.fingerprint();
  if (fingerprint == known) return (fingerprint: fingerprint, json: null);
  return (
    fingerprint: fingerprint,
    json: jsonEncode(await snapshot.complete()),
  );
}

final automaticFolderBackupProvider =
    StateNotifierProvider<AutomaticFolderBackup, FolderBackupState>((ref) {
      final db = ref.watch(databaseProvider);
      return AutomaticFolderBackup(
        preferences: ref.watch(folderBackupPreferencesProvider),
        files: ref.watch(folderBackupFilesProvider),
        export: () => ref.read(backupServiceProvider).exportPending(),
        changes: db
            .tableUpdates(
              TableUpdateQuery.onAllTables([
                db.items,
                db.projects,
                db.contexts,
                db.areas,
                db.attachments,
                db.reviews,
                // Tags and assignments are portable content, and their writes
                // deliberately do not touch the owning Item's updatedAt.
                db.tags,
                db.itemTags,
                db.referenceSections,
                db.referenceFilings,
                db.somedaySections,
                db.somedayFilings,
                db.projectSections,
                db.checklistItems,
              ]),
            )
            .map((_) {}),
        clock: ref.watch(clockProvider),
        heldElsewhere: ref.watch(syncHoldsFolderProvider),
      );
    });

/// Quiet backup status for the More hub and Backup screen. Evaluated against
/// the current time whenever the backup state changes or a screen rebuilds it.
final backupHealthProvider = Provider<BackupHealth>((ref) {
  final state = ref.watch(automaticFolderBackupProvider);
  return evaluateBackupHealth(
    settings: state.settings,
    lastAttemptFailed: state.failed,
    now: ref.watch(clockProvider).now(),
  );
});

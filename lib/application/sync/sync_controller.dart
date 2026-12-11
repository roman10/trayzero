import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/sync_location.dart';
import '../../domain/sync/lan_pairing_code.dart';
import '../../data/providers.dart';
import '../../data/sync/sync_store.dart';
import '../../data/sync/synced_schema.dart';
import '../../domain/sync/device_name.dart';
import '../../domain/sync/sync_problem.dart';
import '../../infrastructure/sync/lan_bluetooth.dart';
import '../../infrastructure/sync/lan_sync_locations.dart';
import '../../infrastructure/sync/lan_sync_transport.dart';
import 'device_identity.dart';
import 'lan_sync_host.dart';
import 'run_sync.dart';
import 'sync_history.dart';
import 'sync_providers.dart';

/// Why the last sync did not finish, in terms a person can act on.
enum SyncIssue {
  /// The folder is gone, moved, or no longer granted to the app.
  locationUnavailable,

  /// This device no longer holds the space's key (restored or reinstalled):
  /// it must join again.
  missingKey,

  /// The folder holds another space, or one with a different key.
  differentSpace,

  /// Another device runs a newer Trayzero.
  newerFormat,

  /// A file in the folder does not open; a folder sync tool may still be
  /// delivering it.
  damagedFile,

  /// The Mac is off, asleep, unreachable, or no longer proves its identity.
  lanUnavailable,
  lanBluetoothPermission,
  lanBluetoothOff,
  lanIdentityMismatch,

  /// The Mac no longer authorizes this device.
  lanAccessRevoked,

  /// Anything else: tried again at the next trigger.
  failed,
}

/// The space this device is in.
final class SyncMembership {
  const SyncMembership({
    required this.spaceId,
    required this.deviceId,
    required this.deviceName,
    required this.location,
  });

  final String spaceId;
  final String deviceId;
  final String deviceName;
  final SyncLocation location;
}

final class SyncStatus {
  const SyncStatus({
    this.loaded = false,
    this.membership,
    this.running = false,
    this.lastSuccess,
    this.issue,
    this.reidentified = false,
    this.pendingLocalChanges = false,
    this.usingBluetooth = false,
  });

  /// False until the first read of the database.
  final bool loaded;

  /// Null while sync is off.
  final SyncMembership? membership;
  final bool running;

  /// When this device last finished syncing its lists.
  final DateTime? lastSuccess;
  final SyncIssue? issue;
  final bool pendingLocalChanges;
  final bool usingBluetooth;

  /// Whether this device found it had been copied and now syncs under a new
  /// id (ADR 0020 §5). Stays until sync is turned off.
  final bool reidentified;

  SyncStatus copyWith({
    bool? running,
    DateTime? Function()? lastSuccess,
    bool? pendingLocalChanges,
    bool? usingBluetooth,
    SyncIssue? Function()? issue,
    bool? reidentified,
    SyncMembership? membership,
  }) => SyncStatus(
    loaded: true,
    membership: membership ?? this.membership,
    running: running ?? this.running,
    lastSuccess: lastSuccess == null ? this.lastSuccess : lastSuccess(),
    pendingLocalChanges: pendingLocalChanges ?? this.pendingLocalChanges,
    usingBluetooth: usingBluetooth ?? this.usingBluetooth,
    issue: issue == null ? this.issue : issue(),
    reidentified: reidentified ?? this.reidentified,
  );
}

/// Runs device sync while the app is in front (ADR 0020 §8): at launch and
/// resume, a few seconds after local edits (at most a minute while editing
/// goes on), every few minutes for other devices' changes, and on request.
/// One sync at a time; a request while one runs is served by one more right
/// after it. Leaving goes through here too, so it never overlaps a sync.
class SyncController extends StateNotifier<SyncStatus> {
  SyncController({
    required SyncStore store,
    required RunSync Function() run,
    required Future<void> Function() leave,
    required Clock clock,
    required Stream<void> localChanges,
    Future<void> Function(LanHostLocation)? prepareHost,
    void Function()? prepareClient,
    SyncHistory? history,
    this.settle = const Duration(seconds: 5),
    this.settleAtMost = const Duration(minutes: 1),
    this.pollEvery = const Duration(minutes: 5),
  }) : _store = store,
       _run = run,
       _leave = leave,
       _prepareHost = prepareHost,
       _prepareClient = prepareClient,
       _history = history,
       _clock = clock,
       super(const SyncStatus()) {
    _subscription = localChanges.listen((_) => _changed());
    unawaited(refresh());
  }

  /// How long edits settle before they go out...
  final Duration settle;

  /// ...unless editing goes on: then they go out this long after the first.
  final Duration settleAtMost;

  /// How often to look for other devices' changes.
  final Duration pollEvery;

  final SyncStore _store;
  final RunSync Function() _run;
  final Future<void> Function() _leave;
  final Future<void> Function(LanHostLocation)? _prepareHost;
  final void Function()? _prepareClient;
  final SyncHistory? _history;
  final Clock _clock;
  late final StreamSubscription<void> _subscription;
  void Function()? _cancelSettle;
  DateTime? _firstUnsettled;
  void Function()? _cancelPoll;
  void Function()? _cancelRemote;
  bool _active = false;
  Future<void>? _current;
  bool _again = false;
  bool _leaving = false;

  /// Reads membership again: after creating, joining or leaving a space.
  Future<void> refresh() async {
    final row = await _store.state();
    if (!mounted) return;
    if (row == null) {
      state = const SyncStatus(loaded: true);
      _cancelTimers();
      return;
    }
    final previous = state.membership;
    final sameDevice =
        previous?.spaceId == row.spaceId && previous?.deviceId == row.deviceId;
    state = state.copyWith(
      lastSuccess: sameDevice
          ? null
          : () => _history?.lastSuccess(row.spaceId, row.deviceId),
      membership: SyncMembership(
        spaceId: row.spaceId,
        deviceId: row.deviceId,
        deviceName: row.deviceName,
        location: SyncLocation.decode(row.location),
      ),
    );
    if (_active) _schedulePoll();
  }

  /// Gives this device a new name (trimmed, at most
  /// [syncDeviceNameMaxLength] characters). It is kept here at once; the
  /// device's record in the space, which other devices list it by, is
  /// rewritten by the sync this starts, or by the next one when the space
  /// cannot be reached now. Throws [ArgumentError] for a blank name and
  /// [StateError] when sync is off.
  Future<void> rename(String name) async {
    final clean = cleanDeviceName(name);
    if (clean == null) throw ArgumentError.value(name, 'name', 'Blank');
    if (state.membership == null) throw StateError('Sync is off');
    await _store.setDeviceName(clean);
    await refresh();
    await syncNow();
  }

  /// The app came to the front (or launched): sync, then keep polling.
  Future<void> resume() {
    _active = true;
    return syncNow();
  }

  /// The app went to the back: no more timers until [resume].
  void pause() {
    _active = false;
    _cancelTimers();
  }

  /// Syncs now; resolves once a sync that started after this call is done.
  Future<void> syncNow() {
    if (!mounted || _leaving) return Future.value();
    final current = _current;
    if (current != null) {
      _again = true;
      return current;
    }
    return _current = _loop();
  }

  /// Takes this device out of its space (`LeaveSyncSpace`), after one last
  /// sync so edits made here since the previous one reach the others. Leaves
  /// even when that sync fails: a folder that is gone must not trap a device.
  Future<void> leave() async {
    await syncNow();
    _leaving = true;
    try {
      _cancelTimers();
      _cancelRemote?.call();
      _cancelRemote = null;
      await _current;
      await _leave();
      await _persistHistory(() => _history?.clear());
    } finally {
      _leaving = false;
    }
    await refresh();
  }

  Future<void> _loop() async {
    try {
      do {
        _again = false;
        await _once();
      } while (_again && mounted && !_leaving);
    } finally {
      // Before this future completes, so a request arriving next starts a
      // new run instead of joining a finished one.
      _current = null;
    }
  }

  void _usingBluetooth(String hostId) {
    if (!mounted || !state.running || state.usingBluetooth) return;
    final location = state.membership?.location;
    if (location is LanClientLocation && location.hostId == hostId) {
      state = state.copyWith(usingBluetooth: true);
    }
  }

  Future<void> _once() async {
    _cancelSettle?.call();
    _cancelSettle = null;
    _firstUnsettled = null;
    try {
      await refresh();
      if (!mounted || state.membership == null) return;
      state = state.copyWith(running: true, usingBluetooth: false);
      final location = state.membership!.location;
      if (location is LanHostLocation) await _prepareHost?.call(location);
      if (location is LanClientLocation) _prepareClient?.call();
      final result = await _run()();
      if (!mounted) return;
      if (result == null) {
        state = state.copyWith(running: false);
        await refresh();
        return;
      }
      final reidentified = result.identity == IdentityCheck.reidentified;
      if (reidentified) await refresh();
      if (!mounted) return;
      final completed = result.awaitingSnapshot ? null : _clock.now().toUtc();
      final member = state.membership;
      if (completed != null && member != null) {
        await _persistHistory(
          () => _history?.record(member.spaceId, member.deviceId, completed),
        );
      }
      if (!mounted) return;
      state = state.copyWith(
        running: false,
        lastSuccess: completed == null ? null : () => completed,
        issue: () => null,
        pendingLocalChanges: false,
        reidentified: state.reidentified || reidentified,
      );
    } on Object catch (error) {
      if (!mounted) return;
      state = state.copyWith(running: false, issue: () => issueOf(error));
      try {
        if (state.membership?.location is LanClientLocation) {
          final pending = await _store.hasLocalChanges();
          if (mounted) state = state.copyWith(pendingLocalChanges: pending);
        }
        await refresh(); // Sync may have been turned off meanwhile.
      } on Object {
        // The issue above stands.
      }
    } finally {
      if (mounted && _active) _schedulePoll();
    }
  }

  Future<void> _persistHistory(Future<void>? Function() save) async {
    try {
      await save();
    } on Object {
      // Preference failures do not change the outcome of a completed sync.
    }
  }

  /// Coalesces writes by Wi-Fi peers, including while the Mac app is open
  /// behind another window. A device's progress records do not trigger it.
  void remoteChanges() {
    if (!mounted ||
        _leaving ||
        state.membership?.location is! LanHostLocation) {
      return;
    }
    _cancelRemote ??= _clock.scheduleAt(
      _clock.now().add(const Duration(seconds: 1)),
      () {
        _cancelRemote = null;
        unawaited(syncNow());
      },
    );
  }

  void _changed() {
    if (!_active || _leaving || state.membership == null) return;
    final now = _clock.now();
    final first = _firstUnsettled ??= now;
    final settled = now.add(settle);
    final latest = first.add(settleAtMost);
    _cancelSettle?.call();
    _cancelSettle = _clock.scheduleAt(
      settled.isBefore(latest) ? settled : latest,
      () {
        _cancelSettle = null;
        _firstUnsettled = null;
        unawaited(_syncIfLocalChanges());
      },
    );
  }

  // A sync's own writes notify too; only this device's edits need a run.
  Future<void> _syncIfLocalChanges() async {
    if (!mounted || !_active) return;
    final pending = await _store.hasLocalChanges();
    if (pending && mounted && _active) await syncNow();
  }

  void _schedulePoll() {
    _cancelPoll?.call();
    final location = state.membership?.location;
    final usesPhoneHost = switch (location) {
      LanHostLocation(:final hostId) ||
      LanClientLocation(:final hostId) => isPhoneLanHost(hostId),
      _ => false,
    };
    final recovering = usesPhoneHost && state.issue == SyncIssue.lanUnavailable;
    final interval = recovering ? const Duration(seconds: 15) : pollEvery;
    _cancelPoll = location == null
        ? null
        : _clock.scheduleAt(_clock.now().add(interval), () {
            _cancelPoll = null;
            if (_active) unawaited(syncNow());
          });
  }

  void _cancelTimers() {
    _cancelSettle?.call();
    _cancelPoll?.call();
    _cancelSettle = _cancelPoll = null;
    _firstUnsettled = null;
  }

  @override
  void dispose() {
    _cancelTimers();
    _cancelRemote?.call();
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

SyncIssue issueOf(Object error) => switch (error) {
  SyncLocationUnavailable() => SyncIssue.locationUnavailable,
  MissingSyncKey() => SyncIssue.missingKey,
  WrongSyncKey() || DifferentSyncSpace() => SyncIssue.differentSpace,
  NewerSyncFormat() => SyncIssue.newerFormat,
  DamagedSyncFile() => SyncIssue.damagedFile,
  LanHostUnavailable() => SyncIssue.lanUnavailable,
  LanBluetoothPermission() => SyncIssue.lanBluetoothPermission,
  LanBluetoothOff() => SyncIssue.lanBluetoothOff,
  LanIdentityMismatch() => SyncIssue.lanIdentityMismatch,
  LanAccessRevoked() => SyncIssue.lanAccessRevoked,
  _ => SyncIssue.failed,
};

/// Built once for the app: the lifecycle hooks in `main` hold it, and its
/// timers must survive settings changes. So it reads its collaborators
/// rather than watching them, and resolves the sync use case per run (it
/// changes with reminder settings).
final syncControllerProvider =
    StateNotifierProvider<SyncController, SyncStatus>((ref) {
      final db = ref.read(databaseProvider);
      final synced = SyncSchema.of(db).tables.keys.toSet();
      StreamSubscription<void>? remoteChanges;
      StreamSubscription<String>? bluetooth;
      ref.onDispose(() {
        unawaited(remoteChanges?.cancel());
        unawaited(bluetooth?.cancel());
      });
      late final SyncController controller;
      controller = SyncController(
        store: ref.read(syncStoreProvider),
        run: () => ref.read(runSyncProvider),
        leave: () => ref.read(leaveSyncSpaceProvider)(),
        clock: ref.read(clockProvider),
        history: ref.read(syncHistoryProvider),
        prepareHost: (location) async {
          final host = ref.read(lanSyncHostProvider);
          remoteChanges ??= host.remoteChanges.listen(
            (_) => controller.remoteChanges(),
          );
          await host.prepare(location);
        },
        prepareClient: () {
          bluetooth ??= ref
              .read(lanSyncLocationsProvider)
              .bluetoothUsed
              .listen(controller._usingBluetooth);
        },
        localChanges: db
            .tableUpdates(
              TableUpdateQuery.onAllTables([
                for (final table in db.allTables)
                  if (synced.contains(table.actualTableName)) table,
              ]),
            )
            .map((_) {}),
      );
      return controller;
    });

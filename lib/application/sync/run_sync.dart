import '../../core/clock.dart';
import '../../core/sync_location.dart';
import '../../data/sync/sync_space.dart';
import '../../data/sync/sync_store.dart';
import '../../domain/sync/sync_device.dart';
import '../../domain/sync/sync_problem.dart';
import '../../domain/sync/sync_snapshot.dart';
import 'apply_sync_effects.dart';
import 'device_identity.dart';
import 'housekeeping.dart';
import 'merge_join_reports.dart';
import 'snapshot_starter.dart';
import 'sync_attachments.dart';
import 'joined_space.dart';

/// What one sync did.
final class SyncResult {
  const SyncResult({
    required this.changes,
    required this.published,
    this.identity = IdentityCheck.intact,
    this.effectsFailed = false,
    this.filesMissing = 0,
    this.filesFailed = false,
    this.adoptedSnapshot = false,
    this.awaitingSnapshot = false,
  });

  /// Rows other devices' changes wrote or removed here.
  final SyncChanges changes;

  /// Segments of this device's own changes published.
  final int published;

  /// Whether this device had to take a new id or publish again: worth a
  /// word to the person when [IdentityCheck.reidentified].
  final IdentityCheck identity;

  /// Whether updating reminders for [changes] failed. The changes are kept;
  /// the next launch re-arms every reminder.
  final bool effectsFailed;

  /// Attachment files whose blob has not reached the space yet; fetched at
  /// a later sync.
  final int filesMissing;

  /// Whether moving attachment files failed; tried again next time.
  final bool filesFailed;

  /// Whether this device started from a snapshot (§12): it was new, or had
  /// been away longer than the others kept their segments.
  final bool adoptedSnapshot;

  /// Whether this device needs a snapshot to go on and none is in the space
  /// yet; another device writes one at its next housekeeping.
  final bool awaitingSnapshot;
}

/// One round of device sync (ADR 0020): open the space, read other devices'
/// new segments, apply them together with this device's pending changes,
/// move attachment files both ways, publish this device's segments and its
/// record.
///
/// Safe to interrupt at any step: applying is one transaction, a segment
/// stays unpublished until its write succeeds, and publishing it again
/// writes the same file.
final class RunSync {
  RunSync({
    required SyncStore store,
    required JoinedSpaces spaces,
    required DeviceIdentity identity,
    required ApplySyncEffects effects,
    required SyncAttachments attachments,
    required SnapshotStarter starter,
    required SyncHousekeeping housekeeping,
    required Clock clock,
    required String platform,
    this.housekeepingEvery = const Duration(hours: 1),
    this.onHousekeepingFailure,
    MergeJoinReports? reports,
  }) : _store = store,
       _spaces = spaces,
       _identity = identity,
       _effects = effects,
       _attachments = attachments,
       _starter = starter,
       _housekeeping = housekeeping,
       _clock = clock,
       _platform = platform,
       _reports = reports;

  final SyncStore _store;
  final JoinedSpaces _spaces;
  final DeviceIdentity _identity;
  final ApplySyncEffects _effects;
  final SyncAttachments _attachments;
  final SnapshotStarter _starter;
  final SyncHousekeeping _housekeeping;
  final Clock _clock;
  final String _platform;
  final MergeJoinReports? _reports;

  /// A device's record is rewritten at least this often, so others see it
  /// is still around even when nothing changes.
  static const recordRefresh = Duration(hours: 1);

  /// How often housekeeping runs while the app stays open (it also runs at
  /// the first sync after launch): it reads every device's record.
  final Duration housekeepingEvery;

  /// Told when housekeeping fails; the sync goes on and it runs again next
  /// time. For logs, and for tests that must not let a failure pass.
  final void Function(Object error, StackTrace stack)? onHousekeepingFailure;
  DateTime? _housekeptAt;

  Future<SyncResult?>? _running;

  /// Returns null when sync is off. Throws a [SyncProblem] the person can act
  /// on: a missing or wrong key, another space, a newer format, a damaged
  /// file; [SyncLocationUnavailable] when the location must be chosen
  /// again. A call while one is running waits for that one's result.
  /// [wifiOnly]: see [SyncLocations.open].
  Future<SyncResult?> call({bool wifiOnly = false}) =>
      _running ??= _sync(wifiOnly).whenComplete(() => _running = null);

  Future<SyncResult?> _sync(bool wifiOnly) async {
    var joined = await _spaces.open(wifiOnly: wifiOnly);
    if (joined == null) return null;
    final identity = await _identity.check(joined);
    if (identity == IdentityCheck.reidentified) {
      // Now under its new id.
      joined = (await _spaces.open(wifiOnly: wifiOnly))!;
    }
    final space = joined.space;
    final deviceId = joined.deviceId;
    final deviceName = joined.deviceName;

    // Attachment files and housekeeping never stop the rest: what failed is
    // tried next time.
    var filesFailed = false;
    Future<bool> bestEffort(
      Future<void> Function() step, {
      void Function(Object error, StackTrace stack)? onFailure,
    }) async {
      try {
        await step();
        return true;
      } on SyncLocationUnavailable {
        rethrow;
      } on Object catch (error, stack) {
        onFailure?.call(error, stack);
        return false;
      }
    }

    Future<void> files(Future<void> Function() step) async {
      if (!await bestEffort(step)) filesFailed = true;
    }

    // Before logging, so the hashes go out with this device's changes.
    await files(_attachments.hashNew);

    final peers = await space.peerRecords(except: deviceId);
    final applied = await _store.appliedSeqs();
    final previous = await _readOwnRecord(space, deviceId);
    final starting = await _starter(
      space,
      deviceId: deviceId,
      peers: peers,
      applied: applied,
      clocks: await _store.appliedClocks(),
    );
    final readFrom = starting.start?.readFrom(deviceId) ?? applied;
    final incoming = await space.segmentsOfOthers(
      deviceId,
      readFrom,
      listed: peers.listed,
    );
    // The first exchange after joining with Merge counts what it did here.
    final tally = _reports?.tally();
    final changes = await _store.exchange(
      incoming,
      _now.millisecondsSinceEpoch,
      start: starting.start,
      tally: tally,
    );
    if (tally != null) _reports!.counted(tally);
    var effectsFailed = false;
    if (changes.isNotEmpty) {
      try {
        await _effects(changes);
      } on Object {
        // Whatever went wrong, the applied changes stand and this device's
        // own still go out; the next launch re-arms every reminder.
        effectsFailed = true;
      }
    }

    await files(_attachments.removeFiles);
    var filesMissing = 0;
    await files(() async => filesMissing = await _attachments.download(space));
    // Before the segments that name them, so readers find them sooner.
    await files(() => _attachments.upload(space));

    final pending = await _store.unpublished();
    for (final seq in pending) {
      await space.publish((await _store.logged(seq))!);
      await _store.markPublished([seq]);
    }

    var snapshot = previous?.snapshot;
    final housekeepingDue = _housekeepingDue;
    if (housekeepingDue) {
      final done = await bestEffort(() async {
        snapshot = await _housekeeping(
          space,
          deviceId,
          peers: peers,
          ownSnapshot: snapshot,
        );
      }, onFailure: onHousekeepingFailure);
      if (done) _housekeptAt = _now;
    }
    await _writeRecord(
      space,
      deviceId,
      deviceName,
      previous: previous,
      snapshot: snapshot,
    );
    if (housekeepingDue) {
      await bestEffort(
        () => _housekeeping.removeFiles(space, deviceId, recorded: snapshot),
        onFailure: onHousekeepingFailure,
      );
    }
    if (!starting.awaiting) {
      // The report is for status on the host. Older hosts and an interrupted
      // report must not undo a lists sync that already finished.
      await bestEffort(
        () => space
            .reportSyncCompletion(deviceName)
            .timeout(const Duration(seconds: 4)),
      );
    }
    return SyncResult(
      changes: changes,
      published: pending.length,
      identity: identity,
      effectsFailed: effectsFailed,
      filesMissing: filesMissing,
      filesFailed: filesFailed,
      adoptedSnapshot: starting.start != null,
      awaitingSnapshot: starting.awaiting,
    );
  }

  Future<SyncDeviceRecord?> _readOwnRecord(SyncSpace space, String id) async {
    try {
      return await space.readDevice(id);
    } on DamagedSyncFile {
      return null; // Rewritten by [_writeRecord].
    }
  }

  Future<void> _writeRecord(
    SyncSpace space,
    String id,
    String name, {
    required SyncDeviceRecord? previous,
    required SnapshotInfo? snapshot,
  }) async {
    final positions = await _store.logPositions();
    final record = SyncDeviceRecord(
      id: id,
      name: name,
      platform: _platform,
      lastSeen: _now,
      applied: await _store.appliedSeqs(),
      appliedClocks: await _store.appliedClocks(),
      published: positions.published,
      pruned: positions.first > 0 ? positions.first - 1 : 0,
      snapshot: snapshot,
      forgotten: await _store.forgotten(),
    );
    final age = record.lastSeen.difference(
      previous?.lastSeen ?? record.lastSeen,
    );
    final unchanged =
        previous != null &&
        previous.name == record.name &&
        previous.platform == record.platform &&
        previous.sameProgressAs(record) &&
        !age.isNegative &&
        age < recordRefresh;
    if (!unchanged) await space.writeDevice(record);
  }

  bool get _housekeepingDue {
    final last = _housekeptAt;
    return last == null || _now.difference(last) >= housekeepingEvery;
  }

  DateTime get _now => _clock.now();
}

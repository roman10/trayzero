import 'dart:io';
import 'dart:math';

import 'package:cleartray/application/rearm_item_reminders.dart';
import 'package:cleartray/application/sync/apply_sync_effects.dart';
import 'package:cleartray/application/sync/blob_pruner.dart';
import 'package:cleartray/application/sync/create_sync_space.dart';
import 'package:cleartray/application/sync/sync_attachments.dart';
import 'package:cleartray/data/sync/attachment_files.dart';
import 'package:cleartray/data/sync/attachment_sync_store.dart';
import 'package:cleartray/application/sync/device_identity.dart';
import 'package:cleartray/application/sync/housekeeping.dart';
import 'package:cleartray/application/sync/snapshot_starter.dart';
import 'package:cleartray/application/sync/join_sync_space.dart';
import 'package:cleartray/application/sync/joined_space.dart';
import 'package:cleartray/application/sync/merge_join_reports.dart';
import 'package:cleartray/application/sync/request_to_join.dart';
import 'package:cleartray/application/sync/sync_keyring.dart';
import 'package:cleartray/application/sync/run_sync.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/core/secret_store.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/sync/sync_store.dart';
import 'package:cleartray/data/sync/synced_schema.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:drift/drift.dart' show QueryExecutor, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' show AllowedArgumentCount, Database;

import 'fakes.dart';

/// A Merge join's backup when the test is not about it.
Future<void> noBackup() async {}

/// Merge, with [noBackup].
const simMerge = JoinMode.merge(backUp: noBackup);

/// One simulated device in a shared in-memory sync space.
final class SimDevice {
  SimDevice(
    String name,
    MemorySyncStorage storage, {
    DateTime? now,
    AppDatabase Function(FakeClock clock)? db,
    SyncLocations? syncLocations,
    int drainBatch = SyncStore.defaultDrainBatch,
    int snapshotEvery = _never,
  }) : this._(
         name,
         storage,
         FakeClock(now ?? DateTime.utc(2026, 12, 6, 9)),
         db ?? _open,
         syncLocations,
         drainBatch,
         snapshotEvery,
       );

  SimDevice._(
    this.name,
    this.storage,
    this.clock,
    AppDatabase Function(FakeClock clock) open,
    this._syncLocations,
    this.drainBatch,
    this.snapshotEvery,
  ) : db = open(clock);

  static AppDatabase _open(FakeClock clock) =>
      simDatabase(NativeDatabase.memory(setup: simClockSetup(clock)));

  final String name;
  final MemorySyncStorage storage;
  final AppDatabase db;
  final FakeClock clock;
  final SyncLocations? _syncLocations;

  /// Segments that move the state on before this device writes another
  /// snapshot: effectively never unless a test asks.
  final int snapshotEvery;
  static const _never = 1 << 30;

  /// How many changes this device logs per segment at most.
  final int drainBatch;

  late final store = SyncStore(db, drainBatch: drainBatch);

  /// This device's app data folder, holding its attachment files.
  late final Directory dataDir = Directory.systemTemp.createTempSync(
    'sync_sim_$name',
  );
  late final attachmentFiles = AttachmentFiles(root: () async => dataDir);

  /// This device's reminders, as device effects of sync left them.
  final notifications = SimNotifications();
  final secrets = _FlakySecretStore();
  late final keyring = SyncKeyring(secrets);
  late final locations = MemorySyncLocations({location.handle: storage});
  static const location = FolderLocation(handle: 'shared', label: 'Sync');
  late final spaces = JoinedSpaces(
    store: store,
    keyring: keyring,
    locations: _syncLocations ?? locations,
  );
  late final effects = ApplySyncEffects(
    reminders: RearmItemReminders(
      items: ItemRepository(db, clock),
      scheduler: notifications,
      clock: clock,
      leadTimeMinutes: 0,
      deferSurfaceMinutes: 9 * 60,
    ),
  );
  late final starter = SnapshotStarter(clock: clock, every: snapshotEvery);

  /// What the first sync after a Merge join counted here.
  late final reports = MergeJoinReports(db);

  /// What turns sync on here by key or by approval.
  late final joinSyncSpace = JoinSyncSpace(
    store: store,
    keyring: keyring,
    locations: _syncLocations ?? locations,
    ids: FixedIdGenerator([name]),
    clock: clock,
    starter: starter,
    effects: effects,
    reports: reports,
  );

  late final runSync = RunSync(
    store: store,
    spaces: spaces,
    identity: DeviceIdentity(store: store, ids: _NewIds('$name-')),
    effects: effects,
    attachments: SyncAttachments(
      store: AttachmentSyncStore(db),
      files: attachmentFiles,
    ),
    starter: starter,
    housekeeping: SyncHousekeeping(
      store: store,
      clock: clock,
      blobs: BlobPruner(store: AttachmentSyncStore(db), clock: clock),
      snapshotEvery: snapshotEvery,
    ),
    // Every sync, so the simulations exercise it constantly; a failure
    // fails the test instead of passing unseen.
    housekeepingEvery: Duration.zero,
    onHousekeepingFailure: (error, stack) =>
        Error.throwWithStackTrace(error, stack),
    clock: clock,
    platform: 'test',
    reports: reports,
  );

  /// Asks to join the space, as a device without its key does.
  Future<JoinRequest> requestToJoin({JoinMode mode = simMerge}) =>
      RequestToJoin(
        store: store,
        locations: _syncLocations ?? locations,
        join: joinSyncSpace,
        ids: FixedIdGenerator(['request-$name']),
        clock: clock,
        platform: 'test',
      )(location, deviceName: name, mode: mode);

  /// Creates the space when there is none, else joins it with [key].
  Future<SyncKey> enable({SyncKey? key, JoinMode mode = simMerge}) async {
    if (key == null) {
      return CreateSyncSpace(
        store: store,
        keyring: keyring,
        locations: _syncLocations ?? locations,
        ids: FixedIdGenerator(['space', name]),
        random: Random(1),
      )(location, deviceName: name);
    }
    await joinSyncSpace(location, key, deviceName: name, mode: mode);
    return key;
  }

  /// What each sync of this device did, oldest first.
  final results = <SyncResult>[];

  Future<SyncResult?> sync() async {
    final result = await runSync();
    if (result != null) results.add(result);
    return result;
  }

  /// Every synced row with its synced columns, by table: what two devices
  /// that have converged hold alike.
  Future<Map<String, List<Map<String, Object?>>>> syncedContent() async {
    final schema = SyncSchema.of(db);
    return {
      for (final table in schema.tables.values)
        table.name: [
          for (final row
              in await db
                  .customSelect(
                    'SELECT ${table.syncedColumns.map((c) => '"$c"').join(', ')} '
                    'FROM "${table.name}" '
                    'ORDER BY ${table.keyColumns.map((c) => '"$c"').join(', ')}',
                  )
                  .get())
            row.data,
        ],
    };
  }

  Future<void> close() async {
    await db.close();
    if (dataDir.existsSync()) dataDir.deleteSync(recursive: true);
  }
}

/// A database whose sync capture records changes at the time of the
/// device's [FakeClock] (see [simClockSetup]), as a real one records them at
/// SQLite's wall clock.
AppDatabase simDatabase(QueryExecutor executor) {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase.forTesting(executor, captureClockSql: _simClockSql);
}

const _simClockSql = 'sim_clock_millis()';

/// Gives a connection the SQL function [simDatabase]'s capture reads the
/// time from: [clock]'s, in Unix milliseconds.
void Function(Database) simClockSetup(FakeClock clock) =>
    (raw) => raw.createFunction(
      functionName: 'sim_clock_millis',
      argumentCount: const AllowedArgumentCount(0),
      // Called from the capture triggers.
      directOnly: false,
      function: (_) => clock.now().millisecondsSinceEpoch,
    );

/// Devices sharing one space.
final class SimSpace {
  SimSpace({MemorySyncStorage? storage})
    : storage = storage ?? MemorySyncStorage();

  final MemorySyncStorage storage;
  final devices = <SimDevice>[];

  /// What new devices use for [SimDevice.snapshotEvery].
  int snapshotEvery = SimDevice._never;

  /// The space's key, once a device has created it.
  SyncKey? key;

  Future<SimDevice> device(
    String name, {
    bool enable = true,
    int drainBatch = SyncStore.defaultDrainBatch,
    int? snapshotEvery,
  }) async {
    final device = SimDevice(
      name,
      storage,
      drainBatch: drainBatch,
      snapshotEvery: snapshotEvery ?? this.snapshotEvery,
    );
    devices.add(device);
    if (enable) await this.enable(device);
    return device;
  }

  /// Turns sync on for [device]: the first creates the space, the rest join.
  Future<void> enable(SimDevice device, {JoinMode mode = simMerge}) async =>
      key = await device.enable(key: key, mode: mode);

  /// A device whose database and keystore are a copy of [source]'s now:
  /// a phone restored from a backup, or a clone.
  Future<SimDevice> copyOf(SimDevice source, String name) async {
    final dir = Directory.systemTemp.createTempSync('sync-sim');
    final path = '${dir.path}/copy.sqlite';
    await source.db.customStatement("VACUUM INTO '$path'");
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final copy = SimDevice(
      name,
      storage,
      now: source.clock.now(),
      snapshotEvery: snapshotEvery,
      db: (clock) =>
          simDatabase(NativeDatabase(File(path), setup: simClockSetup(clock))),
    );
    copy.secrets.values.addAll(source.secrets.values);
    devices.add(copy);
    return copy;
  }

  /// Syncs every device until a full round changes nothing.
  Future<void> settle() async {
    for (var round = 0; round < 10; round++) {
      var busy = false;
      for (final d in devices) {
        final result = await d.sync();
        if (result != null &&
            (result.changes.isNotEmpty || result.published > 0)) {
          busy = true;
        }
      }
      if (!busy) return;
    }
    throw StateError('Devices did not settle');
  }

  Future<void> close() async {
    for (final d in devices) {
      await d.close();
    }
  }
}

/// A [MemorySecretStore] whose writes can be made to fail.
final class _FlakySecretStore extends MemorySecretStore {
  bool failWrites = false;

  @override
  Future<void> write(String name, String value) async {
    if (failWrites) throw StateError('Keystore unavailable');
    return super.write(name, value);
  }
}

/// [SyncLocations] over in-memory folders, by handle.
final class MemorySyncLocations implements SyncLocations {
  MemorySyncLocations(this.folders);
  final Map<String, SyncStorage> folders;

  /// What the next folder picker returns; null as if cancelled.
  FolderLocation? chosen;

  @override
  Future<FolderLocation?> chooseFolder() async => chosen;

  @override
  SyncStorage open(SyncLocation location, {bool wifiOnly = false}) =>
      switch (location) {
        FolderLocation(:final handle) =>
          folders[handle] ?? (throw SyncLocationUnavailable(handle)),
        _ => throw ArgumentError('Expected a folder sync location'),
      };

  /// Locations whose grant was given up.
  final released = <SyncLocation>[];

  @override
  Future<void> release(SyncLocation location) async => released.add(location);
}

/// Ids `<prefix>2`, `<prefix>3`, …: a device's later identities.
final class _NewIds implements IdGenerator {
  _NewIds(this.prefix);
  final String prefix;
  var _next = 2;

  @override
  String newId() => '$prefix${_next++}';
}

/// A device's reminders; [failing] makes reading them throw, as a broken
/// notification plugin would.
final class SimNotifications extends FakeNotificationScheduler {
  bool failing = false;

  @override
  Future<List<PendingNotification>> getPendingNotifications() async {
    if (failing) throw Exception('Notifications unavailable');
    return super.getPendingNotifications();
  }
}

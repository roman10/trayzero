import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/folder_backup.dart';
import '../../core/id_generator.dart';
import '../../core/secret_store.dart';
import '../../core/sync_location.dart';
import '../../data/sync/attachment_files.dart';
import '../../data/sync/attachment_sync_store.dart';
import '../../data/sync/sync_store.dart';
import '../backup_service.dart';
import '../providers.dart';
import 'answer_join_request.dart';
import 'apply_sync_effects.dart';
import 'create_sync_space.dart';
import 'device_identity.dart';
import 'blob_pruner.dart';
import 'housekeeping.dart';
import 'join_sync_space.dart';
import 'joined_space.dart';
import 'leave_sync_space.dart';
import 'list_join_requests.dart';
import 'list_sync_devices.dart';
import 'merge_join_reports.dart';
import 'request_to_join.dart';
import 'safety_backup.dart';
import 'run_sync.dart';
import 'snapshot_starter.dart';
import 'sync_attachments.dart';
import 'sync_folders.dart';
import 'sync_keyring.dart';

/// Device sync's use cases (ADR 0020), wired to this device.

final syncStoreProvider = Provider<SyncStore>(
  (ref) => SyncStore(ref.watch(databaseProvider)),
);

final syncKeyringProvider = Provider<SyncKeyring>(
  (ref) => SyncKeyring(ref.watch(secretStoreProvider)),
);

final joinedSpacesProvider = Provider<JoinedSpaces>(
  (ref) => JoinedSpaces(
    store: ref.watch(syncStoreProvider),
    keyring: ref.watch(syncKeyringProvider),
    locations: ref.watch(syncLocationsProvider),
  ),
);

/// What devices record of themselves: the operating system.
final syncPlatformProvider = Provider<String>(
  (ref) => defaultTargetPlatform.name,
);

final createSyncSpaceProvider = Provider<CreateSyncSpace>(
  (ref) => CreateSyncSpace(
    store: ref.watch(syncStoreProvider),
    keyring: ref.watch(syncKeyringProvider),
    locations: ref.watch(syncLocationsProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);

final syncEffectsProvider = Provider<ApplySyncEffects>(
  (ref) => ApplySyncEffects(reminders: ref.watch(rearmItemRemindersProvider)),
);

final snapshotStarterProvider = Provider<SnapshotStarter>(
  (ref) => SnapshotStarter(clock: ref.watch(clockProvider)),
);

/// One for the app: the join screen reads what the sync after joining
/// counted.
final mergeJoinReportsProvider = Provider<MergeJoinReports>(
  (ref) => MergeJoinReports(ref.watch(databaseProvider)),
);

final joinSyncSpaceProvider = Provider<JoinSyncSpace>(
  (ref) => JoinSyncSpace(
    store: ref.watch(syncStoreProvider),
    keyring: ref.watch(syncKeyringProvider),
    locations: ref.watch(syncLocationsProvider),
    ids: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
    starter: ref.watch(snapshotStarterProvider),
    effects: ref.watch(syncEffectsProvider),
    reports: ref.watch(mergeJoinReportsProvider),
  ),
);

final safetyBackupProvider = Provider<SafetyBackup>(
  (ref) => SafetyBackup(
    backup: ref.watch(backupServiceProvider),
    preferences: ref.watch(folderBackupPreferencesProvider),
    folders: ref.watch(folderBackupFilesProvider),
  ),
);

final requestToJoinProvider = Provider<RequestToJoin>(
  (ref) => RequestToJoin(
    store: ref.watch(syncStoreProvider),
    locations: ref.watch(syncLocationsProvider),
    join: ref.watch(joinSyncSpaceProvider),
    ids: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
    platform: ref.watch(syncPlatformProvider),
  ),
);

final listJoinRequestsProvider = Provider<ListJoinRequests>(
  (ref) => ListJoinRequests(
    spaces: ref.watch(joinedSpacesProvider),
    clock: ref.watch(clockProvider),
  ),
);

final answerJoinRequestProvider = Provider<AnswerJoinRequest>(
  (ref) => AnswerJoinRequest(spaces: ref.watch(joinedSpacesProvider)),
);

final leaveSyncSpaceProvider = Provider<LeaveSyncSpace>(
  (ref) => LeaveSyncSpace(
    store: ref.watch(syncStoreProvider),
    keyring: ref.watch(syncKeyringProvider),
    locations: ref.watch(syncLocationsProvider),
    backups: ref.watch(folderBackupPreferencesProvider),
  ),
);

final runSyncProvider = Provider<RunSync>(
  (ref) => RunSync(
    store: ref.watch(syncStoreProvider),
    spaces: ref.watch(joinedSpacesProvider),
    identity: DeviceIdentity(
      store: ref.watch(syncStoreProvider),
      ids: ref.watch(idGeneratorProvider),
    ),
    effects: ref.watch(syncEffectsProvider),
    attachments: SyncAttachments(
      store: AttachmentSyncStore(ref.watch(databaseProvider)),
      files: AttachmentFiles(),
    ),
    starter: ref.watch(snapshotStarterProvider),
    housekeeping: SyncHousekeeping(
      store: ref.watch(syncStoreProvider),
      clock: ref.watch(clockProvider),
      blobs: BlobPruner(
        store: AttachmentSyncStore(ref.watch(databaseProvider)),
        clock: ref.watch(clockProvider),
      ),
    ),
    clock: ref.watch(clockProvider),
    platform: ref.watch(syncPlatformProvider),
    reports: ref.watch(mergeJoinReportsProvider),
  ),
);

/// Whether device sync reaches the folder [handle] through its grant, so
/// whoever else used it must keep the grant.
final syncHoldsFolderProvider = Provider<Future<bool> Function(String handle)>((
  ref,
) {
  final store = ref.watch(syncStoreProvider);
  return (handle) async {
    final state = await store.state();
    if (state == null) return false;
    final location = SyncLocation.decode(state.location);
    return location is FolderLocation && location.handle == handle;
  };
});

final syncFoldersProvider = Provider<SyncFolders>(
  (ref) => SyncFolders(
    store: ref.watch(syncStoreProvider),
    keyring: ref.watch(syncKeyringProvider),
    locations: ref.watch(syncLocationsProvider),
    backups: ref.watch(folderBackupPreferencesProvider),
  ),
);

final listSyncDevicesProvider = Provider<ListSyncDevices>(
  (ref) => ListSyncDevices(spaces: ref.watch(joinedSpacesProvider)),
);

/// Device sync settings are visible by default. Devices start syncing after
/// the user creates or joins a sync space. Release builds can hide the settings
/// with `--dart-define=TRAYZERO_SYNC_PREVIEW=false`.
const syncPreviewEnabled =
    kDebugMode ||
    bool.fromEnvironment('TRAYZERO_SYNC_PREVIEW', defaultValue: true);

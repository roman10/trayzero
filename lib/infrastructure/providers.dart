import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/secret_store.dart';
import '../core/sync_location.dart';
import 'keystore_secret_store.dart';
import '../core/microsoft_todo_gateway.dart';
import 'microsoft_todo_auth.dart';
import 'microsoft_todo_graph_gateway.dart';
import '../core/apple_reminders_gateway.dart';
import 'method_channel_apple_reminders_gateway.dart';
import '../core/app_icon.dart';
import '../core/app_review.dart';
import 'in_app_review_prompter.dart';
import 'method_channel_app_icon_gateway.dart';
import '../core/calendar_gateway.dart';
import '../core/backup_files.dart';
import '../core/folder_backup.dart';
import 'device_folder_backup.dart';
import 'device_backup_files.dart';
import '../core/text_share.dart';
import 'share_plus_text_share.dart';
import '../core/clock.dart';
import '../core/things_snapshot_reader.dart';
import 'sqlite_things_snapshot_reader.dart';
import '../core/dictation.dart';
import '../core/haptic_feedback.dart';
import '../core/home_widget_bridge.dart';
import '../core/id_generator.dart';
import '../core/notification_scheduler.dart';
import '../core/platform_capabilities.dart';
import '../core/system_settings.dart';
import 'device_calendar_gateway.dart';
import 'device_haptics.dart';
import 'disabled_notification_scheduler.dart';
import 'home_widget_bridge_impl.dart';
import 'local_notification_scheduler.dart';
import 'permission_handler_system_settings.dart';
import 'uuid_id_generator.dart';
import 'speech_to_text_dictation.dart';
import 'sync/device_sync_locations.dart';
import '../application/limited_notification_scheduler.dart';
import '../application/reminder_overflow.dart';
import 'sync/lan_sync_locations.dart';
import '../core/app_updates.dart';
import 'updates/appcast_update_feed.dart';
import 'updates/installed_app.dart';
import 'updates/method_channel_native_updater.dart';

/// The default overrides applied at app startup. Tests pass in a different
/// list (FakeClock, FixedIdGenerator, fake scheduler / bridge) and skip
/// these.
List<Override> defaultInfrastructureOverrides() => [
  microsoftTodoGatewayProvider.overrideWithValue(
    MicrosoftTodoGraphGateway(
      available:
          !isDesktop && MicrosoftTodoAuth.configuredClientId.trim().isNotEmpty,
      authorize: MicrosoftTodoAuth(
        clientId: MicrosoftTodoAuth.configuredClientId,
      ).authorize,
    ),
  ),
  thingsSnapshotReaderProvider.overrideWithValue(SqliteThingsSnapshotReader()),
  appleRemindersGatewayProvider.overrideWithValue(
    const MethodChannelAppleRemindersGateway(),
  ),
  appIconGatewayProvider.overrideWithValue(const MethodChannelAppIconGateway()),
  playHapticCueProvider.overrideWithValue(playDeviceHaptic),
  backupFilesProvider.overrideWithValue(
    DeviceBackupFiles(ids: const UuidIdGenerator()),
  ),
  textShareProvider.overrideWithValue(const SharePlusTextShare()),
  clockProvider.overrideWithValue(const SystemClock()),
  idGeneratorProvider.overrideWithValue(const UuidIdGenerator()),
  notificationSchedulerProvider.overrideWith((ref) {
    if (isDesktop) return const DisabledNotificationScheduler();
    final overflow = ref.watch(reminderOverflowProvider);
    return overflow == null
        ? LocalNotificationScheduler()
        : LimitedNotificationScheduler(LocalNotificationScheduler(), overflow);
  }),
  secretStoreProvider.overrideWithValue(const KeystoreSecretStore()),
  lanSyncLocationsProvider.overrideWith((ref) {
    final locations = LanSyncLocations(
      folders: isDesktop
          ? const DesktopSyncLocations()
          : const MobileSyncLocations(DeviceFolderBackup()),
      secrets: ref.watch(secretStoreProvider),
    );
    ref.onDispose(locations.dispose);
    return locations;
  }),
  syncLocationsProvider.overrideWith(
    (ref) => ref.watch(lanSyncLocationsProvider),
  ),
  if (isDesktop) ...[
    // Desktop update checks: Sparkle on macOS, the appcast elsewhere.
    packageManagedUpdatesProvider.overrideWith((ref) => isArchPackage()),
    installedAppProvider.overrideWithValue(readInstalledApp),
    if (defaultTargetPlatform == TargetPlatform.macOS)
      nativeUpdaterProvider.overrideWithValue(
        const MethodChannelNativeUpdater(),
      )
    else
      updateFeedProvider.overrideWithValue(AppcastUpdateFeed()),
  ],
  if (!isDesktop || hasMacWidgets)
    homeWidgetBridgeProvider.overrideWithValue(HomeWidgetBridgeImpl()),
  if (!isDesktop) ...[
    folderBackupFilesProvider.overrideWithValue(const DeviceFolderBackup()),
    appReviewPrompterProvider.overrideWithValue(const InAppReviewPrompter()),
    dictationFactoryProvider.overrideWithValue(SpeechToTextDictation.new),
    calendarGatewayProvider.overrideWithValue(DeviceCalendarGateway()),
    systemSettingsProvider.overrideWithValue(
      const PermissionHandlerSystemSettings(),
    ),
  ],
];

// Play Store screenshot harness.
//
// Boots a minimal version of the Trayzero UI (router + theme — without the
// share-intent / notification-refresher wrappers that would hit platform
// channels in a profile build), seeds realistic GTD data, drives the router
// to each storefront-worthy screen, and asks the integration_test binding to
// capture a PNG of the surface at each stop.
//
// Run via the matching driver so the PNG bytes actually land on disk:
//
//   cd mobile
//   adb -s <emulator-id> shell wm size 1080x1920
//   flutter drive \
//     --driver=test_driver/screenshot_driver.dart \
//     --target=integration_test/screenshots_test.dart \
//     --profile \
//     -d <emulator-id>
//   # Add --dart-define=TRAYZERO_SCREENSHOT_LOCALE=both for German and pt-BR.
//   adb -s <emulator-id> shell wm size reset
//
// Recommended emulator: Android Studio's "Medium Phone API 36.1" profile
// (1080×2400, 9:20 by default). Force 1080×1920 first so the app reflows
// without cropping off navigation; see `test_driver/screenshot_driver.dart`.
// Output PNGs land in `docs/mobile/play-store-listing/screenshots/` at the
// repository root.
//
// This test does NOT exercise any production logic — it's display-only.
// Provider wiring uses an in-memory database, mock preferences, disabled
// billing, and no-op reminder/calendar ports. Native file and speech adapters
// are supplied for screen construction but are not invoked by this run.

import 'package:cleartray/core/calendar_connection.dart';
import 'package:cleartray/infrastructure/shared_preferences_calendar_connection.dart';
import 'package:cleartray/core/appearance_preferences.dart';
import 'package:cleartray/features/app_import/app_import_controller.dart';
import 'package:cleartray/domain/import/import_plan.dart';
import 'package:cleartray/core/apple_reminders_gateway.dart';
import 'package:cleartray/infrastructure/method_channel_apple_reminders_gateway.dart';
import 'package:cleartray/core/backup_files.dart';
import 'package:cleartray/core/billing.dart';
import 'package:cleartray/core/dictation.dart';
import 'package:cleartray/core/folder_backup.dart';
import 'package:cleartray/core/things_snapshot_reader.dart';
import 'package:cleartray/infrastructure/device_backup_files.dart';
import 'package:cleartray/infrastructure/billing_providers.dart';
import 'package:cleartray/infrastructure/shared_preferences_appearance_store.dart';
import 'package:cleartray/infrastructure/speech_to_text_dictation.dart';
import 'package:cleartray/infrastructure/sqlite_things_snapshot_reader.dart';
import 'package:cleartray/infrastructure/device_folder_backup.dart';
import 'package:cleartray/infrastructure/shared_preferences_folder_backup.dart';
import 'dart:async';

import 'package:cleartray/app/router.dart';
import 'package:cleartray/app/theme.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/core/calendar_gateway.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/home_widget_bridge.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/core/system_settings.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/providers.dart';
import 'package:cleartray/data/seed.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/settings/settings_controller.dart'
    show sharedPreferencesProvider;
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screenshot_data_de.dart';
import 'screenshot_data_pt.dart';

void main() => captureStoreScreenshots();

/// Shared in-memory showcase wiring for the default and migration galleries.
void captureStoreScreenshots({bool migrationOnly = false}) {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const locale = String.fromEnvironment('TRAYZERO_SCREENSHOT_LOCALE');
  final locales = switch (locale) {
    '' => [null],
    'de' => ['de-DE'],
    'pt' => ['pt-BR'],
    'both' => ['de-DE', 'pt-BR'],
    _ => throw ArgumentError.value(locale, 'TRAYZERO_SCREENSHOT_LOCALE'),
  };
  for (final localeTag in locales) {
    _registerCapture(binding, localeTag, migrationOnly: migrationOnly);
  }
}

void _registerCapture(
  IntegrationTestWidgetsFlutterBinding binding,
  String? localeTag, {
  required bool migrationOnly,
}) {
  final locale = switch (localeTag) {
    'de-DE' => const Locale('de', 'DE'),
    'pt-BR' => const Locale('pt', 'BR'),
    _ => null,
  };
  final translations = switch (localeTag) {
    'de-DE' => screenshotDataDe,
    'pt-BR' => screenshotDataPt,
    _ => null,
  };
  const testName = 'capture Play Store screenshots';
  final name = localeTag == null ? testName : '$testName ($localeTag)';
  testWidgets(name, (tester) async {
    Future<void> screenshot(String name) async {
      // Native integration_test only transports screenshot names and image bytes.
      await binding.takeScreenshot(
        localeTag == null ? name : '$localeTag/$name',
      );
    }

    // --- Wiring ----------------------------------------------------------
    SharedPreferences.setMockInitialValues({
      // Skip the onboarding flow — we want to land straight on Inbox.
      // Key must match `_kOnboardingComplete` in settings_controller.dart.
      'onboarding_complete_v1': true,
      // Show the normal inbox after its one-time backup suggestion is dismissed.
      'backup_prompt_done_v1': true,
      // Off so the privacy section of Settings shows the default-off state.
      'crash_reporting_enabled': false,
      // Standing reminders ON so the Settings screen surface includes them.
      'weekly_review_reminder_enabled': true,
      'backup_reminder_enabled': true,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final ids = _CounterIdGenerator();
    addTearDown(db.close);

    final container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      // Show the iOS-only import source, as in production. This screen only
      // reads supported; no EventKit permission is requested for screenshots.
      appleRemindersGatewayProvider.overrideWithValue(
        const MethodChannelAppleRemindersGateway(),
      ),
      sharedPreferencesProvider.overrideWithValue(prefs),
        calendarConnectionPreferencesProvider.overrideWithValue(
          SharedPreferencesCalendarConnection(prefs),
        ),
      billingGatewayProvider.overrideWithValue(const DisabledBillingGateway()),
      folderBackupPreferencesProvider.overrideWithValue(
        SharedPreferencesFolderBackup(prefs),
      ),
      folderBackupFilesProvider.overrideWithValue(const DeviceFolderBackup()),
      // Read by the More hub (appearance summary) and by screens reached from
      // it; each throws "must be overridden" if left out.
      appearancePreferencesStoreProvider.overrideWithValue(
        SharedPreferencesAppearanceStore(prefs),
      ),
      backupFilesProvider.overrideWithValue(DeviceBackupFiles(ids: ids)),
      thingsSnapshotReaderProvider.overrideWithValue(
        SqliteThingsSnapshotReader(),
      ),
      dictationFactoryProvider.overrideWithValue(SpeechToTextDictation.new),
      clockProvider.overrideWithValue(const SystemClock()),
      idGeneratorProvider.overrideWithValue(ids),
      notificationSchedulerProvider
          .overrideWithValue(_NullNotificationScheduler()),
      homeWidgetBridgeProvider.overrideWithValue(_NullHomeWidgetBridge()),
      calendarGatewayProvider.overrideWithValue(_NullCalendarGateway()),
      systemSettingsProvider.overrideWithValue(_NullSystemSettings()),
    ]);
    addTearDown(container.dispose);

    // Use the same localized context labels as first-run production seeding.
    final l10n = await AppLocalizations.delegate.load(
      locale ?? const Locale('en'),
    );
    await seedDefaultContextsIfEmpty(
      container.read(contextRepositoryProvider),
      container.read(idGeneratorProvider),
      phoneLabel: l10n.seedContextPhone,
      computerLabel: l10n.seedContextComputer,
      errandsLabel: l10n.seedContextErrands,
      homeLabel: l10n.seedContextHome,
      officeLabel: l10n.seedContextOffice,
      anywhereLabel: l10n.seedContextAnywhere,
      waitingLabel: l10n.seedContextWaiting,
    );
    await _seedShowcaseData(container, l10n, translations);

    // --- Boot ------------------------------------------------------------
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _ScreenshotApp(locale: locale),
      ),
    );
    await tester.pumpAndSettle();

    // Some Android emulator builds need this before takeScreenshot can
    // actually grab the GPU surface. Cheap to call even when not needed.
    if (defaultTargetPlatform == TargetPlatform.android) {
      await binding.convertFlutterSurfaceToImage();
      await tester.pumpAndSettle();
    }

    final router = container.read(routerProvider);

    Future<void> settle() async {
      // pumpAndSettle finishes once frames are scheduled, but the Drift
      // streams powering each screen emit on a separate microtask cycle —
      // tester.pump(timeAmount) gives them a chance to land and rebuild.
      // Mirrors the pattern in test/widget/inbox_screen_test.dart.
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
    }

    if (migrationOnly) {
      router.go('/settings/import/plainText');
      await settle();
      await container
          .read(appImportControllerProvider.notifier)
          .pasteText(
            ImportSourceApp.plainText,
            '- Book a weekend away\n- Call the dentist\n- Outline the quarterly review',
          );
      await settle();
      expect(
        container.read(appImportControllerProvider).step,
        AppImportStep.preview,
      );
      await screenshot('02-preview');
      await container.read(appImportControllerProvider.notifier).confirm();
      await settle();
      expect(
        container.read(appImportControllerProvider).step,
        AppImportStep.done,
      );
      await screenshot('03-import-result');
      return;
    }

    // 01 — Inbox: capture-zero flow visible.
    router.go('/inbox');
    await settle();
    await screenshot('01-inbox');

    // 02 — Engage / Do: context + energy + time filters.
    router.go('/do');
    await settle();
    await screenshot('02-engage');

    // 03 — Projects: outcomes + statuses.
    router.go('/projects');
    await settle();
    await screenshot('03-projects');

    // 04 — Project detail: outcome, next actions, waiting-for.
    final showcaseProjectId = container.read(_showcaseProjectIdProvider);
    if (showcaseProjectId != null) {
      unawaited(router.push('/project/$showcaseProjectId'));
      await settle();
      await screenshot('04-project-detail');
      router.pop();
      await settle();
    }

    // 05 — Process inbox: the card-stack decision tree.
    unawaited(router.push('/process'));
    await settle();
    await screenshot('05-process');
    router.pop();
    await settle();

    // 06 — Review: weekly review wizard entry + buckets.
    router.go('/review');
    await settle();
    await screenshot('06-review');

    // 07 — Capture sheet.
    unawaited(router.push('/capture'));
    await settle();
    await screenshot('07-capture');
    router.pop();
    await settle();

    // 08 — Settings: GTD primer + backup + privacy + theme.
    router.go('/settings');
    await settle();
    await screenshot('08-settings');

    // Imports and portable backups are part of the current store listing.
    router.go('/settings/import');
    await settle();
    await screenshot('09-import');

    router.go('/settings/backup');
    await settle();
    await screenshot('10-backup');
  });
}

// ---------------------------------------------------------------------------
// Minimal app shell — same router + theme as TrayzeroApp, but no
// ShareIntentListener / NotificationPermissionRefresher (those reach into
// platform channels that aren't wired in a screenshot run).
// ---------------------------------------------------------------------------

class _ScreenshotApp extends ConsumerWidget {
  const _ScreenshotApp({this.locale});

  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}

// ---------------------------------------------------------------------------
// Showcase data. Dates are relative to the real clock so labels read
// "Today / Tomorrow / In 3 days" no matter when the harness is run.
// ---------------------------------------------------------------------------

/// Holds the id of the showcase project we want to deep-link into (#04).
/// Populated by [_seedShowcaseData].
final _showcaseProjectIdProvider = StateProvider<String?>((_) => null);

Future<void> _seedShowcaseData(
  ProviderContainer container,
  AppLocalizations l10n,
  Map<String, String>? translations,
) async {
  final items = container.read(itemRepositoryProvider);
  final projects = container.read(projectRepositoryProvider);
  final ctxs = await container.read(contextRepositoryProvider).all();
  final ids = container.read(idGeneratorProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day, 17);
  final tomorrowAt9 = DateTime(now.year, now.month, now.day + 1, 9);
  final inThreeDays = DateTime(now.year, now.month, now.day + 3, 14);

  String ctxId(String name) => ctxs.firstWhere((c) => c.name == name).id;
  String copy(String english) {
    if (translations == null) return english;
    return translations[english] ??
        (throw StateError('Missing screenshot translation: $english'));
  }

  // --- Inbox -----------------------------------------------------------
  final inbox = [
    'Birthday gift idea for Mira',
    'Insurance renewal — compare 3 quotes',
    "Article: 'Deep work in the AI era'",
    'Find a dentist with weekend hours',
    'Replace bathroom light bulb',
    'Reach out to old mentor about coffee',
  ];
  for (var i = 0; i < inbox.length; i++) {
    final ts = now.subtract(Duration(hours: i));
    await items.upsert(
      Item(
        id: ids.newId(),
        title: copy(inbox[i]),
        status: ItemStatus.inbox,
        createdAt: ts,
        updatedAt: ts,
      ),
    );
  }

  // --- Projects --------------------------------------------------------
  final anniversaryProjectId = ids.newId();
  await projects.upsert(Project(
    id: anniversaryProjectId,
    title: copy("Plan parents' 40th anniversary trip"),
    outcome:
        copy('Surprise weekend booked, gifts wrapped, siblings briefed by month-end.'),
    status: ProjectStatus.active,
    createdAt: now.subtract(const Duration(days: 5)),
    updatedAt: now,
  ));
  container.read(_showcaseProjectIdProvider.notifier).state =
      anniversaryProjectId;

  await items.upsert(Item(
    id: ids.newId(),
    title: copy('Email travel agent for resort options'),
    status: ItemStatus.nextAction,
    projectId: anniversaryProjectId,
    contextId: ctxId(l10n.seedContextComputer),
    energy: Energy.low,
    timeEstimateMinutes: 15,
    createdAt: now,
    updatedAt: now,
  ));
  await items.upsert(Item(
    id: ids.newId(),
    title: copy('Pick a weekend with siblings (text group)'),
    status: ItemStatus.nextAction,
    projectId: anniversaryProjectId,
    contextId: ctxId(l10n.seedContextPhone),
    energy: Energy.low,
    timeEstimateMinutes: 5,
    createdAt: now,
    updatedAt: now,
  ));
  await items.upsert(Item(
    id: ids.newId(),
    title: copy('Mum to send passport scans'),
    status: ItemStatus.waiting,
    projectId: anniversaryProjectId,
    waitingOn: copy('Mum'),
    createdAt: now.subtract(const Duration(days: 3)),
    updatedAt: now.subtract(const Duration(days: 3)),
  ));

  final okrProjectId = ids.newId();
  await projects.upsert(Project(
    id: okrProjectId,
    title: copy('Draft quarterly review'),
    outcome: copy('Three key results, two-page brief, circulated by Friday.'),
    status: ProjectStatus.active,
    createdAt: now.subtract(const Duration(days: 2)),
    updatedAt: now,
  ));
  await items.upsert(Item(
    id: ids.newId(),
    title: copy('Outline the three key results'),
    status: ItemStatus.nextAction,
    projectId: okrProjectId,
    contextId: ctxId(l10n.seedContextComputer),
    energy: Energy.high,
    timeEstimateMinutes: 30,
    dueAt: today,
    createdAt: now,
    updatedAt: now,
  ));

  final marathonProjectId = ids.newId();
  await projects.upsert(Project(
    id: marathonProjectId,
    title: copy('Run a half marathon'),
    outcome: copy('21 km finished without injury at race pace.'),
    status: ProjectStatus.active,
    createdAt: now.subtract(const Duration(days: 14)),
    updatedAt: now,
  ));
  await items.upsert(Item(
    id: ids.newId(),
    title: copy('Book Saturday long run on calendar'),
    status: ItemStatus.nextAction,
    projectId: marathonProjectId,
    contextId: ctxId(l10n.seedContextAnywhere),
    energy: Energy.low,
    timeEstimateMinutes: 5,
    createdAt: now,
    updatedAt: now,
  ));

  await projects.upsert(Project(
    id: ids.newId(),
    title: copy('Refactor the auth module'),
    outcome: copy('Token storage migrated off Gson, mapped to compliance review.'),
    status: ProjectStatus.onHold,
    createdAt: now.subtract(const Duration(days: 30)),
    updatedAt: now,
  ));
  await projects.upsert(Project(
    id: ids.newId(),
    title: copy('Learn enough Korean for the Seoul trip'),
    outcome: copy('Read a menu and order coffee without falling back to English.'),
    status: ProjectStatus.someday,
    createdAt: now.subtract(const Duration(days: 60)),
    updatedAt: now,
  ));

  // --- Standalone Next Actions ----------------------------------------
  await items.upsert(Item(
    id: ids.newId(),
    title: copy('Call Mum'),
    status: ItemStatus.nextAction,
    contextId: ctxId(l10n.seedContextPhone),
    energy: Energy.low,
    timeEstimateMinutes: 10,
    dueAt: today,
    createdAt: now,
    updatedAt: now,
  ));
  await items.upsert(Item(
    id: ids.newId(),
    title: copy('Submit expense report'),
    status: ItemStatus.nextAction,
    contextId: ctxId(l10n.seedContextComputer),
    energy: Energy.low,
    timeEstimateMinutes: 15,
    dueAt: tomorrowAt9,
    createdAt: now,
    updatedAt: now,
  ));
  await items.upsert(Item(
    id: ids.newId(),
    title: copy('Pick up dry cleaning'),
    status: ItemStatus.nextAction,
    contextId: ctxId(l10n.seedContextErrands),
    energy: Energy.low,
    timeEstimateMinutes: 10,
    createdAt: now,
    updatedAt: now,
  ));
  await items.upsert(Item(
    id: ids.newId(),
    title: copy('Update résumé with last role'),
    status: ItemStatus.nextAction,
    contextId: ctxId(l10n.seedContextComputer),
    energy: Energy.medium,
    timeEstimateMinutes: 30,
    createdAt: now,
    updatedAt: now,
  ));
  await items.upsert(Item(
    id: ids.newId(),
    title: copy('Review pull request #142'),
    status: ItemStatus.nextAction,
    contextId: ctxId(l10n.seedContextComputer),
    energy: Energy.high,
    timeEstimateMinutes: 30,
    dueAt: inThreeDays,
    createdAt: now,
    updatedAt: now,
  ));

  // --- Waiting For (standalone) ---------------------------------------
  await items.upsert(Item(
    id: ids.newId(),
    title: copy('Reply from landlord re: lease renewal terms'),
    status: ItemStatus.waiting,
    waitingOn: copy('Landlord'),
    createdAt: now.subtract(const Duration(days: 4)),
    updatedAt: now.subtract(const Duration(days: 4)),
  ));

  // --- Someday / Maybe ------------------------------------------------
  await items.upsert(Item(
    id: ids.newId(),
    title: copy('Take a sabbatical month'),
    status: ItemStatus.someday,
    createdAt: now,
    updatedAt: now,
  ));
  await items.upsert(Item(
    id: ids.newId(),
    title: copy('Try sourdough baking'),
    status: ItemStatus.someday,
    createdAt: now,
    updatedAt: now,
  ));

  // --- Reference -------------------------------------------------------
  await items.upsert(Item(
    id: ids.newId(),
    title: copy('WiFi backup codes'),
    notes: copy('Stored in 1Password — vault: Personal/Network.'),
    status: ItemStatus.reference,
    createdAt: now,
    updatedAt: now,
  ));
}

// ---------------------------------------------------------------------------
// Minimal no-op fakes for every infrastructure port. These mirror just
// enough of the interfaces to keep providers happy — the screenshot test
// never exercises their behaviour.
// ---------------------------------------------------------------------------

class _NullHomeWidgetBridge implements HomeWidgetBridge {
  @override
  Future<void> init() async {}
  @override
  Future<void> publishInbox(InboxWidgetSnapshot snapshot) async {}
  @override
  Stream<Uri> get widgetTaps => const Stream.empty();
  @override
  Future<void> publishToday(TodayWidgetSnapshot snapshot) async {}
  @override
  Stream<void> get queueChanged => const Stream.empty();
  @override
  Future<void> checkPendingLaunch() async {}
  @override
  Future<ExternalQueue> readQueue() async => const ExternalQueue();
  @override
  Future<void> acknowledgeQueue({
    List<String> completionReceipts = const [],
    List<String> captureReceipts = const [],
    List<String> inboxActionReceipts = const [],
    List<String> todayActionReceipts = const [],
    List<String> rejectedTokens = const [],
  }) async {}
}

class _CounterIdGenerator extends IdGenerator {
  int _n = 0;
  @override
  String newId() => 'seed-${++_n}';
}

class _NullNotificationScheduler implements NotificationScheduler {
  final _responses = StreamController<NotificationActionEvent>.broadcast();

  @override
  Future<void> init() async {}

  @override
  Future<void> setLabels(NotificationLabels labels) async {}

  @override
  Future<NotificationPermission> permissionStatus() async =>
      NotificationPermission.granted;
  @override
  Future<NotificationPermission> requestPermission() async =>
      NotificationPermission.granted;

  @override
  Future<bool> canScheduleExactAlarms() async => true;
  @override
  Future<bool> requestExactAlarmsPermission() async => true;

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    String channelId = 'cleartray_reminders',
    String channelName = 'Reminders',
    ScheduleRepeat repeat = ScheduleRepeat.once,
    String? payload,
    Duration? timeoutAfter,
  }) async {}

  @override
  Future<void> cancel(int id) async {}
  @override
  Future<void> cancelAll() async {}
  @override
  Future<List<PendingNotification>> getPendingNotifications() async => const [];
  @override
  Future<List<ActiveNotification>> getActiveNotifications() async => const [];
  @override
  Future<NotificationActionEvent?> takeLaunchResponse() async => null;

  @override
  Stream<NotificationActionEvent> get responses => _responses.stream;
}

class _NullCalendarGateway implements CalendarGateway {
  @override
  Future<bool> requestPermissions() async => false;
  @override
  Future<bool> hasPermissions() async => false;
  @override
  Future<List<CalendarInfo>> listCalendars() async => const [];
  @override
  Future<String?> upsertEvent(CalendarEventDraft draft) async => null;
  @override
  Future<bool> deleteEvent({
    required String calendarId,
    required String eventId,
  }) async => true;
  @override
  Future<List<CalendarEventView>> eventsInRange({
    required String calendarId,
    required DateTime from,
    required DateTime to,
  }) async => const [];
}

class _NullSystemSettings implements SystemSettings {
  @override
  Future<bool> openAppSettings() async => true;
}

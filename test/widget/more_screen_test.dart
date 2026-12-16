import 'dart:async';

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/automatic_folder_backup.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/attention_banner.dart';
import 'package:cleartray/features/common/priority_selector.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:cleartray/features/settings/settings_screen.dart';
import 'package:cleartray/infrastructure/shared_preferences_folder_backup.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/folder_backup_fake.dart';
import '../support/harness.dart';

class _FailedBackup extends AutomaticFolderBackup {
  _FailedBackup(TestEnv env)
    : super(
        preferences: SharedPreferencesFolderBackup(env.prefs),
        files: MemoryFolderBackupFiles(),
        clock: env.clock,
        changes: const Stream.empty(),
        export: () async => pendingBackup({'version': 6, 'items': <Object>[]}),
      ) {
    state = const FolderBackupState(failed: true);
  }
}

void main() {
  late TestEnv env;

  Future<ProviderContainer> boot(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
    NotificationPermission permission = NotificationPermission.granted,
    bool backupFailed = false,
  }) async {
    ReceiveSharingIntent.setMockValues(
      initialMedia: [],
      mediaStream: const Stream.empty(),
    );
    PackageInfo.setMockInitialValues(
      appName: 'Trayzero',
      packageName: 'app.cleartray',
      version: '1.0.5',
      buildNumber: '41',
      buildSignature: '',
    );
    env = await TestEnv.create(
      prefsValues: {'onboarding_complete_v1': true, ...prefs},
    );
    addTearDown(env.dispose);
    env.scheduler.status = permission;
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = env.container([
      if (backupFailed)
        automaticFolderBackupProvider.overrideWith((ref) => _FailedBackup(env)),
    ]);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TrayzeroApp(),
      ),
    );
    container.read(routerProvider).go('/settings');
    await tester.pumpAndSettle();
    return container;
  }

  const noReminders = <String, Object>{
    'weekly_review_reminder_enabled': false,
    'reminder_lead_time_minutes': 0,
    'backup_reminder_enabled': false,
  };

  testWidgets(
    'Android settings pages keep their lists above the system navigation bar',
    (tester) async {
      final container = await boot(tester);
      tester.view.physicalSize = const Size(390, 640);
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 48);
      addTearDown(tester.view.resetPadding);
      final router = container.read(routerProvider);

      for (final path in ['/settings/reminders', '/settings/about']) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(
          tester.getBottomLeft(find.byType(ListView)).dy,
          592,
          reason: path,
        );
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'Android settings list clears system navigation beside the navigation rail',
    (tester) async {
      await boot(tester);
      tester.view.physicalSize = const Size(1000, 740);
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 48);
      addTearDown(tester.view.resetPadding);
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(tester.getBottomLeft(find.byType(ListView)).dy, 692);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'opt in, clarify an action with a priority, then clear it in the editor',
    (tester) async {
      final container = await boot(tester);
      final repo = container.read(itemRepositoryProvider);
      await repo.upsert(anItem(id: 'brief', title: 'Send the brief'));
      final router = container.read(routerProvider);
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      expect(
        container.read(actionPriorityModeProvider),
        ActionPriorityMode.disabled,
      );
      await tap(find.text('Use action priorities'));
      expect(
        container.read(actionPriorityModeProvider),
        ActionPriorityMode.highestFirst,
      );
      router.go('/process');
      await tester.pumpAndSettle();
      for (final label in [
        'Yes — there is something to do',
        'No — keep clarifying',
        "No — it's on me",
        'Yes — single next action',
        'Available now',
      ]) {
        await tap(find.text(label));
      }
      // Priority waits under More details until it holds a value.
      await tap(find.byKey(const Key('more-details-toggle')));
      final high = find.descendant(
        of: find.byType(PrioritySelector),
        matching: find.text('High'),
      );
      await tap(high);
      await tap(find.text('File as next action'));
      final filed = (await repo.getById('brief'))!;
      expect(filed.priority, ActionPriority.high);
      expect(filed.focusedAt, isNull);
      router.go('/settings');
      await tester.pumpAndSettle();
      await tap(find.text('Use action priorities'));
      router.go('/item/brief');
      await tester.pumpAndSettle();
      expect(find.byType(PrioritySelector), findsNothing);
      expect((await repo.getById('brief'))!.priority, ActionPriority.high);
      router.go('/settings');
      await tester.pumpAndSettle();
      await tap(find.text('Use action priorities'));
      router.go('/item/brief');
      await tester.pumpAndSettle();
      await tap(high);
      expect((await repo.getById('brief'))!.priority, isNull);
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets('banner shows when notifications are blocked and a reminder is '
      'in use', (tester) async {
    await boot(tester, permission: NotificationPermission.permanentlyDenied);
    expect(find.text('Reminders are blocked'), findsOneWidget);
    expect(find.text('Fix'), findsOneWidget);
    expect(
      tester.widget<AttentionBanner>(find.byType(AttentionBanner)).tone,
      AttentionTone.problem,
    );
    // The Reminders row carries the red dot only for a real block.
    expect(find.byIcon(Icons.circle), findsOneWidget);
  });

  testWidgets('never-asked permission invites and asks in place', (
    tester,
  ) async {
    await boot(tester, permission: NotificationPermission.denied);
    expect(find.text('Reminders are blocked'), findsNothing);
    expect(find.text('Fix'), findsNothing);
    expect(find.byIcon(Icons.circle), findsNothing);
    expect(find.text('Reminders off'), findsOneWidget);
    expect(
      tester.widget<AttentionBanner>(find.byType(AttentionBanner)).tone,
      AttentionTone.invitation,
    );

    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();
    expect(find.text('Turn on reminders?'), findsOneWidget);
    expect(env.scheduler.requestCount, 0);
    env.scheduler.status = NotificationPermission.granted;
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(env.scheduler.requestCount, 1);
    expect(find.text('Reminders off'), findsNothing);
    expect(find.byType(AttentionBanner), findsNothing);
  });

  testWidgets('banner is hidden when blocked but no reminder is in use', (
    tester,
  ) async {
    await boot(
      tester,
      prefs: noReminders,
      permission: NotificationPermission.denied,
    );
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Reminders are blocked'), findsNothing);
    expect(find.text('Reminders off'), findsNothing);
    expect(find.text('Fix'), findsNothing);
  });

  testWidgets('banner is hidden when permission is granted', (tester) async {
    await boot(tester);
    expect(find.text('Fix'), findsNothing);
  });

  testWidgets('a backup reminder alone counts as a reminder in use', (
    tester,
  ) async {
    await boot(
      tester,
      prefs: {...noReminders, 'backup_reminder_enabled': true},
      permission: NotificationPermission.permanentlyDenied,
    );
    expect(find.text('Reminders are blocked'), findsOneWidget);
  });

  testWidgets('banner shows backup failure and Fix opens backup', (
    tester,
  ) async {
    final container = await boot(tester, backupFailed: true);
    expect(find.text('Backup failed'), findsWidgets);
    expect(find.text('Fix'), findsOneWidget);
    await tester.tap(find.text('Fix'));
    await tester.pumpAndSettle();
    expect(_location(container), '/settings/backup');
  });

  testWidgets('reminders banner wins over backup failure (max one)', (
    tester,
  ) async {
    await boot(
      tester,
      permission: NotificationPermission.permanentlyDenied,
      backupFailed: true,
    );
    expect(find.text('Fix'), findsOneWidget);
    expect(find.text('Reminders are blocked'), findsOneWidget);
  });

  testWidgets('a backup failure outranks the reminders invitation', (
    tester,
  ) async {
    await boot(
      tester,
      permission: NotificationPermission.denied,
      backupFailed: true,
    );
    expect(find.byType(AttentionBanner), findsOneWidget);
    expect(find.text('Backup failed'), findsWidgets);
    expect(find.text('Reminders off'), findsNothing);
  });

  testWidgets('each hub row navigates to its route', (tester) async {
    final container = await boot(tester);
    final rows = <String, String>{
      'Contexts': '/settings/contexts',
      'Tags & people': '/settings/tags',
      'Areas of focus': '/settings/areas',
      'Calendar connection': '/settings/calendar-sync',
      'Appearance': '/settings/appearance',
      'Reminders': '/settings/reminders',
      'Backup & restore': '/settings/backup',
      'Import from another app': '/settings/import',
      'Support Trayzero': '/settings/support',
      'About & privacy': '/settings/about',
    };
    // Some destinations (calendar sync) show a spinner, so pump a fixed time
    // instead of settling.
    Future<void> advance() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    for (final MapEntry(key: label, value: route) in rows.entries) {
      await tester.tap(find.text(label).first);
      await advance();
      expect(_location(container), route, reason: label);
      container.read(routerProvider).pop();
      await advance();
      expect(_location(container), '/settings', reason: 'back from $label');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Language sheet hides Polish and saves a supported language choice',
    (tester) async {
      final container = await boot(tester, prefs: {'app_locale': 'pl'});
      expect(container.read(localeOverrideProvider), isNull);
      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      expect(find.text('Polski'), findsNothing);
      await tester.tap(find.text('Français'));
      await tester.pumpAndSettle();

      expect(find.text('Langue'), findsOneWidget);
      expect(find.text('Français'), findsOneWidget);
      await env.prefs.reload();
      expect(env.prefs.getString('app_locale'), 'fr');
    },
  );

  testWidgets('Skip delegation persists and changes the Clarify route', (
    tester,
  ) async {
    final container = await boot(tester);
    final router = container.read(routerProvider);
    await container.read(itemRepositoryProvider).upsert(anItem(id: 'task'));

    final setting = find.widgetWithText(
      SwitchListTile,
      'Skip delegation in Clarify',
    );
    expect(tester.widget<SwitchListTile>(setting).value, isFalse);
    await tester.tap(setting);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(setting).value, isTrue);
    await env.prefs.reload();
    expect(env.container().read(skipDelegationProvider), isTrue);

    Future<void> openClarify() async {
      unawaited(router.push<void>('/process'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yes — there is something to do'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('No — keep clarifying'));
      await tester.pumpAndSettle();
    }

    await openClarify();
    expect(find.text('Is this a single physical action?'), findsOneWidget);
    expect(find.text('Step 3 of 5'), findsOneWidget);

    final previous = find.byTooltip('Previous step');
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(find.text('Will it take less than 2 minutes?'), findsOneWidget);
    expect(find.text('Step 2 of 5'), findsOneWidget);
    await tester.tap(previous);
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(setting);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(setting).value, isFalse);
    await env.prefs.reload();
    expect(env.container().read(skipDelegationProvider), isFalse);

    await openClarify();
    expect(find.text('Can someone else do it?'), findsOneWidget);
    expect(find.text('Step 3 of 6'), findsOneWidget);
  });

  testWidgets('Reminders row summarizes how many reminders are on', (
    tester,
  ) async {
    await boot(tester, prefs: noReminders);
    expect(find.text('All off'), findsOneWidget);
  });

  testWidgets('Reminders row counts each reminder in use', (tester) async {
    await boot(
      tester,
      prefs: {...noReminders, 'backup_reminder_enabled': true},
    );
    expect(find.text('1 reminder on'), findsOneWidget);
  });

  testWidgets('Reminders row counts weekly review and due-date lead time', (
    tester,
  ) async {
    await boot(tester);
    expect(find.text('2 reminders on'), findsOneWidget);
  });

  test('Russian reminder summary uses the right plural forms', () async {
    final ru = await AppLocalizations.delegate.load(const Locale('ru'));
    expect(ru.moreRemindersSummary(0), 'Все выключены');
    expect(ru.moreRemindersSummary(1), '1 напоминание включено');
    expect(ru.moreRemindersSummary(2), '2 напоминания включены');
    expect(ru.moreRemindersSummary(5), '5 напоминаний включено');
  });

  testWidgets('priorities switch restores the last chosen sort', (
    tester,
  ) async {
    final container = await boot(
      tester,
      prefs: {'action_priority_mode': 'usualOrder'},
    );
    final toggle = find.text('Use action priorities');
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(
      container.read(actionPriorityModeProvider),
      ActionPriorityMode.disabled,
    );
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(
      container.read(actionPriorityModeProvider),
      ActionPriorityMode.usualOrder,
    );
  });

  testWidgets('workflow switches sit in their own group, calendar under Data', (
    tester,
  ) async {
    await boot(tester);
    double y(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(y('Workflow'), greaterThan(y('Third tab')));
    expect(y('Today and daily planning'), greaterThan(y('Workflow')));
    expect(y('Data'), greaterThan(y('Skip delegation in Clarify')));
    expect(y('Calendar connection'), greaterThan(y('Data')));
  });

  testWidgets('phones hide AI assistants until the desktop app ships', (
    tester,
  ) async {
    await boot(tester);
    expect(find.text('AI assistants'), findsNothing);
  });

  testWidgets(
    'desktop Settings lists AI assistants',
    (tester) async {
      await boot(tester);
      tester.view.physicalSize = const Size(1400, 1000);
      await tester.pumpAndSettle();
      expect(find.text('AI assistants'), findsOneWidget);
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );

  testWidgets(
    'desktop Settings drops the phone tab choice and stays compact',
    (tester) async {
      await boot(tester);
      tester.view.physicalSize = const Size(1400, 1000);
      await tester.pumpAndSettle();
      expect(find.text('Third tab'), findsNothing);
      expect(find.text('Contexts'), findsOneWidget);
      // Rows are compact and the list is no wider than the readable column.
      final row = find.ancestor(
        of: find.text('Contexts'),
        matching: find.byType(ListTile),
      );
      expect(tester.getSize(row).height, lessThanOrEqualTo(44));
      expect(tester.getSize(row).width, lessThanOrEqualTo(840));
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );
}

String _location(ProviderContainer c) => c
    .read(routerProvider)
    .routerDelegate
    .currentConfiguration
    .last
    .matchedLocation;

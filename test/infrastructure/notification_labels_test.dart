import 'dart:async';

import 'package:cleartray/app/notification_strings.dart';
import 'package:cleartray/core/notification_intent.dart';
import 'package:cleartray/core/notification_strings.dart';
import 'package:cleartray/infrastructure/local_notification_scheduler.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;

/// The localized words the OS shows outside each request: action buttons,
/// the iOS categories registered at init, and the Android channel name.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  const iconChannel = MethodChannel('app.cleartray/app_icon');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];
  Completer<void>? posted;
  final german = notificationStringsFor(
    lookupAppLocalizations(const Locale('de')),
  ).labels;
  final japanese = notificationStringsFor(
    lookupAppLocalizations(const Locale('ja')),
  ).labels;

  List<Map> argsOf(String method) => [
    for (final c in calls)
      if (c.method == method) c.arguments as Map,
  ];

  List<String> androidActionTitles(Map scheduleArgs) => [
    for (final a in (scheduleArgs['platformSpecifics'] as Map)['actions'] as List)
      (a as Map)['title'] as String,
  ];

  setUp(() {
    tz.initializeTimeZones();
    SharedPreferences.setMockInitialValues({});
    calls.clear();
    posted = null;
    messenger.setMockMethodCallHandler(iconChannel, (call) async {
      throw MissingPluginException();
    });
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'zonedSchedule') posted?.complete();
      if (call.method == 'pendingNotificationRequests') return const [];
      return true;
    });
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    messenger.setMockMethodCallHandler(iconChannel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  final payload = const NotificationPayload(
    kind: NotificationKind.due,
    itemId: 'item',
    title: 'Fällig: Steuer',
    body: '',
  ).encode();

  group('Android', () {
    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      AndroidFlutterLocalNotificationsPlugin.registerWith();
    });

    test('labels set before init name the channel, buttons and are saved',
        () async {
      final scheduler = LocalNotificationScheduler();
      await scheduler.setLabels(german);
      await scheduler.init();
      final channelArgs = argsOf('createNotificationChannel').single;
      expect(channelArgs['id'], 'cleartray_reminders');
      expect(channelArgs['name'], 'Erinnerungen');
      expect(channelArgs['description'], german.channelDescription);

      await scheduler.schedule(
        id: 1,
        at: DateTime.now().add(const Duration(days: 1)),
        title: 'Fällig: Steuer',
        body: '',
        payload: payload,
      );
      final scheduled = argsOf('zonedSchedule').single;
      expect(androidActionTitles(scheduled), [
        'Erledigt',
        'In 1 Std.',
        'Morgen',
      ]);
      expect(
        (scheduled['platformSpecifics'] as Map)['channelName'],
        'Erinnerungen',
      );
      final prefs = await SharedPreferences.getInstance();
      expect(
        NotificationLabels.tryDecode(prefs.getString(notificationLabelsKey)),
        german,
      );
    });

    test('a language change renames the channel; the same labels do not',
        () async {
      final scheduler = LocalNotificationScheduler();
      await scheduler.setLabels(german);
      await scheduler.init();
      calls.clear();
      await scheduler.setLabels(german);
      expect(argsOf('createNotificationChannel'), isEmpty);
      await scheduler.setLabels(japanese);
      expect(argsOf('createNotificationChannel').single['name'], 'リマインダー');
      // Android keeps no categories, so nothing is re-initialized.
      expect(argsOf('initialize'), isEmpty);
    });

    test('a headless Snooze re-posts with the saved labels', () async {
      SharedPreferences.setMockInitialValues({
        notificationLabelsKey: german.encode(),
      });
      posted = Completer<void>();
      notificationTapBackground(
        NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotificationAction,
          id: 42,
          actionId: NotificationAction.snooze.id,
          payload: payload,
        ),
      );
      await posted!.future.timeout(const Duration(seconds: 5));
      final scheduled = argsOf('zonedSchedule').single;
      expect(scheduled['title'], 'Fällig: Steuer');
      expect(androidActionTitles(scheduled), [
        'Erledigt',
        'In 1 Std.',
        'Morgen',
      ]);
      expect(
        (scheduled['platformSpecifics'] as Map)['channelName'],
        'Erinnerungen',
      );
    });

    test('a headless Snooze without saved labels falls back to English',
        () async {
      posted = Completer<void>();
      notificationTapBackground(
        NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotificationAction,
          id: 42,
          actionId: NotificationAction.snooze.id,
          payload: payload,
        ),
      );
      await posted!.future.timeout(const Duration(seconds: 5));
      expect(androidActionTitles(argsOf('zonedSchedule').single), [
        'Done',
        'In 1 hour',
        'Tomorrow',
      ]);
    });

    test('a headless Snooze before the updated app first runs keeps the '
        'buttons it has words for', () async {
      SharedPreferences.setMockInitialValues({
        notificationLabelsKey:
            '{"channel":"Erinnerungen","actions":'
            '{"done":"Als erledigt markieren","snooze":"1 Tag schlummern"}}',
      });
      posted = Completer<void>();
      notificationTapBackground(
        NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotificationAction,
          id: 42,
          actionId: NotificationAction.snooze.id,
          payload: payload,
        ),
      );
      await posted!.future.timeout(const Duration(seconds: 5));
      expect(androidActionTitles(argsOf('zonedSchedule').single), [
        'Als erledigt markieren',
        '1 Tag schlummern',
      ]);
    });

    test('a whole day offers an hour and tomorrow', () async {
      final scheduler = LocalNotificationScheduler();
      await scheduler.schedule(
        id: 1,
        at: DateTime.now().add(const Duration(days: 1)),
        title: 'Due: Tax',
        body: '',
        payload: const NotificationPayload(
          kind: NotificationKind.due,
          itemId: 'item',
          title: 'Due: Tax',
          body: '',
          wholeDay: true,
        ).encode(),
      );
      expect(androidActionTitles(argsOf('zonedSchedule').single), [
        'Done',
        'In 1 hour',
        'Tomorrow',
      ]);
    });

    test('a 10-minute button from an older build still works', () async {
      posted = Completer<void>();
      final before = DateTime.now();
      notificationTapBackground(
        NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotificationAction,
          id: 42,
          actionId: NotificationAction.snooze10Minutes.id,
          payload: payload,
        ),
      );
      await posted!.future.timeout(const Duration(seconds: 5));
      final scheduled = argsOf('zonedSchedule').single;
      final until = NotificationPayload.tryDecode(
        scheduled['payload'] as String,
      )!.snoozedUntil!;
      expect(until.difference(before).inMinutes, inInclusiveRange(9, 10));
      expect(androidActionTitles(scheduled), ['Done', 'In 1 hour', 'Tomorrow']);
    });

    test('a headless Snooze is late rather than lost without exact alarms',
        () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        if (call.method == 'canScheduleExactNotifications') return false;
        if (call.method == 'zonedSchedule') posted?.complete();
        return true;
      });
      posted = Completer<void>();
      notificationTapBackground(
        NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotificationAction,
          id: 42,
          actionId: NotificationAction.snooze10Minutes.id,
          payload: payload,
        ),
      );
      await posted!.future.timeout(const Duration(seconds: 5));
      final details =
          argsOf('zonedSchedule').single['platformSpecifics'] as Map;
      expect(details['scheduleMode'], 'inexactAllowWhileIdle');
    });
  });

  group('iOS', () {
    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      IOSFlutterLocalNotificationsPlugin.registerWith();
    });

    List<String> categoryTitles(Map initArgs, NotificationKind kind) {
      final categories = initArgs['notificationCategories'] as List;
      final category = categories.cast<Map>().singleWhere(
        (c) => c['identifier'] == 'cleartray.${kind.name}',
      );
      return [
        for (final a in category['actions'] as List)
          (a as Map)['title'] as String,
      ];
    }

    test('action categories are registered again in the new language',
        () async {
      final scheduler = LocalNotificationScheduler();
      await scheduler.setLabels(german);
      await scheduler.init();
      expect(categoryTitles(argsOf('initialize').single, NotificationKind.due), [
        german.actionLabel(NotificationAction.done),
        german.actionLabel(NotificationAction.snooze10Minutes),
        german.actionLabel(NotificationAction.snooze1Hour),
        german.actionLabel(NotificationAction.snoozeTomorrow),
      ]);
      await scheduler.setLabels(japanese);
      final reinit = argsOf('initialize').last;
      expect(argsOf('initialize'), hasLength(2));
      expect(categoryTitles(reinit, NotificationKind.weeklyReview), [
        japanese.actionLabel(NotificationAction.startReview),
        japanese.actionLabel(NotificationAction.snooze1Hour),
        japanese.actionLabel(NotificationAction.snoozeTomorrow),
      ]);
      final day = (reinit['notificationCategories'] as List)
          .cast<Map>()
          .singleWhere((c) => c['identifier'] == 'cleartray.due.day');
      expect([
        for (final a in day['actions'] as List) (a as Map)['identifier'],
      ], ['done', 'snooze_1h', 'snooze_tomorrow']);
      expect(argsOf('createNotificationChannel'), isEmpty);
    });
  });
}

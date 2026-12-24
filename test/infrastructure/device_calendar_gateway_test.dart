import 'package:cleartray/core/calendar_gateway.dart';
import 'package:cleartray/infrastructure/device_calendar_gateway.dart';
import 'package:device_calendar/device_calendar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(tzdata.initializeTimeZones);

  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(DeviceCalendarPlugin.channel, null),
  );

  // device_calendar reads an all-day end as the event's last day and adds the
  // extra Android day itself, so a one-day event starts and ends on its day.
  test('a one-day all-day event starts and ends on its own date', () {
    final (start, end) = allDayEventBounds(DateTime(2026, 12, 10, 15, 30));

    expect(start, tz.TZDateTime(tz.local, 2026, 12, 10));
    expect(end, start);
  });

  test('upsertEvent sends the same day for an all-day start and end', () async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(DeviceCalendarPlugin.channel, (call) async {
          calls.add(call);
          return 'event-1';
        });

    final id = await DeviceCalendarGateway().upsertEvent(
      CalendarEventDraft(
        calendarId: 'cal-1',
        title: 'Holiday',
        start: DateTime(2026, 12, 10),
        end: DateTime(2026, 12, 11),
        allDay: true,
      ),
    );

    expect(id, 'event-1');
    final args = calls.single.arguments as Map;
    expect(args['eventAllDay'], isTrue);
    expect(args['eventEndDate'], args['eventStartDate']);
    // Off Android the plugin rebuilds the start as device-local midnight.
    expect(
      args['eventStartDate'],
      DateTime(2026, 12, 10).millisecondsSinceEpoch,
    );
  });

  test(
    'upsertEvent always sends a status so Android updates succeed',
    () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(DeviceCalendarPlugin.channel, (call) async {
            calls.add(call);
            return 'event-1';
          });

      await DeviceCalendarGateway().upsertEvent(
        CalendarEventDraft(
          calendarId: 'cal-1',
          id: 'event-1',
          title: 'Dentist',
          start: DateTime(2026, 12, 10, 10),
          end: DateTime(2026, 12, 10, 11),
        ),
      );

      expect((calls.single.arguments as Map)['eventStatus'], isNotNull);
    },
  );

  group('month-end recurrence rules', () {
    final gateway = DeviceCalendarGateway();
    final start = DateTime(2027, 2, 28, 9);

    test('the 31st is the last day of every month, from any occurrence', () {
      for (final from in [DateTime(2027, 1, 31), start, DateTime(2027, 3, 31)]) {
        final rule = gateway.toDeviceRecurrence(
          const CalendarRecurrence(
            frequency: CalendarFrequency.monthly,
            monthDay: 31,
          ),
          from,
        );
        expect(rule.dayOfMonth, -1);
      }
    });

    test('a 30th series keeps its day from a short month', () {
      final rule = gateway.toDeviceRecurrence(
        const CalendarRecurrence(
          frequency: CalendarFrequency.monthly,
          monthDay: 30,
        ),
        start,
      );
      expect(rule.dayOfMonth, 30);
    });

    test('ordinary monthly and yearly series keep their rule', () {
      final monthly = gateway.toDeviceRecurrence(
        const CalendarRecurrence(frequency: CalendarFrequency.monthly),
        DateTime(2027, 1, 15),
      );
      expect(monthly.dayOfMonth, 15);
      final yearly = gateway.toDeviceRecurrence(
        const CalendarRecurrence(frequency: CalendarFrequency.yearly),
        DateTime(2027, 1, 15),
      );
      expect(yearly.dayOfMonth, isNull);
      expect(yearly.monthOfYear, isNull);
    });

    test('29 Feb is the last day of February', () {
      final rule = gateway.toDeviceRecurrence(
        const CalendarRecurrence(
          frequency: CalendarFrequency.yearly,
          monthDay: 29,
        ),
        DateTime(2029, 2, 28),
      );
      expect(rule.monthOfYear, MonthOfYear.Feburary);
      expect(rule.dayOfMonth, -1);
    });
  });
}

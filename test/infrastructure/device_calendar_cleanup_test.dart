import 'package:cleartray/infrastructure/device_calendar_gateway.dart';
import 'package:device_calendar/device_calendar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() {
    messenger.setMockMethodCallHandler(DeviceCalendarPlugin.channel, null);
    messenger.setMockMethodCallHandler(
      DeviceCalendarGateway.eventsChannel,
      null,
    );
  });
  // The plugin's own lookup, which iOS uses.
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

  test('confirmed native deletion does not require an event lookup', () async {
    messenger.setMockMethodCallHandler(DeviceCalendarPlugin.channel, (
      call,
    ) async {
      expect(call.method, 'deleteEvent');
      expect(call.arguments, {'calendarId': 'original', 'eventId': 'owned'});
      return true;
    });
    expect(
      await DeviceCalendarGateway().deleteEvent(
        calendarId: 'original',
        eventId: 'owned',
      ),
      isTrue,
    );
  });

  testWidgets(
    'an event already removed by the user is confirmed absent',
    variant: ios,
    (_) async {
      final methods = <String>[];
      messenger.setMockMethodCallHandler(DeviceCalendarPlugin.channel, (
        call,
      ) async {
        methods.add(call.method);
        if (call.method == 'deleteEvent') return false;
        expect((call.arguments as Map)['eventIds'], ['owned']);
        return '[]';
      });
      expect(
        await DeviceCalendarGateway().deleteEvent(
          calendarId: 'original',
          eventId: 'owned',
        ),
        isTrue,
      );
      expect(methods, ['deleteEvent', 'retrieveEvents']);
    },
  );

  testWidgets(
    'failed event lookup stays retryable instead of confirming deletion',
    variant: ios,
    (_) async {
      messenger.setMockMethodCallHandler(DeviceCalendarPlugin.channel, (
        call,
      ) async {
        if (call.method == 'deleteEvent') return false;
        throw PlatformException(code: 'permission_denied');
      });
      expect(
        await DeviceCalendarGateway().deleteEvent(
          calendarId: 'original',
          eventId: 'owned',
        ),
        isFalse,
      );
    },
  );

  testWidgets(
    'an event still present after failed deletion stays retryable',
    variant: ios,
    (_) async {
      messenger.setMockMethodCallHandler(DeviceCalendarPlugin.channel, (
        call,
      ) async {
        if (call.method == 'deleteEvent') return false;
        return '[{"eventId":"owned","calendarId":"original"}]';
      });
      expect(
        await DeviceCalendarGateway().deleteEvent(
          calendarId: 'original',
          eventId: 'owned',
        ),
        isFalse,
      );
    },
  );

  group('on Android', () {
    // The plugin reads every occurrence of a repeating event there will ever
    // be: 80 seconds with seven of them.
    testWidgets('events are looked up by id, not through the plugin', (
      _,
    ) async {
      messenger.setMockMethodCallHandler(
        DeviceCalendarPlugin.channel,
        (call) async => fail('Unexpected ${call.method}'),
      );
      messenger.setMockMethodCallHandler(DeviceCalendarGateway.eventsChannel, (
        call,
      ) async {
        expect(call.method, 'existing');
        expect(call.arguments, {
          'calendarId': '1',
          'eventIds': ['3', '4'],
        });
        return ['4'];
      });
      expect(
        await DeviceCalendarGateway().existingEventIds(
          calendarId: '1',
          eventIds: ['3', '4'],
        ),
        {'4'},
      );
    });

    for (final (what, answer, gone) in [
      ('gone', <String>[], true),
      ('still there', ['4'], false),
      ('not known', null, false),
    ]) {
      testWidgets('after a failed deletion an event $what', (_) async {
        messenger.setMockMethodCallHandler(
          DeviceCalendarPlugin.channel,
          (_) async => false,
        );
        messenger.setMockMethodCallHandler(
          DeviceCalendarGateway.eventsChannel,
          (_) async =>
              answer ?? (throw PlatformException(code: 'lookup_failed')),
        );
        expect(
          await DeviceCalendarGateway().deleteEvent(
            calendarId: '1',
            eventId: '4',
          ),
          gone,
        );
      });
    }
  });
}

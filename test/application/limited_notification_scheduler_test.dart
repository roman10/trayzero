import 'package:cleartray/application/limited_notification_scheduler.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/application/reminder_overflow.dart';
import 'package:cleartray/core/notification_intent.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/harness.dart';

void main() {
  final start = DateTime(2026, 12, 20, 9);
  DateTime day(int n) => start.add(Duration(days: n));

  late FakeNotificationScheduler os;
  late ReminderOverflow overflow;
  late LimitedNotificationScheduler scheduler;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    overflow = ReminderOverflow(await SharedPreferences.getInstance());
    os = FakeNotificationScheduler();
    scheduler = LimitedNotificationScheduler(os, overflow, limit: 3);
  });

  Future<void> due(String item, DateTime at, {DateTime? snoozedUntil}) =>
      scheduler.schedule(
        id: notificationIdFor(item, 1),
        at: at,
        title: item,
        body: '',
        payload: NotificationPayload(
          kind: NotificationKind.due,
          itemId: item,
          title: item,
          body: '',
          snoozedUntil: snoozedUntil,
        ).encode(),
      );

  Set<String?> pending() => {
    for (final p in os.pending.values)
      NotificationPayload.tryDecode(p)?.itemId,
  };

  for (final (name, order) in [
    ('soonest first', [1, 2, 3, 4, 5]),
    ('latest first', [5, 4, 3, 2, 1]),
    ('mixed', [4, 1, 5, 3, 2]),
  ]) {
    test('keeps the soonest reminders when added $name', () async {
      for (final n in order) {
        await due('d$n', day(n));
      }
      expect(pending(), {'d1', 'd2', 'd3'});
      expect(overflow.earliest!.isAtSameMomentAs(day(4)), isTrue);
    });
  }

  test('nothing is left out or recorded within the limit', () async {
    for (final n in [1, 2, 3]) {
      await due('d$n', day(n));
    }
    await due('d3', day(9)); // replaces itself, so it needs no new place
    expect(pending(), {'d1', 'd2', 'd3'});
    expect(os.cancelled, isEmpty);
    expect(overflow.earliest, isNull);
  });

  test('a reminder moved beyond the limit does not keep its old time',
      () async {
    for (final n in [1, 2, 3]) {
      await due('d$n', day(n));
    }
    // Over the limit, as after a Snooze from the Lock Screen.
    os.pending[notificationIdFor('s', 1)] = NotificationPayload(
      kind: NotificationKind.due,
      itemId: 's',
      title: 's',
      body: '',
      snoozedUntil: day(1),
    ).encode();
    await due('d1', day(30));
    expect(pending(), {'d2', 'd3', 's'});
    expect(overflow.earliest!.isAtSameMomentAs(day(30)), isTrue);
  });

  test('Snoozes and edited calendar events keep their place', () async {
    await due('snoozed', day(20), snoozedUntil: day(20));
    await due('cal-event', day(30));
    for (final n in [1, 2]) {
      await due('d$n', day(n));
    }
    expect(pending(), {'snoozed', 'cal-event', 'd1'});
    // A new Snooze gets in even though it fires last.
    await due('late', day(40), snoozedUntil: day(40));
    expect(pending(), {'snoozed', 'cal-event', 'late'});
  });

  test('standing reminders neither count nor change', () async {
    final payload = const NotificationPayload(
      kind: NotificationKind.weeklyReview,
      title: 'Review',
      body: '',
    ).encode();
    for (final n in [1, 2, 3]) {
      await due('d$n', day(n));
    }
    await scheduler.schedule(
      id: 990001,
      at: day(60),
      title: 'Review',
      body: '',
      repeat: ScheduleRepeat.weekly,
      payload: payload,
    );
    expect(os.pending[990001], payload);
    expect(pending(), {'d1', 'd2', 'd3', null});
    expect(overflow.earliest, isNull);
  });

  test('requests from an earlier build give way first', () async {
    for (final n in [1, 2, 3, 4, 5]) {
      os.pending[notificationIdFor('old$n', 1)] = NotificationPayload(
        kind: NotificationKind.due,
        itemId: 'old$n',
        title: '',
        body: '',
      ).encode();
    }
    await due('d9', day(9));
    expect(os.pending, hasLength(3));
    expect(pending(), contains('d9'));
    expect(overflow.earliest, isNotNull);
  });

  test('a cancel made after a schedule lands after it', () async {
    final scheduling = due('d1', day(1));
    final cancelling = scheduler.cancel(notificationIdFor('d1', 1));
    await Future.wait([scheduling, cancelling]);
    expect(pending(), isEmpty);
  });

  group('overflow record', () {
    test('survives a restart, and a failed pass', () async {
      await overflow.leftOut(day(8));
      await overflow.leftOut(day(5));
      await overflow.leftOut(day(9));
      await expectLater(
        overflow.duringFullPass(() async => throw StateError('boom')),
        throwsStateError,
      );
      final reloaded = ReminderOverflow(await SharedPreferences.getInstance());
      expect(reloaded.earliest!.isAtSameMomentAs(day(5)), isTrue);
    });

    test('a full pass replaces it with what the pass left out', () async {
      await overflow.leftOut(day(5));
      await overflow.duringFullPass(() => overflow.leftOut(day(7)));
      expect(overflow.earliest!.isAtSameMomentAs(day(7)), isTrue);
      await overflow.duringFullPass(() async {});
      expect(overflow.earliest, isNull);
    });
  });

  test('top-up runs only when a left-out reminder can have a place', () async {
    var passes = 0;
    final topUp = TopUpItemReminders(
      scheduler: scheduler,
      overflow: overflow,
      rearm: () async => passes++,
      limit: 3,
    );
    for (final n in [1, 2, 3]) {
      await due('d$n', day(n));
    }
    await topUp.call();
    expect(passes, 0, reason: 'everything fits');

    await due('d4', day(4));
    await topUp.call();
    expect(passes, 0, reason: 'still full of earlier reminders');

    await scheduler.cancel(notificationIdFor('d1', 1));
    await topUp.call();
    expect(passes, 1, reason: 'a place is free');

    await due('d9', day(9));
    await topUp.call();
    expect(passes, 2, reason: 'a later reminder took the place');
  });

  test('with more dated items than places, finishing some brings in the next',
      () async {
    final env = await TestEnv.create(now: start);
    final c = ProviderContainer(
      overrides: env.overrides([
        reminderOverflowProvider.overrideWithValue(overflow),
        notificationSchedulerProvider.overrideWithValue(
          LimitedNotificationScheduler(os, overflow),
        ),
      ]),
    );
    addTearDown(() async {
      c.dispose();
      await env.dispose();
    });
    // Stored latest first, the order that loses the soonest ones on iOS.
    for (var n = 70; n >= 1; n--) {
      await c.read(itemRepositoryProvider).upsert(
        Item(
          id: 'd$n',
          title: 'd$n',
          status: ItemStatus.nextAction,
          dueAt: day(n),
          createdAt: start,
          updatedAt: start,
        ),
      );
    }
    Set<String> soonest(int from, int to) => {
      for (var n = from; n <= to; n++) 'd$n',
    };
    Set<String?> dueItems() => {
      for (final p in os.pending.values)
        if (NotificationPayload.tryDecode(p) case final payload?
            when payload.kind == NotificationKind.due)
          payload.itemId,
    };

    await c.read(rearmItemRemindersProvider).call();
    final perItem = os.pending.length ~/ dueItems().length;
    final kept = iosItemReminderLimit ~/ perItem;
    expect(os.pending, hasLength(iosItemReminderLimit));
    expect(dueItems(), soonest(1, kept));

    for (var n = 1; n <= 5; n++) {
      await c.read(completeItemProvider).call('d$n');
    }
    await c.read(topUpItemRemindersProvider)!.call();
    expect(os.pending, hasLength(iosItemReminderLimit));
    expect(dueItems(), soonest(6, kept + 5));
  });
}

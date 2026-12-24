import 'dart:convert';
import 'dart:io';

import 'package:cleartray/application/drain_pending_notification_intents.dart';
import 'package:cleartray/application/handle_notification_response.dart';
import 'package:cleartray/application/next_occurrence_reminders.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/core/notification_intent.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/recurrence/successor_id.dart';
import 'package:cleartray/features/settings/settings_controller.dart'
    show reminderLeadTimeProvider;
import 'package:cleartray/infrastructure/pending_notification_intents.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../support/harness.dart';

/// A Done tapped on a reminder while the app is not running (ADR 0031): the
/// background isolate journals the tap and sets the next occurrence's
/// reminders from the payload; the next launch completes the item as of the
/// tap and reconciles. The fake scheduler stands in for the OS, which both
/// isolates share.
void main() {
  // Monday 18 May 2026, 08:00.
  final due = DateTime(2026, 5, 18, 8);
  final tap = DateTime(2026, 5, 18, 8, 5);
  final successorId = recurrenceSuccessorId('meds');
  int idOf(String item, int salt) => notificationIdFor(item, salt);

  late TestEnv env;
  late Directory tmp;
  late PendingNotificationIntents journal;
  late ProviderContainer c;
  late ItemRepository items;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 17, 20));
    tmp = await Directory.systemTemp.createTemp('headless_done_test_');
    journal = PendingNotificationIntents(
      file: File(p.join(tmp.path, 'journal.jsonl')),
    );
    c = env.container();
    items = c.read(itemRepositoryProvider);
  });

  tearDown(() async {
    await env.dispose();
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  /// Saves [item] through the app, which arms its reminders.
  Future<void> save(Item item) => c.read(saveItemProvider).call(item);

  Item meds({Recurrence? recurrence = Recurrence.daily}) => anItem(
    id: 'meds',
    title: 'Take meds',
    notes: 'Two tablets',
    status: ItemStatus.nextAction,
    dueAt: due,
    recurrence: recurrence,
  );

  /// What the background isolate does for a Done on [kind]'s reminder of
  /// [itemId] (`_completeHeadless`), against the shared fake OS.
  Future<NotificationPayload> doneWhileClosed(
    String itemId,
    DateTime at, {
    NotificationKind kind = NotificationKind.due,
  }) async {
    final salt = kind == NotificationKind.due ? 1 : 3;
    final raw = env.scheduler.pending[idOf(itemId, salt)];
    final payload = NotificationPayload.tryDecode(raw)!;
    await journal.append((
      payload: raw,
      actionId: NotificationAction.done.id,
      id: idOf(itemId, salt),
    ), at: at);
    for (final salt in [1, 2, 3]) {
      await env.scheduler.cancel(idOf(itemId, salt));
    }
    await scheduleNextOccurrenceReminders(
      payload,
      tappedAt: at,
      scheduler: env.scheduler,
    );
    return payload;
  }

  Future<void> drain() => DrainPendingNotificationIntents(
    store: journal,
    handler: HandleNotificationResponse(
      scheduler: env.scheduler,
      completeItem: c.read(completeItemProvider),
      moveToNextActions: c.read(moveItemToNextActionsProvider),
      clock: env.clock,
      navigate: (_) {},
    ),
  ).call();

  /// Fire time of the last request scheduled under [id], if still pending.
  DateTime? pendingAt(int id) => env.scheduler.pending.containsKey(id)
      ? env.scheduler.scheduled.lastWhere((s) => s.id == id).at
      : null;

  Set<int> pendingFor(String itemId) => {
    for (final salt in [1, 2, 3])
      if (env.scheduler.pending.containsKey(idOf(itemId, salt)))
        idOf(itemId, salt),
  };

  test('sets the next occurrence\'s reminders without the app', () async {
    await save(meds());
    final payload = await doneWhileClosed('meds', tap);
    expect(payload.next, isNotNull);

    expect(pendingFor('meds'), isEmpty);
    expect(pendingFor(successorId), {
      idOf(successorId, 1),
      idOf(successorId, 3),
    });
    expect(pendingAt(idOf(successorId, 1)), DateTime(2026, 5, 19, 8));
    // Soon, an hour ahead by default.
    expect(pendingAt(idOf(successorId, 3)), DateTime(2026, 5, 19, 7));
    final next = env.scheduler.scheduled.lastWhere(
      (s) => s.id == idOf(successorId, 1),
    );
    expect(next.title, 'Due: Take meds');
    expect(next.body, 'Two tablets');
    final nextPayload = NotificationPayload.tryDecode(next.payload)!;
    expect(nextPayload.itemId, successorId);
    expect(nextPayload.kind, NotificationKind.due);
    // So a Done on it sets the one after.
    expect(nextPayload.next, isNotNull);
  });

  test('the launch completes as of the tap and keeps one set of reminders',
      () async {
    await save(meds());
    await doneWhileClosed('meds', tap);
    final armed = {
      for (final id in pendingFor(successorId)) id: pendingAt(id),
    };

    env.clock.setTo(DateTime(2026, 5, 18, 20));
    await drain();

    final done = (await items.getById('meds'))!;
    expect(done.status, ItemStatus.done);
    expect(done.completedAt, tap);
    final successor = (await items.getById(successorId))!;
    expect(successor.dueAt, DateTime(2026, 5, 19, 8));
    expect(successor.recurrenceDoneCount, 1);
    expect({for (final id in pendingFor(successorId)) id: pendingAt(id)},
        armed);
    expect(pendingFor('meds'), isEmpty);
  });

  test('opened days later, the next one is still the day after the tap',
      () async {
    await save(meds());
    await doneWhileClosed('meds', tap);

    // Without the tap time this would complete on Wednesday and skip to
    // Thursday (ADR 0030).
    env.clock.setTo(DateTime(2026, 5, 20, 7));
    await drain();

    expect((await items.getById('meds'))!.completedAt, tap);
    expect((await items.getById(successorId))!.dueAt, DateTime(2026, 5, 19, 8));
    // Its reminders are in the past now.
    expect(pendingFor(successorId), isEmpty);
  });

  test('a Done on the next one, still closed, sets the one after', () async {
    await save(meds());
    await doneWhileClosed('meds', tap);
    final secondTap = DateTime(2026, 5, 19, 8, 2);
    await doneWhileClosed(successorId, secondTap);
    final third = recurrenceSuccessorId(successorId);
    expect(pendingAt(idOf(third, 1)), DateTime(2026, 5, 20, 8));

    env.clock.setTo(DateTime(2026, 5, 19, 12));
    await drain();

    expect((await items.getById('meds'))!.completedAt, tap);
    final second = (await items.getById(successorId))!;
    expect(second.status, ItemStatus.done);
    expect(second.completedAt, secondTap);
    expect((await items.getById(third))!.dueAt, DateTime(2026, 5, 20, 8));
    expect(pendingFor(successorId), isEmpty);
    expect(pendingAt(idOf(third, 1)), DateTime(2026, 5, 20, 8));
  });

  test('a Done on Soon and a start date move with the series', () async {
    await save(
      meds().copyWith(deferUntil: DateTime(2026, 5, 18, 6)),
    );
    env.clock.setTo(DateTime(2026, 5, 18, 7, 10));
    await doneWhileClosed(
      'meds',
      DateTime(2026, 5, 18, 7, 10),
      kind: NotificationKind.soon,
    );
    expect(pendingAt(idOf(successorId, 1)), DateTime(2026, 5, 19, 8));
    expect(pendingAt(idOf(successorId, 2)), DateTime(2026, 5, 19, 6));
    expect(
      env.scheduler.scheduled.lastWhere((s) => s.id == idOf(successorId, 2))
          .title,
      'Ready: Take meds',
    );
  });

  group('a due day without a time', () {
    final day = DateTime(2026, 5, 18);
    final tap = DateTime(2026, 5, 18, 9, 5);

    /// Fire times of the next occurrence's reminders by salt.
    Map<int, DateTime?> next() => {
      for (final salt in [1, 2, 3]) salt: pendingAt(idOf(successorId, salt)),
    };

    for (final (name, status, allDay) in [
      ('off the Calendar', ItemStatus.nextAction, false),
      ('of an all-day Calendar item', ItemStatus.calendar, true),
    ]) {
      test('$name gets the same next reminders as in the app', () async {
        await c.read(reminderLeadTimeProvider.notifier).set(1440);
        await save(
          meds(recurrence: Recurrence.weekly).copyWith(
            status: status,
            dueAt: day,
            dueDateOnly: true,
            isAllDay: allDay,
          ),
        );
        expect(pendingAt(idOf('meds', 1)), DateTime(2026, 5, 18, 9));
        env.clock.setTo(tap);
        await doneWhileClosed('meds', tap);
        final whileClosed = next();
        expect(whileClosed, {
          1: DateTime(2026, 5, 25, 9),
          2: null,
          3: DateTime(2026, 5, 24, 9),
        });

        await drain();
        expect((await items.getById(successorId))!.dueIsDate, isTrue);
        expect(next(), whileClosed);
      });
    }

    test('reads the same from a payload an older build wrote', () async {
      await save(meds().copyWith(dueAt: day, dueDateOnly: true));
      final id = idOf('meds', 1);
      final raw =
          jsonDecode(env.scheduler.pending[id]!) as Map<String, dynamic>;
      // Before ADR 0032: every date as its instant, and no "days".
      (raw['nx'] as Map)
        ..remove('days')
        ..['due'] = day.toUtc().toIso8601String();
      env.scheduler.pending[id] = jsonEncode(raw);
      env.clock.setTo(tap);
      final payload = await doneWhileClosed('meds', tap);
      expect(payload.next!.containsKey('days'), isFalse);
      final whileClosed = next();
      expect(whileClosed, {1: DateTime(2026, 5, 19, 9), 2: null, 3: null});
      await drain();
      expect(next(), whileClosed);
    });
  });

  test('a reminder from before this change leaves it to the launch',
      () async {
    await save(meds());
    // As scheduled by an older build: no next occurrence in the payload.
    final raw = const NotificationPayload(
      kind: NotificationKind.due,
      itemId: 'meds',
      title: 'Due: Take meds',
      body: 'Two tablets',
    ).encode();
    env.scheduler.pending[idOf('meds', 1)] = raw;
    await doneWhileClosed('meds', tap);
    expect(pendingFor(successorId), isEmpty);

    env.clock.setTo(DateTime(2026, 5, 18, 20));
    await drain();
    expect((await items.getById('meds'))!.completedAt, tap);
    expect(pendingAt(idOf(successorId, 1)), DateTime(2026, 5, 19, 8));
  });

  test('a journal entry without a tap time completes as of the drain',
      () async {
    await save(meds());
    await journal.append((
      payload: env.scheduler.pending[idOf('meds', 1)],
      actionId: NotificationAction.done.id,
      id: idOf('meds', 1),
    ));
    env.clock.setTo(DateTime(2026, 5, 18, 20));
    await drain();
    expect((await items.getById('meds'))!.completedAt, DateTime(2026, 5, 18, 20));
  });

  test('a non-repeating item carries nothing and sets nothing', () async {
    await save(meds(recurrence: null));
    final payload = await doneWhileClosed('meds', tap);
    expect(payload.next, isNull);
    expect(env.scheduler.pending, isEmpty);
  });

  test('a repeat changed before the launch is followed', () async {
    await save(meds());
    await doneWhileClosed('meds', tap);
    // Another device made it weekly meanwhile.
    final current = (await items.getById('meds'))!;
    await items.upsert(current.copyWith(recurrence: Recurrence.weekly));

    env.clock.setTo(DateTime(2026, 5, 18, 20));
    await drain();

    expect((await items.getById(successorId))!.dueAt, DateTime(2026, 5, 25, 8));
    expect(pendingAt(idOf(successorId, 1)), DateTime(2026, 5, 25, 8));
    expect(pendingAt(idOf(successorId, 3)), DateTime(2026, 5, 25, 7));
  });

  test('an item deleted before the launch leaves nothing armed', () async {
    await save(meds());
    await doneWhileClosed('meds', tap);
    await items.delete('meds');

    env.clock.setTo(DateTime(2026, 5, 18, 20));
    await drain();

    expect(await items.getById(successorId), isNull);
    expect(pendingFor(successorId), isEmpty);
  });

  test('an item completed elsewhere keeps that occurrence\'s reminders',
      () async {
    await save(meds());
    await doneWhileClosed('meds', tap);
    // Another device completed it first and moved its next one.
    env.clock.setTo(DateTime(2026, 5, 18, 9));
    await c.read(completeItemProvider).call('meds');
    final elsewhere = (await items.getById(successorId))!;
    await items.upsert(elsewhere.copyWith(dueAt: DateTime(2026, 5, 19, 10)));
    // The headless reminders are back, as the background isolate left them.
    await scheduleNextOccurrenceReminders(
      NotificationPayload.tryDecode(
        env.scheduler.scheduled
            .firstWhere((s) => s.id == idOf('meds', 1))
            .payload,
      )!,
      tappedAt: tap,
      scheduler: env.scheduler,
    );
    expect(pendingAt(idOf(successorId, 1)), DateTime(2026, 5, 19, 8));

    env.clock.setTo(DateTime(2026, 5, 18, 20));
    await drain();

    expect(pendingAt(idOf(successorId, 1)), DateTime(2026, 5, 19, 10));
    expect(pendingAt(idOf(successorId, 3)), DateTime(2026, 5, 19, 9));
  });

  test('a month-end series keeps its day through Dones while closed',
      () async {
    await save(anItem(
      id: 'rent',
      title: 'Rent',
      status: ItemStatus.calendar,
      dueAt: DateTime(2027, 1, 31, 9),
      recurrence: Recurrence.monthly,
    ));
    final february = recurrenceSuccessorId('rent');
    final march = recurrenceSuccessorId(february);
    await doneWhileClosed('rent', DateTime(2027, 1, 31, 9, 1));
    expect(pendingAt(idOf(february, 1)), DateTime(2027, 2, 28, 9));
    await doneWhileClosed(february, DateTime(2027, 2, 28, 9, 1));
    expect(pendingAt(idOf(march, 1)), DateTime(2027, 3, 31, 9));

    env.clock.setTo(DateTime(2027, 3, 1));
    await drain();
    expect((await items.getById(march))!.dueAt, DateTime(2027, 3, 31, 9));
    expect(pendingAt(idOf(march, 1)), DateTime(2027, 3, 31, 9));
  });
}

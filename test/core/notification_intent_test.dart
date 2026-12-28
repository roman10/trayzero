import 'package:cleartray/core/notification_intent.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotificationPayload codec', () {
    test('round-trips every kind, with and without an item id', () {
      for (final kind in NotificationKind.values) {
        final p = NotificationPayload(
          kind: kind,
          itemId: kind == NotificationKind.weeklyReview ? null : 'item-42',
          title: 'A title',
          body: 'Some body',
        );
        final back = NotificationPayload.tryDecode(p.encode())!;
        expect(back.kind, kind);
        expect(back.itemId, p.itemId);
        expect(back.title, 'A title');
        expect(back.body, 'Some body');
      }
    });

    test('null / empty / garbage / unknown-kind decode to null', () {
      expect(NotificationPayload.tryDecode(null), isNull);
      expect(NotificationPayload.tryDecode(''), isNull);
      expect(NotificationPayload.tryDecode('not json'), isNull);
      expect(NotificationPayload.tryDecode('[1,2,3]'), isNull);
      // A kind wire-id this build doesn't know (forward compat).
      expect(NotificationPayload.tryDecode('{"k":"future","t":"x","b":"y"}'),
          isNull);
    });

    test('missing title/body default to empty, not a throw', () {
      final p = NotificationPayload.tryDecode('{"k":"due","id":"i1"}')!;
      expect(p.kind, NotificationKind.due);
      expect(p.itemId, 'i1');
      expect(p.title, '');
      expect(p.body, '');
    });
  });

  group('actionsForKind', () {
    test('Due leads with Done, then Snoozes from short to long', () {
      expect(actionsForKind(NotificationKind.due), [
        NotificationAction.done,
        NotificationAction.snooze10Minutes,
        NotificationAction.snooze1Hour,
        NotificationAction.snoozeTomorrow,
      ]);
    });

    test('Due for a whole day skips the minutes', () {
      expect(actionsForKind(NotificationKind.due, wholeDay: true), [
        NotificationAction.done,
        NotificationAction.snooze1Hour,
        NotificationAction.snoozeTomorrow,
      ]);
    });

    // Soon deliberately ships Done only — snooze on an early warning
    // would re-post as a stale "upcoming" banner the next day, after
    // Due has already fired (the background isolate can't clamp).
    test('Soon ships Done only — no snooze', () {
      expect(
        actionsForKind(NotificationKind.soon),
        const [NotificationAction.done],
      );
    });

    test('Ready leads with triage; standing nudges with their CTA', () {
      expect(actionsForKind(NotificationKind.ready),
          [NotificationAction.moveToNextActions, NotificationAction.snooze]);
      expect(actionsForKind(NotificationKind.weeklyReview), [
        NotificationAction.startReview,
        NotificationAction.snooze1Hour,
        NotificationAction.snoozeTomorrow,
      ]);
      expect(actionsForKind(NotificationKind.backup),
          [NotificationAction.backupNow, NotificationAction.snooze]);
    });

    test('no kind has more buttons than iOS shows', () {
      for (final kind in NotificationKind.values) {
        expect(actionsForKind(kind).length, lessThanOrEqualTo(4));
      }
    });

    test(
        'mutation + snooze stay headless; only screen actions open the app',
        () {
      // Snooze re-arms in place; Done and Move-to-Next-Actions are
      // journaled when the app is dead and replayed on next launch
      // (see PendingNotificationIntents). None should bring the app
      // forward — that would interrupt the user for no payoff.
      for (final snooze in [
        NotificationAction.snooze,
        NotificationAction.snooze10Minutes,
        NotificationAction.snooze1Hour,
        NotificationAction.snoozeTomorrow,
      ]) {
        expect(snooze.foreground, isFalse,
            reason: '$snooze reschedules headlessly');
      }
      expect(NotificationAction.done.foreground, isFalse,
          reason: 'Done has no follow-up screen');
      expect(NotificationAction.moveToNextActions.foreground, isFalse,
          reason: 'Move-to-Next-Actions has no follow-up screen');
      // Start review / Back up now exist to land the user on a screen,
      // so they must bring the app forward.
      expect(NotificationAction.startReview.foreground, isTrue,
          reason: 'Start review opens the review screen');
      expect(NotificationAction.backupNow.foreground, isTrue,
          reason: 'Back up now opens settings to share');
    });
  });

  group('snoozeTarget', () {
    final now = DateTime(2026, 12, 31, 14, 30);
    NotificationPayload due({int? minutesOfDay}) => NotificationPayload(
          kind: NotificationKind.due,
          title: 't',
          body: '',
          minutesOfDay: minutesOfDay,
        );

    test('minutes, an hour and a day count from the tap', () {
      expect(snoozeTarget(NotificationAction.snooze10Minutes, due(), now),
          DateTime(2026, 12, 31, 14, 40));
      expect(snoozeTarget(NotificationAction.snooze1Hour, due(), now),
          DateTime(2026, 12, 31, 15, 30));
      expect(snoozeTarget(NotificationAction.snooze, due(), now),
          DateTime(2027, 1, 1, 14, 30));
    });

    test("tomorrow is at the reminder's own time, however late the tap", () {
      expect(
        snoozeTarget(NotificationAction.snoozeTomorrow,
            due(minutesOfDay: 9 * 60 + 15), now),
        DateTime(2027, 1, 1, 9, 15),
      );
      // A request without the time keeps the time of the tap.
      expect(snoozeTarget(NotificationAction.snoozeTomorrow, due(), now),
          DateTime(2027, 1, 1, 14, 30));
    });

    test('other actions have none', () {
      expect(snoozeTarget(NotificationAction.done, due(), now), isNull);
      expect(snoozeTarget(null, due(), now), isNull);
    });
  });

  group('snoozeNotificationId', () {
    test('Item reminders snooze in place', () {
      for (final k in [
        NotificationKind.due,
        NotificationKind.soon,
        NotificationKind.ready,
      ]) {
        expect(snoozeNotificationId(555, k), 555);
      }
    });

    test('standing reminders snooze under their reserved ids', () {
      expect(
        snoozeNotificationId(555, NotificationKind.weeklyReview),
        weeklyReviewSnoozeId,
      );
      expect(
        snoozeNotificationId(555, NotificationKind.backup),
        backupSnoozeId,
      );
      expect(weeklyReviewSnoozeId, isNot(backupSnoozeId));
    });
  });

  group('routeForPayload', () {
    NotificationPayload p(NotificationKind k, {String? id}) =>
        NotificationPayload(kind: k, itemId: id, title: 't', body: 'b');

    test('item kinds route to the item, falling back to inbox', () {
      expect(routeForPayload(p(NotificationKind.due, id: 'x')), '/item/x');
      expect(routeForPayload(p(NotificationKind.soon, id: 'y')), '/item/y');
      expect(routeForPayload(p(NotificationKind.ready, id: 'z')), '/item/z');
      expect(routeForPayload(p(NotificationKind.due)), '/inbox');
    });

    test('standing reminders route to their screens', () {
      expect(routeForPayload(p(NotificationKind.weeklyReview)), '/review');
      expect(routeForPayload(p(NotificationKind.backup)), '/settings/backup');
    });
  });

  group('decideNotificationResponse', () {
    final now = DateTime(2026, 5, 19, 9);
    const payload = NotificationPayload(
      kind: NotificationKind.due,
      itemId: 'i1',
      title: 'Due: Pay rent',
      body: '',
    );

    test('body tap (null action) opens the payload route', () {
      final d = decideNotificationResponse(
        payload: payload,
        actionId: null,
        now: now,
      );
      expect(d, isA<OpenScreen>());
      expect((d as OpenScreen).location, '/item/i1');
    });

    test('a Snooze keeps what the next Snooze and the buttons need', () {
      final d = decideNotificationResponse(
        payload: const NotificationPayload(
          kind: NotificationKind.due,
          itemId: 'i1',
          title: 'Due: Pay rent',
          body: '',
          minutesOfDay: 540,
          wholeDay: true,
        ),
        actionId: NotificationAction.snooze1Hour.id,
        now: now,
      ) as RescheduleAt;
      expect(d.at, DateTime(2026, 5, 19, 10));
      final back = NotificationPayload.tryDecode(d.payload.encode())!;
      expect(back.snoozedUntil, d.at.toUtc());
      expect(back.minutesOfDay, 540);
      expect(back.wholeDay, isTrue);
      expect(back.firingAt(now).wholeDay, isTrue);
      expect(back.firingAt(now).minutesOfDay, 540);
    });

    test('the one-day Snooze of an older build still works on every kind '
        'that had it', () {
      for (final kind in NotificationKind.values) {
        final d = decideNotificationResponse(
          payload: NotificationPayload(kind: kind, title: 't', body: ''),
          actionId: 'snooze',
          now: now,
        );
        expect(d, kind == NotificationKind.soon
            ? isA<OpenScreen>()
            : isA<RescheduleAt>());
      }
    });

    test('Snooze action reschedules one day out, same content', () {
      final d = decideNotificationResponse(
        payload: payload,
        actionId: NotificationAction.snooze.id,
        now: now,
      );
      expect(d, isA<RescheduleAt>());
      final r = d as RescheduleAt;
      expect(r.at, DateTime(2026, 5, 20, 9));
      expect(r.payload.title, 'Due: Pay rent');
      expect(r.payload.kind, NotificationKind.due);
    });

    test('an unknown action id is treated as a body tap (safe default)', () {
      final d = decideNotificationResponse(
        payload: payload,
        actionId: 'an-action-from-a-newer-build',
        now: now,
      );
      expect(d, isA<OpenScreen>());
    });

    // Defence in depth for the action-retirement case: an in-flight
    // notification scheduled by an older build can still carry a button
    // that the current build no longer offers (Snooze on Soon, as of
    // this branch). The body-tap fallback prevents the retired button
    // from re-opening the bug class the retirement closed.
    test(
        'a known action no longer offered for the kind falls back to body tap',
        () {
      final d = decideNotificationResponse(
        payload: const NotificationPayload(
          kind: NotificationKind.soon,
          itemId: 'i1',
          title: 'Soon: Pay rent',
          body: '',
        ),
        actionId: NotificationAction.snooze.id,
        now: now,
      );
      expect(d, isA<OpenScreen>());
      expect((d as OpenScreen).location, '/item/i1');
    });

    test('Done on an item-scoped payload completes that item', () {
      final d = decideNotificationResponse(
        payload: payload,
        actionId: NotificationAction.done.id,
        now: now,
      );
      expect(d, isA<CompleteItemDecision>());
      expect((d as CompleteItemDecision).itemId, 'i1');
    });

    test('Done with no item id falls back to opening (defensive)', () {
      final d = decideNotificationResponse(
        payload: const NotificationPayload(
          kind: NotificationKind.due,
          title: 'Due: orphan',
          body: '',
        ),
        actionId: NotificationAction.done.id,
        now: now,
      );
      expect(d, isA<OpenScreen>());
    });

    test('Move to Next Actions on a Ready item triages that item', () {
      final d = decideNotificationResponse(
        payload: const NotificationPayload(
          kind: NotificationKind.ready,
          itemId: 'r1',
          title: 'Ready: ship it',
          body: '',
        ),
        actionId: NotificationAction.moveToNextActions.id,
        now: now,
      );
      expect(d, isA<MoveToNextActionsDecision>());
      expect((d as MoveToNextActionsDecision).itemId, 'r1');
    });

    test('Start review / Back up now open their screens', () {
      final review = decideNotificationResponse(
        payload: const NotificationPayload(
          kind: NotificationKind.weeklyReview,
          title: 'Weekly review time',
          body: '',
        ),
        actionId: NotificationAction.startReview.id,
        now: now,
      );
      expect(review, isA<OpenScreen>());
      expect((review as OpenScreen).location, '/review/weekly');

      final body = decideNotificationResponse(
        payload: const NotificationPayload(
          kind: NotificationKind.weeklyReview,
          title: 'Weekly review time',
          body: '',
        ),
        actionId: null,
        now: now,
      );
      expect((body as OpenScreen).location, '/review');

      final backup = decideNotificationResponse(
        payload: const NotificationPayload(
          kind: NotificationKind.backup,
          title: 'Back up your data',
          body: '',
        ),
        actionId: NotificationAction.backupNow.id,
        now: now,
      );
      expect(backup, isA<OpenScreen>());
      expect((backup as OpenScreen).location, '/settings/backup');
    });
  });

  group('next occurrence (ADR 0031)', () {
    const next = {'v': 1, 'r': 'daily', 'w': [1, 3]};
    const payload = NotificationPayload(
      kind: NotificationKind.due,
      itemId: 'i1',
      title: 'Due: x',
      body: '',
      next: next,
    );

    test('round-trips, survives firingAt, and is absent from old payloads',
        () {
      final decoded = NotificationPayload.tryDecode(payload.encode())!;
      expect(decoded.next, next);
      expect(
        NotificationPayload.tryDecode(
          decoded.firingAt(DateTime.utc(2026, 5, 19, 8)).encode(),
        )!.next,
        next,
      );
      expect(
        NotificationPayload.tryDecode(
          '{"k":"due","id":"i1","t":"Due: x","b":""}',
        )!.next,
        isNull,
      );
    });

    test('a Snooze keeps it, so Done on the snoozed reminder still sets the '
        'next one', () {
      final decision = decideNotificationResponse(
        payload: payload,
        actionId: NotificationAction.snooze.id,
        now: DateTime(2026, 5, 18, 8),
      );
      expect((decision as RescheduleAt).payload.next, next);
    });
  });
}

import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/recurrence/recurrence_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Item base({
    Recurrence? r,
    int interval = 1,
    DateTime? dueAt,
    DateTime? deferUntil,
    DateTime? until,
    int? count,
    int doneCount = 0,
  }) =>
      Item(
        id: 'orig',
        title: 'Water plants',
        // Calendar keeps a hard `dueAt`, so these tests assert the rule's
        // date math directly. The next-action anchor-folding rule (Option A)
        // has its own test below.
        status: ItemStatus.calendar,
        createdAt: DateTime(2026, 5, 1),
        updatedAt: DateTime(2026, 5, 1),
        recurrence: r,
        recurrenceInterval: interval,
        dueAt: dueAt,
        deferUntil: deferUntil,
        recurrenceUntil: until,
        recurrenceCount: count,
        recurrenceDoneCount: doneCount,
      );

  test('non-recurring items roll over to null', () {
    final next = nextRecurrenceOf(base(),
        completedAt: DateTime(2026, 5, 14), newId: 'n');
    expect(next, isNull);
  });

  test('"Do it now" marks one occurrence; the next is not a two-minute item',
      () {
    final done = base(r: Recurrence.weekly, dueAt: DateTime(2026, 5, 14, 9))
        .copyWith(isTwoMin: true, isAllDay: true);
    final next = nextRecurrenceOf(done,
        completedAt: DateTime(2026, 5, 14), newId: 'n')!;
    expect(next.isTwoMin, isFalse);
    // All day describes the series, so it carries over.
    expect(next.isAllDay, isTrue);
  });

  test('daily recurrence advances dueAt by interval days', () {
    final next = nextRecurrenceOf(
      base(r: Recurrence.daily, interval: 3, dueAt: DateTime(2026, 5, 14, 9))
          .copyWith(areaId: 'home'),
      completedAt: DateTime(2026, 5, 14, 10),
      newId: 'new-id',
    );
    expect(next, isNotNull);
    expect(next!.dueAt, DateTime(2026, 5, 17, 9));
    expect(next.id, 'new-id');
    expect(next.recurrence, Recurrence.daily);
    expect(next.recurrenceInterval, 3);
    expect(next.areaId, 'home');
  });

  test('weekly recurrence advances 7 * interval days', () {
    final next = nextRecurrenceOf(
      base(r: Recurrence.weekly, interval: 2, dueAt: DateTime(2026, 5, 14)),
      completedAt: DateTime(2026, 5, 14),
      newId: 'n',
    );
    expect(next!.dueAt, DateTime(2026, 5, 14).add(const Duration(days: 14)));
  });

  test('monthly recurrence preserves day-of-month', () {
    final next = nextRecurrenceOf(
      base(r: Recurrence.monthly, dueAt: DateTime(2026, 5, 14, 9)),
      completedAt: DateTime(2026, 5, 14),
      newId: 'n',
    );
    expect(next!.dueAt, DateTime(2026, 6, 14, 9));
  });

  test('yearly recurrence preserves month + day', () {
    final next = nextRecurrenceOf(
      base(r: Recurrence.yearly, dueAt: DateTime(2026, 5, 14)),
      completedAt: DateTime(2026, 5, 14),
      newId: 'n',
    );
    expect(next!.dueAt, DateTime(2027, 5, 14));
  });

  test('rollover advances both dueAt and deferUntil when both present', () {
    final next = nextRecurrenceOf(
      base(
        r: Recurrence.weekly,
        dueAt: DateTime(2026, 5, 14),
        deferUntil: DateTime(2026, 5, 13),
      ),
      completedAt: DateTime(2026, 5, 14),
      newId: 'n',
    );
    expect(next!.dueAt, DateTime(2026, 5, 21));
    expect(next.deferUntil, DateTime(2026, 5, 20));
  });

  test('monthly recurrence clamps day to short months (Jan 31 -> Feb 28)', () {
    final next = nextRecurrenceOf(
      base(r: Recurrence.monthly, dueAt: DateTime(2026, 1, 31, 9)),
      completedAt: DateTime(2026, 1, 31),
      newId: 'n',
    );
    // 2026 is not a leap year: February has 28 days.
    expect(next!.dueAt, DateTime(2026, 2, 28, 9));
  });

  test('monthly recurrence rolls year over (Dec -> Jan next year)', () {
    final next = nextRecurrenceOf(
      base(r: Recurrence.monthly, dueAt: DateTime(2026, 12, 15)),
      completedAt: DateTime(2026, 12, 15),
      newId: 'n',
    );
    expect(next!.dueAt, DateTime(2027, 1, 15));
  });

  test('monthly with interval > 1 advances that many months', () {
    final next = nextRecurrenceOf(
      base(r: Recurrence.monthly, interval: 3, dueAt: DateTime(2026, 11, 10)),
      completedAt: DateTime(2026, 11, 10),
      newId: 'n',
    );
    expect(next!.dueAt, DateTime(2027, 2, 10));
  });

  test('yearly recurrence clamps Feb 29 to Feb 28 in non-leap years', () {
    final next = nextRecurrenceOf(
      base(r: Recurrence.yearly, dueAt: DateTime(2028, 2, 29, 8)),
      completedAt: DateTime(2028, 2, 29),
      newId: 'n',
    );
    // 2029 is not a leap year.
    expect(next!.dueAt, DateTime(2029, 2, 28, 8));
  });

  group('end condition — count cap', () {
    test('advances recurrenceDoneCount and carries the cap forward', () {
      final next = nextRecurrenceOf(
        base(r: Recurrence.daily, count: 3, dueAt: DateTime(2026, 5, 14)),
        completedAt: DateTime(2026, 5, 14),
        newId: 'n',
      );
      expect(next, isNotNull);
      expect(next!.recurrenceDoneCount, 1);
      expect(next.recurrenceCount, 3);
    });

    test('completing the final allowed occurrence ends the series', () {
      // count=3, two already done → this is occurrence 3, the last one.
      final next = nextRecurrenceOf(
        base(
          r: Recurrence.daily,
          count: 3,
          doneCount: 2,
          dueAt: DateTime(2026, 5, 16),
        ),
        completedAt: DateTime(2026, 5, 16),
        newId: 'n',
      );
      expect(next, isNull);
    });

    test('chaining produces exactly count occurrences', () {
      Item? cur =
          base(r: Recurrence.daily, count: 3, dueAt: DateTime(2026, 5, 14));
      var spawned = 0;
      while (cur != null) {
        cur = nextRecurrenceOf(cur,
            completedAt: DateTime(2026, 5, 14), newId: 'n$spawned');
        if (cur != null) spawned++;
      }
      // original + 2 spawned = 3 total occurrences.
      expect(spawned, 2);
    });
  });

  group('no anchor date — series cannot continue', () {
    test('recurring item with neither due nor defer date does not spawn', () {
      final next = nextRecurrenceOf(
        base(r: Recurrence.daily),
        completedAt: DateTime(2026, 5, 14),
        newId: 'n',
      );
      expect(next, isNull);
    });

    test('no anchor overrides a count cap — still no spawn', () {
      // Even with occurrences remaining on the count, a dateless clone
      // would be useless, so the series ends rather than cloning.
      final next = nextRecurrenceOf(
        base(r: Recurrence.daily, count: 5),
        completedAt: DateTime(2026, 5, 14),
        newId: 'n',
      );
      expect(next, isNull);
    });

    test('an anchor on either field is enough to continue', () {
      final viaDefer = nextRecurrenceOf(
        base(r: Recurrence.daily, deferUntil: DateTime(2026, 5, 14)),
        completedAt: DateTime(2026, 5, 14),
        newId: 'n',
      );
      expect(viaDefer, isNotNull);
      expect(viaDefer!.deferUntil, DateTime(2026, 5, 15));
    });
  });

  group('end condition — until date', () {
    test('stops once the next occurrence falls after the end date', () {
      final next = nextRecurrenceOf(
        base(
          r: Recurrence.weekly,
          dueAt: DateTime(2026, 5, 14),
          until: DateTime(2026, 5, 20),
        ),
        completedAt: DateTime(2026, 5, 14),
        newId: 'n',
      );
      // Next would be May 21 — past the May 20 end date.
      expect(next, isNull);
    });

    test('includes an occurrence landing on the end day itself', () {
      final next = nextRecurrenceOf(
        base(
          r: Recurrence.weekly,
          dueAt: DateTime(2026, 5, 14, 9),
          until: DateTime(2026, 5, 21),
        ),
        completedAt: DateTime(2026, 5, 14),
        newId: 'n',
      );
      expect(next, isNotNull);
      expect(next!.dueAt, DateTime(2026, 5, 21, 9));
      expect(next.recurrenceUntil, DateTime(2026, 5, 21));
    });

    test('uses deferUntil as the anchor when there is no due date', () {
      final next = nextRecurrenceOf(
        base(
          r: Recurrence.daily,
          deferUntil: DateTime(2026, 5, 14),
          until: DateTime(2026, 5, 14),
        ),
        completedAt: DateTime(2026, 5, 14),
        newId: 'n',
      );
      // Next defer date is May 15, past the May 14 end date.
      expect(next, isNull);
    });
  });

  test('weekly-by-weekday rolls over and carries the pattern forward', () {
    final completed = base(
      r: Recurrence.weekly,
      dueAt: DateTime(2026, 5, 13, 8), // a Wednesday
    ).copyWith(recurrenceByWeekdays: const [1, 3, 5]);
    final next = nextRecurrenceOf(
      completed,
      completedAt: DateTime(2026, 5, 13),
      newId: 'n',
    );
    // Wed → Fri (next selected weekday in the same week).
    expect(next!.dueAt, DateTime(2026, 5, 15, 8));
    expect(next.recurrenceByWeekdays, const [1, 3, 5]);
  });

  test('monthly nth-weekday carries the qualifier through rollover', () {
    final completed = base(
      r: Recurrence.monthly,
      dueAt: DateTime(2026, 5, 12, 9),
    ).copyWith(recurrenceMonthlyWeek: 2, recurrenceMonthlyWeekday: 2);
    final next = nextRecurrenceOf(
      completed,
      completedAt: DateTime(2026, 5, 12),
      newId: 'n',
    );
    // 2nd Tuesday of June 2026.
    expect(next!.dueAt, DateTime(2026, 6, 9, 9));
    expect(next.recurrenceMonthlyWeek, 2);
    expect(next.recurrenceMonthlyWeekday, 2);
  });

  test('rollover resets done status to next-action', () {
    final completed =
        base(r: Recurrence.daily, dueAt: DateTime(2026, 5, 14)).copyWith(
      status: ItemStatus.done,
      completedAt: DateTime(2026, 5, 14),
    );
    final next = nextRecurrenceOf(
      completed,
      completedAt: DateTime(2026, 5, 14),
      newId: 'n',
    );
    expect(next!.status, ItemStatus.nextAction);
  });

  test('a recurring Inbox item completed directly spawns a next action, '
      'not another Inbox row', () {
    // e.g. "Do it now" in Process Inbox on an imported daily task.
    final completed = base(
      r: Recurrence.daily,
      dueAt: DateTime(2026, 5, 14, 9),
    ).copyWith(status: ItemStatus.inbox);
    final next = nextRecurrenceOf(
      completed,
      completedAt: DateTime(2026, 5, 14),
      newId: 'n',
    );
    expect(next!.status, ItemStatus.nextAction);
    // Next actions anchor on deferUntil, so the advanced due folds there.
    expect(next.dueAt, isNull);
    expect(next.deferUntil, DateTime(2026, 5, 15, 9));
  });

  group('Next Action recurrence dates', () {
    test('a recurring next action can advance with just a start date', () {
      final completed = base(
        r: Recurrence.weekly,
        deferUntil: DateTime(2026, 5, 14),
      ).copyWith(status: ItemStatus.nextAction);
      final next = nextRecurrenceOf(
        completed,
        completedAt: DateTime(2026, 5, 14),
        newId: 'n',
      );
      expect(next!.dueAt, isNull);
      expect(next.deferUntil, DateTime(2026, 5, 21));
    });

    test('a repeating Next Action advances both dates', () {
      final completed = base(
        r: Recurrence.weekly,
        dueAt: DateTime(2026, 5, 14, 17),
        deferUntil: DateTime(2026, 5, 12),
      ).copyWith(status: ItemStatus.nextAction);
      final next = nextRecurrenceOf(
        completed,
        completedAt: DateTime(2026, 5, 14),
        newId: 'n',
      );
      expect(next!.status, ItemStatus.nextAction);
      expect(next.dueAt, DateTime(2026, 5, 21, 17));
      expect(next.deferUntil, DateTime(2026, 5, 19));
    });

    test('a recurring calendar item keeps its dueAt anchor', () {
      final completed = base(
        r: Recurrence.weekly,
        dueAt: DateTime(2026, 5, 14),
      ); // base() is calendar
      final next = nextRecurrenceOf(completed,
          completedAt: DateTime(2026, 5, 14), newId: 'n');
      expect(next!.status, ItemStatus.calendar);
      expect(next.dueAt, DateTime(2026, 5, 21));
    });
  });

  group('completed late: the next one is never already late', () {
    Item? complete(Item item, DateTime at, {bool catchUp = true}) =>
        nextRecurrenceOf(item, completedAt: at, newId: 'n', catchUp: catchUp);

    final daily = base(r: Recurrence.daily, dueAt: DateTime(2026, 12, 10, 8));

    test('a timed daily task skips today once its time has passed', () {
      expect(complete(daily, DateTime(2026, 12, 19, 10))!.dueAt,
          DateTime(2026, 12, 20, 8));
      expect(complete(daily, DateTime(2026, 12, 19, 8))!.dueAt,
          DateTime(2026, 12, 20, 8));
    });

    test('a timed daily task keeps today while its time is still ahead', () {
      expect(complete(daily, DateTime(2026, 12, 19, 7))!.dueAt,
          DateTime(2026, 12, 19, 8));
      // Last night's task ticked this morning leaves tonight's.
      expect(
        complete(
          base(r: Recurrence.daily, dueAt: DateTime(2026, 12, 18, 22)),
          DateTime(2026, 12, 19, 7),
        )!
            .dueAt,
        DateTime(2026, 12, 19, 22),
      );
    });

    test('date-only and all-day tasks keep today, which is not late yet', () {
      final dateOnly =
          base(r: Recurrence.daily, dueAt: DateTime(2026, 12, 10));
      expect(complete(dateOnly, DateTime(2026, 12, 19, 22))!.dueAt,
          DateTime(2026, 12, 19));
      expect(
        complete(daily.copyWith(isAllDay: true), DateTime(2026, 12, 19, 22))!
            .dueAt,
        DateTime(2026, 12, 19, 8),
      );
      // Yesterday's ticked just after midnight.
      expect(
        complete(base(r: Recurrence.daily, dueAt: DateTime(2026, 12, 18)),
                DateTime(2026, 12, 19, 0, 5))!
            .dueAt,
        DateTime(2026, 12, 19),
      );
    });

    test('on-time and early completions advance one step', () {
      for (final at in [
        DateTime(2026, 12, 8, 9),
        DateTime(2026, 12, 9, 23),
        DateTime(2026, 12, 10, 7),
        DateTime(2026, 12, 10, 23, 59),
      ]) {
        expect(complete(daily, at)!.dueAt, DateTime(2026, 12, 11, 8),
            reason: '$at');
      }
    });

    test('an interval stays on the grid of the original date', () {
      final every3 = base(
          r: Recurrence.daily, interval: 3, dueAt: DateTime(2026, 12, 1, 9));
      // 4, 7, 10, 13, 16, 19, 22.
      expect(complete(every3, DateTime(2026, 12, 17))!.dueAt,
          DateTime(2026, 12, 19, 9));
      expect(complete(every3, DateTime(2026, 12, 19, 12))!.dueAt,
          DateTime(2026, 12, 22, 9));
    });

    test('a weekly task due today again waits for today\'s time', () {
      final weekly =
          base(r: Recurrence.weekly, dueAt: DateTime(2026, 12, 10, 18));
      expect(complete(weekly, DateTime(2026, 12, 17, 9))!.dueAt,
          DateTime(2026, 12, 17, 18));
      expect(complete(weekly, DateTime(2026, 12, 17, 19))!.dueAt,
          DateTime(2026, 12, 24, 18));
      final fortnightly = weekly.copyWith(recurrenceInterval: 2);
      expect(complete(fortnightly, DateTime(2026, 12, 25))!.dueAt,
          DateTime(2027, 1, 7, 18));
    });

    test('chosen weekdays and the monthly weekday are kept', () {
      final monWedFri =
          base(r: Recurrence.weekly, dueAt: DateTime(2026, 11, 4, 8))
              .copyWith(recurrenceByWeekdays: const [1, 3, 5]);
      // Saturday 19 December: the next is Monday.
      expect(complete(monWedFri, DateTime(2026, 12, 19))!.dueAt,
          DateTime(2026, 12, 21, 8));
      final secondTuesday =
          base(r: Recurrence.monthly, dueAt: DateTime(2026, 8, 11, 9))
              .copyWith(recurrenceMonthlyWeek: 2, recurrenceMonthlyWeekday: 2);
      expect(complete(secondTuesday, DateTime(2026, 12, 19))!.dueAt,
          DateTime(2027, 1, 12, 9));
    });

    test('a month-end task keeps its day across skipped short months', () {
      final monthEnd =
          base(r: Recurrence.monthly, dueAt: DateTime(2026, 1, 31, 9));
      expect(complete(monthEnd, DateTime(2026, 2, 1))!.dueAt,
          DateTime(2026, 2, 28, 9));
      expect(complete(monthEnd, DateTime(2026, 3, 5))!.dueAt,
          DateTime(2026, 3, 31, 9));
      final leapDay =
          base(r: Recurrence.yearly, dueAt: DateTime(2028, 2, 29, 8));
      expect(complete(leapDay, DateTime(2031, 6, 1))!.dueAt,
          DateTime(2032, 2, 29, 8));
    });

    test('due and start dates move by the same number of repeats', () {
      final next = complete(
        base(
          r: Recurrence.weekly,
          dueAt: DateTime(2026, 11, 20, 17),
          deferUntil: DateTime(2026, 11, 18),
        ),
        DateTime(2026, 12, 19, 10),
      )!;
      expect(next.dueAt, DateTime(2026, 12, 25, 17));
      expect(next.deferUntil, DateTime(2026, 12, 23));
    });

    test('a start date alone, and an Inbox capture, follow the same rule', () {
      final deferOnly =
          base(r: Recurrence.daily, deferUntil: DateTime(2026, 12, 10, 8));
      expect(complete(deferOnly, DateTime(2026, 12, 19, 10))!.deferUntil,
          DateTime(2026, 12, 20, 8));
      final capture = complete(daily.copyWith(status: ItemStatus.inbox),
          DateTime(2026, 12, 19, 10))!;
      expect(capture.dueAt, isNull);
      expect(capture.deferUntil, DateTime(2026, 12, 20, 8));
    });

    test('skipped repeats do not use up the count, but the end date holds', () {
      final counted = complete(
          daily.copyWith(recurrenceCount: 3), DateTime(2026, 12, 19, 10))!;
      expect(counted.recurrenceDoneCount, 1);
      Item until(DateTime d) => daily.copyWith(recurrenceUntil: d);
      expect(
          complete(
              until(DateTime(2026, 12, 19)), DateTime(2026, 12, 19, 10)),
          isNull);
      expect(
          complete(
              until(DateTime(2026, 12, 20)), DateTime(2026, 12, 19, 10)),
          isNotNull);
    });

    test('without catching up it advances one step', () {
      expect(
          complete(daily, DateTime(2026, 12, 19, 10), catchUp: false)!.dueAt,
          DateTime(2026, 12, 11, 8));
    });

    test('a very old date and a broken interval finish at once', () {
      final ancient = base(r: Recurrence.daily, dueAt: DateTime(1, 1, 1, 8));
      final watch = Stopwatch()..start();
      expect(complete(ancient, DateTime(2026, 12, 19, 10))!.dueAt,
          DateTime(2026, 12, 20, 8));
      expect(
          complete(daily.copyWith(recurrenceInterval: 0),
              DateTime(2026, 12, 19, 10)),
          isNotNull);
      expect(watch.elapsedMilliseconds, lessThan(500));
    });
  });

  group('a month-end series keeps its day', () {
    // Completes each occurrence on its own day, as a person keeping up does.
    List<Item> series(Item first, int count) {
      final out = [first];
      for (var i = 1; i < count; i++) {
        final current = out.last;
        out.add(nextRecurrenceOf(
          current,
          completedAt: current.dueAt ?? current.deferUntil!,
          newId: 'n$i',
        )!);
      }
      return out;
    }

    test('monthly on the 31st returns to it after every short month', () {
      final dates = series(
        base(r: Recurrence.monthly, dueAt: DateTime(2027, 1, 31, 9)),
        13,
      ).map((i) => i.dueAt);
      expect(dates, [
        DateTime(2027, 1, 31, 9),
        DateTime(2027, 2, 28, 9),
        DateTime(2027, 3, 31, 9),
        DateTime(2027, 4, 30, 9),
        DateTime(2027, 5, 31, 9),
        DateTime(2027, 6, 30, 9),
        DateTime(2027, 7, 31, 9),
        DateTime(2027, 8, 31, 9),
        DateTime(2027, 9, 30, 9),
        DateTime(2027, 10, 31, 9),
        DateTime(2027, 11, 30, 9),
        DateTime(2027, 12, 31, 9),
        DateTime(2028, 1, 31, 9),
      ]);
    });

    test('the 29th and 30th through a leap February', () {
      expect(
        series(base(r: Recurrence.monthly, dueAt: DateTime(2028, 1, 30)), 4)
            .map((i) => i.dueAt),
        [
          DateTime(2028, 1, 30),
          DateTime(2028, 2, 29),
          DateTime(2028, 3, 30),
          DateTime(2028, 4, 30),
        ],
      );
      expect(
        series(base(r: Recurrence.monthly, dueAt: DateTime(2027, 1, 29)), 3)
            .map((i) => i.dueAt),
        [DateTime(2027, 1, 29), DateTime(2027, 2, 28), DateTime(2027, 3, 29)],
      );
      // Every two months from 31 December skips to February.
      expect(
        series(
          base(r: Recurrence.monthly, interval: 2, dueAt: DateTime(2026, 12, 31)),
          3,
        ).map((i) => i.dueAt),
        [DateTime(2026, 12, 31), DateTime(2027, 2, 28), DateTime(2027, 4, 30)],
      );
    });

    test('yearly on 29 February returns to it in the next leap year', () {
      expect(
        series(base(r: Recurrence.yearly, dueAt: DateTime(2028, 2, 29, 8)), 6)
            .map((i) => i.dueAt),
        [
          DateTime(2028, 2, 29, 8),
          DateTime(2029, 2, 28, 8),
          DateTime(2030, 2, 28, 8),
          DateTime(2031, 2, 28, 8),
          DateTime(2032, 2, 29, 8),
          DateTime(2033, 2, 28, 8),
        ],
      );
    });

    test('due and start dates each keep their day', () {
      final items = series(
        base(
          r: Recurrence.monthly,
          dueAt: DateTime(2027, 1, 31, 17),
          deferUntil: DateTime(2027, 1, 31, 8),
        ),
        4,
      );
      expect(items.map((i) => (i.deferUntil, i.dueAt)), [
        (DateTime(2027, 1, 31, 8), DateTime(2027, 1, 31, 17)),
        (DateTime(2027, 2, 28, 8), DateTime(2027, 2, 28, 17)),
        (DateTime(2027, 3, 31, 8), DateTime(2027, 3, 31, 17)),
        (DateTime(2027, 4, 30, 8), DateTime(2027, 4, 30, 17)),
      ]);
      // A start date early in the month is not moved by the due date's day.
      final early = series(
        base(
          r: Recurrence.monthly,
          dueAt: DateTime(2027, 1, 31),
          deferUntil: DateTime(2027, 1, 24),
        ),
        3,
      );
      expect(early.map((i) => i.deferUntil), [
        DateTime(2027, 1, 24),
        DateTime(2027, 2, 24),
        DateTime(2027, 3, 24),
      ]);
      expect(early.last.dueAt, DateTime(2027, 3, 31));
      // A start date at the end of the month before a due date early in the
      // next one.
      final startOnly = series(
        base(
          r: Recurrence.monthly,
          dueAt: DateTime(2027, 2, 1),
          deferUntil: DateTime(2027, 1, 30),
        ),
        3,
      );
      expect(startOnly.map((i) => i.deferUntil), [
        DateTime(2027, 1, 30),
        DateTime(2027, 2, 28),
        DateTime(2027, 3, 30),
      ]);
      // A start date alone.
      expect(
        series(base(r: Recurrence.monthly, deferUntil: DateTime(2027, 1, 31)),
                3)
            .map((i) => i.deferUntil),
        [DateTime(2027, 1, 31), DateTime(2027, 2, 28), DateTime(2027, 3, 31)],
      );
    });

    test('a late tick on a shortened occurrence catches up to the day', () {
      final february = nextRecurrenceOf(
        base(r: Recurrence.monthly, dueAt: DateTime(2027, 1, 31, 9)),
        completedAt: DateTime(2027, 1, 31, 10),
        newId: 'feb',
      )!;
      expect(february.dueAt, DateTime(2027, 2, 28, 9));
      expect(february.recurrenceMonthDay, 31);
      final next = nextRecurrenceOf(
        february,
        completedAt: DateTime(2027, 5, 3),
        newId: 'may',
      )!;
      expect(next.dueAt, DateTime(2027, 5, 31, 9));
      expect(next.recurrenceMonthDay, 31);
    });

    test('moving an occurrence moves the series', () {
      final february = base(r: Recurrence.monthly, dueAt: DateTime(2027, 2, 28))
          .copyWith(recurrenceMonthDay: 31);
      // To another day: the series follows it.
      final moved = february.copyWith(dueAt: DateTime(2027, 2, 20));
      final next = nextRecurrenceOf(moved,
          completedAt: DateTime(2027, 2, 20), newId: 'n')!;
      expect(next.dueAt, DateTime(2027, 3, 20));
      expect(next.recurrenceMonthDay, isNull);
      // To the 30th of a long month: the series is now on the 30th.
      final thirtieth = february.copyWith(dueAt: DateTime(2027, 3, 30));
      final after = nextRecurrenceOf(thirtieth,
          completedAt: DateTime(2027, 3, 30), newId: 'n')!;
      expect(after.dueAt, DateTime(2027, 4, 30));
      expect(after.recurrenceMonthDay, 30);
      expect(
        nextRecurrenceOf(after, completedAt: DateTime(2027, 4, 30), newId: 'm')!
            .dueAt,
        DateTime(2027, 5, 30),
      );
    });

    test('a series without the day behaves as before', () {
      // An item from an older version that already drifted to the 28th.
      final drifted = base(r: Recurrence.monthly, dueAt: DateTime(2027, 2, 28));
      final next = nextRecurrenceOf(drifted,
          completedAt: DateTime(2027, 2, 28), newId: 'n')!;
      expect(next.dueAt, DateTime(2027, 3, 28));
      expect(next.recurrenceMonthDay, isNull);
      // Days a month never shortens carry nothing.
      expect(
        nextRecurrenceOf(base(r: Recurrence.monthly, dueAt: DateTime(2027, 1, 15)),
                completedAt: DateTime(2027, 1, 15), newId: 'n')!
            .recurrenceMonthDay,
        isNull,
      );
      expect(
        nextRecurrenceOf(base(r: Recurrence.yearly, dueAt: DateTime(2027, 1, 31)),
                completedAt: DateTime(2027, 1, 31), newId: 'n')!
            .recurrenceMonthDay,
        isNull,
      );
    });

    test('other patterns ignore and drop the day', () {
      final nth = base(r: Recurrence.monthly, dueAt: DateTime(2027, 2, 26))
          .copyWith(
        recurrenceMonthlyWeek: -1,
        recurrenceMonthlyWeekday: DateTime.friday,
        recurrenceMonthDay: 31,
      );
      final next = nextRecurrenceOf(nth,
          completedAt: DateTime(2027, 2, 26), newId: 'n')!;
      expect(next.dueAt, DateTime(2027, 3, 26));
      expect(next.recurrenceMonthDay, isNull);
      final weekly = base(r: Recurrence.weekly, dueAt: DateTime(2027, 2, 28))
          .copyWith(recurrenceMonthDay: 31);
      final week = nextRecurrenceOf(weekly,
          completedAt: DateTime(2027, 2, 28), newId: 'n')!;
      expect(week.dueAt, DateTime(2027, 3, 7));
      expect(week.recurrenceMonthDay, isNull);
    });
  });

  group('last day of the month', () {
    Item monthly(DateTime due, {int? monthDay = 31, int? count, DateTime? until}) =>
        Item(
          id: 'i',
          title: 'Close the books',
          status: ItemStatus.nextAction,
          createdAt: due,
          updatedAt: due,
          dueAt: due,
          recurrence: Recurrence.monthly,
          recurrenceMonthDay: monthDay,
          recurrenceCount: count,
          recurrenceUntil: until,
        );

    test('repeats on every month end, whatever month it starts in', () {
      expect(firstRepeats(monthly(DateTime(2027, 2, 28)), max: 4), [
        DateTime(2027, 2, 28),
        DateTime(2027, 3, 31),
        DateTime(2027, 4, 30),
        DateTime(2027, 5, 31),
      ]);
    });

    test('is told apart from a fixed day', () {
      bool last(DateTime date, int? monthDay) => monthly(
        date,
        monthDay: monthDay,
      ).recurrenceRule!.isOnLastDay(date);
      expect(last(DateTime(2027, 2, 28), 31), isTrue);
      expect(last(DateTime(2027, 1, 31), null), isTrue);
      expect(last(DateTime(2027, 2, 28), null), isFalse);
      expect(last(DateTime(2027, 2, 28), 30), isFalse);
      // Moved off the month's end, the series follows its new day.
      expect(last(DateTime(2027, 2, 15), 31), isFalse);
    });

    test('the preview stops where the series does', () {
      final start = DateTime(2027, 1, 31);
      expect(firstRepeats(monthly(start, count: 2)), hasLength(2));
      expect(
        firstRepeats(monthly(start, until: DateTime(2027, 2, 28))),
        [start, DateTime(2027, 2, 28)],
      );
    });
  });
}

# ADR 0030 — Late repeats catch up in one tick

- Status: Accepted
- Date: 2026-12-19

## Context

Completing a repeating item created the next one a single repeat after the
old date. A daily task last due on 10 December and ticked on the 19th came
back due on the 11th, "8 days late", and took ten ticks to catch up. Missed
repeats are not a debt to pay off one by one.

## Decision

**The next one is never already late.** It is the first repeat in the rule's
own pattern that is not late at the moment of completion. "Late" is the test
Do already uses (`isLateDate`): the day has passed, or the item was timed
earlier today and that time has passed. A date-only or all-day item is not
late until its day is over. So, for an item completed on 19 December:

| Last due | Completed | Next |
| --- | --- | --- |
| Daily, 10 Dec 08:00 | 10:00 | 20 Dec 08:00 |
| Daily, 10 Dec 08:00 | 07:00 | 19 Dec 08:00 |
| Daily, 10 Dec, date only or all day | any time | 19 Dec |
| Weekly, 12 Dec 18:00 | 09:00 | 19 Dec 18:00 |
| Weekly, 12 Dec 18:00 | 19:00 | 26 Dec 18:00 |

A repeat that is still open today stays. The app cannot tell whether a late
tick was for the missed one or for today's, and the two mistakes are not
equal: an extra row costs one tick, while a dropped one disappears silently.
Last night's task ticked in the morning, or just after midnight, must not
take today's with it.

On-time and early completions advance one repeat, as before. Completions
queued by a widget or notification count from the tap.

- The pattern holds: time of day, weekdays, the monthly weekday and the
  interval's grid. The date is counted from the old one rather than repeat by
  repeat, so 31 January ticked in March gives 31 March, not 28 March. A single
  step is unchanged (31 January to 28 February), and the series returns to its
  day afterwards (see "Month-end days" below).
- The due date decides, or the start date when there is no due date. Both
  move by the same number of repeats.
- Skipped repeats do not count towards "repeat N times". An end date still
  ends the series when the next repeat falls after it.
- Appointments that complete themselves (ADR 0016) took place, so they still
  catch up occurrence by occurrence (`catchUp: false`), and each one counts.

Two devices that complete the same item at different times can compute
different dates. Both write the same successor id (ADR 0020), so sync merges
them into one item whose date is the last one written.

**"Missed since".** Do's Due group on desktop says "Missed since Dec 10" on a
repeating item two or more days late, instead of "9 days late". Other items,
"since yesterday" and "since 9:00 AM" are unchanged.

**Month-end days (2026-12-20).** Each occurrence used to be counted from the
one before, so a series on the 31st became 28 February, then 28 March for
good (and 29 February yearly became 28 February for good). The occurrence
now carries the day its series falls on (`Item.recurrenceMonthDay`, 29 to 31)
when a short month shortened it: 31 Jan, 28 Feb, 31 Mar, 30 Apr; yearly 29 Feb,
28 Feb, …, 29 Feb in the next leap year. Due and start dates each keep their
own day.

- The day is only honoured on a date where the series would land: the day
  itself, or a shorter month's last day. Moving an occurrence anywhere else
  moves the series to the new day. Moving it to exactly that last day (31st
  series, moved to 30 April) keeps the 31st.
- No new column: it is stored in the monthly-weekday column, which is unused
  while the monthly week is empty, as 1 to 3 for the 29th to 31st. Backups
  and device sync carry it in that field, so older versions read a plain
  day-of-month rule, carry the value forward, and see a valid weekday if they
  switch the rule to "Nth weekday".
- Only one day is stored. A due date on the 31st with a start date on the
  29th or 30th: the start date moves to the 31st after the first short month.
- Series that already drifted to the 28th look like series on the 28th and
  stay there.

### Month-end series in the system calendar

The exported series uses `recurrenceMonthDay`, not the current occurrence's
day, so it is the same from 31 Jan, 28 Feb and 31 Mar. `device_calendar` 4.3.3
takes one `dayOfMonth` integer on both platforms (BYMONTHDAY on Android,
`daysOfTheMonth` on iOS) and no BYSETPOS without a weekday, so "29th to 31st,
clamped" cannot be written:

- 31st: `BYMONTHDAY=-1`, the last day of every month. Exactly the app's dates.
- 30th, and 29th: `BYMONTHDAY=30` or `29`. The calendar has no event in a
  month too short for it; the app puts one on the last day. The current
  occurrence still shows, as the series start.
- Yearly 29 Feb: `BYMONTH=2;BYMONTHDAY=-1`, the app's 28 or 29 Feb.

Ordinary series export as before. Not yet checked in a real calendar app.

**Last day of the month (2026-12-26).** The monthly editor offers "On day N",
"Last day" and "Day of week". Last day is day 31, which a shorter month
shortens to its own last day, so it needs no new field. Choosing it moves the
item's date to its month's end; the first dates of the series are listed below
the choice, so the move is visible. A series on the 31st already was this one
and reads "on the last day".

## Rejected

- Treating today's repeat as done whatever its time: a late tick in the
  morning would drop this evening's.
- Repeating from the completion date: it would lose the weekday, the day of
  the month and the interval's grid.

## Consequences

- A date-only daily item ticked days late comes back once, due today. One more
  tick moves it to tomorrow.
- A published calendar series moves to the new date in one update; the
  skipped days leave the device calendar, as they did after repeated ticks.
- Phone cards, the daily plan and row tooltips still say "Overdue · 9d".

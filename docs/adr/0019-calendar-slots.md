# ADR 0019 — Calendar items have a length and can be all day

- Status: Accepted
- Date: 2026-12-05
- Amended by: ADR 0032 (a date without a time is a day)

## Context

Every Calendar item was treated as one hour long. Published events ended an
hour after they started (ADR 0014), and an appointment cleared itself one hour
after its start (ADR 0016), whatever it really took. A three-hour workshop
showed as one hour in the device calendar and left Trayzero while still on.
Calendar import kept only an event's start, so imported events lost their
length too.

GTD's calendar holds day-specific actions and information as well as
time-specific ones ("call the bank on Tuesday", a public holiday). Trayzero's
Calendar date always asked for a time, so these needed an invented time, a
reminder at that time and a timed event.

The app already reads a due date at local midnight as "no time" for display.
That convention is not reliable enough to decide behaviour on its own: the
Apple Reminders importer deliberately keeps a reminder set for midnight as a
timed item, and a person can choose 12:00 AM.

## Decision

**Length.** A timed Calendar item lasts its time estimate, or one hour when it
has none (`calendarSlotEnd`, `defaultCalendarSlotLength`). That length sets the
published event's end and when an appointment clears. No new field: the time
estimate keeps its label and presets, and the Today total and Daily Plan keep
reading it. In the item editor, a timed Calendar item shows the time estimate
under Scheduled, with a hint that it sets the length, instead of under More
details. Other lists keep it under More details.
Amended 2026-12-19: Clarify's details show it the same way, in the date card
of a timed Calendar filing. There, in the item editor and in the desktop
inspector, a timed Calendar item offers lengths rather than task estimates:
15 min, 30 min, 1 h, 2 h, 3 h and **Other**, which takes 1 to 1440 minutes.
Every other place keeps the task presets (5 to 120 min). Calendar import saves an
event's length as the time estimate, except for one-hour events, which the
default already covers.

**All day.** `Item.isAllDay` (schema v25, default `false`) marks a Calendar
item for a day. Its due date is kept at local midnight
(`enforceItemInvariants`). It reminds at the same morning hour as a date-only
defer, has a "Soon" reminder only for a lead of a day or more (amended
2026-12-20, ADR 0032), is not overdue until its day has passed (already true
of every due date), lasts until the next midnight, and is published as an all-
day event. Imported all-day events keep the flag. The switch, **All day**,
sits under the date in the item editor and in Clarify's Calendar details.
Turning it off asks for a time on the same day. Like Just show up, the flag
only acts while the Item is on Calendar, and filing to Calendar with a newly
picked time clears it.

The gateway hands the device calendar plugin the item's local midnight as both
start and end. The plugin reads an all-day end as the event's last day and
converts for each platform itself (UTC midnights and an exclusive end on
Android, local midnights on iOS); passing the next midnight as the end gave a
two-day event on Android.

"Do it now" on a repeating Inbox item no longer copies its two-minute mark to
the next occurrence: the mark belongs to the occurrence that was done.

## Consequences

- Backup format stays v11; `isAllDay` is an optional field that older backups
  read as `false`.
- Existing Calendar items keep their time and their one-hour length unless
  they already had a time estimate, which now also sets their length.
- A timed Calendar item at exactly midnight stays timed; only the switch makes
  an item all day.

## Rejected alternatives

- **A separate duration field.** A second number next to the time estimate
  would mean the same thing on Calendar and add a field.
- **Midnight means all day.** Simpler, with no schema change, but it would turn
  Apple Reminders' midnight reminders and any 12:00 AM choice into all-day
  items.
- **A deadline without a time for Next Actions and a "Waiting since" date.**
  Considered with this change and deferred.

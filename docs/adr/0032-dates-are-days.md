# ADR 0032 — A date without a time is a day, the same day everywhere

- Status: Accepted
- Date: 2026-12-20
- Amends: ADR 0019 (all-day items), ADR 0020 (device sync), ADR 0031
  (reminder payload)

## Context

A date without a time (an all-day Calendar item, a due or start date
without a time, a Project's due date, a repeat's end date) was stored as
the Unix instant of local midnight on the device that saved it, and "no
time" was read off the value: midnight here means a date. Device sync sent
the same integers. Backups wrote local wall-clock time, so backup and sync
already disagreed.

That holds only while every device stays in one time zone. Saved in
Singapore, an all-day item for 10 May is 9 May 17:00 in London: it showed
on the wrong day, an appointment completed itself a day early, the next
save snapped it to 9 May for good, and a repeating one moved its whole
series. Travelling east, midnight became 07:00, so the value stopped
looking like a date: its "Ready:" or all-day reminder fired at the wrong
hour and a start date was treated as a time.

## Decision

**The rule.** A date without a time is a calendar date: 10 May is 10 May on
every device and after any trip. A value with a time stays a moment: 3 pm in
Singapore is 8 am in London. Reminders of a date fire at the configured
morning hour of that day in the zone the device is in when they fire.

**Storage (schema v37).** Each date keeps its instant column and gains a day
column, `YYYY-MM-DD`: `items.due_date`, `items.defer_date`,
`items.recurrence_until_date`, `projects.due_date`.

| Day column | Meaning |
| --- | --- |
| `2026-05-10` | A date: read as this device's local midnight of 10 May. The instant beside it is that day's local midnight where it was set, kept for older versions, the Android widget's fallback and `IS NULL` tests. This version never reads it. |
| null | The instant is a moment (or there is none). |
| empty | Written by a version before v37 and received through sync (below): the instant is read as that version reads it, a date when it is local midnight here, until this device saves the row again. |

The day says whether a value is a date, so a moment that falls on midnight
somewhere (8 am in Singapore is 00:00 in London) is never taken for a date.
`readStoredDate` and `storedDateOf` (`lib/data/date_columns.dart`) are the
only conversion, used by the mappers, the Project details save and the
reminder-date read. A repeat's end date is always a day.

**In the app.** Everything still works with local `DateTime`s: a date is the
local midnight of its day, whatever the zone, so lists, Calendar days,
overdue, the day line and calendar export read it as before. `Item.dueIsDate`,
`Item.deferIsDate` and `Project.dueIsDate` say what a value is. An all-day
Calendar item is a date; on other lists the All day flag is dormant and says
nothing. Otherwise the stored answer decides (`dueDateOnly`,
`deferDateOnly`), and for a value the app has just made, local midnight, as a
date picker gives it, except on Calendar, where a timed item at 12:00 AM
stays timed (ADR 0019). A new date
from `copyWith` is judged afresh unless the caller passes what it is. The
places that must not guess pass it: the next occurrence of a repeat keeps
its dates' kinds, the Ready reminder of a timed start date at midnight here
fires at that moment, undoing "Unschedule" restores the kind, and the due
date pickers and Clarify pass what was chosen (below).

**SQL.** The queries that compare a due date with a moment (appointments
that have started, the Weekly Review's past calendar) compare a date's day
with the local day instead (`_dueBefore`), and lists ordered by due date are
ordered again by the local value. `IS NULL` tests are unchanged.

**Upgrade (v36 → v37).** Each value is read in the device's zone at upgrade,
as the app showed it the moment before: an all-day Calendar item and a
repeat's end are the local day of their instant; a due date off Calendar, a
start date or a Project due date at local midnight is that day; everything
else is a moment. It runs in the upgrade's transaction, writes only empty day
columns, and is not captured by sync: every device converts its own rows as
it showed them. A value moved by an earlier trip, or that two devices
already showed on different days, cannot be told from one saved that way and
is kept as shown.

**Device sync.** Ops carry columns, so the day columns sync like any new
column. Two rules keep versions apart:

- *A date's instant and day travel together.* The outbox drain and
  snapshots add the partner of either column to every op that carries one
  (`SyncedTable.datePairs`). So an op with an instant and no day came from a
  version before v37.
- *Such an op marks the day empty.* `OpApplier` stores `''` as the day
  (null when the instant is null) with the instant's stamp, so the old
  version's edit is shown as that version shows it rather than hidden behind
  a stale day, and every device stores the same values. The next local save
  turns it into a day or a moment, which syncs.

*Saving a row does not touch a date that is the same day.* Rows are saved
whole, and the local midnight of 10 May differs by zone, so renaming in
London an item saved in Singapore would have rewritten its instant, sent its
date as edited now, and undone a newer date London had not seen. Every write
of a whole row or of Project details (`keepingDateInstants`) keeps the stored
instant when the stored day equals the new one. The instant is therefore the
local midnight where the *date* was last set, alike on every device. A day
that is new or changed, or empty from an older version, is written with its
instant and syncs; so the first save here of a row an older version dated
does send its date, once.

The count after a Merge join (`JoinTally`) compares dates as they read here,
not by column, so neither the same day from another zone nor an older
version's missing day counts as a difference.

Versions before v37 (1.0.12 and builds of schema 33 to 36) park the day
columns as unknown (ADR 0020 §6), apply the instant, and behave exactly as
before: the instant is the local midnight where the date was last set,
right in that zone. When they update, the upgrade gives each day column its
instant's field clock in `sync_rows`, so a parked day applies if it is as new
as the instant there (it came with it) and loses to a later edit made on the
old version. No sync format change is needed and no device stops syncing.

**Backups (format 16).** A date is written as its day (`"2026-05-10"`) and a
moment as its UTC instant (`…Z`), so a restore in another zone keeps both.
Older backups held local wall-clock time and still read as before: midnight
is a date. Following the backup convention, versions that read format 15 or
older refuse a format 16 file ("Unsupported backup format version"). Other
timestamps (created, completed, focused) are unchanged.

**Choosing a due date.** Off the Calendar a day is enough. The due date
picker has an *Add a time* row, which says when a day without one reminds;
a time added there shows in the row and can be removed. The picker returns
the value and what it is (`PickedDue`), so a chosen 12:00 AM is a moment. A
due day is shown as its day and a chosen midnight with its time, everywhere
an item's due date is shown (`Item.dueIsDate`). Calendar items still ask for
a day and a time, with the All day switch (ADR 0019).

**Reminders.** Reminders are scheduled from the local values, so a date's
reminder is at the morning hour of its day here. `dueReminderTimes` is the
one rule for when Due and Soon fire, used by the save, the re-arm, a Done
from a closed app and the sweep of outdated notifications:

- A due day without a time, on any list, and an all-day Calendar item remind
  once, at the morning hour. Before 1.0.13 a due day off the Calendar counted
  as due at midnight: it reminded at 11 PM the evening before and at 12 AM.
- The early reminder ("Remind me before due time") applies to them only from
  a lead of one day, at the morning hour that many calendar days earlier. An
  hour before a day means nothing, so shorter leads give no Soon.
- A due time is unchanged: Due at that time, Soon the lead before it.

Quick capture, importers and the AI assistant save a due date without a time
as a day too. Until 1.0.13 they gave it the morning hour as its time, to avoid
the midnight reminder. Items saved that way keep their time: nothing tells
them from a time someone chose.

The morning hour is the setting that was "Deferred items remind me at", now
"Items without a time remind me at", with its saved value. A change to it, or
to the early reminder, moves the reminders of existing items at once
(`RearmOnSettingChange`); before, they moved at the next launch.

A time zone change re-arms every reminder at the next launch (`LaunchGate`,
time zone condition). The reminder payload for a Done from a closed app (ADR
0031) writes a date as its day and marks that it does (`days`), so the next
occurrence lands on the right day if the zone changes before the tap; older
payloads read as before. An app that stays in memory across a zone change
re-arms when it is next opened (`RearmOnTimeZoneChange`). Until then its
reminders keep the moments set in the old zone.

**Assistant Undo.** A logged step (ADR 0023) keeps a date's day beside its
instant, so undoing it after a trip puts back that day. Older steps read as
before.

**Android widget.** The quick check for when tomorrow's plan has candidates
compares a date's day with today's date; on a database not yet upgraded it
falls back to the old query.

## Consequences

- Schema v37; backup format 16.
- An all-day appointment no longer completes itself a day early, and a
  repeating date-only series no longer moves when a device changes zone.
- Rows written by a version before v37 and received after this device
  upgraded keep the old behaviour until saved here.
- A due date set to exactly 12:00 AM is a time, on every list.
- "Late" still treats a value at local midnight as a date, so a moment that
  falls on midnight in this zone is not late until its day is over. A start
  date that does so shows without a time, unless it was saved as one (quick
  capture's "Monday at 12am").
- Another device's all-day item no longer gets its instant snapped to this
  device's midnight after a sync (`Reconciler.normalizeItems` no longer
  writes dates).

## Not repaired

- Values an earlier trip or a device in another zone already shifted. They
  cannot be told from values saved that way, so the upgrade keeps what each
  device showed. Two devices that showed one item on different days keep
  their own days until it is edited; an edit of its date syncs both columns
  and settles it.
- Old versions still in a sync space keep their bug for what they save.

## Rejected alternatives

- **Store a date as UTC midnight in the existing column.** No new column,
  but older versions would read UTC midnight as a moment: 8 am in Singapore,
  the evening before in New York, and their next save would move it. Safe
  only behind a sync format change that stops every older device until it
  updates.
- **Read "date" off UTC midnight.** A moment at 8 am in Singapore is UTC
  midnight; it would become a date. The day column removes the guess.
- **A flag beside the instant.** Readers would still need the writer's zone
  to find the day.
- **Convert values from older versions while applying sync.** The day would
  depend on the reading device's zone, so devices in different zones would
  store different values for good.
- **A newer segment format.** Would stop 1.0.12 devices from syncing until
  updated; parking unknown columns already keeps them correct.

## Validation

- `test/time_zone/travel_test.dart`, run by
  `tool/test_time_zone_travel.sh` (a CI step) in separate processes under
  different `TZ` values (Dart's local zone cannot change within a process): a database, a
  backup and a sync space written in one zone are read, upgraded, restored,
  synced, completed and re-armed in another, westward and eastward.
- In-process tests craft values saved in another zone with the `timezone`
  package: upgrade of local-midnight rows, a moment at UTC midnight staying a
  moment, ops from older versions, the pairs travelling together, backups of
  every format.

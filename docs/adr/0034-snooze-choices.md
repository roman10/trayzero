# 0034: Short Snoozes on the reminder itself

Status: accepted, 2026-12-26. Android buttons revised 2026-12-29.

## Context

Snooze was one button that waited a day, so it could not help with a reminder
for a set time. It gave no sign of when the reminder would return. A Snooze is
handled by a background isolate with no database, and Android shows three
buttons at most.

## Decision

The buttons depend on the reminder:

| Reminder | Buttons |
|---|---|
| Due at a time | Done, 10 minutes (iOS only), 1 hour, tomorrow |
| Due on a day | Done, 1 hour, tomorrow |
| Weekly review | Start review, 1 hour, tomorrow |
| Ready, backup | as before, with Snooze 1 day |
| Soon | Done only, as before |

- Android has room for three, with short labels ("In 1 hour"), since they
  share one row. It leaves out the 10 minutes, so every Due reminder has the
  same buttons there. At first it left out tomorrow on a task due at a time,
  which left no quick answer for "not today". Reminders scheduled by that
  build carry the 10-minute button until the updated app first runs, and it
  still works.
- Tomorrow means tomorrow at the reminder's own time. The payload carries that
  time (`tod`) and whether the reminder is for a day (`day`).
- iOS fixes a category's buttons, so a Due for a day has its own category,
  `cleartray.due.day`.
- The old action id `snooze` keeps meaning one day. Reminders scheduled before
  the update still carry it on Android.
- A Snooze moves only the alert, never the Item's dates. The editor shows
  "Reminds again" with its time, and a button that drops it.
- A Snooze belongs to the dates it delays. Saving other changes to the Item
  keeps it, with the new title, notes and repeat. A new date, or finishing the
  Item, drops it. Before this, adding a note silently cancelled it.
- A headless Snooze goes through the same scheduler as the app, so Android
  without exact alarms gets a late reminder instead of none.

## Consequences

- Snoozes stay on the device they were made on; they are not synced.
- Until the updated app first runs, a headless Snooze has only the previous
  build's saved labels, so on Android it repeats that build's buttons.
- Changes to several Items at once still drop their Snoozes.
- The editor rereads the OS schedule when the app returns, after a save and
  when the Snooze fires, because the OS does not report changes.

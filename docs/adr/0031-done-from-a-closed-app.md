# ADR 0031 — Done from a closed app sets the next reminder

- Status: Accepted
- Date: 2026-12-20
- Amended by: ADR 0032 (a date without a time is a day)

## Context

Done on a reminder runs in a background isolate when the app is not running.
That isolate has no database, so it journals the tap and cancels the item's
reminders; the next launch replays the journal through `CompleteItem`. A
repeating item's next occurrence, and its reminders, therefore only existed
once the app was opened. A daily "Take meds" ticked from Monday's
notification gave no reminder on Tuesday, or any day after, until then.

The replay also completed the item as of the launch, not the tap, so the
catch-up of ADR 0030 skipped the days in between.

## Decision

**The journal records the tap time,** and the replay completes the item as
of it. A completion and its next occurrence are what they would have been in
the app at the tap. Entries without it (from older builds) complete as of
the launch, as before.

**A repeating item's Due and Soon reminders carry the next occurrence.** The
payload holds what the background isolate needs, without the database: the
item's status, dates and repeat rule, the lead time and morning hour, and the
reminder titles and Ready text already in the app's language
(`nextOccurrenceSeed`). The body is the payload's own (the notes). On Done,
the isolate runs the same `nextRecurrenceOf` and `reconcileItemReminders` as
the app, as of the tap, under the occurrence's derived id (ADR 0020), so its
requests have the ids and, through the shared `dueReminderTimes` (ADR 0032),
the times the replay will give it. Those requests carry the next
occurrence too, so ticking it while still closed sets the one after.

**The replay reconciles.** A new occurrence sets its own reminders, which
replace the background ones id for id. When the replay creates none (the
item was deleted, completed elsewhere, or its occurrence already existed),
the occurrence's reminders follow the database: its own if it exists, none if
it does not. An item edited meanwhile is completed as it now is.

- Requests scheduled before this change have no next occurrence: Done leaves
  it to the launch, as before. Re-arming at launch or on a language change
  rewrites them with it.
- A change to the repeat now re-arms the item's reminders, so the payload
  never describes an old rule.
- The background requests bypass the iOS 50-soonest limiter, like headless
  Snoozes. Each Done adds at most three; past the 64 iOS keeps, the newest
  are dropped, which is the old behaviour. The next launch schedules them
  through the limiter.
- Size: about 0.25 KB more per Due or Soon request of a repeating item, plus
  the title four more times (346 bytes in all for "Take meds", from 83).

## Widgets (added 2026-12-20)

A tick in a home-screen widget had the same gap, and a worse one: the widget
only queued the tap, so the item's own Due, Soon and Ready reminders kept
firing until the app next ran.

**Android settles a widget tap in Dart, in a short-lived engine.** The Today
and Inbox list widget receivers, when no app engine is attached, hand the tap
(item, done or undo, tap time) to `WidgetTapReminders.kt`, which starts an
engine at `widgetTapReminders` in `local_notification_scheduler.dart` and
feeds it the taps in order. A completion cancels the item's reminders through
the plugin, which removes the alarm, the plugin's saved schedule (so its boot
receiver does not re-arm it) and a showing notification, under the current
and old ids, plus any request carrying the item's id. A repeating item's
next reminders are set as above, from a pending Due or Soon request's
`next`. An Undo cancels the next occurrence's reminders again. Nothing is
journaled: the widget queue is the record, and the drain completes or undoes
the tap as before. There is no native copy of the id function or the
recurrence rules.

A live app is not sent taps: the receivers signal it and its drain applies
them at once.

**The drain reconciles the tapped item and its next occurrence** whatever the
tap did: applied, undone, or rejected (the item left the Inbox or Today
meanwhile). After a tap and Undo the item's reminders are back, and no
reminder is left for an occurrence that was never made.

- Ticked after both its Due and Soon fired, a repeating item has no pending
  request to carry the next occurrence (Android does not return a showing
  notification's payload). Its next reminders wait for the app, as before.
- After an Undo, the item's own reminders are back when the app next runs,
  not at once: their fire times are not readable from the background.
- Undo also cancels the reminders of a next occurrence that already existed
  (completed before, then reopened); the drain re-arms them.
- If the app is opened while the engine is still working, both may set the
  same next reminders under the same ids; the result is the same.

**iOS: no change while the app is closed.** The widget App Intents run in
the widget extension. Apple does not document that an extension can read or
remove the app's notification requests (a Notification Service Extension
reportedly sees none pending), and the extension cannot run the app's Dart.
So a tick in the iOS Today or Inbox list widget still leaves the reminders
until the app next runs, when the drain reconciles as above. Options, none
taken without a device to prove them: run the intents in the app process
(an intent the app target also compiles, with an execution target or intent
type that iOS runs there), then remove the requests natively with a Swift
copy of `notificationIdFor`; or remove them from the extension if a device
shows it can.

## Rejected

- Opening the database in the background isolate. The main isolate, sync
  and the Android widgets may hold it, and the isolate can be killed at any
  moment; completing there would duplicate `CompleteItem` without its
  transaction guarantees.
- Precomputing the next fire times at scheduling. The next occurrence
  depends on when Done is tapped (ADR 0030).

## Consequences

- Home-screen widgets: see Widgets above; on iOS the gap remains.
- Background reminders between the tap and the next launch use the
  settings at scheduling time; the launch corrects them.

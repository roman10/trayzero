# ADR 0016 — Appointments clear themselves

- Status: Accepted
- Date: 2026-12-04

## Context

A Calendar item keeps its checkbox and turns overdue the day after its date
until someone ticks it off. That suits a day-specific action ("call Bob on
Tuesday"), which must be renegotiated when missed. It does not suit an
appointment (a dentist visit), where being there was the whole action: the
next morning it nags as overdue in Do and the Weekly Review (issue #12).

GTD separates time-specific actions (appointments) from day-specific actions,
but every Trayzero Calendar item has a time, because the date picker always
asks for one and reminders fire at it. The time cannot tell the two apart.

The Weekly Review only looked ahead: its Calendar step listed open Calendar
items and dated next actions for the next two weeks. GTD's review also looks
back at the previous calendar for follow-ups.

## Decision

`Item.isAppointment` (schema v24, default `false`) marks an attendance-only
Calendar item. It is an optional switch, **Just show up**, in the item editor
and the desktop inspector for Calendar items. It is off by default, so
existing items keep their behaviour. The flag only acts while the Item is on
Calendar. Clarify sets it by the way in (see the amendment below), not with
the switch.

`CompletePastAppointments` completes every open appointment whose one-hour
slot (`appointmentDuration`, matching published events) has ended. ADR 0019
later gave each slot its own length (time estimate, or all day). It runs on
launch, on resume and at each midnight refresh. Each completion goes through
`CompleteItem` dated at the appointment's end, so reminders are cancelled and
a repeating appointment advances; a series not opened for several cycles
catches up one occurrence at a time, bounded per run.

An appointment whose slot has ended is never published or rewritten, and
while it waits for its automatic completion its event is neither updated nor
deleted, so the completion can hand a repeating series to the next occurrence.
An appointment completed at or after its start took place. Calendar
publishing releases its native event instead of deleting it: ownership is
forgotten and the Item's event id cleared, so the event stays in the device
calendar as history, and a later disconnect-and-remove leaves it alone. An
appointment completed before its start was cancelled; its event is removed
as before. A repeating appointment's series event stays with the live
occurrence, as ADR 0014 describes.

The Weekly Review Calendar step is now "Look back and ahead". Above the open
and upcoming list it shows, read-only, the Calendar items from the last seven
days that are done, including appointments that completed themselves. Tapping
one opens it, so a follow-up can be captured.

The backup format stays v11: `isAppointment` is an optional additive field,
read as `false` when absent. Older app versions ignore it.

## Amendment (2026-12-19): a Clarify door for appointments

Clarify's first step offers **Appointment or event to attend** directly under
"Yes — there is something to do", above the "No" answers: in GTD, attending
is an action. It asks for the date and time with the same calendar-aware
picker and repeat sheet as a Calendar filing, then goes straight to the
details with `isAppointment = true`, skipping the two-minute, delegate,
single-step and timing questions; the step counter reads two steps and Back
returns to the first question. The desktop one-screen Clarify offers the same
outcome, **Appointment** on key A, just above Calendar; switching between the
two keeps the chosen day.

Clarify's details no longer show the Just show up switch. The appointment
path shows a plain line, "Done when it's over", and the step-five choice
("On a specific day or time", formerly "Schedule on the calendar") files a
day-specific action with `isAppointment = false`. The switch stays in the
item editor and inspector, where an item's kind can still be changed.

Energy and Priority help choose among actions; an appointment is attended,
not chosen. For an appointment they are hidden in Clarify's details, the
item editor and the inspector unless the item already has a value, so no
stored data disappears. Context, Project, Area and Tags stay.

This supersedes the rejection below of "a required Appointment/Action
choice": the door is optional. Items that are not appointments answer the
first question with Yes as before, and nothing extra is asked of them.

## Rejected

- A separate Event entity or removing the Calendar list: duplicates
  publishing, reminders, recurrence, importers and backups for one idea.
- A required Appointment/Action choice in Clarify: one more decision on every
  Calendar filing. (The optional first-step door of the 2026-12-19 amendment
  avoids that cost.)
- Linking Projects to Calendar items and an "event is over" prompt in Do: a
  Project already has a due date, and deciding what happens to a Project
  belongs in the Weekly Review.
- Inferring appointments from a time of day: every Calendar item has one.

## Consequences

Reopening a past appointment completes it again on the next resume, and it is
not republished; to keep it open, turn off Just show up or move its date.
Moving a released appointment to a future date publishes a new event beside
the kept one.
While the app stays in the foreground, an appointment that ends clears on the
next resume or midnight refresh, not the moment it ends, and stays listed
until then.

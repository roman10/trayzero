# ADR 0004 — Interactive and resumable Weekly Review

- Status: Accepted
- Date: 2026-10-13

## Context

The seven-step Weekly Review displayed instructions without the lists or
actions needed to follow them. Leaving lost the current step, and Projects
could be reviewed only by exiting the wizard.

## Decision

Keep the seven steps and put live canonical lists inside them. Capture creates
Inbox Items; Inbox processing, Item editing, and Project detail open above the
Review and return to it. Next Actions include future deferred work. Calendar
Review includes missed commitments and today through the next 14 days.

Start or resume the latest incomplete weekly Review in a database transaction.
Persist the destination step before displaying it. Leaving never completes a
Review; Finish stamps the same row once. Store stable enum names rather than
step indices. Database v11 adds `current_step` with a `capture` default; backup
v6 includes it and older backups default to Capture.

Use the shared domain Project movement policy. Stalled active Projects appear
first and offer Add next action, On hold, and Done. Waiting or scheduled work
counts as movement. Status updates change only status and timestamp; they
cannot overwrite the outcome or recreate a deleted Project.

Keep persistence and mutations in application use cases and repositories.
The feature controller derives review lists and owns persisted navigation.
Show load/write failures, keep the current step on failed navigation, and retain
next-action dialog text on failed creation so users can retry.

## Amendment, 29 December 2026: paused Projects

From [issue 25](https://github.com/roman10/trayzero/issues/25). Do hides the
actions of a Project that is not active, but the review still listed them and
asked "Still next?". Now:

- The Actions step leaves out Items of Projects that are not active.
- The Projects step lists, and counts, active Projects only.
- The Someday step lists Someday and On hold Projects after the Someday Items,
  each with its open action count, *Make active* and *Open project*. A paused
  Project therefore still comes up once in every review.
- Waiting for and Calendar are unchanged: a reply or a date can matter while
  its Project is paused.
- Putting a Project on hold from the review offers Undo, as Done does, because
  it now leaves the list.

## Validation

Cover real schema migration and reopening, backup round trips and old backups,
overlapping starts, canonical filtering, and Project movement. Exercise the
router-backed capture/process/edit/repair/resume/finish flow in widget tests,
including failed saves, Undo after leaving, and a narrow layout with large text.

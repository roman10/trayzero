# 0033: Change several items at once on phones

Status: accepted, 2026-12-26

## Context

Desktop lists select several rows and change them in the batch panel. On
phones only the Inbox did, so completing or moving five Next actions took five
separate gestures.

## Decision

- Next actions, Search results, and Review's Calendar, Waiting for and Someday /
  Maybe, pick rows as the Inbox does: a visible Select button, or a long press.
- While picking, the app bar shows the count, Close and All; a labelled bar at
  the bottom holds the actions. Back ends picking.
- The actions and their rules are the desktop panel's (`ItemBatchActions`,
  `BatchActionSet`): one is offered only when every picked item allows it, each
  change has one Undo, and Delete asks first. A cancelled picker keeps the rows
  picked.
- Reschedule asks for a day only. Each item moves there with its own time, and
  an all-day item stays all day; length, repeat rule and the rest are unchanged.
  The day may be any the date picker offers, so a time already gone today is
  late, as when one item is moved there. (Until 2026-12-27 the batch asked for
  one time and gave it to every item.) There is no "move all of today to
  tomorrow": the batch is what was picked.
- In Review, picking stays inside one bucket. The others keep their place,
  dimmed and out of reach, so nothing moves under the finger.
- Past-due Calendar items are not picked together: each needs its own new
  decision.

## Consequences

- `ItemSelection` is shared by the Inbox and the phone lists. Desktop keeps
  `ItemListSelection`.
- Today and Projects do not pick several items on phones yet.

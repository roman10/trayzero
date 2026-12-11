# ADR 0021 — Today can be put in order by hand

- Status: Accepted
- Date: 2026-12-06

## Context

Today (ADR 0007) listed its Items in the order they were starred, or highest
priority first when that sort was on. There was no way to choose which task
comes first. GitHub issue #17 asked for one: the Today home-screen widget
(ADR 0009) shows the top of Today, so the task a person wants to see first
must be at the top.

The star time (`focusedAt`) decides whether an Item is in Today or carried over
from an earlier day, and Undo restores it. Rewriting it to express an order
would mix two meanings in one field.

## Decision

**Field.** `Item.focusRank` (schema v30, nullable int) is the Item's place in
Today, lowest first. `ItemRepository.watchFocused`/`getFocused` order Items
with a place first, by place, then the rest by `focusedAt` (then `createdAt`
and rowid, as before). A person who never drags sees no change.

**Writing it.** Dragging a row in Today gives every Item in the Focus list its
index as its place (`SetTodayFocus.reorder` → `ItemRepository.setFocusRanks`).
Like `focusedAt`, the place is daily planning state, not an edit: it does not
stamp `updatedAt`, and an ordinary save (`ItemRepository.upsert`) never
overwrites it from an older copy.

**Stale places.** A place only counts while the Item is in Today, because only
focused Items are ordered by it. Starring an Item (`SetTodayFocus.call` with
`focused: true`, including keeping carry-over in the daily plan) clears its
place, so a newly starred Item joins the end of Today. Unstarring, completing,
trashing and filing elsewhere keep the place unread, so Undo and restoring from
Trash put the Item back where it was. Calendar band Items are not in the Focus
list and are left alone.

**Priority sort.** Highest priority first is one setting for Next actions and
Today. Dragging in Today while it is on saves the order shown and switches the
setting to Usual order, with a short snackbar saying so. Otherwise the drag
would have no visible effect.

**UI.** The Focus list is a `ReorderableListView` with a drag handle per row,
following project steps (ADR 0015): the handle is labelled "Drag to reorder",
and the list's own move actions serve screen readers. There is no handle with
only one Item. The read-only desktop workspace view has no handles.

**Widget.** The iOS widget and the Android first page show the snapshot in
stream order, so they follow the new order without changes. Android's widget
also reads later pages straight from the database; its query orders by
`focus_rank IS NULL, focus_rank` before `focused_at`, matching the repository.
`NULLS LAST` is not used because older Android SQLite versions do not support
it.

**Sync.** `focus_rank` is an ordinary synced column of `items` (ADR 0020). The
capture triggers and snapshots follow the Drift schema, so no sync code
changes. Per-column merge means a drag on one device and a star on another
both survive. An older app version parks the field until it is updated. The
Calendar sync fingerprint is unchanged, because the place is not published to
the device calendar.

## Consequences

- Backups carry the optional `focusRank` without a format bump: it joins the
  unreleased format v11, like other optional additive Item fields. A backup
  without it restores Today in starred order, and an app that does not know
  the field ignores it, losing only the manual order.
- Existing Items get no place on upgrade, so Today keeps its order until the
  first drag.
- Dragging in Today changes the sort of Next actions too, because the priority
  setting is shared.

## Rejected alternatives

- **Rewriting `focusedAt` to fake an order.** No schema change, but it changes
  the meaning of the star time and mixes the order into carry-over and Undo.
- **Clearing the place when an Item leaves Today.** It would remove stale
  values, but Undo of an unstar or a trash would no longer put the Item back
  in its place.
- **Keeping Highest priority first on and ignoring the drag.** The drag would
  appear to do nothing.

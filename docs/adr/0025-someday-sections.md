# ADR 0025 — Sections in Someday / Maybe

- Status: Accepted
- Date: 2026-12-09

## Context

Someday / Maybe grows long: trips, books, skills, purchases. Reference already
sorts its items into sections, and people asked for the same in Someday
(issue #19) to manage many items in groups. The two lists are used
differently. Reference is looked up: a folder per section and a search suit
it. Someday is reviewed, every week, by reading down the whole list; anything
behind a folder is easy to skip, which defeats the review.

## Decision

**Headings, not folders.** Once Someday has sections its list shows the items
in no section first, without a heading (as a Project shows its unsectioned
steps, ADR 0015), then each section as a heading: a chevron, the name in
Someday's colour, a quiet count and a menu to rename or remove it. Empty
sections keep their heading, so they can be filled or removed. A heading
collapses its section; the collapsed sections are remembered on the device
(`someday_collapsed_sections`), every section starts expanded, and a
collapsed section's rows leave keyboard navigation. Rows have no move icon of
their own: on a phone a long press or Select picks items and "Move to
section" in the bar below moves them, with Undo, beside the actions every
phone list offers on picked items; on desktop the row menu, the batch panel and
the `S` key do. Removing a section asks first and leaves its items in Someday
in no section. With no sections the list, its rows and its keys are exactly
as before; only a "New section" button is added.

On phones Someday is a bucket of Review. Without sections it is unchanged.
With sections its subtitle reads "N items · M sections" and it lists one row
per section (and "No section" when some items are in none) instead of the
items, with "Open Someday / Maybe" below; a row opens the list inside the
shell (`/review/someday`, scrolled to that section), so the navigation stays.
Desktop keeps its own Someday page in the sidebar.

**Data.** Someday sections are their own namespace: "Books" in Someday and
"Books" in Reference are unrelated. They live in their own tables,
`someday_sections` and `someday_filings` (schema v33), mirroring Reference's.
Generalising Reference's tables with a list column was considered and
rejected: section ids are the lowercase names, which backups and device sync
use as the identity (two devices naming the same section meet in one row), so
two lists in one table need either a composite key, which sync's references
cannot point at (ADR 0020), or prefixed ids that leak into backups. Parallel
tables keep both identities plain; the code is shared, as one
`ListSectionRepository` serves both. An item has at most one Someday filing.
Leaving Someday drops it, as leaving Reference drops a Reference filing;
Trash keeps it so Undo returns the item to its section, and the purge removes
it with the row. Both tables sync. Backups are format v13 (`somedaySections`,
each Item's `somedaySectionId`); older backups restore and keep this device's
Someday filings, and the restore preview counts the sections.

The item editor and inspector show a Someday item's section, as Reference
items show theirs; where the item's Project has sections too, the field is
called "Someday section". Search names a Someday result's section when it is
in one.

**Clarify.** With no Someday sections, filing to Someday is unchanged: one tap
on a phone, `S` on desktop. Once there are some, the phone's Someday button
opens a picker that leads with No section, lists the sections with their
counts and can name a new one; desktop's `S` opens a strip of section chips
(No section selected), where `S` again or Enter files and ← / → move along
the chips. Undo of a decision that made a section for the item removes that
section while it is still empty.

Clarify never offers to make the first Someday section: no split button or
new-section icon as Reference has. A first Reference section is a natural
step while filing material; most people never need Someday sections, and a
second split button would weigh on every item clarified. The first section
starts in the Someday list, where its need is seen.

## Consequences

- Someday and Reference sections can drift apart in naming; that is intended.
- Reopening a completed item that was in a Someday section puts it back in no
  section, as Reference does.
- A rename moves the remembered collapsed state to the new id; a collapsed
  section renamed on another device shows expanded here.

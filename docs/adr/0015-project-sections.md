# ADR 0015 — Sections inside Projects

- Status: Accepted
- Date: 2026-11-28

## Context

Sequential Projects (schema v21) offer one current step per Project. People
migrating from Mindwtr asked for sections inside a Project, sequential within
each section: a room project with Paint, Shelves and Lighting sections should
offer the top step of each section, not one step for the whole room.

## Decision

A **Section** (`project_sections`: id, project, title, order) groups one
Project's Items; `items.section_id` is nullable. Deleting a Project deletes its
Sections; deleting a Section leaves its Items in the Project with no section.
An Item without a Project has no section (`enforceItemInvariants`), and moving
an Item to another Project leaves its section behind (`SaveItem`). Saves drop a
section that no longer exists or belongs to another Project.

There is one sequencing rule and no per-Project setting. In a sequential
Project every Section is its own sequence, and the Items in no section form one
more; each sequence has its own current step (`domain/project_sequence.dart`).
In a parallel Project Sections only group. Every surface that already read
`queuedStepIds` or `projectStepStates` — Do, the daily plan, the Today widget,
Weekly Review labels and the hidden-steps hint — follows the rule unchanged.
"Completed. Next up" names the next step of the same section; the "What's
next?" prompt stays Project-wide, since it asks about a Project with no next
action at all.

Sections stay invisible until used. The Project screen offers Add section in
its overflow menu. Headers are quiet labels with an add button and a menu for
rename, move up or down, and delete with Undo. A drag in the single step list
moves an Item into the section whose header is nearest above it. Waiting-for,
scheduled and recurring Items keep their own lists. The item editor shows a
Section row only while the Item's Project has sections (and not for
Reference, which has its own); the picker offers No section and the Project's
sections but does not create one. A save that changes an Item's section puts
it at the end of that section, as entering a Project does, so it cannot jump
ahead of the steps queued there; a drag sets the position itself. Changing the
Project starts the Item in no section. Elsewhere a step's section is part of
its Project label ("Renovate study › Shelves") on cards and plan rows, kept to
one line where the Project title shortens first; there is no separate chip.

Backups are format v11 (`projectSections`, `Item.sectionId`). Older backups
restore with no new Sections; older apps reject v11 through the version check.

Mindwtr imports map sections exactly where Trayzero can represent them:
parallel Projects, and sequential Projects scoped per section. A Project-wide
sequential Mindwtr Project whose open tasks span more than one group becomes
one sequence with no Sections, ordered as Mindwtr orders it (section order,
the tasks in none last, then task order), with each task's section noted and
counted in the "kept in notes" warning; splitting it into Sections would
surface steps early. Mindwtr per-section flow is parallel when no section is
sequential; otherwise it becomes a sequential Project, reported as lossy only
when a parallel section or the unsectioned tasks hold more than one open
task. CSV `Section` cells become Sections of their (parallel) Project. An
import into an existing Project reuses its Sections by name and appends the
rest; Undo removes the Sections it created once they are empty and unedited.
Things headings, Todoist sections and TaskPaper `Name:` lines written
directly inside a Project become that Project's Sections in source order,
empty ones included; an archived Things heading's tasks are skipped, as
before. TickTick columns, which TickTick also shows as a list's sections,
become Sections of the list's Project by `Column Order`; the export only
names the columns of tasks, so an empty column is lost. Where there is no
Project to hold them (a list that imports as Inbox, Someday or Waiting, or a
TickTick note), and for deeper TaskPaper headings, the section stays a notes
line. Every import orders a Project's steps section by section, the
unsectioned first.

## Consequences

- Section order is changed from the header menu rather than by dragging
  headers, which keeps the single reorderable list simple.

## Update on 18 December 2026 — Phases

Projects with at least two sections offer **Phases** in the existing mode
picker. Parallel and Sequential keep the behavior described above. A project
already using Phases keeps the picker even if sections are deleted.

In Phases, the first section in display order with an open step is active.
Its steps run **All at once** by default. Choose **One at a time** from that
section’s menu to run them in project order. For example, three preparation
actions can run together, followed by three ordered test steps, followed by
three independent rollout actions. On mobile, later sections start folded.
Expanding a section has no effect on availability.

- An open next action, waiting-for, or calendar step holds its phase open,
  even when deferred. Empty sections are skipped. Recurring and unsectioned
  actions run independently. Inbox, Someday and reference items do not block.
- Adding or reopening an earlier step or reordering sections can change
  which phase is active. Section order and membership are sufficient to
  recompute availability. There is no persisted cursor or automatic status
  change. Explicit Today focus keeps the same override as in Sequential.
- Schema v35 stores Phases as a sequenced project with `phased` enabled.
  A section’s `one_at_a_time` preference survives mode changes. Both fields
  default to false, sync with their rows and are included in backup v15.
  Use updated clients on all devices to get consistent phase behavior.
- MCP reads use only visible steps. `get_project` includes mode, section
  membership, and current or queued state before pagination. The Next view
  also applies availability filters such as deferred start dates.

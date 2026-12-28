# ADR 0037 — Checklists inside an item

- Status: Accepted
- Date: 2026-12-27

## Context

People asked for a short list inside a task, with its progress on the list
("1/3"): what to pack, what to check before publishing. Until now the choices
were a Project, too heavy for a packing list, or `[ ]` lines typed into notes,
which cannot be ticked. Imports had the same gap: Things and Mindwtr checklists
became note lines, and Microsoft To Do steps became separate actions.

GTD draws the line at "more than one action is a project". A checklist must
not blur it, or next actions end up hidden inside a task where Do cannot
offer them.

## Decision

**A line has a title and a tick, nothing else.** No date, context, notes or
nested lines. What needs one of those is an action, and "Turn into project" in
the checklist's menu makes that step: a Project named after the task, with
each open line as a next action. It is not offered for a repeating task (a
Project does not repeat), Someday or Reference. Clarifying a capture as a
Project does the same with its open lines, which would otherwise stay on an
Item no list shows. The feature is called **checklist** and its lines
**items** in the interface; "steps" and "actions" belong to Projects.

**Tick where you are.** Cards and rows show `1/3`. A press opens the lines in
place, to tick without opening the task. Boxes are square; the round button
still completes the task. Ticked lines stay where they are, struck through.
The open lists are remembered for the visit only.

**Ticking everything never completes the task.** "All ticked. Mark complete"
is offered after the last line. The other way round, a task can be completed
with lines open: they keep their state, and nothing asks.

**The next occurrence** of a repeating task gets the same checklist, unticked.
Its lines get ids derived from the occurrence and the line they repeat, as the
occurrence itself does, so two devices that complete it offline do not double
the list.

**Notes stay the person's.** Notes with `[ ]` or `[x]` lines offer "Turn 3
lines into a checklist", with Undo. Nothing is converted by itself, also not
on upgrade.

**Data.** One row per line in `checklist_items` (schema v39): `id`, `item_id`
(deleted with the Item), `title`, `done`, `sort_order`, and the device-local
`search_text`. Rows rather than JSON on the Item, so two devices can tick
different lines and both ticks arrive. Changing a line does not touch
`items.updated_at`. Older app versions park rows of a table they do not know
(ADR 0020) and show the task without its checklist.

- **Backup** (format 17): each Item carries its `checklist`, in order. Older
  backups leave the device's checklists alone.
- **Search** finds a task by a line.
- **AI assistants** (ADR 0023) read lines in `get_item`, only while the person
  shares notes: a line is free text about the task, like a note. They cannot
  change them.
- **Shared projects** (ADR 0017) carry lines with the notes, as note lines
  starting with `☐` or `☑`. Trayzero reads those back as a checklist; an older
  version shows them in the notes.
- **Imports**: Things, Microsoft To Do and Mindwtr checklists arrive as
  checklists with their ticks. Subtasks in Todoist, TickTick, Google Tasks and
  outlines stay separate actions: there they can have dates of their own.

## Left out

Dates, notes and nesting for lines; ticking from widgets and notifications;
checklist templates.

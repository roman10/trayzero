# ADR 0017 — Share a project as a copy

- Status: Accepted
- Date: 2026-12-04

## Context

People asked to share a list or project with another Trayzero user: a
packing list for a partner, a move plan for a flatmate. Trayzero is
local-first, with no accounts and no server, so live shared lists are out of
scope. What is possible is sending a copy through apps people already use
(Messages, WhatsApp, email) and letting the other phone turn it back into a
project.

## Decision

**One-way copy as TaskPaper text.** The project screen's overflow menu has
*Share a copy…*. A sheet names what goes out ("Move apartment · 3 open
actions · 2 sections"), has two switches, *Include notes* (on) and *Include
completed* (off), says "Sends a copy. Later changes won't sync.", and offers
*Share* (the system share sheet, through share_plus, which backups already
use, behind the `core/text_share.dart` port) and *Copy text*. Context and
Agenda screens have no overflow menu, so they do not offer it yet.

The text is TaskPaper, readable by people and by the existing plain-text
importer (ADR 0008):

```text
Move apartment: @parallel(false) @due(2027-02-01)
	Keys handed over.
	- Measure the hall @estimate(30m)
	Before moving day:
		- Book van @due(2027-01-10)
			Ask for the big one
		- Pack kitchen @defer(2027-01-03 17:30)
	Admin:
		- Cancel internet @phone @tags(agenda: Sam, bills)
```

- The project line carries `@parallel(false)` when sequential (OmniFocus's
  spelling) and its `@due`. Outcome lines follow as notes.
- Actions in no section come first, then each section (ADR 0015) as an
  indented `Name:` heading with its actions, in the project screen's order
  (`compareProjectOrder`), so a sequential project keeps its sequence.
  Empty sections are kept.
- Per action: the context as a bare `@name` when that reads back unchanged,
  else `@context(Errands & shops)`; tags as `@tags(…)` (person tags as
  `agenda: Name`, ADR 0010); `@defer`, `@due` as `YYYY-MM-DD` or
  `YYYY-MM-DD HH:mm`; `@estimate(1h30m)`; completed ones `@done(date)`, which
  the reader skips.
- Shared: open Next, Waiting For and Calendar Items. Not shared: Area,
  Today focus, reminders, attachments, priority, energy, Waiting For names,
  repeat rules, and the project's Someday, Reference and Inbox Items (the
  reader would turn them into actions).
- No "Shared from Trayzero" footer: a trailing unindented line imports as an
  Inbox task.

**Escapes.** TaskPaper has none, so the writer and reader share three
(`domain/import/taskpaper_syntax.dart`), used only where text would be
misread: a leading `\` makes a line literal (never a task: a note `\- tape`,
a heading `\- Odd:`); a trailing `\` keeps a note line ending in `:` from
becoming a heading; `\@word` in a title is text, not a tag. Parameter values
escape `)` and `,` with `\`. Round-trip tests cover these, multi-line notes,
titles with colons, leading dashes or checkboxes, and names with spaces and
punctuation.

The reader changed with it: a project's `@parallel(false)` and `@due` now
import (OmniFocus projects too), and a multi-line TaskPaper note keeps single
line breaks instead of blank lines between lines.

**Receiving.** Text shared into the app (Android share intent, iOS share
extension) still becomes one Inbox item, unless a single shared text is
recognizably a project: some `Name:` line is followed by more deeply indented
lines that include a task (`- `, `* `, `• `, `– `), and the TaskPaper reader
finds a project with at least one action. "Shopping: milk", a heading with
flush bullets, a plain list and ordinary multi-line notes do not qualify.
Before checking, chat-app damage is undone: line endings, no-break and other
odd spaces in indentation, zero-width marks, lines before the first such
heading ("Forwarded", a typed comment), and text that arrives twice. A
recognized project opens `/import/shared`, the plain-text import preview,
pushed over whatever screen is open (cold start included). Besides Import
it offers *Add as 1 Inbox item* (the old behaviour, with the original text)
and Cancel; all three return to where the user was. Importing reuses the
importer's merge rules, duplicate warning and Undo.

## Consequences

- Nothing is synced or linked: each copy is independent, and re-sharing an
  updated project imports into the same-named project, adding its actions
  again (the preview warns when the exact text was imported before).
- If a chat app strips leading whitespace entirely, the text no longer
  qualifies and arrives as one Inbox item; *Add as 1 Inbox item* is never
  lost, only the import shortcut.
- A project named like a special list (Inbox, Someday, Waiting) imports into
  that list, as for any TaskPaper import.
- Later: an "Open in Trayzero" link carrying the same text. The writer is a
  pure function over `ProjectShare` so a link, a context list or an Agenda
  can reuse it.

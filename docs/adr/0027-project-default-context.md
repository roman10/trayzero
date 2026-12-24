# ADR 0027 — Default context of a project

- Status: Accepted
- Date: 2026-12-17

## Context

Most actions of a project are often done in one place: a hallway is painted
with things bought on errands. Each new action still had to be opened to set
its context, or it was missing from that context in Do (issue #20).

## Decision

**A Project has an optional default context.** Edit project offers "Default
context for new actions" under Area, once contexts exist, and it starts as
None.

**Copied, not inherited.** The default is copied into an action when the
action is created. Changing it later changes no existing action. An inherited
context, as Areas are (`effectiveAreaId`), was rejected: every list, filter,
widget and export would have to resolve it, an action could not say "none",
and changing the default would move actions between context lists unseen.

**What the person says wins.** In order: an `@context` typed in the title; a
context chosen for this action, or no context chosen for it; the project's
default; in "What's next?" only, the finished step's context. The order lives
in `NewActionContext`, and every place that adds a next action to a project
goes through `AddProjectNextAction`: the Add next action dialog (also from a
section and from the Weekly Review), the desktop outline, the desktop Projects
table, the desktop Weekly Review and "What's next?". All of them read typed
contexts with `parseNextActionDraft`. Only contexts that exist are recognized.

**Clarify shows it.** Choosing a project in Process Inbox fills in its default
where the context is chosen, if none is selected, as does an item that arrives
with a project. The user sees it and can clear it. Choosing another project
replaces a context that was filled in, never one the user chose, and a context
the user cleared is not filled in again for that project. Outcomes that show
no context field (delegate, do it now) do not apply it.

**Where it does not apply.** Moving an existing action in, adding existing
actions, references, capture, imports, and projects and actions AI assistants
create.

**Data.** `projects.default_context_id` (schema v34), nullable, without a
SQLite foreign key like the other references of `projects`. Deleting a context
clears it, merging duplicate contexts repoints it, and device sync declares it
as a reference, so it is repaired the same way on every device. An older
version parks the field until it is updated. Undoing an import keeps a context
that became a project's default. Backups are format v14 (`defaultContextId`);
a restore remaps it as it does an Item's context, and an older backup keeps
the default this device has.

## Consequences

- The column is added before the v22 → v23 context merge runs, which names it.
- A section has no default of its own, and nothing applies a default to
  existing actions.

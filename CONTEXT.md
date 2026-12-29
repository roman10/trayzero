# Context

Trayzero — a GTD (Getting Things Done) productivity app. Flutter + Riverpod,
local-first (Drift/SQLite), with native calendar mirroring and notifications.
(App store identifier and package id remain `app.cleartray`.)

## Product name and compatibility

Use **Trayzero** (one word, capital T) in visible copy, exported filenames,
store listings, and documentation. The name was changed from Cleartray on
2026-05-29.

Keep the established identifiers unchanged: `app.cleartray` and its extension
bundle IDs, `group.app.cleartray`, `cleartray://` deep links, native widget
provider names and kinds, notification IDs, the `cleartray.sqlite` database
filename, and the internal Dart package `cleartray`. Existing installs,
widgets, reminders, links, and stored data depend on these identifiers.

## Domain language

Use these terms exactly; they match the code.

- **Item** — the universal capture entity. Everything the user records starts
  as an Item in the inbox and is moved to a canonical list during Clarify.
- **ItemStatus** — where an Item lives: `inbox`, `nextAction`, `project`,
  `waiting`, `someday`, `reference`, `calendar`, `done`, `trashed`.
  `project` is an umbrella row representing the Project itself; real Project
  metadata lives on the **Project** entity, and next-actions link to it via
  `Item.projectId`.
- **Appointment** — a Calendar Item with `isAppointment` ("Just show up"):
  attendance is the whole action, so it completes itself once its slot has
  ended and keeps its published event (ADR 0016). Clarify files one through
  its "Appointment or event to attend" door; the editor's switch changes it
  later. Other Calendar Items are day-specific actions that turn overdue
  until checked off.
- **Calendar slot** — how long a Calendar Item lasts: its time estimate, or
  one hour without one; an **All day** Item (`isAllDay`, due at local
  midnight) lasts its whole day (ADR 0019). The slot sets a published event's
  end and when an Appointment clears.
- **Date and moment** — a date without a time (an all-day Item, a due or start
  date, a Project's due date, a repeat's end) is a calendar day, the same day
  in every time zone; a value with a time is a moment. `dueIsDate` and
  `deferIsDate` say which, and only `data/date_columns.dart` converts stored
  values (ADR 0032).
- **Project** — a multi-step outcome. **ProjectStatus**: `active`, `onHold`,
  `someday`, `done`, `dropped`.
- **Checklist** — short lines inside one Item, each a title and a tick
  (`ChecklistItem`). A line is not an action: it has no date or context, never
  shows on a list, and ticking all of them does not complete the Item
  (ADR 0037).
- **Default context** — the GtdContext a Project gives to next actions added
  to it (`Project.defaultContextId`), copied when the action is created and
  beaten by any context chosen or typed (ADR 0027).
- **Section** — a named group of one Project's Items (`Item.sectionId`),
  unrelated to Reference sections. In a sequential Project each Section, and
  the Items in none, is its own sequence (ADR 0015).
- **GtdContext** — the "@context" an action can be done in (e.g. @home).
  Its name is its identity, ignoring case, spaces and a leading `@`: the
  editor refuses a clash, and importers and restore reuse the matching
  context. Exact-name duplicates are merged automatically (ADR 0013).
- **Area** — an Area of Responsibility grouping projects/items.
- **Review** — a reflection session. **ReviewType**: `daily`, `weekly`.
  A Weekly Review stores a stable **WeeklyReviewStep** (`capture`, `inbox`,
  `actions`, `waiting`, `projects`, `calendar`, `someday`). Leaving preserves
  the incomplete session; only Finish sets `completedAt`. Review includes
  deferred Next Actions, and Projects with waiting or scheduled work count
  as moving; only active Projects without movement need repair. Projects on
  hold or someday wait for the `someday` step, and their Next Actions are left
  out of `actions`, as in Do.
- **Attachment** — a file/link attached to an Item.
- **AI assistant** — an app such as Claude Code that reads lists, captures
  to the Inbox and, where allowed, asks to change Items through the Mac app
  (ADR 0023). `addedBy` on an Item or Project names the assistant that added
  it; null means the person did. The **Added by** filter on Next actions,
  Inbox and Projects uses it, and shows only where an assistant added
  something; late and due-today Next Actions stay whatever it says.
- **Assistant review** — the changes an AI assistant asked for, waiting in a
  panel beside the page. Each is a **proposal** the person accepts or
  declines; nothing is written before that.
- **Recurrence / RecurrenceRule / RecurrencePolicy** — repeating actions.
  `Recurrence` is the cadence (`daily`/`weekly`/`monthly`/`yearly`); the rule
  carries interval, end condition (until date / count), and structured
  patterns (by-weekday, monthly Nth-weekday). On completion a recurring Item
  is cloned with shifted dates by the policy; completed late, it skips the
  missed repeats (ADR 0030).
- **Energy** — `low` / `medium` / `high`, for filtering "what can I do now".
- **Sync space** — a folder or WebDAV location the user chose, shared by
  their devices (ADR 0020). Each device publishes its changes there as
  numbered **segments** of **sync changes** (`SyncOp`: an insert, update or
  delete of one row, stamped with a hybrid logical clock, `Hlc`, at the
  time the change was made). Fields merge by stamp; a delete wins over
  edits. What a device held before it turned sync on is stamped earlier than
  anything in the space, so the space's copy wins when it joins with
  **Merge**. Trayzero runs no sync server.
- **Join request / pairing code** — how a device joins a sync space without
  typing its key: it asks through the shared folder, a device already in the
  space (a **member**) answers, both show the same six-digit **pairing
  code**, and approving on the member hands the key over sealed.
- **AI assistant** — an AI app (Claude Code, Codex, …) the person approved to
  use Trayzero on this computer (ADR 0023). It reads only through
  `AssistantLibrary` and writes only through `AssistantWrites`.
- **Hidden Area** — an Area no AI assistant can see, with everything in it.
  An Item in a hidden Project is hidden whatever its own Area. Hidden answers
  like unknown. Device-local, as are **Include notes** and the activity log.
- **Activity** — what AI assistants read and changed on this computer in the
  last 30 days, with Undo for what they changed. Changes made **without
  asking** (unattended) exist only with a saved Undo.

The five GTD steps structure the UX: **Capture → Clarify → Organize →
Reflect → Engage**.

## Architecture & layer rules

Strict layered (Clean-ish) architecture. Dependencies point **inward only**:

```
features ─┐
          ├─► application ─► data ─► domain
app ──────┘                    ▲
core  ◄─ (ports) ◄─ infrastructure
```

- **`domain/`** — entities + recurrence logic. Pure Dart. **No Flutter, no
  imports from any other layer.**
- **`data/`** — Drift database, repositories, mappers. Depends on `domain`
  (+ `core` ports). Owns persistence; exposes repositories.
- **`application/`** — use-case classes (one verb each: `capture_item`,
  `complete_item`, …) and their Riverpod providers. Depends on `domain`,
  `data`, `core`. **Must not import from `features/`.**
- **`infrastructure/`** — device adapters that implement `core` ports
  (calendar gateway, notification scheduler, id generator, time zone).
- **`core/`** — cross-cutting ports/abstractions (`Clock`, `IdGenerator`,
  `Result`, `CalendarGateway`, `NotificationScheduler`). No layer deps.
- **`features/`** — UI: one folder per feature, each a screen plus a
  controller for non-trivial state. Depends on `application`, `domain`, and
  app-level providers. **A feature must not import another feature** (shared
  UI goes in `features/common/`); shared services belong in `application/`.
- **`app/`** — composition root: router, theme, app widget, provider wiring.

### Hard rules (enforced by review; see ADR-0001)

1. No layer imports a layer "outward" of it.
2. `application/` never imports `features/`.
3. No `features/<a>` imports `features/<b>` (use `features/common/` or lift
   the logic into `application/`).
4. Anything device/platform-specific is a `core` port + `infrastructure`
   implementation, injected via Riverpod — never called directly from UI or
   application code.

## Conventions

- User-visible UI copy belongs in the ARB localization files, including enum
  labels and dates formatted for the selected app language. Keep domain enums
  independent of Flutter; map them to localized labels in presentation code.
- Preserve the system text scaler. Use wrapping and scrolling rather than a
  global font-size cap. Check core flows on a compact phone at 2x–3x text,
  including translated copy and forms with the keyboard open.
- State management: Riverpod. No ad-hoc top-level `StateProvider`s in
  screen files and no filtering/grouping/sorting in `build()` — that
  derivation moves into a `<feature>_controller.dart` as a pure function
  exposed via a read-model provider. Ephemeral widget-only state (text
  controllers, wizard indices, toggles) stays in the `State` class. See
  ADR-0002.
- One use-case = one file = one class in `application/`.
- Tests mirror the layer (`test/domain`, `test/data`, `test/application`,
  `test/widget`, `test/integration`).

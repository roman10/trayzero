# ADR 0007 — Daily driver: Today focus, quick-capture parsing, project review, review prompt

- Status: Accepted
- Date: 2026-10-26

## Context

Trayzero covers the full GTD loop, but daily use still has friction:
the Do tab is a flat Next Actions list with no way to commit to a short list
for today; capture accepts only a plain title, so context, project, and dates
are re-entered during Clarify; the Weekly Review flags Projects without a next
action but not Projects that have quietly stopped moving; and nothing asks
happy users for a store rating. This release addresses those four gaps without
adding a navigation destination or a paid gate.

## Decision

### 1. Today focus and the daily plan

**Model.** `items.focused_at` (nullable timestamp, schema v12) records when an
Item was committed to today. An Item is *in Today* when `focused_at` falls on
the current local day. When `focused_at` falls on an earlier day, the Item is
*carried over*: it is still visible, never silently dropped, and awaits a
decision. Midnight rollover therefore needs no background job; the existing
`currentTimeProvider` midnight tick moves today's focus to carry-over.

Only Next Actions (including Project actions and deferred ones), Waiting For,
and Calendar Items can be focused. The persistence invariant
(`enforceItemInvariants`) clears focus when an Item moves to Inbox, Someday,
Reference, Trash, or becomes a Project row. Done keeps its stamp so Undo
restores focus and Today can count "done today". A recurrence successor is a
new commitment and is not focused. Focus writes are targeted column updates
that do not stamp `updatedAt` or touch reminders. Focus is daily planning
state, not an edit.

**Opt-in (amended 2026-11-28).** Today shipped always on in 1.0.8. It is now off
by default behind More → Preferences → *Today and daily planning*
(`today_enabled`, `todayEnabledProvider`). GTD's Engage step is the Calendar
band followed by Next Actions, and that view already includes the band. The
star, the daily plan, and carry-over sit on top of it as a planning layer
that Allen's method does not include (he warns against daily to-do lists).
While the setting is off:

- the Do tab shows only Next actions, with no segment switch.
  `effectiveDoViewProvider` ignores a remembered Today view;
- `ItemCard` hides the star everywhere;
- `/today/plan` redirects to `/do`. The `today` and `plan` links open Next
  actions, and item links don't select Today;
- the Today widget gets an `off` snapshot. Native code checks it before the
  day, so a widget left idle for days still shows "Today is turned off · Turn
  on in More" (`cleartray://settings`) and doesn't fall back to "Plan your day".

A one-time startup migration (`migrateTodayOptIn`) keeps Today on for anyone
who already used it: an Item was ever starred (`focused_at` survives
completion), a daily plan was finished, or Today was the last Do view. Fresh
installs and everyone else start with it off. The migration runs only while
the pref is absent, so a choice made later in More is never overridden.

Turning the setting off keeps `focused_at` data, so turning it back on
restores the stars. Turning it on also selects the Today view. The Android
*Today* launcher shortcut is listed only while Today is on. iOS App Shortcuts
are declared statically, so *Show Today* stays and opens Next actions while
Today is off.

**Placement.** The Do tab gains a two-segment switch: *Today* and *Next
actions*. The bottom navigation stays at five tabs. *Next actions* is
unchanged except for a star on each card. The same star appears wherever
focusable Items are listed: Project detail and the Review tab's Waiting For and
Calendar lists (starring a future Calendar Item is still meaningful). Calendar
Items due today or overdue, shown in the Do tab's Calendar band, carry no star:
they are on Today by definition. The switch keeps each label on
one line and scrolls sideways at large text sizes instead of wrapping. The last selected segment is
remembered on the device, and the default is *Next actions*, so existing users
and users who never plan see no change. *Today* shows:

1. a "Plan your day" card until today's plan is done. While carry-over
   remains, the card also says "N from earlier need a decision" (there is no
   separate banner, since Start my day resolves both). Band Items are not
   counted as carry-over;
2. the Calendar band (the hard landscape: Calendar Items due today or
   overdue), headed by one line with a count. GTD puts the calendar first,
   and these items are part of today by definition, so they have no star;
3. the focused Items, with complete, star, and open actions, plus a
   "N done today" line. The count also includes Calendar Items due today and
   completed today, even if never focused, without double-counting. Calendar
   Items are recognised by `previousStatus` (completion overwrites the status),
   so a completed Waiting follow-up with a due date is not counted.

Context, energy, and time filters stay on *Next actions*. A short list does
not need them. The empty state says "Nothing focused yet" and offers *Plan
today*.

**Daily plan (`/today/plan`, about two minutes).** This is one scrolling
screen, not a wizard. It has these sections:

1. *From earlier*: carry-over Items, each with a star; *Keep all*.
2. *Calendar*: Calendar Items due today or overdue, read-only with an "On
   Today" label and no star. Tapping opens the Item. They are not counted in
   the focused total and never appear under *From earlier*.
3. *Waiting follow-ups*: Waiting Items whose follow-up date (defer, else due)
   is today or earlier.
4. *Available from today*: Next Actions whose defer date is today and has
   passed.
5. *Next actions*: every other available Next Action.

Stars write immediately, so leaving without finishing loses nothing. The
carry-over set is captured when the screen opens, so rows do not jump while
the user taps them. *Start my day* clears focus from carry-over Items that were
not kept and records a completed `Reviews` row of type `daily`. That type
already exists, so the table does not change. A snackbar offers Undo, which
restores the cleared focus. The plan screen says "Items you don't keep go back
to their lists" before the user commits.

**Planning-row refinement (2026-11-08).** Each linked Item shows its Project
beneath the title, followed by compact Context, duration, and applicable date
metadata. Waiting Items retain their person and follow-up date even in carry-over;
Calendar Items show their scheduled date/time. Start, follow-up, and hard dates
keep distinct labels; Next Actions retain their start-date-only invariant.
Tapping the row opens details; a separate 48dp star changes Today focus. Both
accessibility targets retain the Project and metadata needed to distinguish
identical titles. Automatic Calendar Items retain “On Today” with no star.
The existing sections and ordering are unchanged. Rows and section headers wrap
at large text sizes, including on a 320px-wide phone.
The planning cards share their surface, border, title typography, and icon-label
component with Next Actions. Project names remain on a dedicated wrapping line;
planning metadata uses wrapping groups rather than the full task-card contents.
The fixed footer combines Start my day with a star and focused count; its full
localized count remains available to accessibility and as a tooltip, without a
separate count block consuming the viewport at large text sizes.

A daily-review reminder notification was considered and deferred. The
existing review and backup reminders hard-code English copy and support only
weekly repeats. Adding a daily repeat, routing, a Settings toggle, and re-arm
logic for an off-by-default nudge is not the simplest version of this release.

### 2. Natural-language quick capture

`domain/quick_capture_parser.dart` is pure Dart with no I/O. It recognizes:

- `@word`: an existing Context. The match ignores case and a leading `@`.
  An exact match wins; otherwise it requires a unique prefix.
- `#word`: an existing active Project. Matching ignores case, spaces, and
  punctuation. An exact match wins; otherwise it requires a unique prefix of
  at least two characters, else a unique word start of at least three
  (`#garage` finds "Clean the garage").
- English dates:
  - `today`, `tonight`, `tomorrow`, `tmrw`, and `tmr`;
  - full weekday names, with optional `this` or `next`;
  - `next week`, `next month`, `this weekend`, and `weekend`;
  - `in N days`, `in N weeks`, `in N months`, and `in a week`;
  - month-name dates such as `Oct 28`, `28 October`, and `oct 28th, 2027`;
  - ISO dates such as `2026-10-28`.

An optional leading `on` is consumed with the date.

A date is a **start (defer) date by default**. This follows GTD: most dates
mean "not before", and the hard landscape is reserved for real deadlines. Use
`due <date>`, `by <date>`, or a trailing `!` (for example, `friday!`) to mark a
**due date**. The parser applies the first recognized token of each kind.
Later tokens of the same kind stay as text. If removing the tokens would leave
an empty title, the parser recognizes nothing.

Captured Items **still land in the Inbox**. Capture is not Clarify: the user
has not yet decided whether the Item is actionable, takes less than two
minutes, or is a Project. The parsed fields are saved on the Inbox Item and
pre-fill Clarify:

- Process Inbox preselects the parsed Context and Project.
- The Defer step offers "Start on <date>" as a one-tap choice. A
  captured due date is the deadline: *Available now* shows "Due by <date>" and
  keeps it, and *On a specific day or time* (formerly *Schedule on the
  calendar*) opens its picker on that date
  (keeping the date keeps its repeat rule and All day). Without a due date the
  Calendar and appointment pickers open on the captured start date instead,
  which the filing then replaces. The former one-tap
  "On calendar <date>" was removed (issue #16): it steered tasks with a
  deadline onto the Calendar, which GTD keeps for day- or time-specific work.
- *Do it ASAP* clears a captured start date.

Captured dates arm reminders through the normal reconciliation, just as the
launch re-arm already would. A captured due date without a time
is saved as a day and reminds at the "Items without a time remind me at" hour
(ADR 0032); before 1.0.13 it was given that hour as its time. Item cards show a
"Starts <date>" chip for any future start date, so a dated Inbox Item is never
silently dated.

**Never surprise.** The title field highlights recognized spans while the user
types. A chip row below the field states each interpretation, such as
"Starts Tue, Oct 28", "Due Fri, Oct 31", "@phone", or "Project: Garage". Each
chip has a delete action, "Keep as text", that puts the words back into the
saved title and keeps them unrecognized while the user continues typing.

**Locales.** Dates are read in the app language, where it has date phrases:
English and, since 2026-12-26, Spanish (`CaptureDateLanguage`). `@` and `#`
work in every language because they use language-neutral sigils and match only
existing names. In the other languages a title is never changed unless it
contains such a sigil.

**Spanish dates (2026-12-26).** `quick_capture_spanish.dart` covers what the
English patterns do: `hoy`, `esta noche`, `mañana`, `pasado mañana`, weekdays
(`el viernes`, `el lunes que viene`), `la próxima semana`, `el mes que viene`,
`este fin de semana`, `en 3 días`, `15 de enero`. Accents are optional. The
meaning is the same: a date is a start date, and `para`, `vence`, `antes de`,
`a más tardar` (before or after the date) or a trailing `!` makes it a due
date. Phrases that only look like dates stay text: "por la mañana", "los lunes,
miércoles y viernes", "lunes y jueves", "de lunes a viernes", "hasta el
viernes", "Viernes Santo", and `domingo` on its own, also a name.

**Times (2026-12-26).** A clear time right beside a recognized date, after or
before it, is part of the date: "Monday at 9am", "at 3pm Friday", "el lunes a
las 9", "a las 10 mañana". It keeps the date's meaning (start or due), is saved
as a moment (ADR 0032) and shows on the chip and in Clarify. The Item still
lands in the Inbox. `quick_capture_times.dart` lists the forms. A time without
a date stays text, and so does anything unclear:

- English "Monday at 9" and "at 3:30" could be morning or evening. "Tonight at
  9" is 21:00.
- Spanish "a las 9" is 9:00 and "a las 18" is 18:00, as on the 24-hour clock
  that Spanish writes with. `de la tarde`, `de la noche` or `pm` make it later,
  and "esta noche a las 9" is 21:00. "A la 1" to "a las 6" stay text without
  one of those: they are mostly said of the afternoon, and a reminder at 5:00
  would surprise. "05:00" is read.
- "Midnight" may be either end of the day, except with tonight. "12am" is the
  start of the day named, "12pm" and "a las 12" its noon.
- Counts, ranges, choices and time zones: "a las 9 personas", "9am-5pm", "at
  9am or 10am", "9am EST".

Dictation listens in the app language: the device's own locale when it speaks
that language, else the first recognizer that does.

### 3. Per-project review in the Weekly Review

`projects.last_reviewed_at` (nullable, v12) records review. The Projects step
of the Weekly Review flags two conditions:

- **No next action.** This uses the existing movement policy, under which
  Waiting and Calendar work count as movement.
- **No activity in 14 days.** An active Project is flagged when no Item linked
  to it has been created, edited, or completed in the last 14 days. Activity
  is the latest `updatedAt` across the Project's Items, or the Project's
  creation date if it has no Items.

Only active Projects are listed; those on hold or someday come up in the
Someday step (ADR 0004, amended). Flagged Projects sort first: stalled, then inactive, then the rest. The sort
does not depend on review state, so cards do not jump when the user marks one.
Each card shows "Last reviewed <date>" or "Not reviewed yet" and a *Mark
reviewed* button. After the user taps the button, the card shows "Reviewed"
for the rest of the session, because `last_reviewed_at` is now at or after the
session's start. A header shows "Reviewed X of Y". Marking a Project reviewed
does not stamp `updatedAt`, so the Projects list order is unchanged. The
release has no per-project cadence and no threshold setting.

### 4. In-app review prompt

The `core` port `AppReviewPrompter` has a no-op default. Its infrastructure
adapter wraps `in_app_review`. On Android, that plugin depends on Google Play
Core (`com.google.android.play:review`), which F-Droid rejects. The FOSS
transform (`tool/foss/strip.sh`) therefore handles it the same way as
RevenueCat:

- It removes the `in_app_review:` dependency.
- It replaces the adapter with an inert stub.

`build_foss_apk.sh` backs up and restores the adapter and checks that the
built APK contains no Play Core review classes.

`shouldPromptForReview` is a pure policy. A prompt is allowed only when all of
these are true:

- at least 5 distinct local calendar dates of activity have been recorded;
- at least 7 days have passed since the first recorded launch;
- at least 120 days have passed since the previous prompt;
- fewer than 3 prompt requests have been attempted in the preceding 365 days;
- the platform reports that review is available.

Prompts follow a meaningful success:

- finishing a Weekly Review;
- reaching Inbox Zero after processing at least 5 Items in one session;
- completing all work in Today after planning the day, with at least 3 Items
  completed today and no remaining Calendar, focused, or carry-over Items.
  This opportunity follows a completion in Today, never opening an already
  finished plan or merely removing its remaining commitments.

Completion feedback and any Undo snackbar finish before a one-second quiet
period. Input, navigation, or backgrounding cancels the pending request. Weekly
Review requests originate on the returned Review screen after successful finish;
Inbox Zero skips the opportunity when reminder-permission recovery UI was
needed, so its feedback cannot be interrupted. Requests scheduled while the app
is already inactive are ignored as well.

Launches, resumes, and interaction record the local date, retaining only the first
five distinct dates needed for eligibility. Upgrades preserve first-use and prompt
history, but do not infer active days from the legacy launch count.

Settings exposes independent Rate Trayzero (opens the appropriate store listing)
and Send feedback (composes email to support@trayzero.app, with a selectable
address fallback when no email client is available). Neither action depends on
automatic prompt eligibility.

Attempt timestamps are retained for a rolling 365-day quota; the lifetime count
is retained for compatibility only. Legacy installs have only a count and last
attempt date, so migration conservatively places up to three prior attempts at
that date. They become eligible again as that history expires. Overlapping
review requests are rejected while a request is in progress.

State is stored in SharedPreferences behind a `ReviewPromptStore` port. The OS
applies its own quotas on top of this policy.

## Data and backup

Schema version 11 becomes 12. Version 12 adds `items.focused_at` and
`projects.last_reviewed_at` with `addColumn`, so existing rows read as null.
Backup format version 6 becomes 7, and version 7 exports both fields. Older
backups import with both fields null. Daily plans are ordinary `Reviews`
rows, which are already in the backup.

## Self-review

- *New Today tab?* Rejected. Today is part of Engage, and a sixth tab would
  crowd small phones and translated labels.
- *Boolean star that persists until cleared?* Rejected. Stale stars rot into
  a second Next Actions list. A day-stamped focus expires on its own, and the
  carry-over banner makes sure nothing disappears silently.
- *Auto-include deferred-to-today Items in Today?* Rejected. GTD defer means
  "not before", not "do today". Today holds only Items the user committed to,
  plus the hard landscape. Newly available Items appear as plan suggestions.
- *Route parsed captures directly to Next Actions?* Rejected. That would skip
  Clarify. Pre-filling Clarify saves the same typing and keeps the Inbox
  trustworthy.
- *Default dates to due?* Rejected. That would push discretionary work onto
  the hard landscape and create false urgency.
- *Default the Do tab to Today?* Rejected for now. It would change existing
  users' landing view, and users who never plan would land on an empty screen.

## Accessibility and localization

- Stars, chips, and plan rows have 48dp targets and localized tooltips or
  semantics, such as "Add to Today" and "Remove from Today". Plan rows expose
  toggled state.
- Layouts wrap at large text sizes; nothing sets a fixed height.
- All new copy is in the ten ARB locales. Date chips use the selected app
  locale's date format.

## Validation

- Unit tests cover:
  - the parser: keywords, ranges, `due`/`by`/`!`, the empty-title guard,
    dismissed tokens, prefix and ambiguity rules, and non-English no-op;
  - focus logic and its invariant;
  - the Today and plan read models;
  - stalled and inactive detection;
  - the review-prompt policy and use case.
- The real v11 → v12 migration is tested, along with backup v7 round trips
  and v6 import.
- Widget tests cover the Today segment, the plan screen, capture chips with
  undo, and the review project card.

Review follow-up: ordinary saves (`ItemRepository.upsert`,
`ProjectRepository.upsert`) no longer write `focused_at` or
`last_reviewed_at` to an existing row, so an edit screen's stale copy cannot
undo a star or review mark made elsewhere meanwhile. Only `setFocusedAt` and
`markReviewed` write them; the focus invariant still clears focus when an edit
moves an Item to a status that cannot hold it, and backup restore
(`upsertAll`) still writes both. The capture date chip decides whether to show
the year from the app clock rather than the system clock.

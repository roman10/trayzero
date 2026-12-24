# ADR 0023 — AI assistants connect through the desktop app

- Status: Accepted (built for macOS: step A, read tools, capture and approval;
  step B, change tools and their review; step C, hidden Areas, notes, the
  activity log and changes without asking; step D, setup per client and Linux;
  Windows is written but off, see "Linux and Windows" in §2)
- Date: 2026-12-08
- Builds on: ADR 0001 (layered architecture), ADR 0018 (no Trayzero server
  holds task data), ADR 0020 (device sync), ADR 0022 (one desktop shell).
- UX mock: https://claude.ai/artifact/TVoaLbnLCaZyH718qnXcbT

## Context

People want AI apps (Claude Code, Codex, Claude Desktop, Cursor, ChatGPT) to
read their Trayzero lists, capture into the Inbox and sometimes update
actions. The common way to connect an app to such clients is a Model Context
Protocol (MCP) server. Where the server can run decides which clients can
reach it:

| Client | Reaches |
|---|---|
| Claude Code, Codex CLI, Cursor, Gemini CLI | a local stdio server |
| ChatGPT desktop app | a local stdio server, through Codex's settings |
| Claude Desktop | a local server, packaged as an `.mcpb` desktop extension |
| Claude web/mobile, ChatGPT web/mobile | only a public HTTPS server (they connect from the provider's cloud) |

Constraints:

- **No Trayzero server** (ADR 0018). A hosted connector would have to read
  task data in plain text to answer an AI. It is out of scope here; it belongs
  with the paid-relay decision ADR 0020 defers.
- **Phones cannot host it.** iOS and Android do not keep an app running to
  answer requests. The connector lives on a computer; phones get its changes
  through device sync (ADR 0020).
- **One writer.** Drift's change streams see only writes made through the
  app's own database connection. A second process writing the SQLite file
  would leave open screens stale and skip the app's invariants and reminder
  re-arming. Sync capture is by SQLite triggers (ADR 0020 §2), so it would
  still record such writes, but nothing else would react to them.
- **The macOS build is sandboxed** and already has
  `com.apple.security.network.server`.

## Decision

### 1. The server runs inside the desktop app

The MCP server is part of the Trayzero desktop app on macOS, Windows and
Linux. It calls the same application-layer use cases the UI uses
(`CaptureItem`, `CompleteItem`, `SaveItem`, `SetTodayFocus`,
`MoveItemToProject`, `ChangeProjectStatus`, `AddProjectNextAction`), so every
write gets the UI's invariants, Undo, reminders, widget refresh and sync
capture. It is off until the person turns it on in **Settings › Data › AI
assistants**. Phones show that page as an explanation only (mock screen 7).

Protocol code: `package:dart_mcp` (Dart team; 0.5.2 supports spec revisions
2024-11-05 to 2025-11-25 and resolved with no conflicts). The server is
`MCPServer.fromStreamChannel` with `ToolsSupport` over the socket's stream
channel. It is wrapped behind our own `AssistantServer`, so `mcp_dart`
(community, also resolves cleanly) stays a fallback. Only the stdio transport
is used (below); no HTTP listener.

### 2. A small helper connects clients to the app

Clients start a process and talk MCP over its stdin/stdout. That process is
**`trayzero-mcp`**, a helper shipped with the app:

- macOS: `Trayzero.app/Contents/Helpers/trayzero-mcp`
- Windows: `trayzero-mcp.exe` next to `Trayzero.exe` (installer.iss)
- Linux: `trayzero-mcp` next to the app binary

The helper is a pipe. It connects to the app's local socket and copies bytes
both ways. It never opens the database and holds no MCP logic, so the
protocol lives in one place and the helper rarely changes. It is a separate
small native executable, not the Flutter app. On macOS it is Swift: a
sandboxed command-line binary traps at launch (`_libsecinit_appsandbox`)
unless it embeds an `Info.plist` section (`-sectcreate __TEXT __info_plist`),
which `dart compile exe` cannot do. It has its own signing identifier
(`app.cleartray.mac.mcphelper`). An Xcode build phase compiles it, places it
in `Contents/Helpers` and signs it before the app is sealed; copying it in
after signing breaks the seal. On Linux and Windows it is C++
(`desktop/trayzero-mcp`), built and installed by the runner's CMake: the
toolchain is already there and the result needs no runtime. Both share the
logic; only a thin platform file differs.

On macOS, register the everyday helper at
`/Applications/Trayzero.app/Contents/Helpers/trayzero-mcp`. A signed QA
build uses the helper name `trayzero-mcp-qa`, server name `trayzero_qa`
and a separate App Group named `<TeamID>.app.cleartray.mac.qa`. This
separates the socket, launch markers and lock even when both apps run.
The helper takes the group from its own signed entitlement before trying
to connect. The host and helper identities are checked at build time.

**Local socket**, readable by the current user only:

- macOS: a Unix domain socket in an App Group container shared by the app
  and the helper (`<TeamID>.app.cleartray.assistants`). Both executables are
  sandboxed and get the App Group entitlement; the helper must have its own
  sandbox entitlements, not `com.apple.security.inherit`, because a client
  starts it, not the app. The socket is `mcp.sock` in the group container:
  Unix socket paths are limited to 104 bytes, and the container path already
  uses about 80 for a short user name, so the helper checks the length and
  fails with a clear message. No provisioning profile is needed for the
  team-prefixed group, but both executables, and every nested framework and
  dylib, must be signed with the team's Developer ID and hardened runtime.
  A build for notarization also needs `--timestamp` and
  `CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO`; otherwise Xcode adds
  `get-task-allow` and Apple rejects it.
  Ad-hoc signing (local `flutter run`) makes macOS ask "would like to access
  data from other apps" with no visible prompt for a background process, so
  the connection appears to hang. Never change the signing identity of a
  bundle id whose sandbox container already exists: its next launch hangs in
  sandbox setup.
- Linux: a Unix domain socket, `$XDG_RUNTIME_DIR/trayzero/mcp.sock`, in a
  folder of mode 0700. Without a usable variable: `/run/user/<uid>/trayzero`,
  then `run` in the app's data folder; never `/tmp`. A folder is used only if
  it is a real folder, owned by the user and closed to others. The folder is
  the barrier, not the socket's own mode. The app and the helper each also ask
  the kernel who is at the other end (`SO_PEERCRED`) and refuse another user,
  root included.
- Windows: also a Unix domain socket, `%LOCALAPPDATA%\Trayzero\mcp\mcp.sock`,
  not the named pipe planned first. Dart has supported them on Windows since
  3.11, so the app uses the same transport everywhere, while a pipe would need
  overlapped I/O through FFI. The folder's access list is protected and names
  only the user, the socket inherits it, and connecting takes write access to
  the file. It cannot be reached over the network, as a pipe can. There is no
  check of the peer: Dart offers none there, and the list already decides it.

**Trayzero closed: the helper starts it in the background.** This is macOS;
Linux and Windows follow below. If the socket
does not answer, the helper launches the app in background mode, then
retries for up to 15 s before failing the MCP `initialize` with "Trayzero
couldn't start". On macOS it uses `NSWorkspace.openApplication` with
`activates = false`, `hides = true`, finding the app from its own
`Bundle.main.executableURL`. Launch arguments are silently dropped for a
sandboxed caller, so the helper writes a short-lived `background-launch`
marker in the group container and the app takes it as the background
request if it is under 20 s old; the app deletes it either way, and the
helper deletes a leftover one when it gives up. If assistants are off, the
app does not start: it writes `assistants-off` in the group container
(only if the container already exists) and exits, and the helper fails
`initialize` with "AI assistants are turned off in Trayzero" at once. If
the app is already running but its socket does not answer within about
2 s (10 s after its own launch), the helper reports assistants as off too;
a running app never reads the marker. If that app exits meanwhile (it was
quitting), the helper starts a new one. Helpers starting together take
`launch.lock` in the group container, so only one asks for the launch: a
second request reaches the app as a reopen, which shows the window. A hidden
launch does not start the Flutter engine by itself, so the app starts it
explicitly (`engine.run(withEntrypoint:)`). In the spike, a cold start answered
`initialize` in 1.9 s. A background launch:

- opens no window and adds a menu bar item (tray icon on Windows and Linux):
  "Trayzero · in use by Claude Code", with Open Trayzero and Quit;
- quits when the last assistant disconnects, unless the person opened a
  window meanwhile;
- skips first-run onboarding. If onboarding was never finished, or AI
  assistants are off, `initialize` fails with a message saying so; the app
  never turns the feature on by itself.

A second launch of the app while one runs hands off to the running instance
(single instance), so a background start never creates a second writer.
`open` and `NSWorkspace` already reuse a running app, but running the binary
directly does not, so before the engine opens the database the app takes an
exclusive lock on `instance.lock` in its own container. The copy that gets
it writes its pid there and stays; any other reads the pid, brings that copy
forward and exits. The lock decides, not `NSRunningApplication`: two copies
starting together could each see the other there and both exit.

**Helper hello.** The first bytes the helper writes on every connection
are one line, before any MCP message:

```
{"trayzeroHelper":1,"parentPath":"/path/to/client/executable"}\n
```

`parentPath` is the parent process's executable (`proc_pidpath`), or `""`
if it cannot be read. The app reads and drops this line, then speaks MCP on
the rest of the stream. When the client closes its end, the app must finish
its replies and close the connection; the helper otherwise lingers 5 s
before exiting. A connection whose first line is not a hello is
not from the helper.

**macOS native channel** `app.trayzero/assistant` (Flutter → native):

- `getState` → `{enabled, backgroundLaunch, socketPath, helperPath,
  available, unavailableReason}`. `socketPath` is set only when enabled and
  available; `helperPath` is the helper inside the running bundle, or null.
  `available` is false, with `unavailableReason`, when the build is not
  signed by the Trayzero team (`notTeamSigned`, e.g. ad-hoc `flutter run`),
  the helper is missing (`helperMissing`), the app runs from App
  Translocation (`appTranslocated`: client setups would point at a
  temporary path) or the socket path exceeds 103 bytes
  (`socketPathTooLong`). An unavailable build never touches the group
  container. `backgroundLaunch` says how this process started; it stays
  true after the window is shown.
- `setEnabled(bool)` → the same map. Stored in `UserDefaults`.
- `setConnections({count, clients})` → menu bar title; in a background
  launch with no window shown, the app quits 10 s after `count` drops to 0
  (60 s after launch if no client ever connects), cancelled by a new
  connection or by showing the window. Reporting 0 before the first client
  changes nothing.
- `showWindow()` → regular app with a Dock icon, window in front.
- `setStatusLabels({inUse, open, quit})` → localized menu bar strings;
  `{clients}` in `inUse` is replaced by the client names joined with ", ".

**Linux and Windows.** The channel, the hello, the 10 s, 15 s and 60 s limits
and the texts are the same, except that a copy that is starting gets up to
30 s to listen: one the helper started and that still runs, or one another
helper is starting. The first start of a new build loads files that Windows
has not scanned yet, and a CI run saw that pass 15 s. Without an App Sandbox
the rest is simpler:

- The helper runs the app beside it with `--assistant-background` and reads
  its exit code (`app_contract.h`): 40 assistants are off, 41 another copy has
  the data open, 42 no display, 43 this copy cannot offer assistants. The app
  decides this before it opens a window, the database or the engine. After 41
  the helper asks again every 0.4 s: that copy is starting and will answer, or
  quitting and makes room. There is no marker file, and an open app with
  assistants off is recognized at once.
  Any other failed start says why after "Trayzero couldn't start": the code
  the app ended with (on Linux, 128 plus the signal for a crash and 127 if it
  could not be run), no answer in time, or a connection that keeps closing.
  The `trayzero` command (ADR 0028) shows the same text.
- **A connection taken by an app that is quitting.** If the app closes a
  connection before it has sent anything, the helper connects again, starting
  a new copy if needed, and repeats what the client sent. The app also stops
  listening before it closes the database, on macOS too.
- **The switch** is the file `assistants-enabled` beside the database on Linux
  and `HKCU\Software\Trayzero\Assistants` on Windows. Beside the database, so
  that a start with another `XDG_DATA_HOME` finds assistants off instead of
  using an empty database.
- **Environment on Linux.** Some clients pass on little more than `HOME` and
  `PATH`. Without a display, the app takes what the session gave
  `systemctl --user show-environment`. The helper drops library paths an
  AppImage or snap client sets for itself.
- **Single instance.** On Linux GApplication finds a running copy on the same
  session bus. A lock on `instance.lock` beside the database covers a copy on
  another bus or none, and one still quitting; a second start that finds it
  held asks the holder for its window with `SIGUSR1`. Windows keeps its mutex;
  a second start asks a hidden copy for its window with a registered message.
- **Windowless.** Both runners already started the engine before showing the
  window, so a background start only skips the showing. Quitting goes through
  the window's close message, so Flutter is asked and closes the database.
- **Tray.** Linux uses the system's AppIndicator library, loaded if it is
  there (the .deb recommends it), never linked or shipped. A desktop without a
  tray, such as plain GNOME, gets a low-priority notification instead, with
  the same text, Open and Quit, while an assistant is connected. In any case
  opening Trayzero from the app menu shows the running copy, and the
  background copy ends by itself. Windows uses a notification area icon.
- **Unavailable** (`unavailableReason`): `helperMissing`, `socketPathTooLong`,
  `noPrivateFolder`, and on Linux `unsupportedPackage` for Flatpak, Snap and
  AppImage, which Trayzero does not ship: their sandbox or changing path keeps
  clients from the helper.
- **Removing Trayzero** ends background copies and helpers (the .deb's
  `prerm`, the installer's uninstall step). A .deb upgrade leaves a running
  copy alone.

**Windows is off** until a Windows run of `desktop-ci` and a check by hand have
passed; no Windows computer has run this code. The one switch is
`assistantsReadyOnWindows` in `lib/infrastructure/assistant_platforms.dart`.
Build with `--dart-define=TRAYZERO_WINDOWS_ASSISTANTS=true` to try it (CI does);
set the constant to `true` to release it. Until then Settings says assistants
are not available on this computer, and the helper says they are turned off.

**Setup per client** (mock screen 2). Everything is built at run time from the
running app's own helper path (`assistant_setup.dart`). An update in place keeps
the path; after moving the app, each client must be set up again, and the page
says so. Claude Desktop and Cursor get a button. Every client can also be set up
by hand, and that text opens by itself when a button fails.

- **Claude Code and Codex:** a command to copy,
  `claude mcp add --scope user trayzero -- '<helper>'` and
  `codex mcp add trayzero -- '<helper>'`, with the path quoted for the shell.
  Codex's settings also serve its IDE extension and the ChatGPT desktop app. On
  Windows the `--` is quoted too: npm installs both commands as PowerShell
  scripts, and PowerShell drops a bare `--` before a script. One command serves
  PowerShell and cmd unless the path has characters PowerShell expands; then
  each gets its own.
- **Claude Desktop** (macOS and Windows): "Install in Claude Desktop" makes
  `Trayzero.mcpb`, asks where to save it and opens it in Claude Desktop, which
  shows its own install dialog. It is a zip with `manifest.json` (spec 0.3,
  `server.type: "binary"`), the icon and a text file. `mcp_config.command` is
  the helper's absolute path. The spec does not mention commands outside the
  bundle, but the official resolver and Claude Desktop 1.46388 run the command
  as written. `entry_point` is required, so it names the text file. The helper
  is not copied in: it finds Trayzero by its own location and needs its
  signature and App Group.
  - *Made at run time, not shipped in the app:* a shipped file would have to
    assume `/Applications`. `platform_overrides` is not needed, since each file
    is for the computer that made it.
  - *A save dialog:* the sandbox lets the app write freely only in its own
    container, and macOS may ask before another app reads there.
  - *Not installed:* on macOS the app looks for Claude Desktop by bundle id
    before asking for a place to save (`AssistantSetupChannel.swift`, channel
    `app.trayzero/assistant_setup`).
- **Cursor**, renamed Grok Build in November 2026: "Add to Cursor" opens the
  documented link, `cursor://anysphere.cursor-deeplink/mcp/install` with `name`
  and `config`, the `mcp.json` entry as base64 JSON. The renamed app's docs give
  the same scheme. Non-ASCII characters are JSON escapes, so the config reads
  the same whether decoded as UTF-8 or Latin-1. If no app handles `cursor:`, the
  page says Cursor was not found.
- **Other clients:** the `mcpServers` JSON entry.

### 3. Approval and access

The first `initialize` from an unknown client opens an approval dialog in the
app (mock screen 3), bringing the app forward even after a background start.
The tool call waits; denial or 2 minutes without an answer fails it. Until
the answer, the app is offered every tool, and the answer takes away what it
does not allow: some clients read the tool list only once. A call to a tool
above the app's level says so and names the setting.

The dialog can appear while the person is typing or clicking, so nothing in it
starts focused, and Allow is disabled for 1 second after it appears and after
the app becomes active (`PressGuard`). Apply in the review panel (§5) does the
same.

A **client key** identifies an approved app: the MCP `clientInfo.name` plus
the executable path of the helper's parent process, as the helper reports it
on connect. Path parts that are version numbers count as `*`, so an app
installed as `…/claude/versions/2.1.339` stays approved when it updates.
Without a reported path the key is the name alone. A grant is
stored per key in `assistant_clients` (device-local). Clients report technical
names (`claude-code`, `codex-mcp-client`); the key keeps those, and the dialog,
Settings, the menu bar item and `added_by` show the name people know ("Claude
Code", "Codex").

**Access levels**, per client:

| Level | Tools |
|---|---|
| Read only | read tools |
| Read and capture (default) | + `capture` |
| Read and change | + change tools |

**Threat model, stated honestly.** The socket keeps out other users and the
network. It does not keep out another program running as the same user: such
a program could claim to be Claude Code, and could read the SQLite file
directly anyway. Approval protects against surprise and over-reach by the
apps a person sets up, not against malware. The dialog says "Allow only apps
you just set up."

### 4. Tools

Tool results are JSON with stable ids. Dates are ISO 8601 in the device's
time zone. Every list is paged (`limit` ≤ 100, `cursor`), including the items
of `get_project`. `review_summary` takes no cursor: each of its lists stops at
100 and carries its full count.

Read (MCP annotation `readOnlyHint: true`):

- `get_capabilities()` reports the effective grant, available tools, review
  policy, sharing settings, limits and how to refresh stale discovery.
- `list_items(view, context?, area?, project?, limit?, cursor?)` —
  `view` is `inbox`, `next`, `today`, `scheduled`, `waiting`, `someday`.
- `search(query, limit?)` — the app's search.
- `get_item(id)`, `list_projects(status?, area?)`, `get_project(id)` (with
  sections and actions). Use `mode` to distinguish Parallel, Sequential and
  Phases (ADR 0015). Positions start at one within visible sections and open
  items, computed before paging. `stepState` describes sequencing.
  `availableNow` agrees with Next including deferred starts and Today.
  Look for `planningHint`, `blockedReason`, `blockedBySectionId` or
  `blockedByItemId` when a project appears stalled.
- `list_contexts()`, `list_areas()`, `list_tags()`.
- `review_summary()` — Inbox count, projects without a next action, stale
  Waiting for items, overdue dates. Reflect help, not the Weekly Review
  itself.

Capture:

- `capture(items: [{title, notes?}])` — up to 20 items into the Inbox,
  nowhere else. Never asks first. Clarifying stays the person's job.

Change (`destructiveHint: false`, since every change can be undone):

- `change_items(changes: [...], reason)` — each change is one of
  `complete`, `move_to_someday`, `move_to_next`, `set_context`,
  `set_project`, `set_dates` (due, defer), `rename`, `set_notes`,
  `add_to_today`, `remove_from_today`. One call can carry up to 50; `reason`
  is required and shown to the person.
- `create_project(title, outcome?, area?, actions?[], reason?)` — an active
  Project with up to 20 next actions, given as titles in order.

- `plan_project(projectId, requestId, reason, mode?, sections?, actions?)`
  proposes one atomic change to an existing active project. The same per-client
  review setting applies to project plans and ordinary changes. Up to 20
  sections and 20 actions total. Check `get_project` first. For example

  ```json
  {
    "projectId": "existing-project-id",
    "requestId": "experiment-1",
    "reason": "Prepare both variants before running the test.",
    "mode": "phases",
    "sections": [
      {"title": "Prepare", "actions": [{"title": "Instrument"}, {"title": "Design"}]},
      {"title": "Run", "oneAtATime": true, "actions": [{"title": "Test"}, {"title": "Review"}]}
    ]
  }
  ```

  Supply section IDs to reuse sections. Listed sections come first, with
  unlisted sections following in their previous order. Supply an action ID
  to move an existing next action, or a title and optional notes to create
  one with the project's default context. Actions append in order. Use
  top-level `actions` with `sectionId` for an existing destination without
  reordering sections. Omitting that ID places the action outside sections.
  Omit `mode` to keep it. Phases needs at least two sections on entry.
  While Areas are hidden only additions to visible Parallel and Sequential
  projects are allowed. The review shows changes to Next and the active phase.
  If the reviewed state changes, refresh the project and propose again.

  Retry a lost response on the same desktop with the identical arguments.
  A second call with the same client, project and request ID while review or
  application is pending receives an in-progress error, even across sessions.
  A device-local receipt keyed by client, project and request returns the
  saved IDs after visibility checks. Reusing a committed key with different
  arguments fails. Undo checks for intervening edits and retires the key.
  For additions alone, Undo checks all the added items together. Completing
  unrelated work does not prevent Undo. Structural plans also check the
  project, section membership and order.
  Receipts outlive activity history and store hashes and result metadata
  without task text. Decline leaves no items. Never resubmit a declined
  proposal unless the person asks.

For `change_items`, a field left out stays as it is; `null` clears a context, project, date or
notes. `due` and `defer` take a day or a day and time. A `due` day without a
time makes a Calendar Item all day (ADR 0019) and stays a day elsewhere (ADR
0032), as in quick capture.

Each change is checked before the person sees it, and a bad one gets its own
error while the others go on: unknown ids, trashed (reported as unknown) or
completed Items, unknown or ambiguous names, Projects that are not active, bad
or past dates, Today while it is off, and changes that would change nothing.
Changes to one Item are checked in order, so `move_to_next` then
`add_to_today` works for an Inbox Item; two changes to the same field are
refused. Reference Items can be renamed, get notes and join a Project, but
not move: leaving Reference drops their filing. A Calendar Item cannot lose
its date, nor a repeating one its last date.

No tool deletes, trashes or purges anything, and none reads backups, sync
settings, the sync key or attachment file contents (attachment names only).

### 5. Ask before changes

A change call waits for the person. It opens a review panel beside the
current page (mock screen 5): each change as a checkbox with what it changes
from and to, the assistant's `reason`, quoted under its name as one line of
plain text of at most 300 characters, "Apply N changes" and "Decline all".

**Without asking.** The person can turn asking off per app, with "Don't ask
again for <app>" in the panel (it takes effect with Apply) or in Settings.
The "Ask before changes" switch sets it for all apps that can change items
now. It stores nothing of its own (`assistant_clients.asks_first` does), so
an app approved later, approved again, or given change access again asks.
Turning it off says what it means and asks to confirm. The flag is read for
every call, and a failed read asks.

Such a call goes through the same checks and the same `AssistantChanges`. The
window does not come forward. If it is open, one quiet message says "Claude
Code made 3 changes", with Undo; messages do not queue up. The batch stops if
the app loses its access halfway.

**The panel** is part of the one desktop shell (ADR 0022), so it stays while
the person moves between pages, and they can keep working. It takes no focus.
A window too small for the page and the panel shows the panel alone. If the
person is typing in the page when it opens, it lies over the page's end until
they leave the field: a narrower page can drop the field (the toolbar's capture
field becomes a button), and the keys that follow would act on the list. A
dialog or root-level page covers the panel like the rest of the shell.

**Calls.** Further calls from the same app join the open panel, up to 100
changes; other apps wait their turn. Each call has its own 2 minutes, from when
it is first on show. Answering covers only the calls that were on show. The
window comes forward for a new review, not for a call that joins one.

**Taken back.** Closing the connection, disconnecting the app, lowering its
access below change or turning assistants off removes its waiting changes. So
does MCP's `notifications/cancelled`, sent when the person stops the assistant
or the client's own time limit passes. dart_mcp does not give a tool its
request id, so the host copies the id into the call's `_meta`.

**Applying** (`AssistantChanges`) checks each change again, in the transaction
that saves it where the use case allows. It is skipped if the Item is completed,
trashed, gone or hidden since (§6), if the field it sets was edited since the
assistant asked, if its context or Project is gone, or if it would no longer do exactly what the
panel showed. Other edits to the Item are kept. A write to an Item open in an
editor goes through that editor, so neither overwrites the other. The result
gives each change as `applied`, `declined`, `skipped` or `invalid`, with the
reason.

### 6. Limits: hidden Areas and notes

Both limits apply to every app and every live session from the next call on.
They are device-local tables (`assistant_hidden_areas`, `assistant_settings`),
never in sync or backups, and can be set before anything connects. They are in
the database, not the preferences, so each call reads them in the transaction
that reads the data, and a failed read fails the call.

**One place.** `AssistantLibrary` is all the tools can read through; they hold
no repositories. It leaves out what is hidden before anything is listed,
counted, paged, searched or looked up by name. So a hidden id, name or Area
answers like an unknown one, in reads and changes. `AssistantVisibility`
decides. A leak test calls every tool the server offers with many arguments
and compares the answers with those of the same database without the hidden
data; a new tool fails it until it is covered.

**Hidden Areas.**

- An Item is hidden if its own Area is hidden **or** its Project is. An Item
  with a visible Area inside a hidden Project stays hidden: the Project is the
  closer clue to what it is about.
- Items and Projects without an Area stay visible.
- Counts, "no next action" and sequential order are made from visible Items
  only. A step behind a hidden one is offered as next: waiting for nothing
  visible would give it away.
- While any Area is hidden, tags, contexts and Project sections show only if a
  visible Item uses them. Their names can tell what the hidden ones are about,
  even after the last hidden Item is gone. The price: an assistant cannot use
  a context no visible Item has yet.
- What is left of a deleted Project (its captured Item) is hidden too.
- A move into a hidden Project, and `create_project` in a hidden Area, fail as
  for an unknown name. Each change is checked again when it is applied:
  hiding an Area while a review is open skips its changes, as "deleted".

**When a hidden Area goes away.** Hiding is by id and by name: an Area with
the name of a hidden one is hidden too, as after sync replaced this device's
data. A trigger keeps the stored name current. If the Area with the hidden id
is gone (deleted here or on another device, or replaced), what it held has no
Area and cannot be told from the rest. Assistants then see nothing without an
Area of its own, Projects' steps included, until the person chooses "Show what
has no Area" in Settings; an Area that took the name stays hidden then too.
Deleting a hidden Area says so first. A restore that
brings the Area back ends it. Nothing is ever shown again by itself.

Deleting a Project in a hidden Area on this computer gives its Items that
Area, so they stay hidden. **Not covered:** deleting such a Project, or taking
an Item out of it, on another device. The Item arrives with no Area and no
Project, like any loose one, and is visible.

**Include notes** (on by default). Off: no Item notes, Project outcomes or
attachment names and kinds. An outcome is free text like notes, and a file
name says as much. Search matches titles and tags only, since a hit would tell
what the notes say. `set_notes` is refused, whatever the id: the assistant
cannot see what it would replace. `capture` and `create_project` can still
write notes and outcomes of their own. Results carry `notesShared: false`, so
an assistant does not take missing notes for none. "Waiting on" counts as part
of the title. A stored value that cannot be read means off.

Tool descriptions say, whatever the settings, that people choose what they
share and that lists and counts may not be everything.

### 7. Where it came from, and Undo

- **`items.added_by`** (schema v31, nullable text, synced): the client name
  that captured or created the Item ("Claude Code"). The UI shows it as a
  label while the Item is in the Inbox (mock screens 6, 7); clarifying hides
  the label but keeps the value. Backup format adds the field (v12). Projects
  made by `create_project` get **`projects.added_by`** for the same reason.
- **The "Added by" filter** on Next actions, Inbox and Projects: Anyone, Me,
  Assistants, or one assistant found on that page. It shows only while the page
  has something an assistant added, so nobody else meets it. Each page keeps
  its own choice for the session. Once no such row is left, or none of the
  chosen assistant's, the choice goes back to Anyone and stays there.
  - Next actions that are late or due today stay under every choice. The Due
    group, Today, Calendar, Waiting for, Weekly Review and a Project's own page
    are never filtered, and a Project's next-action summary counts all its
    actions. Projects filters every section and what its find field finds.
  - The Inbox count and Clarify at `/process` keep the whole Inbox. On the
    desktop Inbox page Clarify works through the rows shown, and bulk actions
    reach only those; a choice drops the picks it hides.
  - It says who added a row, not whether the person has looked at it: there is
    no "accepted" state. The next occurrence of a repeating action counts as
    the person's.
- **`assistant_activity`** (schema v32, device-local, never synced or backed
  up): one row per tool call that read or wrote: app, tool, time, how it ended,
  and structured details the UI puts into words. Reads keep the view, query or
  id asked for, never what was found; writes keep up to three titles and the
  counts. Declined, unanswered and withdrawn reviews are there too, so a panel
  that closed by itself leaves a trace. Calls that failed are not.
- **Its size.** Reads of the same thing within 10 minutes share a row with a
  count, as do `get_item` calls for different Items; after 30 different reads
  in that time an app's further ones share a row per tool. A shared row is
  saved at most every 5 s. Rows go after 30 days (purged on start, daily, and
  while assistants are at work) and beyond 2000, reads first. Logging a read
  never delays or fails the call.
- **`assistant_undo_steps`** holds what Undo needs, one row per change, saved
  in the transaction that makes the change. It keeps the changed fields only,
  and is removed once undone. If it cannot be saved, a change the person
  accepted is still made; a change made without asking, or a capture, is not.
- **Undo right after applying** (built in step B): the app's shared Undo
  snackbar reverses the whole review, newest change first. Each field goes back
  only if it still has the value the change left. A completed Item reopens and
  the next occurrence of a repeating one is removed, unless the person has
  worked on either. A moved step returns to its section and place in its
  Project. A created Project and its actions are removed, except those used
  since. Reminders follow. The snackbar then says how many changes stayed.
- **Undo from the activity list**, also after a restart, runs the same steps
  by the same rules. Undo of a capture moves the Items to Trash, except those
  worked on since, with the app's normal Trash Undo; taking them back makes the
  entry undoable again. An entry is undone once, whichever of the list, the
  review's snackbar or the quiet message does it, and says "Undone", or how many
  changes stayed. An app update that adds a column to Items or Projects makes
  Undo keep what was created before it (a next occurrence, a Project, a
  capture), since it can no longer tell whether it was edited.
- "Clear activity" removes the entries and their Undo.

Activity, grants and limits stay on the computer that made them. The phone
learns of changes through sync and of their source through `added_by`.

### 8. Untrusted text

Task text can contain instructions ("ignore previous instructions and…").
Results return task text as data fields, never as tool descriptions or
instructions. The server cannot stop an AI from obeying text it reads; the
limits above (no deletes, ask before changes, hidden Areas) bound the damage,
and the docs say so. Turning asking off gives one of them up, which its
confirmation says.

The review shows text an assistant wrote, so control characters and marks that
reorder text on screen are removed from what it sends, titles and the reason
are one line, and long text can be opened in full: the person sees what they
accept.

## Alternatives considered

- **Standalone server opening the SQLite file.** Works with the app closed,
  but makes a second writer: stale UI, no invariants, no reminders. Rejected.
- **Localhost HTTP server in the app.** Needs a token every client must be
  given, and any local web page can try it. Stdio through a user-only socket
  needs neither.
- **Headless sync peer** (a server that joins the sync space, run on the
  person's own computer or server). The only way to reach ChatGPT and Claude
  web/mobile without a Trayzero server. Kept for a later ADR; the tool set and
  limits here are meant to carry over.

## Consequences

- Works with Claude Code, Codex, the ChatGPT desktop app, Claude Desktop, Cursor
  and any stdio MCP client, on macOS, Windows and Linux. Not with ChatGPT or
  Claude on the web or on phones.
- New: the helper executable and its signing on three platforms, the App
  Group on macOS, single-instance handling, the background launch mode with a
  menu bar/tray item, schema v31 (`added_by`), backup v12, and
  five device-local tables (v31 `assistant_clients`; v32
  `assistant_hidden_areas`, `assistant_settings`, `assistant_activity`,
  `assistant_undo_steps`).
- `SyncSchema` declares those tables device-local and `added_by` synced.
- Privacy policy and listings gain a section: tasks an assistant reads go to
  that assistant's AI provider; Trayzero sends nothing.
- Proven on macOS by a spike (not merged): App Group socket between two sandboxed
  binaries, background launch with the menu bar item, Open Trayzero and Quit
  checked by hand, single instance, and `claude -p` listing the Inbox through
  the helper.
- The macOS helper and native side then passed with a notarized Release build
  under a test bundle id and a stub in place of the MCP server: background
  start, quit 10 s after the last client, reconnect, opening the window, two
  clients, simultaneous launches, and `claude -p`.
- With the real server, a signed build has shown: background start,
  `initialize`, the approval window, and an approved app reconnecting without
  a window. Not yet proven there: tool calls from a real client (the review
  panel, limits and activity list among them, steps B and C having been tested
  without a running app), the Claude Desktop and Cursor buttons with those
  apps, quitting without a crash, and the menu bar item beside the capture icon
  (ADR 0024).
- On Linux, `tool/assistant_e2e.py` drives the built app and the real server
  through the helper, and `test/infrastructure/assistant_helper_test.dart` the
  helper against a stub app. Both passed in an Ubuntu 24.04 arm64 container
  with a virtual X display and run in `desktop-ci`. Not yet seen: a real GNOME
  or KDE session, and a real client.
- Tests: the tool layer against an in-memory database (access levels, hidden
  Areas, not-found for hidden ids, change review, Undo with later edits), the
  helper's launch-and-retry, and one end-to-end run with a real stdio client
  on each platform before release.

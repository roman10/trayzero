# ADR 0028 — The `trayzero` command

- Status: Accepted (Linux and macOS)
- Date: 2026-12-19; macOS 2026-12-28
- Builds on: ADR 0023 (AI assistants connect through the desktop app).
- Request: https://github.com/roman10/trayzero/issues/21

## Context

People who work in a terminal want to add a task, or see their next actions in
a context, without leaving it. A REST API was suggested too. ADR 0023 rejected
a localhost HTTP server: it needs a token for each client, and any web page
can try the port. It already gives local programs a private way in, with
approval, and tools that cover this: `capture` and `list_items`.

## Decision

### The commands

```
trayzero                  open the app
trayzero add <task>       add to the Inbox       --note, --json
trayzero next [@context]  list next actions      --json
```

- Verbs say what happens. `add` was preferred to `inbox`, which reads like a
  list but would write, and `next` to `do`, which sounds like it runs
  something. `next` is the app's own word.
- Words need no quotes. Text starting with `-` goes after `--`.
- Results go to stdout, one action per line. Errors and hints go to stderr. An
  empty list prints nothing on stdout and is not a failure.
- Exit codes: 0 done, 1 Trayzero could not be reached or refused, 2 wrong
  usage. Help and usage errors never start the app.
- `--json` prints the objects of the MCP tools: an array for `next`, one object
  for `add`. Fields may be added, not renamed or removed.
- Color only dims details, only on a terminal, and respects `NO_COLOR`.
  Control and text direction characters in titles are removed from plain
  output, since titles can come from imports and assistants.
- English only, like most commands.

### It is an MCP client

`bin/trayzero_cli.dart` is compiled to `trayzero-cli` beside the app. It starts
the `trayzero-mcp` next to it and speaks MCP, so finding the socket, starting
the app in the background, the launch lock and the messages for what goes wrong
stay in one place. It never opens the database. It is Dart, not C++, so that
the logic is tested against the real server and can be used on macOS, where the
signed helper alone needs the sandbox and App Group.

Failed tool results carry `_meta["app.trayzero/error"]`, a code. The texts are
written for assistants ("The person can allow it…"); the command shows its own.

### `trayzero` stays the app

`/usr/bin/trayzero` already opens the app. Given any argument but the
helper's `--assistant-background`, the app's `main` replaces itself with
`trayzero-cli` before GTK starts. Package links, the desktop entry and
`trayzero` alone are unchanged.

### macOS

The command is in `Trayzero.app/Contents/Helpers`, next to `trayzero-mcp`:

- `trayzero`, a small C program and the one people run. Alone it opens the
  app. Given arguments it replaces itself with the command, always from the
  app's own folder, so a link to it shares one approval.
- `trayzero-cli`, Dart's runtime for compiled code, for both kinds of Mac.
- `trayzero-cli-arm64.aot` and `trayzero-cli-x86_64.aot`, the command.

One file, as on Linux, does not work here. Dart appends the compiled code to
the program, and hardened runtime, which notarization requires, then stops it
unless it has the entitlement to run unsigned code. A program joined for both
kinds of Mac loses the appended code. In parts, every file is signed, none
needs an entitlement, and the runtime loads only code signed by the team.

Like other terminal programs, these run outside the sandbox; only the helper
they start has the sandbox and App Group.

Dart compiles for the kind of Mac it runs on, so the release build downloads
the matching Dart SDK for the other kind and needs Rosetta. Other builds make
the command for their own kind only, and Debug builds leave it out.

A sandboxed app cannot put a command on the `PATH`. People add a link once:

```
sudo mkdir -p /usr/local/bin
sudo ln -s /Applications/Trayzero.app/Contents/Helpers/trayzero /usr/local/bin/
```

The link keeps working after updates.

### Access

The command is one client, `trayzero-cli`, approved once like any assistant.
The helper reports the executable that started it, which is the command and not
the shell, so bash, zsh and cron share the approval.

Hidden Areas and hidden notes (ADR 0023 §6) stay hidden from the command.
An AI agent with a terminal can run it too, and must not see more that way.
For the same reason it needs the AI assistants setting to be on.

## Consequences

- The Linux bundle grows by about 6 MB, the Mac app by about 13 MB.
- On a Mac the command needs macOS 14, as Dart's runtime does. The app itself
  runs on 12.
- A command that finds the app closed waits for it to start. The app quits
  10 s after the last one.
- It needs a desktop session: not a server without a display.
- The setting is called AI assistants, which a person who only wants the
  command may not expect. The help and the error name it. Renaming it is left
  until the command is used.
- Not built: completing and editing, other lists, shell completion, and
  Windows packaging.

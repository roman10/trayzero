# ADR 0024 — Capture from anywhere on the Mac

- Status: Accepted
- Date: 2026-12-08

## Context

On the Mac, capturing a thought meant switching to Trayzero first. GTD
capture should take seconds from whatever app is in front, as Things' and
OmniFocus's Quick Entry do. The app is sandboxed (Mac App Store) and has one
Flutter window; closing it quits the app.

## Decision

**A native capture box, saved by Dart.** `macos/Runner/QuickCapture.swift`
adds a menu-bar icon (an SF Symbol template image, so it follows light and
dark menu bars) and a global shortcut. Both open the same small
non-activating `NSPanel`: a title line, an optional notes line, "Open
Trayzero" and "Quit Trayzero". Enter saves, Esc or a click elsewhere closes,
and an unsaved draft stays for next time. Because the panel does not activate
the app, the main window is not brought forward. The panel sends
`{title, notes}` over `app.trayzero/menu_bar_capture`; `MenuBarCaptureBridge`
parses it like the bar's capture field (one Item per line, ADR 0007 details)
and saves through `captureItemProvider`. There is one write path, so the
database, tags, reminders, sync and backup behave as for any capture. Native
shows "Added to Inbox" for a moment, then closes.

A second Flutter view or engine for the box was rejected: a second engine
would open a second database connection; a second view needs multi-view
work the app does not otherwise need. A plugin was not needed for a status
item and one hotkey.

**The shortcut uses Carbon `RegisterEventHotKey`**, which works in the App
Sandbox without Accessibility permission (event taps would need it). The
default is ⌃⌥⌘Space: ⌘Space, ⌃Space and ⌥⌘Space belong to macOS, and
⌃⌥Space is Things' and OmniFocus's Quick Entry, likely present on a GTD
user's Mac. Settings can turn it off or record another; the recorder is a
native key monitor, so it gets real macOS key codes. When registration fails,
Settings says the shortcut is in use.

**Dart owns settings and strings.** "Show in menu bar" and "Capture shortcut"
(macOS Settings, "Capture from anywhere") are shared preferences, both on by
default. The bridge sends them with the localized strings in `configure`;
nothing native appears before that, so no string is unlocalized.

**The window-close policy follows the icon.** With the icon on, closing the
window hides it: the Flutter engine keeps running, with its drafts, so the
box and shortcut still save. The Dock icon, switching to the app and any menu
command that shows something bring the window back. ⌘W at a root section goes
through the same native close, so it follows the same policy. With the icon
off, closing quits through terminate as before.

## Consequences

- The capture box is AppKit, not Flutter: its look is native and its
  behaviour (Enter, Esc, edit shortcuts) is in Swift, verified by hand; the
  Dart side (settings, configuration, saving) has widget tests.
- Existing Mac users get the icon and keep-running-on-close after updating;
  one switch turns both off.
- A shortcut another app already holds may register without ever firing;
  macOS gives no way to tell. Settings can only report a refusal.

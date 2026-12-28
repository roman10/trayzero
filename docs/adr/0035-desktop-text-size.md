# 0035: A text size for the desktop app

Status: accepted, 2026-12-27

## Context

A Mac user asked for ⌘+ and ⌘− or a text size setting. Window → Zoom only
resizes the window. Phones, Windows and Linux report the system's text size;
Flutter on macOS always reports 100%.

## Decision

- One setting, in percent: 80, 90, 100, 110, 125, 150, 175, 200. It is saved
  on the computer and not synced, as each screen needs its own.
- It scales text, and icons with it (`IconThemeData.applyTextScaling`), on top
  of the system's text size. Layouts already adapt to a text scale.
- ⌘+, ⌘− and ⌘0 (Ctrl on Windows and Linux), three View menu items, Settings →
  Appearance, and the command palette, which lists the actions only when
  searched for. = counts as +, as in browsers.
- It is called "text size", not "zoom", because of Window → Zoom.
- The sidebar needs the same window height at any text size, since it scrolls.
  The width it needs still grows with the text.
- The Settings slider applies on release: applying during a drag would resize
  the slider under the pointer.
- Desktop only. Phones and tablets keep following the system.

Magnifying the whole window was rejected: the traffic lights cannot grow with
it, and pages overflowed in small windows.

## Consequences

- An icon in a box of fixed size must leave room for 200%, or scale the box.
- The menu bar capture box (`QuickCapture.swift`) is native, so Dart sends it
  the size with its other settings and it scales its own fonts, spacing and
  width. ⌘+ and ⌘− do nothing in the box itself.

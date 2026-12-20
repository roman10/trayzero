# ADR 0029 — The Mac title bar is the app's own bar

- Status: Accepted
- Date: 2026-12-19
- Builds on: ADR 0022 (one shell for every desktop page).
- Mock: `docs/mobile/design/desktop-chrome-before-after.html`, After

## Context

On macOS an empty system title bar sat above the sidebar and the page's bar,
which already names the page. The usual Mac layout has one bar: the traffic
lights at the top of the sidebar, and the page's toolbar beside them.

## Decision

macOS only. Windows, Linux, phones and tablets are unchanged.

**The window** (`TitleBar.swift`). Flutter draws under a transparent title bar
whose title is hidden but still set, for the Window menu, Mission Control and
VoiceOver. An empty `NSToolbar` in the unified style centres the traffic
lights 26pt from the top, the middle of the app's 52pt bar. AppKit keeps them
there through resizing, theme changes and full screen. Moving the buttons by
hand was rejected: it has to be redone after each of those. No package is used.

**Clicks and drags.** AppKit passes clicks through the empty toolbar to
Flutter, but would move the window on a drag from anywhere under it, text
selection included. It makes an exception for controls, so an invisible
`NSControl` that lets all events through covers that area. Flutter then says
when to move the window: `WindowDragArea` surrounds a bar and reacts only to a
press that no control in it listens to. It watches the pointer outside the
gesture arena, so controls answer at once. A double-click does what System
Settings says, at the system's double-click speed.

**Insets** (`window_title_bar.dart`). The room for the lights is the window's
top padding in `MediaQuery`, like a phone's status bar, so `SafeArea`s,
dialogs and pages without a bar keep clear without knowing about it. The shell
removes it where the lights are over the navigation:

| Window | Lights | Page |
| --- | --- | --- |
| Sidebar, labelled rail | over the navigation | bar at the top |
| Compact rail | reach past it | bar at the top, its start moved past them |
| No navigation, full-window pages | over the page | the same |
| Full screen | hidden | no room kept |

A page's `AppBar` takes its place with `inShell`, or `inTitleBar` outside the
shell's bar. The lights' width is measured by the window. All of it is in
fixed points, whatever the text size.

## Consequences

- A new page with an `AppBar` needs `inShell` or `inTitleBar`. Without it the
  page is still usable, with its bar lower and not movable by it.
- The sidebar's divider (ADR 0022) starts below the page's bar, so a drag
  from the bar's start still moves the window. On Windows and Linux, where
  the bar does not move the window, it runs the whole height.
- A page with no bar wraps itself in `TitleBarStrip` so the window can be
  moved. While a dialog is open, the strip above it moves the window.
- The smallest window keeps its outer size. The sidebar's 480pt of height is
  now counted below the lights, so it needs a window about 20pt taller.
- In full screen the toolbar is hidden and the title bar is opaque, for when
  it slides down with the menu bar.
- That AppKit spares controls is observed (macOS 26), not documented. If it
  stopped, dragging from a button would move the window; clicks would work.

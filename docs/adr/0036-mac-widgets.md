# 0036: Mac widgets

Status: accepted, 2026-12-27

## Context

A Mac user asked for widgets that show next actions on the desktop or in
Notification Center and let them tick actions off. The phones have widgets
([ADR 0009](0009-capture-anywhere-today-widget.md)). The `home_widget` plugin
has no Mac side, and `group.app.cleartray` is an iOS app group.

## Decision

- **Two widgets.** Next actions (small, medium, large) lists what Do offers
  now, in Do's order, with a circle to complete each. Inbox (small) shows the
  count; clicking it opens capture. They need macOS 14, the first version with
  buttons in widgets. The app still runs on 12.
- **A WidgetKit extension**, `macos/TrayzeroWidgets`, with the app's ID plus
  `.widgets`. It never opens the database.
- **The app group the Mac app already has**
  ([ADR 0023](0023-ai-assistant-connector.md)), which differs for development,
  QA and production copies. Below it, `widgets/` holds a snapshot file per
  widget and the queue of ticks, shared under a file lock.
- **Team-signed copies only.** macOS asks "access data from other apps?" when
  an ad-hoc build touches a group container. Ad-hoc builds embed the widgets,
  which then only say to open Trayzero.
- **Ticks go through the app.** A click queues the item, marks its row and
  sends a Darwin notification. The app completes it through the same queue and
  use case as a phone widget, publishes the new list, then removes the tick.
  If Trayzero is not running, the row stays crossed out until it next opens.
- **Published from the repositories**, not from `nextActionsProvider`. A
  derived provider waits for a frame, and a hidden window draws none, but sync
  or an AI assistant can still change the list.
- **Links without a registered scheme.** macOS hands a widget's link to the
  app that holds the widget. Registering `cleartray://` would make the
  everyday app and a test build compete for it.

## Consequences

- The list is as fresh as the app. While Trayzero is closed, changes from
  other devices do not appear, nor does an action whose start time comes.
- Action titles are stored a second time, in the group container, and are
  visible on the desktop.
- Every distributed build must sign the extension too.
  `tool/check_macos_identity.sh` checks its ID, version, sandbox and group.
- Not included: a choice of context or project per widget, Undo, and the
  phones' Today widget.

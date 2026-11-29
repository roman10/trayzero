# ADR 0009 — Capture from anywhere and the interactive Today widget

- Status: Accepted
- Date: 2026-10-26

## Context

Capture is supposed to take under a second from anywhere (plan §1). Today the
only system entry points are the Inbox widget and the share sheet. ADR 0007
added Today focus, but the list is only visible inside the app. This ADR adds
system capture entry points on both platforms and a home-screen widget for
Today's focused Items.

Two constraints shape the design:

- The Drift database lives in the app sandbox, not in the App Group.
  Extensions and background entry points cannot write it safely.
- Mutations must run through the existing use cases (`CompleteItem`,
  `CaptureItem`) so recurrence rollover, reminder teardown, and invariants
  stay in one place.

## Decision

### 1. Entry points

| Surface | Android | iOS |
|---|---|---|
| Quick capture | Quick Settings tile "Capture to Trayzero"; launcher shortcut *Capture* | App Intent *Open Quick Capture*; Control Center control (iOS 18) |
| Capture without opening the main screen | Inbox widget opens a temporary text dialog over the launcher | App Intent *Add to Inbox* with a text parameter, from Siri, Shortcuts, Spotlight, or the Action button |
| Today | Launcher shortcut *Today*; Today widget | App Intent *Show Today*; Today widget (iOS 17) |
| Process | Launcher shortcut *Process Inbox* and wider Inbox widgets | Medium Inbox widget when the actions fit |

`AppShortcutsProvider` registers the three intents so their phrases appear
in Shortcuts and Spotlight without setup. Phrases include the app name, as
Siri requires.

The Android Inbox widget confirms once the text is stored in its local queue,
then closes the dialog. Android includes queued captures in the Inbox count
and shows their titles first on the Inbox list widget. On iOS the intent and
queue acknowledgment request a WidgetKit reload. Inbox help offers Android
launcher pinning and iOS widget and Shortcuts setup.

On wider Inbox widgets, Capture stays primary and Process Inbox opens the
guided flow directly. On Android, Capture fills the action row when the Inbox
is empty. The first capture restores Process Inbox on a wide widget.
The count still opens the Inbox list. A Process link
waits for the queue drain before routing, so a just-captured item is available
when the flow opens.

Android launcher shortcuts are **dynamic** and published from `MainActivity`
at launch. Static `shortcuts.xml` entries were rejected for two reasons: the
debug build's `.debug` application id would need a hard-coded target
package, and static shortcuts launch with `CLEAR_TASK`, which would destroy
the running Flutter engine. Dynamic shortcuts attach to the current launcher
entry (ADR 0005 icon aliases). Shortcuts are republished after an icon
change, and their labels follow the system language.

### 2. One link funnel

Entry points that open the main app resolve to a `cleartray://` link:

- `capture`
- `inbox`
- `today`
- `plan`
- `process`
- `item?id=<id>`

The links reach Dart through one `HomeWidgetBridge.widgetTaps` stream.
`app/app_links.dart` maps each link to a router location with the existing
`openDeepLink` anchoring. `today`, `plan`, and Today widget rows are anchored
on the Do tab with the Today view selected. Closing the plan or an Item
therefore returns to Today, not the Inbox. Unknown links open the Inbox, as
before.

- **Android.** Launches use home_widget's launch action. It already
  preserves the cold-start intent (`99b31dc`). Tile, shortcut, and widget
  `PendingIntent`s target `MainActivity` directly. Its empty task affinity
  makes Android reuse the existing task, and `singleTop` delivers
  `onNewIntent` rather than starting a second engine. `MainActivity` also
  converts external `VIEW cleartray://…` intents to the launch action, so
  typed or pasted links still work.
- **iOS.** `SceneDelegate` claims `cleartray://` URLs, both at scene
  connection (cold start) and in `openURLContexts` (warm start). It passes
  them to `LaunchLinkRelay`, which holds a link until Dart asks for it over
  `app.cleartray/launch_link`, then pushes later links directly. App Intents
  that open the app write `pending_launch_url` to the App Group and post an
  in-process notification. The relay picks up the link whether the intent ran
  in the app process or in the widget extension (the control). Dart also
  asks again on every resume.
- **Flutter's built-in deep linking is disabled** on both platforms
  (`flutter_deeplinking_enabled` / `FlutterDeepLinkingEnabled`). With it on,
  the engine pushed `cleartray://capture` to go_router as a route. Because
  the link has an empty path, go_router treated it as `/`, which matches no
  route. On a warm start that navigation could land after the bridge
  navigation and leave the error page. The app has no web or universal
  links, so nothing else depends on it.

### 3. Queues instead of background database access

The **Add to Inbox** intent, Android capture dialog, and widget checkbox
write to small JSON queues. iOS uses atomically replaced App Group files
with a cross-process file lock. Android stores captures in an atomically
replaced app-private file and completions in home_widget's
`SharedPreferences`. It serializes queue changes in the app process.
Previously queued actions are migrated on first read. The app drains the
queues through the normal use cases.

- `inbox_captures` contains `{ "receipt", "text", "at" }` entries.
- `today_completions` contains `{ "receipt", "id", "at" }` entries.

`DrainExternalQueue` runs at startup, on every resume, and when native code
signals `queueChanged`. Android signals while the Flutter engine is alive,
so a widget tap with the app in the background can apply immediately. On iOS,
the in-app Add to Inbox intent signals too.

The drain acknowledges each successful or redundant action by its unique
receipt after applying the use case. Failed actions stay queued for the next
drain. Native acknowledgment reads and updates its queue under the same
lock as append, so a concurrent tap remains queued. A retried capture uses
the same Item ID and recognizes an Item saved before its receipt was
acknowledged.

A home_widget background Dart callback that completes the Item directly was
rejected:

- It opens a second Drift connection. Drift stream invalidation does not
  cross connections, so a running app would show stale lists.
- It needs notification, time-zone, and settings bootstrap in a headless
  engine for every tap.
- It has no iOS equivalent, because the database is not in the App Group.

One queue design serves both platforms and keeps every mutation in the main
isolate.

**Completion semantics.** A queued completion carries the tap time, and
`CompleteItem` accepts it as the completion instant (clamped to now). An
"every N days after completion" recurrence therefore advances from when the
user tapped, not from when the app next ran. Failure modes:

- *Item deleted since the tap:* skipped.
- *Already done or trashed* (completed in the app or from a notification):
  skipped, so no second recurrence successor is created.
- *Edited since the tap:* still completed. The tap expressed intent for that
  Item, and the user could only edit it after opening the app, which drains
  first.
- *Corrupt entry:* dropped, like the notification journal.
- *App never opened:* the completion waits. Until then, a pending reminder
  for that Item can still fire; completing from the notification is
  idempotent. This is accepted. Native code cannot cancel
  flutter_local_notifications alarms without duplicating its id scheme.

**External text lands raw in the Inbox.** It is not run through the
quick-capture parser:

- ADR 0007's "never surprise" rule relies on the chip preview that lets the
  user keep words as text. Siri gives no such preview, and parsing would
  strip date words from the title out of sight.
- Dictation never produces the `@` or `#` sigils.
- Capture is not Clarify. "Buy milk tomorrow" is a complete Inbox Item and
  is clarified later.

Text over 120 characters keeps the first 117 characters plus an ellipsis as
the title and the full text as notes, like a shared item. Entry points that
open the capture sheet (tile, shortcut, control, *Open Quick Capture*)
parse with the usual chip preview.

### 4. Today widget

**Data flow.** The app publishes `today_snapshot`, a JSON object with these
fields:

- `v`: the snapshot version;
- `day`: the local date;
- `items`: up to 8 objects with `id` and `title`;
- `more`: the number of focused Items not listed;
- `done`: the number of focused Items done today;
- `emptyPlan`: optional flag indicating no daily plan candidates will remain once
  the current focused items are complete. This accounts for carry-over and
  any available recurring successors.
  Android combines this with its live Inbox count to choose the empty-state action.

It is built by the pure `buildTodayWidgetSnapshot` from `focusedItemsProvider`
and the clock, and published whenever the JSON changes. That happens on
focus, completion, edit, and the midnight tick. Items are listed in
focus order. The hard-landscape band is not added: the widget shows the
user's commitments, matching the Today list.

**Optimistic state.** On Android a completion immediately increments the
done count and offers Undo on the row. If completed rows would hide the
next focused item, the widget keeps the latest Undo and reveals open items
in focus order. A one-row layout places Undo in the header. The system
accessibility timeout still applies. When the Undo window expires, the row
disappears even if the app is closed. The completion and any Undo are
queued with the same token so the app can apply them in order on replay.
The drain publishes committed state before acknowledgment. iOS continues
to show a pending check until the app applies the completion.

**Rollover.** When `day` is not the widget's current local date, the
snapshot is stale. Every listed Item is now carry-over from an earlier day,
not today's focus, so the widget shows the empty state. iOS schedules a
timeline entry at the next local midnight. Android re-renders on its
30-minute update period and whenever the app publishes. A device time-zone
change is handled the same way, because the comparison uses the widget's
local date.

**Layout.**

- *Header:* "Today" with the done count. Older pending completions retain
  their pending indicator until imported.
- *Rows:* a checkbox (complete) and the title (opens the Item).
- *Footer:* "+N more" (opens Today).
- *Empty state:* "Nothing focused yet", or "All done for today" when
  something was done, plus a **Plan your day** button that opens the daily
  plan. When the Android widget has no planning candidates and the Inbox
  has items, **Process Inbox** opens the guided flow directly. When both the
  plan and Inbox are known to be empty, **Capture** opens the quick composer.

On Android, the RemoteViews layout fits rows to each launcher size and
reserves room for its overflow link. Each checkbox has a 48dp touch area.
The widget picker uses sample rows. The layout avoids `Space` (see `63789df`)
and uses an `ImageView` checkbox to support releases before API 31. Row
actions are explicit broadcasts to a **non-exported** receiver, so other apps
cannot complete Items. On iOS the widget requires iOS 17 for `Button(intent:)`.
The medium and large widgets fit as many 44pt rows as their available
height allows. The iOS gallery shows sample tasks. The Inbox widget keeps
its existing kind. It uses `containerBackground` so iOS 17 and later
render it correctly.

**Appearance.** The existing Inbox widget does not follow the selected app
color or icon, so neither does the Today widget. It uses a system light or
dark surface with the brand accent. Following the app color would need the
palette exported to native code; that is left for later.

### Inbox list widget

The widget gallery offers **Inbox list** as a separate choice. Existing
Inbox widgets continue showing counts. Adding the list explicitly opts
that home screen into showing item titles. Both widgets retain quick
capture. On Android, the compact list moves Process into the header when
the localized controls fit and the change exposes another item.

The app publishes the Inbox count and up to eight item IDs and titles in
Inbox order. As users complete items with Trayzero closed, the Android
widget reads additional Inbox titles and IDs from the local database in
the same order. Completions and Undos still go through the action queue.
Native layouts fit rows to the available space. A title opens
its item with Inbox underneath it in the navigation stack. **Process Inbox**
opens the guided flow. On iOS 16, titles link into the app; on iOS 17+ and
Android, a separate completion control handles work already done before
triage.

On Android, the Inbox list starts its Undo timer when the user taps Complete.
The default is 30 seconds and honors the system accessibility timeout. If
completed rows would crowd out the next open item, the widget keeps Undo
for the latest completion and shows the next item. On a one-row layout,
Undo moves into the header. Expired controls disappear even with the app closed.
Undo restores the checkbox immediately, so the same item can be completed again.

The Inbox list queues completion and Undo in tap order. Each completion
has a token that its Undo references. The app checks that the item is
still in Inbox before completing it. Undo targets that specific completion
so it can also reverse a recurrence rollover. The Android Today widget uses the same token-based Undo behavior.

## Localization

Native surfaces use native string resources in the ten app locales:

- Android: `values-*/strings.xml`, with `values-zh` (Simplified) and
  `values-zh-rTW`/`-rHK` (Traditional).
- iOS: `*.lproj/Localizable.strings` in Runner and the widget extension, and
  `AppShortcuts.strings` for Siri phrases. Runner's `CFBundleLocalizations`
  gains `ru`.

These surfaces follow the **system** language, not the in-app language
override. They sit beside the launcher, Control Center, and Siri, which do
the same. Publishing translated strings in the snapshot was rejected: it
needs a second copy of every string for the case where the app has never
run. Dart gains no new user-facing strings.

## Accessibility

- Checkbox targets are at least 44pt or 48dp. Open items are labelled
  "Complete <title>" and queued items announce that completion is pending.
  Titles link separately to their items.
- iOS widget text uses Dynamic Type styles; Android uses `sp` sizes.
- The tile, shortcuts, and control have text labels and monochrome icons.

## Self-review

- *Simplest?* Every entry point is a link or a queue entry. No new database
  access paths, no headless engines, and no new Dart dependency.
- *What happens on retry?* An unacknowledged tap stays queued. The drain
  retries it and removes it after the use case succeeds or reports that
  the action has already taken effect.
- *Could it double-complete?* Already-done Items are skipped, and the
  repository completion is transactional.
- *Maintainability.* Shared Swift lives in `ios/TrayzeroShared`, and
  `add_extensions.rb` attaches every native file. The snapshot builder,
  queue drain, and link mapping are pure Dart with unit tests.
- *Descoped.* Widget color following the app palette and Undo in the iOS Today widget.

## Validation

- Unit tests cover:
  - the snapshot builder: order, cap, done count, carry-over exclusion, and
    the day stamp;
  - the queue drain: missing, done, and trashed Items, the tap-time
    completion stamp, raw capture, and long-text split;
  - link resolution;
  - replay after an acknowledgment failure, retention after a failed write,
    and acknowledgment by receipt over mocked channels.
- Builds: `flutter build apk --debug` and `flutter build ios --no-codesign
  --debug`.
- Emulator checks: the tile, shortcuts, widget completion with the app dead
  and alive, and cold and warm link routing.
- Real-device checks (not covered here):
  - Siri phrase discovery and *Add to Inbox* with the app terminated;
  - interactive widget timing;
  - the Control Center control;
  - OEM launcher shortcut behavior.

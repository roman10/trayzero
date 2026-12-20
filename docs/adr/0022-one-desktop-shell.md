# ADR 0022 — One shell for every desktop page

- Status: Accepted
- Date: 2026-12-08

## Context

On desktop the sidebar, the bar's capture field and the rail are built by
`AppShell`. Only the section pages (Inbox, Do, the Review lists, Projects,
Reference, Review, Settings) were routes inside go_router's `ShellRoute`.
Every page opened over a section (an Item beside its list, a project, Clarify,
the Weekly Review, Organize, the Settings pages) was a route on the root
navigator that built its own `AppShell` around itself, told it where it was
(`location`, `selectedProjectId`) and how to leave (`onNavigate`, the
`shellHost` callbacks). Moving between a section and one of those pages
therefore replaced the whole window: a second sidebar was built, its scroll
position and focus were lost, and the page transition animated the window.
Each shell also judged the sidebar against its own page's width, so the
window switched between the sidebar and the rail from page to page, and the
sidebar compared a click with the list under the page rather than the page,
so a click on "Waiting for" with a Waiting for item open did nothing.

## Decision

**One route tree, two placements.** `router.dart` defines every page opened
over a section once (`_pageRoutes`). On desktop they are children of the
`ShellRoute`, in its navigator, as instant pages (`_ShellPage`: zero
transition time, but still wrapped by the theme's transition so a page that
arrives instantly gets the focus the theme hands it). On phones and tablets
the same definitions are root routes, full screen above the shell, as
before. Paths do not change. Onboarding is in the shell on desktop, but the
shell shows it, and the import begun from it, without navigation. The shell's
page has a fixed key, so a router made again (when onboarding finishes)
updates the window's shell rather than building a second one.

**The shell reads the location.** The `ShellRoute` builds the one `AppShell`
with the location of the page in front. `shellPlace` (next to
`sidebarSelection` in `shell_destinations.dart`) maps a location to the
section it belongs to, the project open, and whether it is a page over a
section or a full-window page. Nothing is passed from the pages. A sidebar or
rail click is compared with the real location, so a list's row opens the list
from an Item open beside it.

**One check before leaving.** Opening a section, a project or a link replaces
the pages on screen without popping them, so their back handling never runs.
`readyToLeavePage` (`features/common/leave_guard.dart`) runs first on every
such path: the sidebar, rail and bottom bar (through `openShellDestination`),
the command palette, ⌘1–⌘8 and the Go menu (`goToDesktopTab`), notifications
and app links (`openDeepLink`), and quitting. It saves every open item
editor's draft (`ItemEditScreen.flushOpenEditors`) and awaits each mounted
page's registered guard: the project outline's outcome write, and Clarify's
and the Weekly Review's save in flight (`BusyLeaveGuard`, which waits rather
than refuses, so a notification is not dropped). If a save fails, the window
stays and the page shows its error.

`GoRoute.onExit` was considered and not used. It runs only for routes leaving
the match list, asynchronously inside `setNewRoutePath`, so `openDeepLink`'s
`go` then `push` would push onto the old stack and the `go` would then drop
the push. It also turns every pop of a guarded route into an asynchronous
one. One explicit call where the window leaves its pages is simpler and has
one order.

**One width rule.** The navigation depends on the window only, the same on
every page, measured against a 560px page (what a list needs) at the text
scale: the sidebar from 232 + 560 wide and 480 tall; otherwise the labelled
rail from 184 + 560; otherwise the compact rail from 468 by 360; otherwise
none, with the bottom bar on a section's page and Back on a page over one.
Pages that need more adapt inside the content area: a list and its inspector
show the editor alone, Clarify and the Weekly Review their step-by-step
pages.

**A sidebar the user can resize** (added 20 December 2026,
`resizable_sidebar.dart`). The sidebar's edge can be dragged, so long project
names need not be cut off. It goes from 200 to 400px at the text scale, and
always leaves the page its 560px. The width rule above still uses 232, the
default, whatever the user chose: dragging never swaps the sidebar for the
rail, and the window does so at the same size as before. A narrower window
takes the extra width first and gives it back when it grows; only the user
changes the saved width. It is kept on each computer and does not sync.
`ShellPanes` holds the width below the page and the sidebar, so a drag lays
them out again without building them.

**Feedback.** On desktop every page shares the shell's `ScaffoldMessenger`,
so an Undo offered by a page outlives the page closing.

## Consequences

- Moving between any two desktop pages keeps the same `AppShell` and
  `DesktopSidebar` states (`test/widget/desktop_one_shell_test.dart`).
- A root-level page may not push an in-shell route on desktop: go_router
  would clone the shell match and its navigator key. Search, the daily plan,
  agendas and the Review screen's Reference library are in the shell for
  that reason; capture and the shared-list preview stay root pages and push
  nothing.
- Dialogs and sheets that use the nearest navigator dim the content area,
  not the sidebar, on every desktop page, as they already did on the
  section pages.
- Between 793 and 1092 px (at 1x text) some pages show their compact form
  beside the sidebar where they used to drop the sidebar for their wide
  form.

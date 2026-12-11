import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/theme.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/calendar_aware_date_picker.dart';
import 'package:cleartray/features/common/complete_circle.dart';
import 'package:cleartray/features/common/item_list_status_bar.dart';
import 'package:cleartray/features/common/item_list_tile.dart';
import 'package:cleartray/features/common/item_row.dart';
import 'package:cleartray/features/engage/do_desktop_layout.dart';
import 'package:cleartray/features/engage/engage_controller.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/search/command_palette.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:cleartray/features/shell/shell_destinations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

const _mac = TargetPlatformVariant({TargetPlatform.macOS});

/// Thursday 9:00.
final _now = DateTime(2026, 5, 14, 9);

Item _action(
  String id,
  String title, {
  String? context,
  String? project,
  int? minutes,
  Energy? energy,
  bool focused = false,
}) =>
    anItem(
      id: id,
      title: title,
      status: ItemStatus.nextAction,
      contextId: context,
      projectId: project,
    ).copyWith(
      timeEstimateMinutes: minutes,
      energy: energy,
      focusedAt: focused ? _now : null,
    );

Item _calendar(
  String id,
  String title,
  DateTime due, {
  int? minutes,
  bool allDay = false,
}) => anItem(
  id: id,
  title: title,
  status: ItemStatus.calendar,
  dueAt: due,
).copyWith(timeEstimateMinutes: minutes, isAllDay: allDay);

Future<void> _seed(
  ProviderContainer c, {
  bool overdue = true,
  bool focus = false,
  int extra = 0,
}) async {
  final contexts = c.read(contextRepositoryProvider);
  for (final (i, id, name) in [(0, 'calls', 'Calls'), (1, 'home', '@Home')]) {
    await contexts.upsert(
      GtdContext(id: id, name: name, icon: 'label', color: 0, sortOrder: i),
    );
  }
  await c
      .read(areaRepositoryProvider)
      .upsert(const Area(id: 'work', name: 'Work'));
  await c
      .read(projectRepositoryProvider)
      .upsert(
        Project(
          id: 'site',
          title: 'Launch site',
          status: ProjectStatus.active,
          areaId: 'work',
          createdAt: _now,
          updatedAt: _now,
        ),
      );
  final items = c.read(itemRepositoryProvider);
  for (final item in [
    _action(
      'call',
      'Call Sam',
      context: 'calls',
      minutes: 10,
      energy: Energy.low,
      focused: focus,
    ),
    _action(
      'bank',
      'Call the bank',
      context: 'calls',
      minutes: 45,
      energy: Energy.high,
    ),
    _action(
      'sweep',
      'Sweep porch',
      context: 'home',
      minutes: 5,
      energy: Energy.low,
      focused: focus,
    ),
    _action(
      'copy',
      'Write copy',
      project: 'site',
      minutes: 30,
      energy: Energy.medium,
    ),
    for (var i = 0; i < extra; i++)
      _action('x$i', 'Extra $i', context: i.isEven ? 'calls' : 'home'),
    if (overdue)
      _calendar('lease', 'Send the lease back', DateTime(2026, 5, 12, 14)),
    _calendar('bins', 'Bins out', DateTime(2026, 5, 14), allDay: true),
    _calendar('sync', 'Team sync', DateTime(2026, 5, 14, 11), minutes: 30),
  ]) {
    await items.upsert(item);
  }
  final tags = c.read(tagRepositoryProvider);
  await tags.upsert(
    const Tag(id: 'w', name: 'writing'),
    createdAt: _now,
  );
  await tags.replaceItemTags({
    'copy': ['w'],
  });
}

Future<ProviderContainer> _boot(
  WidgetTester tester, {
  Size size = const Size(1280, 800),
  String start = '/do',
  bool today = false,
  bool overdue = true,
  bool priorities = false,
  int extra = 0,
}) async {
  ReceiveSharingIntent.setMockValues(
    initialMedia: [],
    mediaStream: const Stream.empty(),
  );
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final env = await TestEnv.create(
    now: _now,
    prefsValues: {
      'onboarding_complete_v1': true,
      'reference_tab_enabled_v1': false,
      'today_enabled': today,
      if (today) 'do_view': 'today',
      if (priorities) 'action_priority_mode': 'usualOrder',
    },
  );
  addTearDown(env.dispose);
  final c = env.container();
  await _seed(c, overdue: overdue, focus: today, extra: extra);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: c, child: const TrayzeroApp()),
  );
  await tester.pumpAndSettle();
  c.read(routerProvider).go(start);
  await tester.pumpAndSettle();
  return c;
}

String _location(ProviderContainer c) =>
    c.read(routerProvider).state.uri.toString();

Future<Item?> _stored(ProviderContainer c, String id) =>
    c.read(itemRepositoryProvider).getById(id);

Finder _row(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(ItemRow));

Finder _key(String key) => find.byKey(Key(key));

/// The muted line under a row's title (project and @context), or null.
String? _details(String title) {
  final line = find.descendant(
    of: _row(title),
    matching: find.byKey(const Key('item-row-details')),
  );
  final found = line.evaluate();
  return found.isEmpty ? null : (found.single.widget as Text).data;
}

/// The context group header's text ("@Calls  2"), or null.
String? _contextHeader() {
  final headers = find.byType(ItemListHeader).evaluate();
  if (headers.isEmpty) return null;
  return [
    for (final h in headers) (h.widget as ItemListHeader).label,
  ].join('|');
}

SidebarSelection _sidebar(WidgetTester tester) =>
    tester.widget<DesktopSidebar>(find.byType(DesktopSidebar)).selection;

Finder _statusBar() => find.byType(ItemListStatusBar);

Finder _inStatusBar(String text) =>
    find.descendant(of: _statusBar(), matching: find.text(text));

Finder _menuItem(String text) => find.descendant(
  of: find.byWidgetPredicate((w) => w is PopupMenuEntry),
  matching: find.text(text),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Picks a Time or Energy option ([kind] `time` or `energy`) from the bar,
/// as a picker segment or, when the bar is too narrow for the pickers, from
/// its menu.
Future<void> _pick(WidgetTester tester, String kind, String value) async {
  final option = find.byKey(Key('engage-$kind-$value'));
  if (option.hitTestable().evaluate().isEmpty) {
    await _tap(tester, _key('engage-bar-$kind'));
  }
  await _tap(tester, option.hitTestable().last);
}

/// Lets Undo snack bars and saves time out, so no timer outlives the test.
Future<void> _finish(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetCommandPalette);

  group('Next actions beside the sidebar', () {
    testWidgets('one flat header: the day line, then one filter bar row; no '
        'context chips or Calendar band', (tester) async {
      await _boot(tester);

      expect(_key('day-line'), findsOneWidget);
      expect(_key('day-line-event-sync'), findsOneWidget);
      expect(_key('day-line-fit'), findsOneWidget);
      expect(_key('engage-filter-bar'), findsOneWidget);
      // One row: Time, Energy and the menus side by side.
      expect(tester.getSize(_key('engage-filter-bar')).height, lessThan(40));
      // The sidebar's context rows are the context filter.
      expect(_key('engage-filter-wrap'), findsNothing);
      expect(_key('engage-filter-time-energy'), findsNothing);
      expect(find.byKey(const ValueKey('do-calendar-band')), findsNothing);
      // Nothing is set, so there is nothing to reset.
      expect(_key('engage-filter-reset'), findsNothing);
      // Chips in the mock's order: Context, Time, Energy, Area; then the
      // tag menu.
      final chips = [
        'engage-bar-context',
        'engage-bar-time',
        'engage-bar-energy',
        'engage-bar-area',
        'engage-bar-tag',
      ];
      for (final (i, key) in chips.indexed) {
        expect(_key(key), findsOneWidget, reason: key);
        if (i > 0) {
          expect(
            tester.getTopLeft(_key(key)).dx,
            greaterThan(tester.getTopRight(_key(chips[i - 1])).dx),
            reason: key,
          );
        }
      }
      // Nothing filters, so no "N of M shown".
      expect(_key('engage-filter-shown'), findsNothing);
      // Sort only once priorities are on.
      expect(_key('engage-bar-sort'), findsNothing);
      // The header sits above the list: the bar's bottom is above every row.
      final barBottom = tester.getBottomLeft(_key('engage-filter-bar')).dy;
      expect(tester.getTopLeft(_row('Call Sam')).dy, greaterThan(barBottom));
    }, variant: _mac);

    testWidgets('group headers carry "@"; durations are compact', (
      tester,
    ) async {
      await _boot(tester);
      // "Calls" has no "@" of its own; "@Home" is not doubled.
      expect(find.textContaining('@Calls'), findsOneWidget);
      expect(find.textContaining('@Home'), findsOneWidget);
      expect(find.textContaining('@@'), findsNothing);
      expect(
        find.descendant(of: _row('Call the bank'), matching: find.text('45m')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _row('Sweep porch'), matching: find.text('5m')),
        findsOneWidget,
      );
    }, variant: _mac);

    testWidgets('Time and Energy filter; Reset clears them and keeps the '
        'context page', (tester) async {
      final c = await _boot(tester, start: '/do?context=calls');
      expect(_row('Call Sam'), findsOneWidget);
      expect(_row('Call the bank'), findsOneWidget);
      expect(_row('Sweep porch'), findsNothing);

      await _pick(tester, 'time', '15');
      expect(_row('Call Sam'), findsOneWidget);
      expect(_row('Call the bank'), findsNothing);
      expect(c.read(engageFilterProvider).maxTimeMinutes, 15);

      await _pick(tester, 'energy', 'high');
      expect(_row('Call Sam'), findsNothing);
      expect(c.read(engageFilterProvider).energy, Energy.high);

      await _tap(tester, _key('engage-filter-reset'));
      final filter = c.read(engageFilterProvider);
      expect(filter.maxTimeMinutes, isNull);
      expect(filter.energy, isNull);
      expect(filter.contextId, 'calls');
      expect(_row('Call Sam'), findsOneWidget);
      expect(_row('Call the bank'), findsOneWidget);
      expect(_row('Sweep porch'), findsNothing);
      expect(_key('engage-filter-reset'), findsNothing);
    }, variant: _mac);

    testWidgets('the tag and Area menus filter; the bar falls back to menus '
        'when it cannot fit in one row', (tester) async {
      final c = await _boot(tester);

      await _tap(tester, _key('engage-bar-tag'));
      await _tap(tester, _menuItem('writing'));
      expect(c.read(engageFilterProvider).tagId, 'w');
      expect(_row('Write copy'), findsOneWidget);
      expect(_row('Call Sam'), findsNothing);
      expect(_key('engage-filter-reset'), findsOneWidget);
      await _tap(tester, _key('engage-filter-reset'));
      expect(c.read(engageFilterProvider).tagId, isNull);

      await _tap(tester, _key('engage-bar-area'));
      await _tap(tester, _menuItem('Work'));
      expect(c.read(engageFilterProvider).area, (id: 'work'));
      expect(_row('Write copy'), findsOneWidget);
      expect(_row('Call Sam'), findsNothing);
      await _tap(tester, _key('engage-bar-area'));
      await _tap(tester, _menuItem('No area'));
      expect(c.read(engageFilterProvider).area, (id: null));
      expect(_row('Call Sam'), findsOneWidget);
      expect(_row('Write copy'), findsNothing);
      await _tap(tester, _key('engage-filter-reset'));
      expect(c.read(engageFilterProvider).area, isNull);

      // With the inspector open the column is narrower than the pickers.
      await _tap(tester, find.text('Call Sam'));
      expect(find.byType(ItemEditScreen), findsOneWidget);
      await _tap(tester, _key('engage-bar-time'));
      await _tap(tester, find.byKey(const Key('engage-time-30')).last);
      expect(find.byKey(const Key('engage-time-30')), findsNothing);
      expect(c.read(engageFilterProvider).maxTimeMinutes, 30);
      expect(_row('Call the bank'), findsNothing);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('the sort menu shows while priorities are on', (tester) async {
      final c = await _boot(tester, priorities: true);
      expect(_key('engage-bar-sort'), findsOneWidget);
      await _tap(tester, _key('engage-bar-sort'));
      await _tap(tester, _menuItem('Highest priority first'));
      expect(
        c.read(actionPriorityModeProvider),
        ActionPriorityMode.highestFirst,
      );
      // Highest first is one list: no context groups; each row names its
      // context under its title instead.
      expect(find.byType(ItemListHeader), findsNothing);
      expect(_details('Call Sam'), '@Calls');
    }, variant: _mac);

    testWidgets("the status bar's hidden count and Clear filters keep "
        'working, within the context page', (tester) async {
      final c = await _boot(tester);
      await _pick(tester, 'energy', 'low');
      // Call Sam and Sweep porch are low energy.
      expect(_inStatusBar('2 next actions · 2 hidden by filters'), findsOne);
      await _tap(tester, _inStatusBar('Clear filters'));
      expect(c.read(engageFilterProvider).isEmpty, isTrue);
      expect(_inStatusBar('4 next actions'), findsOneWidget);

      c.read(routerProvider).go('/do?context=calls');
      await tester.pumpAndSettle();
      await _pick(tester, 'energy', 'low');
      // Only Call the bank is hidden: the other context is not counted.
      expect(_inStatusBar('1 next action · 1 hidden by filters'), findsOne);
      await _tap(tester, _inStatusBar('Clear filters'));
      expect(c.read(engageFilterProvider).contextId, 'calls');
      expect(c.read(engageFilterProvider).energy, isNull);
    }, variant: _mac);

    testWidgets('rows name their project and @context on a second line', (
      tester,
    ) async {
      await _boot(tester);
      // Grouped by context: the header names it, the row its project only.
      expect(_details('Write copy'), startsWith('Launch site'));
      expect(_details('Call Sam'), isNull);
      // A Calendar row with neither has no second line.
      expect(_details('Send the lease back'), isNull);
      final c = ProviderScope.containerOf(tester.element(_row('Call Sam')));
      await c
          .read(itemRepositoryProvider)
          .upsert(
            _calendar(
              'pick',
              'Pick up keys',
              DateTime(2026, 5, 14),
              allDay: true,
            ).copyWith(contextId: 'calls', projectId: 'site'),
          );
      await tester.pumpAndSettle();
      // The Due group's rows say both.
      expect(_details('Pick up keys'), 'Launch site · @Calls');
      // Two lines, not a column: the row has no secondary text column.
      expect(
        find.descendant(of: _row('Write copy'), matching: find.text('@Calls')),
        findsNothing,
      );
    }, variant: _mac);

    testWidgets('the Context chip and the sidebar are one choice; the rows '
        'sit under "@context  N", the Due group stays whole', (tester) async {
      final c = await _boot(tester);
      expect(
        _sidebar(tester),
        const SidebarSelection.list(SidebarList.nextActions),
      );
      expect(
        find.descendant(
          of: _key('engage-bar-context'),
          matching: find.text('All'),
        ),
        findsOneWidget,
      );

      // The chip picks a context: the sidebar selects its row.
      await _tap(tester, _key('engage-bar-context'));
      await _tap(tester, _menuItem('@Calls'));
      expect(c.read(engageFilterProvider).contextId, 'calls');
      expect(_sidebar(tester), const SidebarSelection.context('calls'));
      expect(_contextHeader(), '@Calls');
      expect(
        find.descendant(
          of: find.byType(ItemListHeader),
          matching: find.textContaining('@Calls  2', findRichText: true),
        ),
        findsOneWidget,
      );
      expect(_row('Call Sam'), findsOneWidget);
      expect(_row('Sweep porch'), findsNothing);
      expect(_row('Write copy'), findsNothing);
      // Calendar items are not narrowed to the context, and stay on top.
      expect(_row('Send the lease back'), findsOneWidget);
      expect(
        tester.getTopLeft(_row('Send the lease back')).dy,
        lessThan(tester.getTopLeft(_row('Call Sam')).dy),
      );

      // The ✕ clears it, and the sidebar is back on Next actions.
      await _tap(tester, _key('engage-bar-context-clear'));
      expect(c.read(engageFilterProvider).contextId, isNull);
      expect(
        _sidebar(tester),
        const SidebarSelection.list(SidebarList.nextActions),
      );
      expect(_key('engage-bar-context-clear'), findsNothing);
      expect(_row('Sweep porch'), findsOneWidget);

      // The sidebar picks a context: the chip shows it.
      await _tap(
        tester,
        find.descendant(
          of: find.byType(DesktopSidebar),
          matching: find.text('Home'),
        ),
      );
      expect(c.read(engageFilterProvider).contextId, 'home');
      expect(
        find.descendant(
          of: _key('engage-bar-context'),
          matching: find.text('@Home'),
        ),
        findsOneWidget,
      );
      expect(_contextHeader(), '@Home');
      expect(_row('Sweep porch'), findsOneWidget);
      expect(_row('Call Sam'), findsNothing);
      // Reset leaves the context: it is the page the person chose.
      await _pick(tester, 'energy', 'high');
      await _tap(tester, _key('engage-filter-reset'));
      expect(c.read(engageFilterProvider).contextId, 'home');
    }, variant: _mac);

    testWidgets('the sidebar counts each context\'s next actions', (
      tester,
    ) async {
      await _boot(tester, extra: 3);
      Finder count(String name, String n) => find.descendant(
        of: find
            .ancestor(
              of: find.descendant(
                of: find.byType(DesktopSidebar),
                matching: find.text(name),
              ),
              matching: find.byType(Row),
            )
            .first,
        matching: find.text(n),
      );
      // Calls: Call Sam, Call the bank, Extra 0, Extra 2. Home: Sweep porch,
      // Extra 1.
      expect(count('Calls', '4'), findsOneWidget);
      expect(count('Home', '2'), findsOneWidget);
    }, variant: _mac);

    testWidgets('"N of M shown" ends the bar while a filter is on', (
      tester,
    ) async {
      final c = await _boot(tester);
      await _pick(tester, 'energy', 'low');
      expect(find.text('2 of 4 shown'), findsOneWidget);
      // At the bar's end.
      expect(
        tester.getTopRight(_key('engage-filter-shown')).dx,
        greaterThan(tester.getTopRight(_key('engage-filter-reset')).dx),
      );
      await _tap(tester, _key('engage-filter-reset'));
      expect(_key('engage-filter-shown'), findsNothing);
      // The context counts as a filter.
      c.read(routerProvider).go('/do?context=calls');
      await tester.pumpAndSettle();
      expect(find.text('2 of 4 shown'), findsOneWidget);
    }, variant: _mac);

    testWidgets('row polish: "—" for an unset estimate beside other '
        'columns, a light notes glyph, aligned columns', (tester) async {
      final c = await _boot(tester);
      await c.read(itemRepositoryProvider).upsertAll([
        _action('lazy', 'Tidy desk', context: 'home', energy: Energy.low),
        _action('bare', 'Think about trip', context: 'home'),
        _action(
          'noted',
          'Read notes',
          context: 'home',
          minutes: 15,
        ).copyWith(notes: 'Chapter 3'),
      ]);
      await tester.pumpAndSettle();
      Finder dash(String title) => find.descendant(
        of: _row(title),
        matching: _key('item-row-no-estimate'),
      );
      // Energy but no estimate: the dash says it is not set yet.
      expect(dash('Tidy desk'), findsOneWidget);
      expect(
        tester
            .widget<Tooltip>(
              find.ancestor(
                of: dash('Tidy desk'),
                matching: find.byType(Tooltip),
              ),
            )
            .message,
        'No time estimate',
      );
      // Nothing in its columns: the row stays blank.
      expect(dash('Think about trip'), findsNothing);
      // An estimate shows itself.
      expect(dash('Read notes'), findsNothing);
      // The notes glyph is a faint page, not the ≡ that looked like bars.
      final notes = find.descendant(
        of: _row('Read notes'),
        matching: _key('item-row-notes'),
      );
      expect(notes, findsOneWidget);
      expect(
        find.descendant(
          of: _row('Read notes'),
          matching: find.byIcon(Icons.notes),
        ),
        findsNothing,
      );
      // The estimate columns line up: the dash and "15m" end together.
      expect(
        tester.getRect(dash('Tidy desk')).right,
        closeTo(
          tester
              .getRect(
                find.descendant(
                  of: _row('Read notes'),
                  matching: find.text('15m'),
                ),
              )
              .right,
          1,
        ),
      );
    }, variant: _mac);

    testWidgets('the upcoming link says when the first one starts', (
      tester,
    ) async {
      final c = await _boot(tester);
      await c.read(itemRepositoryProvider).upsertAll([
        _action(
          'later',
          'Renew passport',
        ).copyWith(deferUntil: DateTime(2026, 5, 22)),
        _action(
          'later2',
          'Book hotel',
        ).copyWith(deferUntil: DateTime(2026, 6, 1)),
      ]);
      await tester.pumpAndSettle();
      expect(find.text('2 upcoming actions · starts May 22'), findsOneWidget);
    }, variant: _mac);

    testWidgets('a wide window keeps the header and rows in one readable '
        'column, left-aligned', (tester) async {
      await _boot(tester, size: const Size(1680, 1000));
      final bar = tester.getRect(_key('engage-filter-bar'));
      final line = tester.getRect(_key('day-line'));
      final row = tester.getRect(_row('Call Sam'));
      // The column is 880 wide; the bar and line sit inside its padding.
      expect(bar.width, lessThanOrEqualTo(880));
      expect(line.width, lessThanOrEqualTo(880));
      expect(row.width, lessThanOrEqualTo(880));
      // One start edge beside the sidebar: the bar starts where the line's
      // text does.
      expect(line.left, closeTo(232, 1));
      expect(bar.left, closeTo(line.left + doHeaderStart, 1));
      expect(row.left, lessThan(bar.left + 10));
      // The same right edge for the bar and the rows' column.
      expect((bar.right - row.right).abs(), lessThan(16));
    }, variant: _mac);
  });

  group('filter bar', () {
    Future<void> pumpBar(WidgetTester tester, double width) async {
      final env = await TestEnv.create(now: _now);
      addTearDown(env.dispose);
      await pumpApp(
        tester,
        Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: EngageFilterBar(onHighestFirst: () {}),
            ),
          ),
        ),
        env: env,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('Time and Energy are compact chips in one left-aligned '
        'row; their menus pick', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1600, 400);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pumpBar(tester, 1500);
      final bar = tester.getRect(_key('engage-filter-bar'));
      expect(bar.height, lessThan(40));
      final time = tester.getRect(_key('engage-bar-time'));
      final energy = tester.getRect(_key('engage-bar-energy'));
      // Left-aligned, side by side, on one line.
      expect(time.left, closeTo(bar.left, 1));
      expect(energy.left, greaterThan(time.right));
      expect(energy.top, closeTo(time.top, 1));
      expect(
        find.descendant(
          of: _key('engage-bar-time'),
          matching: find.text('Any'),
        ),
        findsOneWidget,
      );
      // The options live in the menu.
      expect(_key('engage-time-15'), findsNothing);
      expect(_key('engage-filter-reset'), findsNothing);
      expect(_key('engage-filter-shown'), findsNothing);
      await _tap(tester, _key('engage-bar-time'));
      for (final key in [
        'engage-time-any',
        'engage-time-5',
        'engage-time-60',
      ]) {
        expect(_key(key), findsOneWidget, reason: key);
      }
      await _tap(tester, _key('engage-time-15'));
      expect(
        find.descendant(
          of: _key('engage-bar-time'),
          matching: find.text('< 15m'),
        ),
        findsOneWidget,
      );
      expect(_key('engage-filter-reset'), findsOneWidget);
      expect(_key('engage-filter-shown'), findsOneWidget);
      await _tap(tester, _key('engage-filter-reset'));
      expect(_key('engage-filter-reset'), findsNothing);
    }, variant: _mac);

    testWidgets('the chips open from the keyboard', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1600, 400);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pumpBar(tester, 1500);
      Focus.of(
        tester.element(
          find.descendant(
            of: _key('engage-bar-energy'),
            matching: find.text('Any'),
          ),
        ),
      ).requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_key('engage-energy-high'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_key('engage-energy-high'), findsNothing);
    }, variant: _mac);

    testWidgets('without room the chips wrap, without overflow', (
      tester,
    ) async {
      await pumpBar(tester, 260);
      final time = tester.getRect(_key('engage-bar-time'));
      final energy = tester.getRect(_key('engage-bar-energy'));
      expect(energy.top, greaterThan(time.top));
      expect(tester.takeException(), isNull);
    }, variant: _mac);
  });

  group('Calendar group', () {
    testWidgets('overdue and all-day items lead the list as dense rows; '
        'timed ones stay on the day line', (tester) async {
      await _boot(tester);
      final group = find.byKey(const ValueKey('do-calendar-group-rows'));
      expect(_key('do-calendar-group'), findsOneWidget);
      expect(
        find.descendant(of: group, matching: find.byType(ItemRow)),
        findsNWidgets(2),
      );
      expect(_row('Send the lease back'), findsOneWidget);
      expect(_row('Bins out'), findsOneWidget);
      expect(_row('Team sync'), findsNothing);
      expect(
        tester.getTopLeft(_row('Bins out')).dy,
        lessThan(tester.getTopLeft(_row('Call Sam')).dy),
      );
      // Every row has a ring in the Calendar colour, an overdue one too.
      final calendar = Theme.of(
        tester.element(_row('Call Sam')),
      ).extension<GtdColors>()!.calendar;
      for (final title in ['Send the lease back', 'Bins out']) {
        final row = tester.widget<ItemRow>(_row(title));
        expect(row.onComplete, isNotNull, reason: title);
        expect(row.ringColor, calendar, reason: title);
        expect(
          find.descendant(
            of: _row(title),
            matching: find.byType(CompleteCircle),
          ),
          findsOneWidget,
          reason: title,
        );
      }
      // The overdue row says how late it is, in the error colour, rather
      // than a bare date.
      expect(
        find.descendant(
          of: _row('Send the lease back'),
          matching: find.text('May 12'),
        ),
        findsNothing,
      );
      final due = tester.widget<Text>(
        find.descendant(
          of: _row('Send the lease back'),
          matching: find.text('2 days late'),
        ),
      );
      expect(
        due.style?.color,
        Theme.of(tester.element(_row('Call Sam'))).colorScheme.error,
      );
      // Past due is said once: in the group's header, not under the ruler.
      expect(find.textContaining('past due'), findsNothing);
      expect(
        find.textContaining('Due  2 · 1 late', findRichText: true),
        findsOneWidget,
      );
      // All-day items are chips on the day line too.
      expect(_key('day-line-all-day-bins'), findsOneWidget);
      expect(_key('day-line-all-day-lease'), findsNothing);
    }, variant: _mac);

    testWidgets('the group collapses and expands', (tester) async {
      await _boot(tester);
      await _tap(tester, _key('do-calendar-group'));
      expect(_row('Send the lease back'), findsNothing);
      expect(_row('Bins out'), findsNothing);
      expect(_row('Call Sam'), findsOneWidget);
      await _tap(tester, _key('do-calendar-group'));
      expect(_row('Send the lease back'), findsOneWidget);
    }, variant: _mac);

    testWidgets('an overdue row completes from its ring', (tester) async {
      final c = await _boot(tester);
      await _tap(
        tester,
        find.descendant(
          of: _row('Send the lease back'),
          matching: find.byType(CompleteCircle),
        ),
      );
      expect((await _stored(c, 'lease'))!.status, ItemStatus.done);
      expect(_row('Send the lease back'), findsNothing);
      expect(find.textContaining('Due  1', findRichText: true), findsOneWidget);
      expect(find.textContaining('late', findRichText: true), findsNothing);
      await _finish(tester);
    }, variant: _mac);

    testWidgets("an overdue row's menu reschedules, completes and trashes", (
      tester,
    ) async {
      final c = await _boot(tester);
      await tester.tap(_row('Send the lease back'), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(_menuItem('Reschedule'), findsOneWidget);
      expect(_menuItem('Mark complete'), findsOneWidget);
      expect(_menuItem('Trash'), findsOneWidget);
      await _tap(tester, _menuItem('Reschedule'));
      expect(find.byType(CalendarAwareDatePickerDialog), findsOneWidget);
      await _tap(tester, find.text('Cancel'));
      expect((await _stored(c, 'lease'))!.status, ItemStatus.calendar);

      await tester.tap(_row('Send the lease back'), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      await _tap(tester, _menuItem('Mark complete'));
      expect((await _stored(c, 'lease'))!.status, ItemStatus.done);
      expect(_row('Send the lease back'), findsNothing);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('Space completes an overdue row', (tester) async {
      final c = await _boot(tester);
      // J walks the rows in screen order: the day line's, then the group's.
      for (var i = 0; i < 3 && !_location(c).contains('lease'); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
        await tester.pumpAndSettle();
      }
      expect(_location(c), '/item/lease?workspace=do');
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect((await _stored(c, 'lease'))!.status, ItemStatus.done);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('without an overdue item the group shows only today', (
      tester,
    ) async {
      await _boot(tester, overdue: false);
      expect(_row('Bins out'), findsOneWidget);
      expect(find.textContaining('late', findRichText: true), findsNothing);
    }, variant: _mac);

    testWidgets('at least 10 rows show above the fold at 1280×800 with the '
        'inspector open', (tester) async {
      await _boot(tester, extra: 8);
      await _tap(tester, find.text('Call Sam'));
      expect(find.byType(ItemEditScreen), findsOneWidget);
      final fold = tester.getTopLeft(_statusBar()).dy;
      final visible = find.byType(ItemRow).evaluate().where((e) {
        final box = e.renderObject! as RenderBox;
        final top = box.localToGlobal(Offset.zero).dy;
        return top >= 0 && top + box.size.height <= fold;
      }).length;
      expect(visible, greaterThanOrEqualTo(10));
      await _finish(tester);
    }, variant: _mac);
  });

  group('Due group and the day line', () {
    String jm(int h, [int m = 0]) =>
        DateFormat.jm('en').format(DateTime(2026, 5, 14, h, m));
    FakeClock clock(ProviderContainer c) => c.read(clockProvider) as FakeClock;
    Finder groupRow(String title) => find.descendant(
      of: find.byKey(const ValueKey('do-calendar-group-rows')),
      matching: _row(title),
    );
    Finder dueText(String title, String text) =>
        find.descendant(of: _row(title), matching: find.text(text));
    Finder header(String text) => find.textContaining(text, findRichText: true);

    testWidgets('a timed item is pinned as Next within 30 minutes, as Now '
        'while it runs, and joins as late once missed', (tester) async {
      final c = await _boot(tester);
      // 9:00: Team sync (11:00) is only on the day line.
      expect(groupRow('Team sync'), findsNothing);
      expect(header('Due  2 · 1 late'), findsOneWidget);
      expect(find.text('4 actions · 2 due'), findsOneWidget);

      clock(c).setTo(DateTime(2026, 5, 14, 10, 40));
      await tester.pumpAndSettle();
      expect(groupRow('Team sync'), findsOneWidget);
      expect(dueText('Team sync', 'in 20m'), findsOneWidget);
      // Pinned at the top of the group, with a ring.
      expect(
        tester.getTopLeft(_row('Team sync')).dy,
        lessThan(tester.getTopLeft(_row('Send the lease back')).dy),
      );
      expect(tester.widget<ItemRow>(_row('Team sync')).onComplete, isNotNull);
      expect(header('Due  3 · 1 late'), findsOneWidget);
      expect(find.text('4 actions · 3 due'), findsOneWidget);

      clock(c).setTo(DateTime(2026, 5, 14, 11, 10));
      await tester.pumpAndSettle();
      expect(dueText('Team sync', 'Now'), findsOneWidget);
      expect(header('Due  3 · 1 late'), findsOneWidget);

      clock(c).setTo(DateTime(2026, 5, 14, 11, 45));
      await tester.pumpAndSettle();
      expect(dueText('Team sync', 'since ${jm(11)}'), findsOneWidget);
      expect(header('Due  3 · 2 late'), findsOneWidget);
      // On the line it reads "not done".
      expect(find.text('${jm(11)} · not done'), findsOneWidget);

      // Ticked off from its row, it leaves the group and stays on the line.
      await _tap(
        tester,
        find.descendant(
          of: _row('Team sync'),
          matching: find.byType(CompleteCircle),
        ),
      );
      expect((await _stored(c, 'sync'))!.status, ItemStatus.done);
      expect(groupRow('Team sync'), findsNothing);
      expect(_key('day-line-event-sync'), findsOneWidget);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('an item from yesterday reads "since yesterday"', (
      tester,
    ) async {
      final c = await _boot(tester);
      await c
          .read(itemRepositoryProvider)
          .upsert(_calendar('pills', 'Order pills', DateTime(2026, 5, 13, 16)));
      await tester.pumpAndSettle();
      expect(dueText('Order pills', 'since yesterday'), findsOneWidget);
      expect(dueText('Send the lease back', '2 days late'), findsOneWidget);
      expect(dueText('Bins out', 'Today'), findsOneWidget);
    }, variant: _mac);

    Future<ProviderContainer> bootEvening(WidgetTester tester) async {
      final c = await _boot(tester);
      final items = c.read(itemRepositoryProvider);
      for (final (id, title, h, m) in const [
        ('help', 'Help Zhiyuan', 18, 24),
        ('push', 'Pushups', 19, 0),
        ('pill', 'Dental pill', 19, 30),
        ('remind', 'Remind Zhi', 20, 1),
        ('read', 'Read 30 mins', 20, 30),
      ]) {
        await items.upsert(
          _calendar(id, title, DateTime(2026, 5, 14, h, m), minutes: 60),
        );
      }
      await tester.pumpAndSettle();
      return c;
    }

    const evening = ['help', 'push', 'pill', 'remind', 'read'];
    Finder chip() => find.byWidgetPredicate((w) {
      final key = w.key;
      return key is ValueKey<String> &&
          [for (final id in evening) 'day-line-more-$id'].contains(key.value);
    });

    testWidgets('a crowded evening folds into a "+N" chip whose panel lists '
        'every folded item', (tester) async {
      final c = await bootEvening(tester);
      expect(chip(), findsOneWidget);
      final text = tester
          .widget<Text>(
            find.descendant(of: chip(), matching: find.textContaining('+')),
          )
          .data!;
      final count = int.parse(RegExp(r'^\+(\d+) ').firstMatch(text)!.group(1)!);
      final named = [
        for (final id in evening)
          if (_key('day-line-event-$id').evaluate().isNotEmpty) id,
      ];
      expect(named.length + count, evening.length);
      expect(named.length, lessThanOrEqualTo(2));
      expect(text, endsWith(jm(21, 30)));

      await _tap(tester, chip());
      final folded = [
        for (final id in evening)
          if (!named.contains(id)) id,
      ];
      for (final id in folded) {
        expect(_key('day-line-more-row-$id'), findsOneWidget, reason: id);
      }
      expect(_key('day-line-more-calendar'), findsOneWidget);
      expect(find.textContaining('$count items · '), findsOneWidget);

      // Esc closes it.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_key('day-line-more-row-${folded.first}'), findsNothing);

      // Its ring completes the item, as the line's check button does.
      await _tap(tester, chip());
      await _tap(tester, _key('day-line-more-complete-${folded.last}'));
      expect((await _stored(c, folded.last))!.status, ItemStatus.done);
      await _finish(tester);

      // The title opens the item.
      await _tap(tester, chip());
      await _tap(tester, _key('day-line-more-open-${folded.first}'));
      expect(_location(c), '/item/${folded.first}?workspace=do');
      await _finish(tester);
    }, variant: _mac);

    testWidgets("the panel's rings are Tab stops that Space and Enter "
        'complete, beside ↑↓ between titles', (tester) async {
      final c = await bootEvening(tester);
      final named = [
        for (final id in evening)
          if (_key('day-line-event-$id').evaluate().isNotEmpty) id,
      ];
      final folded = [
        for (final id in evening)
          if (!named.contains(id)) id,
      ];
      expect(folded.length, greaterThanOrEqualTo(3));
      bool focusedIn(String key) {
        final node = FocusManager.instance.primaryFocus?.context;
        if (node == null) return false;
        var found = false;
        node.visitAncestorElements((e) {
          if (e.widget.key == Key(key)) found = true;
          return !found;
        });
        return found || node.widget.key == Key(key);
      }

      await _tap(tester, chip());
      // The panel opens on the first title.
      expect(focusedIn('day-line-more-open-${folded[0]}'), isTrue);
      // ↓ moves between titles, not onto a ring.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(focusedIn('day-line-more-open-${folded[1]}'), isTrue);
      // Tab reaches the next row's ring, which says what it completes.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focusedIn('day-line-more-complete-${folded[2]}'), isTrue);
      final title = (await _stored(c, folded[2]))!.title;
      expect(
        find.descendant(
          of: _key('day-line-more-complete-${folded[2]}'),
          matching: find.bySemanticsLabel(RegExp(RegExp.escape(title))),
        ),
        findsOneWidget,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect((await _stored(c, folded[2]))!.status, ItemStatus.done);
      // Completing closes the panel.
      expect(_key('day-line-more-calendar'), findsNothing);
      await _finish(tester);

      // ← from a title reaches its ring; Enter completes too.
      await _tap(tester, chip());
      expect(focusedIn('day-line-more-open-${folded[0]}'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(focusedIn('day-line-more-complete-${folded[0]}'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect((await _stored(c, folded[0]))!.status, ItemStatus.done);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('the panel opens the Calendar list, and a click outside '
        'closes it', (tester) async {
      final c = await bootEvening(tester);
      await _tap(tester, chip());
      expect(_key('day-line-more-calendar'), findsOneWidget);
      await tester.tapAt(const Offset(900, 700));
      await tester.pumpAndSettle();
      expect(_key('day-line-more-calendar'), findsNothing);

      await _tap(tester, chip());
      await _tap(tester, _key('day-line-more-calendar'));
      expect(_location(c), '/calendar');
    }, variant: _mac);

    testWidgets('the chip opens from the keyboard', (tester) async {
      await bootEvening(tester);
      Focus.of(
        tester.element(
          find.descendant(of: chip(), matching: find.byType(Center)),
        ),
      ).requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_key('day-line-more-calendar'), findsOneWidget);
    }, variant: _mac);
  });

  group('Today beside the sidebar', () {
    testWidgets('the plan entry is one bar; focused items are dense rows '
        'with a drag handle; the day line says the free time', (tester) async {
      final c = await _boot(tester, today: true);
      expect(_key('today-plan-bar'), findsOneWidget);
      expect(_key('day-line'), findsOneWidget);
      expect(_key('day-line-free'), findsOneWidget);
      expect(_key('day-line-fit'), findsNothing);
      expect(_key('engage-filter-bar'), findsNothing);
      expect(find.byType(Card), findsNothing);
      expect(_row('Call Sam'), findsOneWidget);
      expect(_row('Sweep porch'), findsOneWidget);
      expect(find.byKey(const ValueKey('today-drag-call')), findsOneWidget);
      expect(find.byKey(const ValueKey('today-focus-header')), findsOneWidget);
      // The same Calendar group as Next actions.
      expect(_row('Send the lease back'), findsOneWidget);
      expect(
        tester.getTopLeft(_row('Send the lease back')).dy,
        lessThan(tester.getTopLeft(_row('Call Sam')).dy),
      );

      await _tap(
        tester,
        find.descendant(
          of: _key('today-plan-bar'),
          matching: find.text('Plan today'),
        ),
      );
      expect(_location(c), '/today/plan');
    }, variant: _mac);

    testWidgets('a focused row completes from its circle', (tester) async {
      final c = await _boot(tester, today: true);
      await _tap(
        tester,
        find.descendant(
          of: _row('Sweep porch'),
          matching: find.byType(CompleteCircle),
        ),
      );
      await _finish(tester);
      expect((await _stored(c, 'sweep'))!.status, ItemStatus.done);
    }, variant: _mac);
  });

  group('elsewhere the layout is unchanged', () {
    testWidgets('a narrow Mac window (the rail) keeps the chip strip and '
        'band', (tester) async {
      await _boot(tester, size: const Size(760, 800));
      expect(_key('engage-filter-bar'), findsNothing);
      expect(_key('engage-filter-wrap'), findsOneWidget);
      expect(_key('do-calendar-group'), findsNothing);
    }, variant: _mac);

    testWidgets(
      'tablets and phones keep the chip strip and band',
      (tester) async {
        await _boot(tester, size: const Size(1280, 800));
        expect(_key('engage-filter-bar'), findsNothing);
        expect(_key('do-calendar-group'), findsNothing);
        expect(_key('day-line'), findsNothing);
        expect(find.text('Calls'), findsWidgets);
        expect(find.text('@Calls'), findsNothing);
        expect(find.text('10 min'), findsOneWidget);
        expect(find.text('10m'), findsNothing);
      },
      variant: const TargetPlatformVariant({TargetPlatform.android}),
    );
  });
}

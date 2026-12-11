import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/adaptive_workspace.dart';
import 'package:cleartray/features/common/item_row.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:cleartray/features/shell/desktop_toolbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

void main() {
  testWidgets(
    'a desktop row and the sidebar are one Tab stop each',
    (tester) async {
      ReceiveSharingIntent.setMockValues(
        initialMedia: [],
        mediaStream: const Stream.empty(),
      );
      final env = await TestEnv.create(
        now: DateTime(2026, 5, 14, 9),
        prefsValues: {'onboarding_complete_v1': true},
      );
      addTearDown(env.dispose);
      final c = env.container();
      for (var i = 0; i < 3; i++) {
        await c
            .read(itemRepositoryProvider)
            .upsert(
              anItem(
                id: 'a$i',
                title: 'Task $i',
                status: ItemStatus.nextAction,
              ),
            );
      }
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        UncontrolledProviderScope(container: c, child: const TrayzeroApp()),
      );
      await tester.pumpAndSettle();
      c.read(routerProvider).go('/do');
      await tester.pumpAndSettle();

      // One full lap of Tab.
      var rowStops = 0;
      var sidebarStops = 0;
      var laps = 0;
      final rowsSeen = <Widget>{};
      for (var i = 0; i < 40; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final context = FocusManager.instance.primaryFocus?.context;
        if (context == null) continue;
        if (context.findAncestorWidgetOfExactType<DesktopSidebar>() != null) {
          sidebarStops++;
        }
        final row = context.findAncestorWidgetOfExactType<ItemRow>();
        if (row != null && rowsSeen.add(row)) rowStops++;
        if (row?.item.id == 'a0') laps++;
        if (context.findAncestorWidgetOfExactType<ItemRow>() != null) {
          // Not the circle, the star or the more button.
          expect(context.findAncestorWidgetOfExactType<IconButton>(), isNull);
        }
      }
      expect(rowStops, 3);
      // 40 presses is two laps or more, each entering the sidebar once.
      expect(laps, greaterThanOrEqualTo(2));
      expect(sidebarStops, lessThanOrEqualTo(laps + 1));
      expect(sidebarStops, greaterThanOrEqualTo(1));

      // Arrow keys move between the sidebar's rows once it has focus.
      await tester.pumpAndSettle();
      for (var i = 0; i < 40; i++) {
        final focus = FocusManager.instance.primaryFocus?.context;
        if (focus?.findAncestorWidgetOfExactType<DesktopSidebar>() != null) {
          break;
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      final before = FocusManager.instance.primaryFocus;
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, isNot(before));
      expect(
        FocusManager.instance.primaryFocus!.context!
            .findAncestorWidgetOfExactType<DesktopSidebar>(),
        isNotNull,
      );

      // Screen readers still get the row's completion action.
      final semantics = tester.ensureSemantics();
      expect(find.bySemanticsLabel('Mark Task 0 done'), findsOneWidget);
      semantics.dispose();
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );

  // The window's Tab order: the sidebar, the bar, the list, then the inspector
  // (reading order, the bar before what it heads), and Shift+Tab the reverse.
  // It comes from how the window is built, not from `FocusTraversalOrder`: a
  // page is a focus scope of its own whose edge hands Tab to the shell's scope
  // (the sidebar), so the page's panes are walked in a lap, then the sidebar.
  String pane(FocusNode? node) {
    final context = node?.context;
    if (context == null) return 'none';
    if (context.findAncestorWidgetOfExactType<DesktopSidebar>() != null) {
      return 'sidebar';
    }
    // The inspector's own bar (its close button) is part of the inspector.
    final side = context
        .findAncestorWidgetOfExactType<WorkspaceDetailScope>()
        ?.sidePane;
    if (side == true) return 'inspector';
    if (context.findAncestorWidgetOfExactType<DesktopToolbar>() != null) {
      return 'bar';
    }
    return 'list';
  }

  /// The panes Tab (or Shift+Tab) visits in one lap from the sidebar.
  Future<List<String>> lap(WidgetTester tester, {required bool shift}) async {
    // Get to the sidebar, forwards or not.
    for (
      var i = 0;
      i < 60 && pane(FocusManager.instance.primaryFocus) != 'sidebar';
      i++
    ) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(pane(FocusManager.instance.primaryFocus), 'sidebar');
    final seen = <String>['sidebar'];
    for (var i = 0; i < 60; i++) {
      if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      final at = pane(FocusManager.instance.primaryFocus);
      if (seen.last != at) seen.add(at);
      if (at == 'sidebar') break;
    }
    return seen;
  }

  Future<void> bootTabs(
    WidgetTester tester, {
    required bool inspector,
    int count = 3,
    String route = '/do',
    ItemStatus status = ItemStatus.nextAction,
    bool today = false,
  }) async {
    ReceiveSharingIntent.setMockValues(
      initialMedia: [],
      mediaStream: const Stream.empty(),
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final env = await TestEnv.create(
      now: DateTime(2026, 5, 14, 9),
      prefsValues: {
        'onboarding_complete_v1': true,
        'today_enabled': today,
        'reference_tab_enabled_v1': true,
      },
    );
    addTearDown(env.dispose);
    final c = env.container();
    for (var i = 0; i < count; i++) {
      final item = anItem(id: 'a$i', title: 'Task $i', status: status);
      await c
          .read(itemRepositoryProvider)
          .upsert(
            today ? item.copyWith(focusedAt: DateTime(2026, 5, 14, 9)) : item,
          );
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const TrayzeroApp()),
    );
    await tester.pumpAndSettle();
    c.read(routerProvider).go(route);
    await tester.pumpAndSettle();
    if (inspector) {
      await tester.tap(find.text('Task 1'));
      await tester.pumpAndSettle();
    }
  }

  for (final inspector in [false, true]) {
    final where = inspector ? 'with an inspector open' : 'on a list alone';
    testWidgets(
      'Tab goes sidebar, bar, list${inspector ? ', inspector' : ''} $where; '
      'Shift+Tab is the reverse',
      (tester) async {
        await bootTabs(tester, inspector: inspector);
        final forward = [
          'sidebar',
          'bar',
          'list',
          if (inspector) 'inspector',
          'sidebar',
        ];
        expect(await lap(tester, shift: false), forward);
        expect(await lap(tester, shift: true), forward.reversed.toList());
        // And the lap comes round: Tab on from the sidebar is the bar again.
        expect(await lap(tester, shift: false), forward);
      },
      variant: const TargetPlatformVariant({TargetPlatform.macOS}),
    );
  }

  testWidgets(
    'with the list scrolled, Tab still goes to the bar before the list',
    (tester) async {
      await bootTabs(tester, inspector: false, count: 40);
      await tester.drag(find.text('Task 3'), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(await lap(tester, shift: false), [
        'sidebar',
        'bar',
        'list',
        'sidebar',
      ]);
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );

  // A lazy list keeps rows scrolled out above its viewport laid out, above
  // the filter strip over the list. Shift+Tab from the top visible row used
  // to go to the strip, then back to such a row, one row per lap, and never
  // reach the bar.
  String stop(FocusNode? node) {
    final at = pane(node);
    if (at != 'list') return at;
    return Scrollable.maybeOf(node!.context!, axis: Axis.vertical) == null
        ? 'controls'
        : 'rows';
  }

  final scrolledLists = {
    'Next actions': ('/do', ItemStatus.nextAction, false),
    'Today': ('/do?view=today', ItemStatus.nextAction, true),
    'Reference': ('/reference/list', ItemStatus.reference, false),
  };
  for (final MapEntry(key: name, value: (route, status, today))
      in scrolledLists.entries) {
    testWidgets(
      'in a scrolled $name list, Shift+Tab from a row leaves the list, '
      'then goes to the bar and the sidebar',
      (tester) async {
        await bootTabs(
          tester,
          inspector: false,
          count: 40,
          route: route,
          status: status,
          today: today,
        );
        await tester.drag(find.text('Task 3').first, const Offset(0, -600));
        await tester.pumpAndSettle();

        // Forward: the sidebar, the bar, the list's controls, its rows.
        for (var i = 0; i < 80; i++) {
          if (stop(FocusManager.instance.primaryFocus) == 'sidebar') break;
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        final forward = <String>['sidebar'];
        for (var i = 0; i < 60 && forward.last != 'rows'; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          final at = stop(FocusManager.instance.primaryFocus);
          if (forward.last != at) forward.add(at);
        }
        expect(forward, [
          'sidebar',
          'bar',
          'controls',
          'rows',
        ]);
        // A few rows on, into the visible part of the list.
        for (var i = 0; i < 5; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        expect(stop(FocusManager.instance.primaryFocus), 'rows');

        final back = <String>['rows'];
        for (var i = 0; i < 80 && back.last != 'sidebar'; i++) {
          await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          await tester.pump();
          final at = stop(FocusManager.instance.primaryFocus);
          if (back.last != at) back.add(at);
        }
        expect(back, ['rows', 'controls', 'bar', 'sidebar']);
      },
      variant: const TargetPlatformVariant({TargetPlatform.macOS}),
    );
  }
}

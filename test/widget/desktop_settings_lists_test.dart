import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/data/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/desktop_readable_width.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:cleartray/features/shell/desktop_toolbar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

/// Areas, Contexts, Tags and Organize actions beside the desktop sidebar:
/// adding (or filing) is in the page's bar, as on the other pages, and the
/// floating button is only for the narrow window beside the rail.
void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  final now = DateTime(2026, 5, 14, 9);

  Future<ProviderContainer> boot(WidgetTester tester, Size size) async {
    ReceiveSharingIntent.setMockValues(
      initialMedia: [],
      mediaStream: const Stream.empty(),
    );
    final env = await TestEnv.create(
      now: now,
      prefsValues: {
        'onboarding_complete_v1': true,
        'reference_tab_enabled_v1': false,
        'today_enabled': false,
      },
    );
    addTearDown(env.dispose);
    final container = env.container();
    await container
        .read(contextRepositoryProvider)
        .upsert(
          const GtdContext(id: 'calls', name: 'Calls', icon: 'phone', color: 0),
        );
    final items = container.read(itemRepositoryProvider);
    await items.upsert(
      anItem(id: 'a', title: 'Call the plumber', status: ItemStatus.nextAction),
    );
    await items.upsert(
      anItem(id: 'b', title: 'Buy stamps', status: ItemStatus.nextAction),
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TrayzeroApp(),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Finder inBar(String label) => find.descendant(
    of: find.byType(DesktopToolbar),
    matching: find.widgetWithText(TextButton, label),
  );

  for (final (path, label) in [
    ('/settings/areas', 'New area'),
    ('/settings/contexts', 'New context'),
    ('/settings/tags', 'New tag'),
  ]) {
    testWidgets('$path: beside the sidebar, "$label" is in the bar', (
      tester,
    ) async {
      final c = await boot(tester, const Size(1280, 800));
      c.read(routerProvider).go(path);
      await tester.pumpAndSettle();
      expect(find.byType(DesktopSidebar).hitTestable(), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(inBar(label), findsOneWidget);
      await tester.tap(inBar(label));
      await tester.pumpAndSettle();
      // The same editor the floating button opens.
      expect(find.byType(TextField), findsWidgets);
    }, variant: mac);

    testWidgets('$path: beside the rail, the floating button as before', (
      tester,
    ) async {
      final c = await boot(tester, const Size(760, 700));
      c.read(routerProvider).go(path);
      await tester.pumpAndSettle();
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.widgetWithText(TextButton, label), findsNothing);
    }, variant: mac);
  }

  testWidgets('the contexts list keeps a readable width', (tester) async {
    final c = await boot(tester, const Size(1440, 800));
    c.read(routerProvider).go('/settings/contexts');
    await tester.pumpAndSettle();
    final list = find.descendant(
      of: find.byType(DesktopReadableWidth),
      matching: find.byType(ListView),
    );
    expect(list, findsOneWidget);
    expect(
      tester.getSize(list).width,
      lessThanOrEqualTo(desktopReadableMaxWidth),
    );
  }, variant: mac);

  group('Organize actions', () {
    testWidgets('beside the sidebar, filing the selection is in the bar', (
      tester,
    ) async {
      final c = await boot(tester, const Size(1280, 800));
      c.read(routerProvider).go('/organize');
      await tester.pumpAndSettle();
      expect(inBar('Assign 1 to project'), findsNothing);
      await tester.tap(find.text('Call the plumber'));
      await tester.pumpAndSettle();
      expect(inBar('Assign 1 to project'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
      await tester.tap(find.text('Buy stamps'));
      await tester.pumpAndSettle();
      expect(inBar('Assign 2 to project'), findsOneWidget);
    }, variant: mac);

    testWidgets('beside the rail, the floating button as before', (
      tester,
    ) async {
      final c = await boot(tester, const Size(760, 700));
      c.read(routerProvider).go('/organize');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Call the plumber'));
      await tester.pumpAndSettle();
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(
        find.widgetWithText(TextButton, 'Assign 1 to project'),
        findsNothing,
      );
    }, variant: mac);
  });
}

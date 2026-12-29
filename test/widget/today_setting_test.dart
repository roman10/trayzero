import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/app_links.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/engage/today_controller.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

/// Today is an opt-in layer over GTD's Engage step (ADR 0007): off by
/// default, the Do tab is the Calendar band plus Next actions.
void main() {
  late TestEnv env;

  Future<ProviderContainer> boot(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
  }) async {
    ReceiveSharingIntent.setMockValues(
      initialMedia: [],
      mediaStream: const Stream.empty(),
    );
    PackageInfo.setMockInitialValues(
      appName: 'Trayzero',
      packageName: 'app.cleartray',
      version: '1.0.7',
      buildNumber: '47',
      buildSignature: '',
    );
    env = await TestEnv.create(
      prefsValues: {'onboarding_complete_v1': true, ...prefs},
    );
    addTearDown(env.dispose);
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await ItemRepository(env.db, env.clock).upsert(
      anItem(id: 'a', title: 'Email Sara', status: ItemStatus.nextAction),
    );
    final container = env.container();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TrayzeroApp(),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> go(WidgetTester tester, ProviderContainer c, String to) async {
    c.read(routerProvider).go(to);
    await tester.pumpAndSettle();
  }

  testWidgets('off by default: Do is Next actions with no Today or stars', (
    tester,
  ) async {
    final c = await boot(tester);
    await go(tester, c, '/do');
    expect(find.text('Email Sara'), findsOneWidget);
    expect(find.byType(SegmentedButton<DoView>), findsNothing);
    expect(find.bySemanticsLabel('Add Email Sara to Today'), findsNothing);
    expect(c.read(todayEnabledProvider), isFalse);
  });

  testWidgets('a remembered Today view stays hidden while Today is off', (
    tester,
  ) async {
    final c = await boot(tester, prefs: {'do_view': 'today'});
    await go(tester, c, '/do');
    expect(c.read(effectiveDoViewProvider), DoView.nextActions);
    expect(find.text('Email Sara'), findsOneWidget);
    expect(find.text('Plan your day'), findsNothing);
  });

  testWidgets('the plan route lands on Do while Today is off', (tester) async {
    final c = await boot(tester);
    await go(tester, c, '/today/plan');
    expect(
      c.read(routerProvider).routerDelegate.currentConfiguration.uri.path,
      '/do',
    );
  });

  testWidgets('turning Today on in More shows the Today view on Do', (
    tester,
  ) async {
    final c = await boot(tester);
    await go(tester, c, '/settings');
    await tester.scrollUntilVisible(
      find.text('Today and daily planning'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Today and daily planning'));
    await tester.pumpAndSettle();
    expect(env.prefs.getBool('today_enabled'), isTrue);

    await go(tester, c, '/do');
    expect(find.byType(SegmentedButton<DoView>), findsOneWidget);
    expect(c.read(effectiveDoViewProvider), DoView.today);
    expect(find.text('Plan your day'), findsOneWidget);
  });

  testWidgets('the Today widget gets an off snapshot', (tester) async {
    final c = await boot(tester);
    final sub = c.listen(todayWidgetSnapshotProvider, (_, _) {});
    addTearDown(sub.close);
    final json = sub.read()!.toJson();
    expect(json['off'], isTrue);
    expect(json['items'], isEmpty);
  });

  group('app links while Today is off', () {
    AppLinkTarget resolve(String link) =>
        resolveAppLink(Uri.parse(link), todayEnabled: false);

    test('today and plan open Next actions', () {
      expect(resolve('cleartray://today'), const AppLinkTarget('/do'));
      expect(resolve('cleartray://plan'), const AppLinkTarget('/do'));
    });

    test('items open above Do without selecting Today', () {
      expect(
        resolve('cleartray://item?id=abc-1'),
        const AppLinkTarget('/item/abc-1', anchor: '/do'),
      );
    });

    test('settings opens More, where Today is turned on', () {
      expect(resolve('cleartray://settings'), const AppLinkTarget('/settings'));
    });
  });
}

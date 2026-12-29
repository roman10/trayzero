import 'package:cleartray/core/platform_capabilities.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/import/import_plan.dart';
import 'package:cleartray/features/common/desktop_readable_width.dart';
import 'package:cleartray/features/app_import/app_import_source_screen.dart';
import 'package:cleartray/features/engage/engage_screen.dart';
import 'package:cleartray/features/inbox/inbox_screen.dart';
import 'package:cleartray/features/projects/projects_screen.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/settings/settings_screen.dart';
import 'package:cleartray/features/settings/settings_tiles.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void _wideWindow(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1400, 1000);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  group('readable width', () {
    testWidgets(
      'Settings rows stop growing on desktop only',
      (tester) async {
        _wideWindow(tester);
        final env = await TestEnv.create();
        addTearDown(env.dispose);
        await pumpApp(tester, const SettingsScreen(), env: env);
        await tester.pumpAndSettle();

        final width = tester.getSize(find.byType(SettingsRow).first).width;
        if (isDesktop) {
          expect(width, lessThanOrEqualTo(desktopReadableMaxWidth));
        } else {
          expect(width, greaterThan(desktopReadableMaxWidth));
        }
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
    );

    testWidgets(
      'item editor fields stop growing on desktop only',
      (tester) async {
        _wideWindow(tester);
        final env = await TestEnv.create();
        addTearDown(env.dispose);
        await ItemRepository(
          env.db,
          env.clock,
        ).upsertAll([anItem(id: 'wide', title: 'Wide item')]);
        await pumpApp(tester, const ItemEditScreen(itemId: 'wide'), env: env);
        await tester.pumpAndSettle();

        final width = tester.getSize(find.byType(TextField).first).width;
        if (isDesktop) {
          expect(width, lessThanOrEqualTo(desktopReadableMaxWidth));
        } else {
          expect(width, greaterThan(desktopReadableMaxWidth));
        }
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
    );
  });

  testWidgets(
    'Do context chips wrap on desktop and scroll sideways on mobile',
    (tester) async {
      _wideWindow(tester);
      tester.view.physicalSize = const Size(900, 1000);
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      final contexts = ContextRepository(env.db);
      for (var i = 0; i < 12; i++) {
        await contexts.upsert(
          GtdContext(
            id: 'context-$i',
            name: 'Sample context $i',
            icon: 'home',
            color: 0xFF1E88E5,
          ),
        );
      }
      await ItemRepository(
        env.db,
        env.clock,
      ).upsertAll([anItem(id: 'next', status: ItemStatus.nextAction)]);
      await pumpApp(tester, const EngageScreen(), env: env);
      await tester.pumpAndSettle();

      final wrap = find.byKey(const Key('engage-filter-wrap'));
      if (isDesktop) {
        expect(wrap, findsOneWidget);
        for (var i = 0; i < 12; i++) {
          expect(find.text('Sample context $i').hitTestable(), findsOneWidget);
        }
        // Time and energy are inline on desktop, not behind the sheet chip.
        expect(
          find.byKey(const Key('engage-time-any')).hitTestable(),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('engage-filter-time-energy')),
          findsNothing,
        );
      } else {
        expect(wrap, findsNothing);
        expect(find.text('Sample context 11').hitTestable(), findsNothing);
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets(
    'pointer copy on desktop; touch copy unchanged on mobile',
    (tester) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      await pumpApp(tester, const InboxScreen(), env: env);
      await tester.pumpAndSettle();
      final click = find.textContaining('Click Capture');
      final tap = find.textContaining('Tap Capture');
      expect(click, isDesktop ? findsOneWidget : findsNothing);
      expect(tap, isDesktop ? findsNothing : findsOneWidget);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets(
    'plain-text import step uses pointer copy on desktop only',
    (tester) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      await pumpApp(
        tester,
        const AppImportSourceScreen(source: ImportSourceApp.plainText),
        env: env,
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Click Paste text below and paste them.'),
        isDesktop ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('Tap Paste text below and paste them.'),
        isDesktop ? findsNothing : findsOneWidget,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets(
    'Things import starts on the Mac steps on macOS only',
    (tester) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      await pumpApp(
        tester,
        const AppImportSourceScreen(source: ImportSourceApp.things),
        env: env,
      );
      await tester.pumpAndSettle();
      final mac = defaultTargetPlatform == TargetPlatform.macOS;
      expect(
        find.textContaining('Quit Things on your Mac.'),
        mac ? findsOneWidget : findsNothing,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets(
    'Do Capture button is labelled on desktop like Inbox',
    (tester) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      await pumpApp(tester, const EngageScreen(), env: env);
      await tester.pumpAndSettle();
      final label = find.descendant(
        of: find.byType(FloatingActionButton),
        matching: find.text('Capture'),
      );
      expect(label, isDesktop ? findsOneWidget : findsNothing);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets(
    'empty Projects shows one New project button on desktop',
    (tester) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      await pumpApp(tester, const ProjectsScreen(), env: env);
      await tester.pumpAndSettle();
      expect(
        find.text('New project'),
        isDesktop ? findsOneWidget : findsNWidgets(2),
      );
      expect(
        find.byType(FloatingActionButton),
        isDesktop ? findsNothing : findsOneWidget,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );
}

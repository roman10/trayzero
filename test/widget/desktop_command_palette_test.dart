import 'dart:async';

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/application/sync/sync_controller.dart';
import 'package:cleartray/application/sync/sync_providers.dart';
import 'package:cleartray/core/secret_store.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/data/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/capture/capture_sheet.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/process/clarify_one_screen.dart';
import 'package:cleartray/features/process/process_inbox_screen.dart';
import 'package:cleartray/features/projects/project_detail_screen.dart';
import 'package:cleartray/features/search/command_palette.dart';
import 'package:cleartray/features/search/command_palette_controller.dart';
import 'package:cleartray/features/search/search_controller.dart';
import 'package:cleartray/features/search/search_screen.dart';
import 'package:cleartray/features/shell/desktop_toolbar.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';
import '../support/sync_sim.dart';

void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  const desktop = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  });
  const ios = TargetPlatformVariant({TargetPlatform.iOS});
  final now = DateTime(2026, 5, 14, 9);

  setUp(resetCommandPalette);

  LogicalKeyboardKey modifier() => defaultTargetPlatform == TargetPlatform.macOS
      ? LogicalKeyboardKey.metaLeft
      : LogicalKeyboardKey.controlLeft;

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyDownEvent(modifier());
    await tester.sendKeyEvent(key);
    await tester.sendKeyUpEvent(modifier());
    await tester.pumpAndSettle();
  }

  Future<ProviderContainer> boot(
    WidgetTester tester, {
    Size size = const Size(1280, 800),
    bool todayEnabled = false,
    bool onboarded = true,
    List<Override> overrides = const [],
    Future<void> Function(ProviderContainer)? seed,
  }) async {
    ReceiveSharingIntent.setMockValues(
      initialMedia: [],
      mediaStream: const Stream.empty(),
    );
    final env = await TestEnv.create(
      now: now,
      prefsValues: {
        'onboarding_complete_v1': onboarded,
        'reference_tab_enabled_v1': false,
        'today_enabled': todayEnabled,
      },
    );
    addTearDown(env.dispose);
    final container = env.container(overrides);
    await seed?.call(container);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TrayzeroApp(),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> seedSystem(ProviderContainer c) async {
    final projects = c.read(projectRepositoryProvider);
    await projects.upsert(
      Project(
        id: 'site',
        title: 'Launch site',
        status: ProjectStatus.active,
        createdAt: now,
        updatedAt: now,
      ),
    );
    final items = c.read(itemRepositoryProvider);
    for (final item in [
      anItem(id: 'in1', title: 'Loose thought'),
      anItem(id: 'call', title: 'Call Sam', status: ItemStatus.nextAction),
      anItem(
        id: 'call2',
        title: 'Call the bank about the launch',
        status: ItemStatus.waiting,
      ),
      anItem(
        id: 'copy',
        title: 'Write copy',
        status: ItemStatus.nextAction,
        projectId: 'site',
      ),
    ]) {
      await items.upsert(item);
    }
  }

  final palette = find.byKey(commandPaletteFieldKey);
  final panel = find.byKey(commandPalettePanelKey);
  Finder inPalette(String text) => find.descendant(
    of: find.descendant(of: panel, matching: find.byType(ListView)),
    matching: find.text(text),
  );

  /// The labels of the palette's rows and headings, top to bottom.
  List<String> labels(WidgetTester tester) => [
    for (final text in tester.widgetList<Text>(
      find.descendant(
        of: find.descendant(of: panel, matching: find.byType(ListView)),
        matching: find.byType(Text),
      ),
    ))
      text.data ?? '',
  ];

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(palette, text);
    await tester.pump(searchTypingPause + const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.tap(inPalette(label));
    await tester.pumpAndSettle();
  }

  String location(ProviderContainer c) =>
      c.read(routerProvider).state.uri.toString();

  testWidgets(
    'the shortcut opens the palette; Esc and the shortcut close it',
    (tester) async {
      await boot(tester);
      expect(palette, findsNothing);
      await press(tester, LogicalKeyboardKey.keyK);
      expect(palette, findsOneWidget);
      expect(tester.widget<TextField>(palette).focusNode!.hasFocus, isTrue);
      expect(panel, findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(palette, findsNothing);

      await press(tester, LogicalKeyboardKey.keyK);
      expect(palette, findsOneWidget);
      await press(tester, LogicalKeyboardKey.keyK);
      expect(palette, findsNothing);
      // A second press while closing does not stack a palette.
      await press(tester, LogicalKeyboardKey.keyK);
      expect(palette, findsOneWidget);
    },
    variant: desktop,
  );

  testWidgets('the toolbar button opens it, labelled with the shortcut', (
    tester,
  ) async {
    await boot(tester);
    final button = find.byKey(desktopPaletteButtonKey);
    expect(button, findsOneWidget);
    expect(
      tester.widget<IconButton>(button).tooltip,
      'Search and commands (⌘K)',
    );
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(palette, findsOneWidget);
    // Clicking the scrim closes it.
    await tester.tapAt(const Offset(10, 790));
    await tester.pumpAndSettle();
    expect(palette, findsNothing);
  }, variant: mac);

  testWidgets(
    'Windows and Linux use Ctrl+K',
    (tester) async {
      await boot(tester);
      expect(
        tester.widget<IconButton>(find.byKey(desktopPaletteButtonKey)).tooltip,
        'Search and commands (Ctrl+K)',
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  testWidgets('empty, it lists Go to and Actions', (tester) async {
    await boot(tester, seed: seedSystem);
    await press(tester, LogicalKeyboardKey.keyK);
    expect(labels(tester), [
      'Go to',
      'Inbox',
      '⌘1',
      'Next actions',
      '⌘2',
      'Calendar',
      '⌘3',
      'Waiting for',
      '⌘4',
      'Projects',
      '⌘5',
      'Someday / Maybe',
      '⌘7',
      'Reference',
      '⌘8',
      'Weekly review',
      'Settings',
      '⌘,',
      'Actions',
      'Capture to Inbox',
      '⌘N',
      'Process inbox',
      'Start weekly review',
      'New project',
      'Hide key hints',
    ]);
  }, variant: mac);

  testWidgets('Sync now runs in a narrow window and offers repair on failure', (
    tester,
  ) async {
    final secrets = _WaitingSecretStore();
    final container = await boot(
      tester,
      size: const Size(660, 700),
      overrides: [
        secretStoreProvider.overrideWithValue(secrets),
        syncLocationsProvider.overrideWithValue(MemorySyncLocations({})),
      ],
      seed: (c) => c
          .read(syncStoreProvider)
          .enable(
            deviceId: 'test-desktop',
            spaceId: 'space',
            deviceName: 'Desktop',
            location: const FolderLocation(handle: 'shared', label: 'Shared'),
          ),
    );
    await press(tester, LogicalKeyboardKey.keyK);
    await type(tester, 'sync');
    expect(inPalette('Sync now'), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(location(container), '/inbox');
    expect(find.text('Syncing…'), findsOneWidget);
    expect(container.read(syncControllerProvider).running, isTrue);

    await press(tester, LogicalKeyboardKey.keyK);
    await type(tester, 'sync');
    expect(inPalette('Sync now'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    secrets.keyRead.complete(null);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(container.read(syncControllerProvider).issue, SyncIssue.missingKey);
    expect(find.text('Sync needs attention'), findsOneWidget);
    expect(find.text('Syncing…'), findsNothing);
    expect(location(container), '/inbox');
    await tester.tap(find.widgetWithText(SnackBarAction, 'Sync devices'));
    await tester.pumpAndSettle();
    expect(location(container), '/settings/sync');
  }, variant: mac);

  testWidgets('Today is listed only while it is turned on', (tester) async {
    await boot(tester, todayEnabled: true);
    await press(tester, LogicalKeyboardKey.keyK);
    expect(inPalette('Today'), findsOneWidget);
    expect(labels(tester).indexOf('Today'), 3);
    // Today keeps ⌘6 whatever the setting, so no other number moves.
    expect(labels(tester).sublist(3, 5), ['Today', '⌘6']);
    expect(labels(tester), contains('⌘2'));
  }, variant: mac);

  testWidgets('typing filters Go to and Actions', (tester) async {
    await boot(tester, seed: seedSystem);
    await press(tester, LogicalKeyboardKey.keyK);
    await type(tester, 'wai');
    expect(labels(tester).take(3), ['Go to', 'Waiting for', '⌘4']);
    expect(inPalette('Inbox'), findsNothing);
    await type(tester, 'REVIEW');
    expect(inPalette('Weekly review'), findsOneWidget);
    expect(inPalette('Start weekly review'), findsOneWidget);
    await type(tester, 'zzzz');
    expect(find.text('No matches for "zzzz"'), findsOneWidget);
    expect(inPalette('Show all in Search'), findsNothing);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(palette, findsOneWidget);
    expect(tester.widget<TextField>(palette).focusNode!.hasFocus, isTrue);
  }, variant: mac);

  testWidgets('it searches items and projects with the search screen rules', (
    tester,
  ) async {
    final container = await boot(tester, seed: seedSystem);
    await press(tester, LogicalKeyboardKey.keyK);
    await type(tester, 'launch');
    final shown = labels(tester);
    expect(
      shown,
      containsAllInOrder([
        'Projects',
        'Launch site',
        'Items',
        'Call the bank about the launch',
        'Waiting',
      ]),
    );
    // The search screen's own providers give the same answer.
    container.read(searchQueryProvider.notifier).state = 'launch';
    final sub = container.listen(filteredSearchResultsProvider, (_, _) {});
    await tester.pump(searchTypingPause + const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(
      [for (final i in sub.read().valueOrNull ?? const <Item>[]) i.title],
      container
              .read(paletteItemResultsProvider('launch'))
              .valueOrNull
              ?.items
              .map((i) => i.title)
              .toList() ??
          const <String>[],
    );
    sub.close();

    // The palette does not touch the search screen's query.
    expect(container.read(searchQueryProvider), 'launch');
  }, variant: mac);

  testWidgets('overflow opens unlimited Search with the palette query', (
    tester,
  ) async {
    final container = await boot(
      tester,
      seed: (c) async {
        final items = c.read(itemRepositoryProvider);
        for (var i = 7; i >= 0; i--) {
          await items.upsert(
            anItem(
              id: 'match-$i',
              title: 'A porcupine $i',
              status: ItemStatus.nextAction,
            ),
          );
        }
        await items.upsert(
          anItem(
            id: 'exact',
            title: 'Porcupine',
            status: ItemStatus.nextAction,
          ),
        );
      },
    );
    container.read(searchFilterProvider.notifier).toggleStatus(ItemStatus.inbox);
    await press(tester, LogicalKeyboardKey.keyK);
    await type(tester, 'porcupine');

    final preview = container
        .read(paletteItemResultsProvider('porcupine'))
        .requireValue;
    expect(preview.items.map((item) => item.id), [
      'exact',
      for (var i = 0; i < 7; i++) 'match-$i',
    ]);
    expect(preview.hasMore, isTrue);
    expect(inPalette('A porcupine 7'), findsNothing);
    expect(inPalette('Show all in Search'), findsOneWidget);

    // Up from the first item wraps to the overflow row.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.pump(searchTypingPause);
    await tester.pumpAndSettle();

    expect(palette, findsNothing);
    expect(location(container), '/search');
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(container.read(searchQueryProvider), 'porcupine');
    expect(
      container.read(filteredSearchResultsProvider).requireValue,
      hasLength(9),
    );
  }, variant: mac);

  testWidgets('a long item title and large text do not overflow', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await boot(
      tester,
      size: const Size(900, 700),
      seed: (c) async {
        await c
            .read(itemRepositoryProvider)
            .upsert(
              anItem(
                id: 'long',
                title: 'Launch ${'a very long item title ' * 12}',
                status: ItemStatus.nextAction,
              ),
            );
      },
    );
    await press(tester, LogicalKeyboardKey.keyK);
    await type(tester, 'launch');
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Launch a very long'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }, variant: mac);

  testWidgets('arrows move the highlight and Enter runs it', (tester) async {
    final container = await boot(tester, seed: seedSystem);
    await press(tester, LogicalKeyboardKey.keyK);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    // Inbox -> Next actions -> Calendar -> Waiting for.
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(palette, findsNothing);
    expect(location(container), '/waiting');

    // Up from the first row wraps to the last.
    await press(tester, LogicalKeyboardKey.keyK);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    // The last row is Hide key hints.
    expect(palette, findsNothing);
    expect(container.read(showKeyHintsProvider), isFalse);
  }, variant: mac);

  testWidgets('Go to rows switch destination', (tester) async {
    final container = await boot(tester, seed: seedSystem);
    for (final (label, path) in [
      ('Calendar', '/calendar'),
      ('Someday / Maybe', '/someday'),
      ('Reference', '/reference'),
      ('Weekly review', '/review'),
      ('Settings', '/settings'),
      ('Inbox', '/inbox'),
    ]) {
      await press(tester, LogicalKeyboardKey.keyK);
      await choose(tester, label);
      expect(palette, findsNothing, reason: label);
      expect(location(container), path, reason: label);
    }
    await press(tester, LogicalKeyboardKey.keyK);
    await choose(tester, 'Next actions');
    expect(location(container), '/do');
  }, variant: mac);

  testWidgets('Capture to Inbox focuses the capture field', (tester) async {
    await boot(tester);
    await press(tester, LogicalKeyboardKey.keyK);
    await choose(tester, 'Capture to Inbox');
    expect(palette, findsNothing);
    expect(
      tester
          .widget<TextField>(find.byKey(desktopCaptureFieldKey))
          .focusNode!
          .hasFocus,
      isTrue,
    );
  }, variant: mac);

  testWidgets('Capture opens the sheet where no toolbar fits', (tester) async {
    await boot(tester, size: const Size(700, 600));
    await press(tester, LogicalKeyboardKey.keyK);
    await type(tester, 'capture');
    await choose(tester, 'Capture to Inbox');
    expect(find.byType(CaptureSheet), findsOneWidget);
  }, variant: mac);

  testWidgets('Process inbox opens the Inbox workbench from elsewhere', (
    tester,
  ) async {
    final container = await boot(tester, seed: seedSystem);
    container.read(routerProvider).go('/waiting');
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.keyK);
    await choose(tester, 'Process inbox');
    // The Inbox is the Clarify workbench on desktop: no separate page.
    expect(location(container), '/inbox');
    expect(find.byType(ClarifyOneScreen), findsOneWidget);
  }, variant: mac);

  testWidgets('Process inbox from the Inbox workbench only focuses it', (
    tester,
  ) async {
    final container = await boot(tester, seed: seedSystem);
    container.read(routerProvider).go('/inbox');
    await tester.pumpAndSettle();
    expect(find.byType(ClarifyOneScreen), findsOneWidget);
    // Focus is somewhere else, in the bar's capture field.
    await tester.tap(find.byKey(desktopCaptureFieldKey).hitTestable());
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.keyK);
    await choose(tester, 'Process inbox');
    expect(location(container), '/inbox');
    expect(find.byType(ClarifyOneScreen), findsOneWidget);
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'Clarify keys');
  }, variant: mac);

  testWidgets('Process inbox opens the clarify page where the Inbox has no '
      'room for the workbench', (tester) async {
    final container = await boot(
      tester,
      size: const Size(1000, 800),
      seed: seedSystem,
    );
    container.read(routerProvider).go('/waiting');
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.keyK);
    await choose(tester, 'Process inbox');
    expect(location(container), '/process');
    expect(find.byType(ProcessInboxScreen), findsOneWidget);
    expect(find.byType(ClarifyOneScreen), findsNothing);
  }, variant: mac);

  testWidgets('the weekly review action starts, then resumes it', (
    tester,
  ) async {
    final container = await boot(tester);
    await press(tester, LogicalKeyboardKey.keyK);
    await choose(tester, 'Start weekly review');
    expect(location(container), '/review/weekly');
    await tester.pump(const Duration(seconds: 1));

    container.read(routerProvider).pop();
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.keyK);
    expect(inPalette('Resume weekly review'), findsOneWidget);
    expect(inPalette('Start weekly review'), findsNothing);
  }, variant: mac);

  testWidgets('New project creates one and opens it', (tester) async {
    final container = await boot(tester);
    await press(tester, LogicalKeyboardKey.keyK);
    await choose(tester, 'New project');
    final fields = find.byType(TextField);
    final name = fields.at(fields.evaluate().length - 2);
    await tester.enterText(name, 'Plan the move');
    await tester.tap(find.text('Create'));
    await tester.pump();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final created = (await tester.runAsync(
      () => container.read(projectRepositoryProvider).watchAll().first,
    ))!.single;
    expect(created.title, 'Plan the move');
    expect(location(container), '/project/${created.id}');
    expect(find.byType(ProjectDetailScreen), findsOneWidget);
  }, variant: mac);

  testWidgets('choosing an item opens it as a search result does', (
    tester,
  ) async {
    final container = await boot(tester, seed: seedSystem);
    await press(tester, LogicalKeyboardKey.keyK);
    await type(tester, 'Call Sam');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(location(container), '/item/call?workspace=search');
    expect(find.byType(ItemEditScreen), findsOneWidget);
    expect(find.byType(SearchScreen), findsOneWidget);
  }, variant: mac);

  testWidgets('choosing a project opens the project', (tester) async {
    final container = await boot(tester, seed: seedSystem);
    await press(tester, LogicalKeyboardKey.keyK);
    await type(tester, 'launch s');
    await tester.tap(inPalette('Launch site'));
    await tester.pump();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(location(container), '/project/site');
    expect(find.byType(ProjectDetailScreen), findsOneWidget);
  }, variant: mac);

  testWidgets('it saves an open editor before switching destination', (
    tester,
  ) async {
    final container = await boot(tester, seed: seedSystem);
    unawaited(container.read(routerProvider).push('/item/in1'));
    await tester.pumpAndSettle();
    final title = find
        .descendant(
          of: find.byType(ItemEditScreen),
          matching: find.byType(TextField),
        )
        .first;
    await tester.enterText(title, 'Edited before leaving');
    // Text field focus does not block the shortcut.
    await press(tester, LogicalKeyboardKey.keyK);
    expect(palette, findsOneWidget);
    await choose(tester, 'Waiting for');
    expect(location(container), '/waiting');
    final saved = await tester.runAsync(
      () => container.read(itemRepositoryProvider).getById('in1'),
    );
    expect(saved!.title, 'Edited before leaving');
    await tester.pump(const Duration(seconds: 2));
  }, variant: mac);

  testWidgets('a focused text field does not block the shortcut', (
    tester,
  ) async {
    await boot(tester);
    await tester.tap(find.byKey(desktopCaptureFieldKey));
    await tester.pump();
    await press(tester, LogicalKeyboardKey.keyK);
    expect(palette, findsOneWidget);
  }, variant: desktop);

  testWidgets('wide Inbox opens an accessible palette after capture', (
    tester,
  ) async {
    final container = await boot(tester, size: const Size(1120, 720));
    container.read(routerProvider).go('/inbox');
    await tester.pumpAndSettle();
    final capture = find.byKey(desktopCaptureFieldKey);
    await tester.enterText(capture, 'Zebra test');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(ClarifyOneScreen), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.keyK);
    expect(palette, findsOneWidget);
    const channel = MethodChannel('app.trayzero/desktop_commands');
    Future<void> nativeToggle() async {
      final reply = await tester.binding.defaultBinaryMessenger
          .handlePlatformMessage(
            channel.name,
            channel.codec.encodeMethodCall(const MethodCall('commandPalette')),
            null,
          );
      expect(channel.codec.decodeEnvelope(reply!), isTrue);
      await tester.pumpAndSettle();
    }

    await nativeToggle();
    expect(palette, findsNothing);
    await nativeToggle();
    // The workbench's E shortcut must not edit the item behind the palette.
    await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(palette).focusNode!.hasFocus, isTrue);
    await type(tester, 'zeb');
    final result = inPalette('Zebra test');
    expect(result, findsOneWidget);
    expect(
      tester.getSemantics(result),
      isSemantics(
        label: 'Zebra test\nInbox',
        isButton: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
  }, variant: mac);

  testWidgets('it does not open during onboarding or over a dialog', (
    tester,
  ) async {
    final container = await boot(tester, onboarded: false);
    expect(location(container), '/onboarding');
    await press(tester, LogicalKeyboardKey.keyK);
    expect(palette, findsNothing);
  }, variant: mac);

  testWidgets('it does not open over a modal dialog', (tester) async {
    await boot(tester);
    final context = tester.element(find.byKey(desktopCaptureFieldKey));
    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => const AlertDialog(title: Text('Confirm')),
      ),
    );
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.keyK);
    expect(palette, findsNothing);
    expect(find.text('Confirm'), findsOneWidget);
  }, variant: mac);

  testWidgets('⌘F still opens the search screen', (tester) async {
    await boot(tester);
    await press(tester, LogicalKeyboardKey.keyF);
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(palette, findsNothing);
  }, variant: mac);

  testWidgets('phones and tablets have no palette', (tester) async {
    await boot(tester, size: const Size(1024, 768));
    expect(find.byKey(desktopPaletteButtonKey), findsNothing);
    await press(tester, LogicalKeyboardKey.keyK);
    expect(palette, findsNothing);
  }, variant: ios);
}

class _WaitingSecretStore extends MemorySecretStore {
  final keyRead = Completer<String?>();

  @override
  Future<String?> read(String name) => keyRead.future;
}

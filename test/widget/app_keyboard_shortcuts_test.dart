import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/app_keyboard_shortcuts.dart'
    show closeWindowProvider, trayzeroHelpUri;
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/application/settle_reminders.dart';
import 'package:cleartray/features/capture/capture_sheet.dart';
import 'package:cleartray/features/common/item_card.dart';
import 'package:cleartray/features/common/keyboard_shortcut_actions.dart';
import 'package:cleartray/features/engage/today_controller.dart';
import 'package:cleartray/features/inbox/inbox_screen.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/review/review_list_screen.dart';
import 'package:cleartray/features/review/review_screen.dart';
import 'package:cleartray/features/search/command_palette.dart'
    show commandPalettePanelKey, resetCommandPalette;
import 'package:cleartray/features/search/search_screen.dart';
import 'package:cleartray/features/settings/feedback_links.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:cleartray/features/settings/settings_screen.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:cleartray/features/shell/desktop_toolbar.dart';
import 'package:cleartray/infrastructure/updates/method_channel_native_updater.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';
import '../support/menu_bar_recorder.dart';

Future<void> pressCommand(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  LogicalKeyboardKey modifier = LogicalKeyboardKey.metaLeft,
}) async {
  await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(modifier);
}

void main() {
  const ios = TargetPlatformVariant({TargetPlatform.iOS});
  const desktop = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  });

  Future<ProviderContainer> boot(
    WidgetTester tester, {
    bool referencePinned = false,
    FocusNode? windowFocus,
    List<Override> overrides = const [],
  }) async {
    ReceiveSharingIntent.setMockValues(
      initialMedia: [],
      mediaStream: const Stream.empty(),
    );
    final env = await TestEnv.create(
      prefsValues: {
        'onboarding_complete_v1': true,
        'reference_tab_enabled_v1': referencePinned,
      },
    );
    addTearDown(env.dispose);
    final container = env.container(overrides);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: windowFocus == null
            ? const TrayzeroApp()
            : Focus(focusNode: windowFocus, child: const TrayzeroApp()),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('Search and Capture work on phone, Duo, and iPad widths', (
    tester,
  ) async {
    final container = await boot(tester);
    final router = container.read(routerProvider);
    for (final size in const [
      Size(390, 844),
      Size(669, 951),
      Size(1376, 1032),
    ]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpAndSettle();
      await pressCommand(tester, LogicalKeyboardKey.keyF);
      // A second press before the first frame must not stack Search.
      await pressCommand(tester, LogicalKeyboardKey.keyF);
      await tester.pumpAndSettle();
      final search = find.byType(SearchScreen);
      expect(search, findsOneWidget, reason: 'viewport $size');
      final query = find.descendant(
        of: search,
        matching: find.byType(TextField),
      );
      await tester.enterText(query, 'Follow up');
      final focus = tester.widget<TextField>(query).focusNode!;
      focus.unfocus();
      await tester.pump();
      expect(focus.hasFocus, isFalse);
      await pressCommand(tester, LogicalKeyboardKey.keyF);
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isTrue);
      expect(find.text('Follow up'), findsOneWidget);

      await pressCommand(tester, LogicalKeyboardKey.keyN);
      await tester.pumpAndSettle();
      final capture = find.byType(CaptureSheet);
      expect(capture, findsOneWidget, reason: 'viewport $size');
      final title = find
          .descendant(of: capture, matching: find.byType(TextField))
          .first;
      expect(tester.widget<TextField>(title).focusNode!.hasFocus, isTrue);
      await tester.tap(find.byTooltip('Cancel'));
      await tester.pumpAndSettle();
      expect(capture, findsNothing);
      expect(find.text('Follow up'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      expect(search, findsNothing);
      expect(find.byType(InboxScreen), findsOneWidget);
    }
    await tester.pump(const Duration(milliseconds: 1));
  }, variant: ios);

  testWidgets('shortcut hints fit roomy Inbox and Do actions', (tester) async {
    final semantics = tester.ensureSemantics();
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = await boot(tester);
    final router = container.read(routerProvider);
    for (final tab in ['/inbox', '/do']) {
      router.go(tab);
      await tester.pumpAndSettle();
      final search = find.byType(SearchShortcutButton);
      final capture = find.byType(CaptureShortcutButton);
      final fab = find.byType(FloatingActionButton);
      Size? compactDoFabSize;
      for (final (size, showHints) in const [
        (Size(390, 844), false),
        (Size(844, 390), false),
        (Size(466, 678), false),
        (Size(669, 951), true),
        (Size(951, 669), true),
        (Size(1376, 1032), true),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        expect(search.hitTestable(), findsOneWidget);
        expect(capture.hitTestable(), findsOneWidget);
        for (final (action, label, chord) in [
          (search, 'Search', '⌘F'),
          (capture, 'Capture', '⌘N'),
        ]) {
          expect(
            find.descendant(of: action, matching: find.text(chord)),
            showHints ? findsOneWidget : findsNothing,
            reason: '$tab at $size',
          );
          expect(find.bySemanticsLabel(chord), findsNothing);
          final node = tester.getSemantics(action);
          final data = node.getSemanticsData();
          expect(data.hint, showHints ? chord : '');
          expect([data.label, data.tooltip], contains(label));
          if (showHints) {
            expect(
              data.hasAction(SemanticsAction.tap),
              isTrue,
              reason: '$tab $size $chord ${node.toStringDeep()}',
            );
          }
        }
        if (tab == '/do') {
          final fabSize = tester.getSize(fab);
          compactDoFabSize ??= fabSize;
          expect(fabSize, compactDoFabSize);
        }
        expect(tester.takeException(), isNull);
      }
    }
    semantics.dispose();
    await tester.pump(const Duration(milliseconds: 1));
  }, variant: ios);

  testWidgets('open capture keeps its draft and blocks other app shortcuts', (
    tester,
  ) async {
    await boot(tester);
    await pressCommand(tester, LogicalKeyboardKey.keyN);
    await pressCommand(tester, LogicalKeyboardKey.keyN);
    await tester.pumpAndSettle();
    final capture = find.byType(CaptureSheet);
    expect(capture, findsOneWidget);
    final title = find
        .descendant(of: capture, matching: find.byType(TextField))
        .first;
    await tester.enterText(title, 'An unsaved idea');
    await pressCommand(tester, LogicalKeyboardKey.keyF);
    await pressCommand(tester, LogicalKeyboardKey.keyN);
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsNothing);
    expect(capture, findsOneWidget);
    expect(tester.widget<TextField>(title).controller!.text, 'An unsaved idea');

    await tester.tap(find.text('Add to inbox'));
    await tester.pumpAndSettle();
    expect(capture, findsNothing);
    expect(find.text('An unsaved idea'), findsOneWidget);
  }, variant: ios);

  testWidgets('search opens above a draft editor and returns to it', (
    tester,
  ) async {
    final container = await boot(tester);
    final repo = container.read(itemRepositoryProvider);
    await repo.upsert(anItem(id: 'draft', title: 'Original title'));
    final router = container.read(routerProvider);
    unawaited(router.push('/item/draft'));
    await tester.pumpAndSettle();
    final editor = find.byType(ItemEditScreen);
    final title = find
        .descendant(of: editor, matching: find.byType(TextField))
        .first;
    final state = tester.state(editor);
    await tester.enterText(title, 'Edited title');
    await pressCommand(tester, LogicalKeyboardKey.keyF);
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    expect(tester.state(editor), same(state));
    expect(tester.widget<TextField>(title).controller!.text, 'Edited title');
    await tester.pump(const Duration(seconds: 2));
  }, variant: ios);

  testWidgets('desktop search and capture use their platform shortcuts', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    await boot(tester);
    final mac = defaultTargetPlatform == TargetPlatform.macOS;
    // Only macOS has a native menu bar; Windows and Linux are unchanged.
    expect(find.byType(PlatformMenuBar), mac ? findsOneWidget : findsNothing);
    final modifier = mac
        ? LogicalKeyboardKey.metaLeft
        : LogicalKeyboardKey.controlLeft;
    final wrongModifier = mac
        ? LogicalKeyboardKey.controlLeft
        : LogicalKeyboardKey.metaLeft;
    // The bar shows search and commands (⌘K) and capture; ⌘F still works.
    expect(find.text(mac ? '⌘K' : 'Ctrl+K'), findsOneWidget);
    expect(find.text(mac ? '⌘N' : 'Ctrl+N'), findsOneWidget);
    await pressCommand(
      tester,
      LogicalKeyboardKey.keyF,
      modifier: wrongModifier,
    );
    await tester.pumpAndSettle();
    final search = find.byType(SearchScreen);
    expect(search, findsNothing);
    await pressCommand(tester, LogicalKeyboardKey.keyF, modifier: modifier);
    await pressCommand(tester, LogicalKeyboardKey.keyF, modifier: modifier);
    await tester.pumpAndSettle();
    expect(search, findsOneWidget);
    final query = find.descendant(of: search, matching: find.byType(TextField));
    await tester.enterText(query, 'Follow up');
    final searchFocus = tester.widget<TextField>(query).focusNode!;
    searchFocus.unfocus();
    await tester.pump();
    await pressCommand(tester, LogicalKeyboardKey.keyF, modifier: modifier);
    await tester.pumpAndSettle();
    expect(searchFocus.hasFocus, isTrue);
    expect(find.text('Follow up'), findsOneWidget);

    await pressCommand(tester, LogicalKeyboardKey.keyN, modifier: modifier);
    await tester.pumpAndSettle();
    final capture = find.byType(CaptureSheet);
    expect(
      find.ancestor(of: capture, matching: find.byType(Dialog)),
      findsOneWidget,
    );
    expect(find.byTooltip('Dictate'), findsNothing);
    final title = find
        .descendant(of: capture, matching: find.byType(TextField))
        .first;
    await tester.enterText(title, 'Keep this draft');
    final controller = tester.widget<TextField>(title).controller!;
    const selection = TextSelection(baseOffset: 5, extentOffset: 9);
    controller.selection = selection;
    await tester.binding.setSurfaceSize(const Size(480, 430));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(title).focusNode!.hasFocus, isTrue);
    expect(controller.text, 'Keep this draft');
    expect(controller.selection, selection);
    expect(tester.takeException(), isNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Keep editing'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(controller.text, 'Keep this draft');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(capture, findsNothing);
    expect(search, findsOneWidget);
  }, variant: desktop);

  testWidgets('desktop navigation collapses to a compact side rail', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    await boot(tester);
    final rail = find.byType(NavigationRail).hitTestable();
    // Roomy windows show the sidebar instead (see desktop_shell_test.dart).
    expect(find.byType(DesktopSidebar), findsOneWidget);
    expect(rail, findsNothing);
    await tester.binding.setSurfaceSize(const Size(780, 600));
    await tester.pumpAndSettle();
    expect(find.byType(DesktopSidebar), findsNothing);
    expect(tester.widget<NavigationRail>(rail).extended, isTrue);
    expect(find.byType(NavigationBar), findsNothing);
    final reviewLabel = find.descendant(
      of: rail,
      matching: find.text('Review'),
    );
    final reviewFocus = Focus.of(tester.element(reviewLabel));
    reviewFocus.requestFocus();
    await tester.pump();
    expect(reviewFocus.hasPrimaryFocus, isTrue);

    await tester.binding.setSurfaceSize(const Size(480, 430));
    await tester.pumpAndSettle();
    expect(tester.widget<NavigationRail>(rail).extended, isFalse);
    expect(find.byType(NavigationBar), findsNothing);
    expect(reviewFocus.hasPrimaryFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(ReviewScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: desktop);

  testWidgets('desktop Find refocuses the visible Search workspace pane', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1150, 800));
    final container = await boot(tester);
    final repo = container.read(itemRepositoryProvider);
    await repo.upsert(anItem(id: 'result', title: 'Find this item'));
    final router = container.read(routerProvider);
    final modifier = defaultTargetPlatform == TargetPlatform.macOS
        ? LogicalKeyboardKey.metaLeft
        : LogicalKeyboardKey.controlLeft;
    final search = find.byType(SearchScreen);
    final query = find.descendant(of: search, matching: find.byType(TextField));
    await pressCommand(tester, LogicalKeyboardKey.keyF, modifier: modifier);
    await tester.pumpAndSettle();
    await tester.enterText(query, 'Find this');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ItemCard, 'Find this item'));
    await tester.pumpAndSettle();

    final editor = find.byType(ItemEditScreen);
    final state = tester.state(editor);
    final title = find
        .descendant(of: editor, matching: find.byType(TextField))
        .first;
    await tester.enterText(title, 'Find this new title');
    await pressCommand(tester, LogicalKeyboardKey.keyF, modifier: modifier);
    await tester.pumpAndSettle();
    expect(tester.state(editor), same(state));
    expect(tester.widget<TextField>(query).focusNode!.hasFocus, isTrue);
    expect(
      tester.widget<TextField>(title).controller!.text,
      'Find this new title',
    );

    // The same command can still open Search when the left pane is hidden.
    await tester.binding.setSurfaceSize(const Size(480, 430));
    await tester.pumpAndSettle();
    expect(search, findsNothing);
    await tester.tap(title);
    await pressCommand(tester, LogicalKeyboardKey.keyF, modifier: modifier);
    await tester.pumpAndSettle();
    expect(search, findsOneWidget);
    expect(tester.widget<TextField>(query).focusNode!.hasFocus, isTrue);
    router.pop();
    await tester.pumpAndSettle();
    expect(tester.state(editor), same(state));
    await tester.pump(const Duration(seconds: 2));
  }, variant: desktop);

  testWidgets(
    'macOS menu commands work without page focus and respect modal routes',
    (tester) async {
      const channel = MethodChannel('app.trayzero/desktop_commands');
      final messenger = tester.binding.defaultBinaryMessenger;
      Future<bool> selectMenu(String command) async {
        final reply = await messenger.handlePlatformMessage(
          channel.name,
          channel.codec.encodeMethodCall(MethodCall(command)),
          null,
        );
        return channel.codec.decodeEnvelope(reply!) as bool;
      }

      final windowFocus = FocusNode();
      addTearDown(windowFocus.dispose);
      final container = await boot(tester, windowFocus: windowFocus);
      final router = container.read(routerProvider);
      windowFocus.requestFocus();
      await tester.pump();
      expect(windowFocus.hasPrimaryFocus, isTrue);
      expect(ModalRoute.of(windowFocus.context!), isNull);

      expect(await selectMenu('search'), isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(SearchScreen), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();

      final inboxContext = tester.element(find.byType(InboxScreen));
      for (final useRootNavigator in [true, false]) {
        windowFocus.requestFocus();
        await tester.pump();
        unawaited(
          showDialog<void>(
            context: inboxContext,
            useRootNavigator: useRootNavigator,
            requestFocus: false,
            builder: (_) => const AlertDialog(title: Text('Confirm')),
          ),
        );
        await tester.pumpAndSettle();
        expect(windowFocus.hasPrimaryFocus, isTrue);
        expect(await selectMenu('search'), isFalse);
        expect(await selectMenu('capture'), isFalse);
        expect(await selectMenu('commandPalette'), isFalse);
        expect(await selectMenu('settings'), isFalse);
        Navigator.of(inboxContext, rootNavigator: useRootNavigator).pop();
        await tester.pumpAndSettle();
      }

      // The sidebar's toolbar has a capture field; Capture focuses it.
      expect(await selectMenu('capture'), isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(CaptureSheet), findsNothing);
      final field = tester.widget<TextField>(
        find.byKey(desktopCaptureFieldKey),
      );
      expect(field.focusNode!.hasFocus, isTrue);

      // Without room for the sidebar, Capture opens the sheet.
      await tester.binding.setSurfaceSize(const Size(700, 600));
      await tester.pumpAndSettle();
      windowFocus.requestFocus();
      await tester.pump();
      expect(await selectMenu('capture'), isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(CaptureSheet), findsOneWidget);
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );

  group('macOS menu commands', () {
    const mac = TargetPlatformVariant({TargetPlatform.macOS});
    const channel = MethodChannel('app.trayzero/desktop_commands');

    Future<Object?> menu(WidgetTester tester, String method, [Object? args]) {
      final completer = Completer<Object?>();
      tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(MethodCall(method, args)),
        (reply) => completer.complete(channel.codec.decodeEnvelope(reply!)),
      );
      return completer.future;
    }

    String location(ProviderContainer container) =>
        container.read(routerProvider).state.uri.toString();

    testWidgets(
      'Settings saves the open editor and selects the Settings section',
      (tester) async {
        final bar = MenuBarRecorder(tester);
        final container = await boot(tester, referencePinned: true);
        // The Go menu numbers the sidebar's lists, whatever the mobile tabs
        // show, and the numbers do not move when Today is turned on.
        final sections = [
          'Inbox',
          'Next actions',
          'Calendar',
          'Waiting for',
          'Projects',
          'Today',
          'Someday / Maybe',
          'Reference',
        ];
        for (final today in [false, true]) {
          await container.read(todayEnabledProvider.notifier).set(today);
          await tester.pumpAndSettle();
          final go = bar.menu('Go');
          final lists = [
            for (final item in go)
              if (item['shortcutTrigger'] case final int trigger
                  when trigger >= LogicalKeyboardKey.digit1.keyId &&
                      trigger <= LogicalKeyboardKey.digit8.keyId)
                item,
          ];
          expect([for (final item in lists) item['label']], sections);
          for (var i = 0; i < lists.length; i++) {
            expect(
              lists[i]['shortcutTrigger'],
              LogicalKeyboardKey.digit1.keyId + i,
            );
            expect(lists[i]['shortcutModifiers'], MenuBarRecorder.meta);
            expect(lists[i]['enabled'], i != 5 || today, reason: sections[i]);
          }
        }
        await container.read(todayEnabledProvider.notifier).set(false);
        await tester.pumpAndSettle();

        final repo = container.read(itemRepositoryProvider);
        await repo.upsert(anItem(id: 'draft', title: 'Original title'));
        final router = container.read(routerProvider);
        unawaited(router.push('/item/draft'));
        await tester.pumpAndSettle();
        final editor = find.byType(ItemEditScreen);
        final title = find
            .descendant(of: editor, matching: find.byType(TextField))
            .first;
        await tester.enterText(title, 'Edited title');
        // Still inside the save debounce.
        await pressCommand(tester, LogicalKeyboardKey.comma);
        await tester.pumpAndSettle();
        expect(location(container), '/settings');
        expect(find.byType(SettingsScreen), findsOneWidget);
        expect(find.byType(DesktopSidebar), findsOneWidget);
        expect(editor, findsNothing);
        expect((await repo.getById('draft'))!.title, 'Edited title');

        // The menu paths agree, and a repeat does not stack Settings.
        expect(await menu(tester, 'settings'), isTrue);
        await bar.select('Settings…');
        await tester.pumpAndSettle();
        expect(location(container), '/settings');
        expect(router.canPop(), isFalse);
      },
      variant: mac,
    );

    testWidgets('⌘1–⌘8 and the Go menu follow the sidebar', (tester) async {
      final bar = MenuBarRecorder(tester);
      final container = await boot(tester);
      for (final (key, path) in [
        (LogicalKeyboardKey.digit2, '/do'),
        (LogicalKeyboardKey.digit3, '/calendar'),
        (LogicalKeyboardKey.digit4, '/waiting'),
        (LogicalKeyboardKey.digit5, '/projects'),
        (LogicalKeyboardKey.digit1, '/inbox'),
      ]) {
        await pressCommand(tester, key);
        await tester.pumpAndSettle();
        expect(location(container), path);
      }
      expect(await menu(tester, 'section', 4), isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(ReviewListScreen), findsOneWidget);
      expect(await menu(tester, 'section', 9), isFalse);
      await bar.select('Reference');
      await tester.pumpAndSettle();
      expect(location(container), '/reference');
      await bar.select('Inbox');
      await tester.pumpAndSettle();
      expect(location(container), '/inbox');

      // Today is ⌘6 and only works while it is on; no other number moves.
      await pressCommand(tester, LogicalKeyboardKey.digit6);
      await tester.pumpAndSettle();
      expect(location(container), isNot('/do'));
      await container.read(todayEnabledProvider.notifier).set(true);
      await tester.pumpAndSettle();
      await pressCommand(tester, LogicalKeyboardKey.digit6);
      await tester.pumpAndSettle();
      expect(location(container), '/do');
      expect(container.read(effectiveDoViewProvider), DoView.today);
      await pressCommand(tester, LogicalKeyboardKey.digit2);
      await tester.pumpAndSettle();
      expect(container.read(effectiveDoViewProvider), DoView.nextActions);
      await pressCommand(tester, LogicalKeyboardKey.digit5);
      await tester.pumpAndSettle();
      expect(location(container), '/projects');
      await pressCommand(tester, LogicalKeyboardKey.digit7);
      await tester.pumpAndSettle();
      expect(location(container), '/someday');

      // Sections work at any window size, and wait while a dialog is open.
      await tester.binding.setSurfaceSize(const Size(700, 600));
      await pressCommand(tester, LogicalKeyboardKey.digit3);
      await tester.pumpAndSettle();
      expect(location(container), '/calendar');
      await pressCommand(tester, LogicalKeyboardKey.keyN);
      await tester.pumpAndSettle();
      await pressCommand(tester, LogicalKeyboardKey.digit2);
      expect(await menu(tester, 'section', 2), isFalse);
      await tester.pumpAndSettle();
      expect(location(container), '/calendar');
      expect(find.byType(CaptureSheet), findsOneWidget);
    }, variant: mac);

    testWidgets('Esc and ⌘[ leave full pages but not root sections', (
      tester,
    ) async {
      final container = await boot(tester);
      final router = container.read(routerProvider);
      router.go('/settings');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pressCommand(tester, LogicalKeyboardKey.bracketLeft);
      await tester.pumpAndSettle();
      expect(location(container), '/settings');

      unawaited(router.push('/settings/about'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(location(container), '/settings');
      expect(router.canPop(), isFalse);

      unawaited(router.push('/settings/about'));
      await tester.pumpAndSettle();
      await pressCommand(tester, LogicalKeyboardKey.bracketLeft);
      await tester.pumpAndSettle();
      expect(router.canPop(), isFalse);

      // Esc in a text field stays with the field.
      unawaited(router.push('/search'));
      await tester.pumpAndSettle();
      final query = find.descendant(
        of: find.byType(SearchScreen),
        matching: find.byType(TextField),
      );
      await tester.tap(query);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(SearchScreen), findsOneWidget);
      expect(await menu(tester, 'back'), isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(SearchScreen), findsNothing);
    }, variant: mac);

    testWidgets('Close Window closes the topmost dialog or page first', (
      tester,
    ) async {
      // Too narrow for the sidebar, so ⌘N opens the capture sheet.
      await tester.binding.setSurfaceSize(const Size(700, 600));
      final container = await boot(tester);
      final router = container.read(routerProvider);
      expect(await menu(tester, 'close'), isFalse);

      unawaited(router.push('/settings/about'));
      await tester.pumpAndSettle();
      expect(await menu(tester, 'close'), isTrue);
      await tester.pumpAndSettle();
      expect(router.canPop(), isFalse);

      // A capture draft asks before closing.
      await pressCommand(tester, LogicalKeyboardKey.keyN);
      await tester.pumpAndSettle();
      final capture = find.byType(CaptureSheet);
      await tester.enterText(
        find.descendant(of: capture, matching: find.byType(TextField)).first,
        'Keep me',
      );
      await tester.pump();
      expect(await menu(tester, 'close'), isTrue);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(capture, findsOneWidget);
      expect(find.text('Keep me'), findsOneWidget);
      expect(await menu(tester, 'close'), isTrue);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(capture, findsNothing);
      expect(await menu(tester, 'close'), isFalse);
    }, variant: mac);

    testWidgets('Go sections work before any page has focus', (tester) async {
      final bar = MenuBarRecorder(tester);
      final windowFocus = FocusNode();
      addTearDown(windowFocus.dispose);
      final container = await boot(tester, windowFocus: windowFocus);
      windowFocus.requestFocus();
      await tester.pumpAndSettle();
      expect(windowFocus.hasPrimaryFocus, isTrue);
      expect(bar.enabled('Capture'), isTrue);
      expect(bar.enabled('Back'), isFalse);
      expect(await menu(tester, 'section', 2), isTrue);
      await tester.pumpAndSettle();
      expect(location(container), '/do');
      windowFocus.requestFocus();
      await tester.pump();
      await bar.select('Calendar');
      await tester.pumpAndSettle();
      expect(location(container), '/calendar');
      await bar.select('Next actions');
      await tester.pumpAndSettle();
      expect(location(container), '/do');
      // Keys still need a focused page.
      windowFocus.requestFocus();
      await tester.pump();
      await pressCommand(tester, LogicalKeyboardKey.digit1);
      await tester.pumpAndSettle();
      expect(location(container), '/do');
    }, variant: mac);

    testWidgets('menu availability follows dialogs and pages', (tester) async {
      final bar = MenuBarRecorder(tester);
      // Too narrow for the sidebar, so ⌘N opens the capture sheet.
      await tester.binding.setSurfaceSize(const Size(700, 600));
      final container = await boot(tester);
      // Page commands, and Back.
      const commands = [
        'Settings…',
        'Capture',
        'Process inbox',
        'Start weekly review',
        'New project',
        'Import from another app…',
        'Backup & restore',
        'Inbox',
        'Search',
        'Search and commands',
      ];
      // Always available: they act on whatever has focus, or on the window.
      const always = [
        'Close Window',
        'Undo',
        'Copy',
        'Paste',
        'Trayzero Help',
        'Send feedback…',
      ];
      void expectEnabled({required bool commandsOn, required bool back}) {
        for (final label in commands) {
          expect(bar.enabled(label), commandsOn, reason: label);
        }
        for (final label in always) {
          expect(bar.enabled(label), isTrue, reason: label);
        }
        expect(bar.enabled('Back'), back);
      }

      expectEnabled(commandsOn: true, back: false);
      await pressCommand(tester, LogicalKeyboardKey.keyN);
      await tester.pumpAndSettle();
      expectEnabled(commandsOn: false, back: true);
      // A disabled item does nothing even if AppKit sends it.
      await bar.select('Inbox');
      await tester.pumpAndSettle();
      expect(find.byType(CaptureSheet), findsOneWidget);
      await tester.tap(find.byTooltip('Cancel'));
      await tester.pumpAndSettle();
      expectEnabled(commandsOn: true, back: false);
      unawaited(container.read(routerProvider).push('/settings/about'));
      await tester.pumpAndSettle();
      expectEnabled(commandsOn: true, back: true);
    }, variant: mac);

    testWidgets('Send Feedback opens mail, or shows the address', (
      tester,
    ) async {
      final bar = MenuBarRecorder(tester);
      final opened = <Uri>[];
      var canOpen = true;
      await boot(
        tester,
        overrides: [
          externalLinkLauncherProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return canOpen;
          }),
        ],
      );
      expect(await menu(tester, 'feedback'), isTrue);
      expect(opened.single.scheme, 'mailto');
      expect(opened.single.path, trayzeroSupportEmail);
      expect(opened.single.queryParameters['subject'], 'Trayzero feedback');
      await bar.select('Send feedback…');
      await tester.pumpAndSettle();
      expect(opened, hasLength(2));
      expect(opened.last, opened.first);
      await bar.select('Trayzero Help');
      await tester.pumpAndSettle();
      expect(opened.last, trayzeroHelpUri);
      canOpen = false;
      final reply = menu(tester, 'feedback');
      await tester.pumpAndSettle();
      expect(find.text(trayzeroSupportEmail), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(await reply, isTrue);
    }, variant: mac);

    testWidgets('the menu bar has the menus and items macOS users expect', (
      tester,
    ) async {
      final bar = MenuBarRecorder(tester);
      await boot(tester);
      expect(bar.sends, greaterThan(0));
      expect(
        [for (final menu in bar.menus) menu['label']],
        ['Trayzero', 'File', 'Edit', 'View', 'Go', 'Window', 'Help'],
      );

      // Each item as a short name: its label, the AppKit item it stands for,
      // or a separator.
      Object? describe(Map<Object?, Object?> item) =>
          switch (item['platformProvidedMenu']) {
            final int type => PlatformProvidedMenuItemType.values[type],
            _ when item['isDivider'] == true => '—',
            _ => item['label'],
          };
      List<Object?> menu(String label) => [
        for (final item in bar.menu(label)) describe(item),
      ];

      expect(menu('Trayzero'), [
        PlatformProvidedMenuItemType.about,
        'Check for Updates…',
        '—',
        'Settings…',
        '—',
        PlatformProvidedMenuItemType.servicesSubmenu,
        '—',
        PlatformProvidedMenuItemType.hide,
        PlatformProvidedMenuItemType.hideOtherApplications,
        PlatformProvidedMenuItemType.showAllApplications,
        '—',
        PlatformProvidedMenuItemType.quit,
      ]);
      expect(menu('File'), [
        'Capture',
        'Process inbox',
        'Start weekly review',
        'New project',
        '—',
        'Import from another app…',
        'Backup & restore',
        '—',
        'Close Window',
      ]);
      expect(menu('Edit'), [
        'Undo',
        'Redo',
        '—',
        'Cut',
        'Copy',
        'Paste',
        'Select All',
        '—',
        'Speech',
      ]);
      expect(
        [
          for (final item in (bar.item('Speech')['children']! as List<Object?>))
            describe(item! as Map<Object?, Object?>),
        ],
        [
          PlatformProvidedMenuItemType.startSpeaking,
          PlatformProvidedMenuItemType.stopSpeaking,
        ],
      );
      expect(menu('View'), [
        'Search and commands',
        '—',
        'Bigger text',
        'Smaller text',
        'Default text size',
        '—',
        'Hide key hints',
        '—',
        PlatformProvidedMenuItemType.toggleFullScreen,
      ]);
      expect(menu('Go'), [
        'Back',
        '—',
        'Inbox',
        'Next actions',
        'Calendar',
        'Waiting for',
        'Projects',
        'Today',
        'Someday / Maybe',
        'Reference',
        '—',
        'Search',
      ]);
      expect(menu('Window'), [
        PlatformProvidedMenuItemType.minimizeWindow,
        PlatformProvidedMenuItemType.zoomWindow,
        '—',
        PlatformProvidedMenuItemType.arrangeWindowsInFront,
      ]);
      expect(menu('Help'), ['Trayzero Help', 'Send feedback…']);

      // Shortcuts, as AppKit shows them.
      const meta = MenuBarRecorder.meta;
      const shift = MenuBarRecorder.shift;
      for (final (label, key, modifiers) in [
        ('Settings…', LogicalKeyboardKey.comma, meta),
        ('Capture', LogicalKeyboardKey.keyN, meta),
        ('Close Window', LogicalKeyboardKey.keyW, meta),
        ('Undo', LogicalKeyboardKey.keyZ, meta),
        ('Redo', LogicalKeyboardKey.keyZ, meta | shift),
        ('Cut', LogicalKeyboardKey.keyX, meta),
        ('Copy', LogicalKeyboardKey.keyC, meta),
        ('Paste', LogicalKeyboardKey.keyV, meta),
        ('Select All', LogicalKeyboardKey.keyA, meta),
        ('Search and commands', LogicalKeyboardKey.keyK, meta),
        ('Back', LogicalKeyboardKey.bracketLeft, meta),
        ('Search', LogicalKeyboardKey.keyF, meta),
        ('Default text size', LogicalKeyboardKey.digit0, meta),
      ]) {
        final item = bar.item(label);
        expect(item['shortcutTrigger'], key.keyId, reason: label);
        expect(item['shortcutModifiers'], modifiers, reason: label);
      }
      expect(bar.item('Bigger text')['shortcutCharacter'], '+');
      expect(bar.item('Smaller text')['shortcutCharacter'], '-');
      expect(bar.item('Trayzero Help')['shortcutCharacter'], '?');
      expect(bar.item('Trayzero Help')['shortcutModifiers'], meta);
      for (final label in [
        'Process inbox',
        'Start weekly review',
        'New project',
        'Import from another app…',
        'Backup & restore',
        'Send feedback…',
        'Check for Updates…',
      ]) {
        expect(bar.item(label)['shortcutTrigger'], isNull, reason: label);
      }
    }, variant: mac);

    testWidgets('Check for Updates… asks Sparkle to check now', (tester) async {
      final bar = MenuBarRecorder(tester);
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        MethodChannelNativeUpdater.channel,
        (call) async {
          calls.add(call.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          MethodChannelNativeUpdater.channel,
          null,
        ),
      );
      await boot(tester);
      expect(bar.item('Check for Updates…')['enabled'], isTrue);
      await bar.select('Check for Updates…');
      await tester.pumpAndSettle();
      expect(calls, ['checkNow']);
    }, variant: mac);

    testWidgets('Close Window closes as the close button does, and commands '
        'bring a hidden window back', (tester) async {
      final bar = MenuBarRecorder(tester);
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        calls.add(call.method);
        return null;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      final container = await boot(tester);

      // Native decides between hiding and quitting; Flutter never quits here.
      await bar.select('Close Window');
      await tester.pumpAndSettle();
      expect(calls, ['closeWindow']);

      calls.clear();
      await bar.select('Projects');
      await tester.pumpAndSettle();
      expect(calls, ['showWindow']);
      expect(location(container), '/projects');

      // With the window hidden, Close Window leaves the page as it is.
      await bar.select('Search');
      await tester.pumpAndSettle();
      expect(find.byType(SearchScreen), findsOneWidget);
      calls.clear();
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await bar.select('Close Window');
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(calls, isEmpty);
      expect(find.byType(SearchScreen), findsOneWidget);
    }, variant: mac);

    testWidgets('menu items run the same commands as the keys and palette', (
      tester,
    ) async {
      addTearDown(resetCommandPalette);
      final bar = MenuBarRecorder(tester);
      String? clipboard;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => switch (call.method) {
          'Clipboard.setData' => () {
            clipboard = (call.arguments as Map)['text'] as String?;
          }(),
          'Clipboard.getData' => {'text': clipboard},
          'Clipboard.hasStrings' => {'value': clipboard != null},
          _ => null,
        },
      );
      var windowCloses = 0;
      final container = await boot(
        tester,
        overrides: [
          closeWindowProvider.overrideWithValue(() => windowCloses++),
        ],
      );
      final router = container.read(routerProvider);

      await bar.select('Search and commands');
      await tester.pumpAndSettle();
      expect(find.byKey(commandPalettePanelKey), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(commandPalettePanelKey), findsNothing);

      await bar.select('Search');
      await tester.pumpAndSettle();
      expect(find.byType(SearchScreen), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();

      await bar.select('Capture');
      await tester.pumpAndSettle();
      final captureField = find.byKey(desktopCaptureFieldKey);
      expect(
        tester.widget<TextField>(captureField).focusNode!.hasFocus,
        isTrue,
      );

      // The Edit menu acts on the focused field.
      await tester.enterText(captureField, 'Call Sam');
      await bar.select('Select All');
      await bar.select('Copy');
      await tester.pumpAndSettle();
      expect(clipboard, 'Call Sam');
      await bar.select('Cut');
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(captureField).controller!.text, isEmpty);
      await bar.select('Paste');
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(captureField).controller!.text,
        'Call Sam',
      );
      tester.widget<TextField>(captureField).controller!.clear();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      await bar.select('Import from another app…');
      await tester.pumpAndSettle();
      expect(location(container), '/settings/import');
      await bar.select('Backup & restore');
      await tester.pumpAndSettle();
      expect(location(container), '/settings/backup');

      await bar.select('Start weekly review');
      await tester.pumpAndSettle();
      expect(location(container), startsWith('/review/weekly'));
      router.pop();
      await tester.pumpAndSettle();

      router.go('/projects');
      await tester.pumpAndSettle();
      await bar.select('Process inbox');
      await tester.pumpAndSettle();
      expect(location(container), anyOf('/inbox', '/process'));

      // Close Window closes the page first, then asks to quit.
      router.go('/inbox');
      await tester.pumpAndSettle();
      unawaited(router.push('/settings/about'));
      await tester.pumpAndSettle();
      await bar.select('Close Window');
      await tester.pumpAndSettle();
      expect(router.canPop(), isFalse);
      expect(windowCloses, 0);
      await bar.select('Close Window');
      await tester.pumpAndSettle();
      expect(windowCloses, 1);
    }, variant: mac);

    testWidgets('each shortcut runs once: Flutter keeps its own keys and '
        'leaves the rest to the menu', (tester) async {
      addTearDown(resetCommandPalette);
      final container = await boot(tester);
      final router = container.read(routerProvider);

      // AppKit offers a key to the menu bar only when Flutter leaves it
      // unhandled, so a key Flutter handles cannot also run its menu item.
      Future<bool> press(LogicalKeyboardKey key, {bool shift = false}) async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        final handled = await tester.sendKeyDownEvent(key);
        await tester.sendKeyUpEvent(key);
        if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();
        return handled;
      }

      // Bound in Flutter: handled there, and run once.
      expect(await press(LogicalKeyboardKey.digit3), isTrue);
      expect(location(container), '/calendar');
      expect(await press(LogicalKeyboardKey.comma), isTrue);
      expect(location(container), '/settings');
      expect(router.canPop(), isFalse);
      expect(await press(LogicalKeyboardKey.keyF), isTrue);
      expect(find.byType(SearchScreen), findsOneWidget);
      expect(await press(LogicalKeyboardKey.bracketLeft), isTrue);
      expect(find.byType(SearchScreen), findsNothing);
      expect(await press(LogicalKeyboardKey.keyK), isTrue);
      expect(find.byKey(commandPalettePanelKey), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      router.go('/inbox');
      await tester.pumpAndSettle();
      expect(await press(LogicalKeyboardKey.keyN), isTrue);
      final captureField = find.byKey(desktopCaptureFieldKey);
      expect(
        tester.widget<TextField>(captureField).focusNode!.hasFocus,
        isTrue,
      );

      // In a text field the field keeps its editing keys.
      await tester.enterText(captureField, 'Call Sam');
      for (final key in [
        LogicalKeyboardKey.keyA,
        LogicalKeyboardKey.keyC,
        LogicalKeyboardKey.keyV,
      ]) {
        expect(await press(key), isTrue, reason: key.debugName);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      // Menu only: Flutter leaves these to their menu item.
      router.go('/inbox');
      await tester.pumpAndSettle();
      expect(await press(LogicalKeyboardKey.keyW), isFalse);
      expect(await press(LogicalKeyboardKey.keyZ, shift: true), isFalse);
      for (final key in [
        LogicalKeyboardKey.keyX,
        LogicalKeyboardKey.keyC,
        LogicalKeyboardKey.keyV,
        LogicalKeyboardKey.keyA,
      ]) {
        expect(await press(key), isFalse, reason: key.debugName);
      }
      // At a root section Back is left to the menu, where it is disabled.
      expect(await press(LogicalKeyboardKey.bracketLeft), isFalse);
    }, variant: mac);
  });

  group('quitting', () {
    testWidgets('waits for the reminders of the last change', (tester) async {
      await boot(tester);
      final gate = Completer<void>();
      unawaited(settleReminders(() => gate.future));
      AppExitResponse? response;
      unawaited(
        tester.binding.handleRequestAppExit().then((r) => response = r),
      );
      await tester.pump();
      expect(response, isNull);
      gate.complete();
      await tester.pump();
      expect(response, AppExitResponse.exit);
    }, variant: desktop);

    testWidgets('saves editor text still inside the save debounce', (
      tester,
    ) async {
      final container = await boot(tester);
      final repo = container.read(itemRepositoryProvider);
      await repo.upsert(anItem(id: 'draft', title: 'Original title'));
      unawaited(container.read(routerProvider).push('/item/draft'));
      await tester.pumpAndSettle();
      final title = find
          .descendant(
            of: find.byType(ItemEditScreen),
            matching: find.byType(TextField),
          )
          .first;
      await tester.enterText(title, 'Typed before quitting');
      final response = await tester.runAsync(
        () => tester.binding.handleRequestAppExit(),
      );
      expect(response, AppExitResponse.exit);
      expect((await repo.getById('draft'))!.title, 'Typed before quitting');
      await tester.pump(const Duration(seconds: 2));
    }, variant: desktop);

    testWidgets('a capture sheet question raises the window, once', (
      tester,
    ) async {
      final calls = <String>[];
      const channel = MethodChannel('app.trayzero/desktop_commands');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (call) async {
          calls.add(call.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      await tester.binding.setSurfaceSize(const Size(700, 600));
      await boot(tester);
      final modifier = defaultTargetPlatform == TargetPlatform.macOS
          ? LogicalKeyboardKey.metaLeft
          : LogicalKeyboardKey.controlLeft;
      await pressCommand(tester, LogicalKeyboardKey.keyN, modifier: modifier);
      await tester.pumpAndSettle();
      await tester.enterText(
        find
            .descendant(
              of: find.byType(CaptureSheet),
              matching: find.byType(TextField),
            )
            .first,
        'Half a thought',
      );
      calls.clear();
      final first = tester.binding.handleRequestAppExit();
      final second = tester.binding.handleRequestAppExit();
      await tester.pumpAndSettle();
      expect(calls, ['raiseWindow', 'raiseWindow']);
      expect(find.text('Keep editing'), findsOneWidget);
      expect(await second, AppExitResponse.cancel);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(await first, AppExitResponse.cancel);
    }, variant: desktop);

    testWidgets('asks before discarding a capture draft', (tester) async {
      // Too narrow for the sidebar, so the shortcut opens the capture sheet
      // (desktop_shell_test.dart covers the sidebar's capture field).
      await tester.binding.setSurfaceSize(const Size(700, 600));
      await boot(tester);
      expect(await tester.binding.handleRequestAppExit(), AppExitResponse.exit);
      final modifier = defaultTargetPlatform == TargetPlatform.macOS
          ? LogicalKeyboardKey.metaLeft
          : LogicalKeyboardKey.controlLeft;
      await pressCommand(tester, LogicalKeyboardKey.keyN, modifier: modifier);
      await tester.pumpAndSettle();
      final capture = find.byType(CaptureSheet);
      await tester.enterText(
        find.descendant(of: capture, matching: find.byType(TextField)).first,
        'Half a thought',
      );
      var exit = tester.binding.handleRequestAppExit();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(await exit, AppExitResponse.cancel);
      expect(find.text('Half a thought'), findsOneWidget);

      exit = tester.binding.handleRequestAppExit();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(await exit, AppExitResponse.exit);
    }, variant: desktop);
  });

  testWidgets(
    'phones and tablets keep their keyboard behaviour',
    (tester) async {
      final container = await boot(tester);
      final router = container.read(routerProvider);
      expect(find.byType(PlatformMenuBar), findsNothing);
      for (final size in const [Size(390, 844), Size(1376, 1032)]) {
        await tester.binding.setSurfaceSize(size);
        router.go('/inbox');
        await tester.pumpAndSettle();
        await pressCommand(tester, LogicalKeyboardKey.digit2);
        await pressCommand(tester, LogicalKeyboardKey.comma);
        await tester.pumpAndSettle();
        expect(router.state.uri.toString(), '/inbox', reason: '$size');

        unawaited(router.push('/settings/about'));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await pressCommand(tester, LogicalKeyboardKey.bracketLeft);
        await tester.pumpAndSettle();
        expect(router.canPop(), isTrue, reason: '$size');
        router.pop();
        await tester.pumpAndSettle();

        // Capture's draft guard is unchanged and no quit guard is installed.
        await pressCommand(tester, LogicalKeyboardKey.keyN);
        await tester.pumpAndSettle();
        await tester.enterText(
          find
              .descendant(
                of: find.byType(CaptureSheet),
                matching: find.byType(TextField),
              )
              .first,
          'Mobile draft',
        );
        expect(
          await tester.binding.handleRequestAppExit(),
          AppExitResponse.exit,
        );
        await tester.pumpAndSettle();
        expect(find.text('Discard'), findsNothing);
        await tester.tap(find.byTooltip('Cancel'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Discard'));
        await tester.pumpAndSettle();
        expect(find.byType(CaptureSheet), findsNothing, reason: '$size');
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );
}

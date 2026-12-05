import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/features/capture/capture_sheet.dart';
import 'package:cleartray/features/common/item_card.dart';
import 'package:cleartray/features/common/keyboard_shortcut_actions.dart';
import 'package:cleartray/features/inbox/inbox_screen.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/review/review_screen.dart';
import 'package:cleartray/features/search/search_screen.dart';
import 'package:cleartray/features/settings/feedback_links.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:cleartray/features/settings/settings_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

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
    final modifier = mac
        ? LogicalKeyboardKey.metaLeft
        : LogicalKeyboardKey.controlLeft;
    final wrongModifier = mac
        ? LogicalKeyboardKey.controlLeft
        : LogicalKeyboardKey.metaLeft;
    expect(find.text(mac ? '⌘F' : 'Ctrl+F'), findsOneWidget);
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
        expect(await selectMenu('settings'), isFalse);
        Navigator.of(inboxContext, rootNavigator: useRootNavigator).pop();
        await tester.pumpAndSettle();
      }

      expect(await selectMenu('capture'), isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(CaptureSheet), findsOneWidget);
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );

  group('macOS menu commands', () {
    const mac = TargetPlatformVariant({TargetPlatform.macOS});
    const channel = MethodChannel('app.trayzero/desktop_commands');
    const stateChannel = MethodChannel('app.trayzero/desktop_menu_state');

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
        final messenger = tester.binding.defaultBinaryMessenger;
        final nativeLabels = <Object?>[];
        messenger.setMockMethodCallHandler(channel, (call) async {
          expect(call.method, 'setLabels');
          nativeLabels.add(call.arguments);
          return null;
        });
        final container = await boot(tester, referencePinned: true);
        expect(nativeLabels.single, {
          'capture': 'Capture',
          'search': 'Search',
          'settings': 'Settings',
          'back': 'Back',
          'section1': 'Inbox',
          'section2': 'Do',
          'section3': 'Reference',
          'section4': 'Review',
          'section5': 'Settings',
          'help': 'Trayzero Help',
          'feedback': 'Send feedback…',
        });
        // Unpinning Reference relabels the third section.
        await container.read(referenceTabEnabledProvider.notifier).set(false);
        await tester.pumpAndSettle();
        expect((nativeLabels.last! as Map)['section3'], 'Projects');
        await container.read(referenceTabEnabledProvider.notifier).set(true);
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
        expect(find.byType(NavigationRail).hitTestable(), findsOneWidget);
        expect(editor, findsNothing);
        expect((await repo.getById('draft'))!.title, 'Edited title');

        // The menu path agrees, and a repeat does not stack Settings.
        expect(await menu(tester, 'settings'), isTrue);
        await tester.pumpAndSettle();
        expect(location(container), '/settings');
        expect(router.canPop(), isFalse);
      },
      variant: mac,
    );

    testWidgets('⌘1–⌘5 and the Go menu follow the side rail', (tester) async {
      final container = await boot(tester);
      for (final (key, path) in [
        (LogicalKeyboardKey.digit2, '/do'),
        (LogicalKeyboardKey.digit3, '/projects'),
        (LogicalKeyboardKey.digit4, '/review'),
        (LogicalKeyboardKey.digit5, '/settings'),
        (LogicalKeyboardKey.digit1, '/inbox'),
      ]) {
        await pressCommand(tester, key);
        await tester.pumpAndSettle();
        expect(location(container), path);
      }
      expect(await menu(tester, 'section', 4), isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(ReviewScreen), findsOneWidget);
      expect(await menu(tester, 'section', 9), isFalse);

      // Sections wait while a dialog is open.
      await pressCommand(tester, LogicalKeyboardKey.keyN);
      await tester.pumpAndSettle();
      await pressCommand(tester, LogicalKeyboardKey.digit2);
      expect(await menu(tester, 'section', 2), isFalse);
      await tester.pumpAndSettle();
      expect(location(container), '/review');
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
      final states = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        stateChannel,
        (call) async {
          states.add(call.arguments);
          return null;
        },
      );
      final windowFocus = FocusNode();
      addTearDown(windowFocus.dispose);
      final container = await boot(tester, windowFocus: windowFocus);
      windowFocus.requestFocus();
      await tester.pumpAndSettle();
      expect(windowFocus.hasPrimaryFocus, isTrue);
      expect(states.last, {'commands': true, 'back': false});
      expect(await menu(tester, 'section', 2), isTrue);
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
      final states = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        stateChannel,
        (call) async {
          expect(call.method, 'setState');
          states.add(call.arguments);
          return null;
        },
      );
      final container = await boot(tester);
      expect(states.last, {'commands': true, 'back': false});
      await pressCommand(tester, LogicalKeyboardKey.keyN);
      await tester.pumpAndSettle();
      expect(states.last, {'commands': false, 'back': true});
      await tester.tap(find.byTooltip('Cancel'));
      await tester.pumpAndSettle();
      expect(states.last, {'commands': true, 'back': false});
      unawaited(container.read(routerProvider).push('/settings/about'));
      await tester.pumpAndSettle();
      expect(states.last, {'commands': true, 'back': true});
    }, variant: mac);

    testWidgets('Send Feedback opens mail, or shows the address', (
      tester,
    ) async {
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
      canOpen = false;
      final reply = menu(tester, 'feedback');
      await tester.pumpAndSettle();
      expect(find.text(trayzeroSupportEmail), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(await reply, isTrue);
    }, variant: mac);
  });

  group('quitting', () {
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

    testWidgets('asks before discarding a capture draft', (tester) async {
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

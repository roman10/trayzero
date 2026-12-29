import 'dart:async';

import 'package:cleartray/application/appearance_controller.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/capture/menu_bar_capture.dart';
import 'package:cleartray/features/settings/menu_bar_capture_settings.dart';
import 'package:cleartray/l10n/gen/app_localizations_en.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

const _mac = TargetPlatformVariant({TargetPlatform.macOS});

void main() {
  late TestEnv env;
  setUp(() async => env = await TestEnv.create(idQueue: ['a', 'b', 'c']));
  tearDown(() => env.dispose());

  /// Every `configure` the bridge sends, and what native answers.
  late List<Map<Object?, Object?>> configured;
  late bool registerSucceeds;
  late Map<String, Object?>? recorded;

  void mockNative(WidgetTester tester) {
    configured = [];
    registerSucceeds = true;
    recorded = null;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      menuBarCaptureChannel,
      (call) async {
        switch (call.method) {
          case 'configure':
            configured.add(call.arguments as Map<Object?, Object?>);
            final hotkey = (call.arguments as Map)['hotkey'];
            return {'hotkeyRegistered': hotkey != null && registerSucceeds};
          case 'recordShortcut':
            return recorded;
          case 'cancelRecording':
            return null;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        menuBarCaptureChannel,
        null,
      ),
    );
  }

  Future<ProviderContainer> pumpSettings(WidgetTester tester) async {
    await pumpApp(
      tester,
      MenuBarCaptureBridge(
        child: Scaffold(
          body: ListView(children: const [MenuBarCaptureSettingsGroup()]),
        ),
      ),
      env: env,
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(
      tester.element(find.byType(MenuBarCaptureSettingsGroup)),
    );
  }

  /// Sends what native sends when Enter is pressed in the capture box.
  Future<Object?> captureFromNative(
    WidgetTester tester,
    String title, [
    String notes = '',
  ]) async {
    // The save awaits drift, which needs real async time.
    return tester.runAsync(() async {
      final completer = Completer<Object?>();
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        menuBarCaptureChannel.name,
        menuBarCaptureChannel.codec.encodeMethodCall(
          MethodCall('capture', {'title': title, 'notes': notes}),
        ),
        (reply) => completer.complete(
          menuBarCaptureChannel.codec.decodeEnvelope(reply!),
        ),
      );
      return completer.future;
    });
  }

  group('CaptureHotkey', () {
    final l10n = AppLocalizationsEn();

    test('the default is ⌃⌥⌘Space', () {
      expect(CaptureHotkey.defaultHotkey.label(l10n), '⌃⌥⌘Space');
    });

    test('round-trips through its stored form, even a colon key', () {
      const hotkey = CaptureHotkey(
        keyCode: 41,
        modifiers: CaptureHotkey.command | CaptureHotkey.shift,
        key: ':',
      );
      expect(CaptureHotkey.decode(hotkey.encode()), hotkey);
      expect(hotkey.label(l10n), '⇧⌘:');
      expect(CaptureHotkey.decode('nonsense'), isNull);
    });
  });

  testWidgets(
    'sends the icon, the default shortcut and the localized strings',
    (tester) async {
      mockNative(tester);
      await pumpSettings(tester);
      expect(configured, hasLength(1));
      final config = configured.single;
      expect(config['showInMenuBar'], isTrue);
      expect(config['hotkey'], {'keyCode': 49, 'modifiers': 6400});
      expect(
        config['strings'],
        containsPair('placeholder', 'Capture to Inbox'),
      );
      expect(config['strings'], containsPair('added', 'Added to Inbox'));
      expect(config['strings'], containsPair('quit', 'Quit Trayzero'));
      expect(
        find.text('⌃⌥⌘Space opens the capture box from any app'),
        findsOneWidget,
      );
    },
    variant: _mac,
  );

  testWidgets('sends the text size, again whenever it changes', (tester) async {
    mockNative(tester);
    final container = await pumpSettings(tester);
    expect(configured.single['textSize'], 100);
    await container.read(appearanceProvider.notifier).setTextSize(150);
    await tester.pumpAndSettle();
    expect(configured, hasLength(2));
    expect(configured.last['textSize'], 150);
    // The rest of the configuration comes along unchanged.
    expect(configured.last['hotkey'], configured.first['hotkey']);
    expect(configured.last['strings'], configured.first['strings']);
  }, variant: _mac);

  testWidgets(
    'turning the icon off tells native to quit with the window again',
    (tester) async {
      mockNative(tester);
      final container = await pumpSettings(tester);
      await tester.tap(find.widgetWithText(SwitchListTile, 'Show in menu bar'));
      await tester.pumpAndSettle();
      expect(configured.last['showInMenuBar'], isFalse);
      expect(
        env.prefs.getBool(MenuBarCaptureController.showInMenuBarKey),
        isFalse,
      );
      expect(container.read(menuBarCaptureProvider).showInMenuBar, isFalse);

      await tester.tap(find.widgetWithText(SwitchListTile, 'Show in menu bar'));
      await tester.pumpAndSettle();
      expect(configured.last['showInMenuBar'], isTrue);
    },
    variant: _mac,
  );

  testWidgets(
    'the shortcut can be turned off, and a refused one is explained',
    (tester) async {
      mockNative(tester);
      await pumpSettings(tester);
      await tester.tap(find.widgetWithText(SwitchListTile, 'Capture shortcut'));
      await tester.pumpAndSettle();
      expect(configured.last['hotkey'], isNull);
      expect(
        env.prefs.getBool(MenuBarCaptureController.hotkeyEnabledKey),
        isFalse,
      );
      expect(find.text('Change shortcut…'), findsNothing);

      registerSucceeds = false;
      await tester.tap(find.widgetWithText(SwitchListTile, 'Capture shortcut'));
      await tester.pumpAndSettle();
      expect(configured.last['hotkey'], isNotNull);
      expect(
        find.text(
          '⌃⌥⌘Space is in use by another app. Choose another shortcut.',
        ),
        findsOneWidget,
      );
    },
    variant: _mac,
  );

  testWidgets('records a new shortcut, saves it and registers it', (
    tester,
  ) async {
    mockNative(tester);
    await pumpSettings(tester);
    recorded = {
      'keyCode': 34,
      'modifiers': CaptureHotkey.control | CaptureHotkey.option,
      'key': 'I',
    };
    await tester.tap(find.text('Change shortcut…'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(configured.last['hotkey'], {'keyCode': 34, 'modifiers': 6144});
    expect(
      env.prefs.getString(MenuBarCaptureController.hotkeyKey),
      '34:6144:I',
    );
    expect(find.text('⌃⌥I'), findsOneWidget);
  }, variant: _mac);

  testWidgets(
    'a capture from the menu bar lands in the Inbox with its details',
    (tester) async {
      mockNative(tester);
      final container = await pumpSettings(tester);
      final contexts = container.read(contextRepositoryProvider);
      await tester.runAsync(
        () => contexts.upsert(
          const GtdContext(
            id: 'ctx-home',
            name: '@home',
            icon: 'home',
            color: 0xFF000000,
          ),
        ),
      );

      expect(
        await captureFromNative(
          tester,
          'Fix the tap @home +chores 2027-03-05 at 6pm',
          'washer',
        ),
        isTrue,
      );
      final inbox = (await tester.runAsync(
        () => container.read(itemRepositoryProvider).watchInbox().first,
      ))!;
      final item = inbox.single;
      expect(item.title, 'Fix the tap');
      expect(item.notes, 'washer');
      expect(item.contextId, 'ctx-home');
      expect(item.deferUntil, DateTime(2027, 3, 5, 18));
      expect(item.status, ItemStatus.inbox);
      final tags = (await tester.runAsync(
        () => container.read(tagRepositoryProvider).watchAll().first,
      ))!;
      expect(tags.map((t) => t.name), ['chores']);

      expect(await captureFromNative(tester, '   '), isFalse);
      expect(
        await tester.runAsync(
          () => container.read(itemRepositoryProvider).watchInbox().first,
        ),
        hasLength(1),
      );
    },
    variant: _mac,
  );

  testWidgets(
    'other platforms leave the native side alone',
    (tester) async {
      mockNative(tester);
      await pumpApp(
        tester,
        const MenuBarCaptureBridge(
          child: Scaffold(body: MenuBarCaptureSettingsGroup()),
        ),
        env: env,
      );
      await tester.pumpAndSettle();
      expect(configured, isEmpty);
      expect(find.text('Show in menu bar'), findsNothing);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.iOS,
    }),
  );
}

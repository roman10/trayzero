import 'package:cleartray/core/app_icon.dart';
import 'package:cleartray/core/appearance_preferences.dart';
import 'package:cleartray/features/settings/appearance_screen.dart';
import 'package:cleartray/features/settings/dock_icon_picker.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

class _Dock implements DockIconGateway {
  AppIconState state = const AppIconState(supported: true, followsSystem: true);
  bool fail = false;
  int copies = 0;
  bool copySucceeds = true;

  @override
  Future<AppIconState> load() async => state;

  @override
  Future<AppIconState> setIcon(AppPalette palette) async {
    if (fail) throw StateError('Missing artwork');
    return state = AppIconState(supported: true, palette: palette);
  }

  @override
  Future<AppIconState> resetDockIcon() async =>
      state = const AppIconState(supported: true, followsSystem: true);

  @override
  Future<bool> copyIconAndOpenFinder() async {
    copies++;
    return copySucceeds;
  }
}

void main() {
  late TestEnv env;
  late _Dock dock;
  setUp(() async {
    env = await TestEnv.create();
    dock = _Dock();
  });
  tearDown(() => env.dispose());
  Finder choice(String id) => find.byKey(ValueKey('dock_icon_$id'));
  const mac = TargetPlatformVariant(<TargetPlatform>{TargetPlatform.macOS});

  testWidgets('Appearance supports keyboard, retry, Finder and system reset', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const AppearanceScreen(),
      env: env,
      extraOverrides: [appIconGatewayProvider.overrideWithValue(dock)],
    );
    await tester.pumpAndSettle();
    // Below the fold, so not built until scrolled to.
    await tester.scrollUntilVisible(
      choice('blue'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(choice('blue'));
    await tester.pumpAndSettle();
    Focus.of(
      tester.element(
        find.descendant(of: choice('blue'), matching: find.byType(Text)),
      ),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(dock.state.palette, AppPalette.blue);
    dock.fail = true;
    await tester.tap(choice('green'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not change'), findsOneWidget);
    expect(dock.state.palette, AppPalette.blue);
    dock.fail = false;
    Future<void> tapVisible(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tapVisible(find.byType(ExpansionTile));
    final copy = find.text('Copy icon and open Finder');
    dock.copySucceeds = false;
    await tapVisible(copy);
    expect(find.textContaining('Could not copy'), findsOneWidget);
    expect(find.textContaining('Could not change'), findsNothing);
    expect(dock.state.palette, AppPalette.blue);
    dock.copySucceeds = true;
    await tapVisible(copy);
    expect(dock.copies, 2);
    expect(find.textContaining('Could not copy'), findsNothing);

    await tapVisible(choice('system'));
    expect(dock.state.followsSystem, isTrue);
    expect(find.byType(ExpansionTile), findsNothing);
    await tapVisible(choice('amber'));
    expect(dock.state.followsSystem, isFalse);
    expect(dock.state.palette, AppPalette.amber);
    expect(tester.takeException(), isNull);
  }, variant: mac);

  testWidgets(
    'narrow dark window accommodates all locales at double text size',
    (tester) async {
      tester.view.physicalSize = const Size(400, 540);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await dock.setIcon(AppPalette.rose);
      for (final locale in AppLocalizations.supportedLocales) {
        await pumpApp(
          tester,
          Scaffold(
            key: ValueKey(locale),
            body: const SingleChildScrollView(child: DockIconPicker()),
          ),
          env: env,
          theme: ThemeData.dark(),
          locale: locale,
          textScaler: const TextScaler.linear(2),
          extraOverrides: [appIconGatewayProvider.overrideWithValue(dock)],
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byType(ExpansionTile));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(ExpansionTile));
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(DockIconPicker)),
        );
        expect(find.text(l10n.copyIconAndOpenFinder), findsOneWidget);
        expect(choice('rose'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '$locale');
      }
    },
    variant: mac,
  );
}

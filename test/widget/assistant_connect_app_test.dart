import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:cleartray/application/assistant/assistant_setup.dart';
import 'package:cleartray/features/assistant/assistant_connect_app.dart';
import 'package:cleartray/infrastructure/assistant_setup_launcher.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../support/harness.dart';

const _helper = '/Applications/Trayzero.app/Contents/Helpers/trayzero-mcp';

final class _FakeLauncher implements AssistantSetupLauncher {
  bool installed = true;
  bool opens = true;
  String? savesTo = '/Users/jo/Downloads/Trayzero.mcpb';
  Exception? saveError;
  Completer<void>? hold;

  final bundles = <Uint8List>[];
  final opened = <String>[];
  final links = <Uri>[];

  @override
  Future<bool> claudeDesktopInstalled() async => installed;

  @override
  Future<String?> saveBundle(Uint8List bundle, {required String title}) async {
    await hold?.future;
    if (saveError case final error?) throw error;
    bundles.add(bundle);
    return savesTo;
  }

  @override
  Future<bool> openInClaudeDesktop(String path) async {
    opened.add(path);
    return opens;
  }

  @override
  Future<bool> openLink(Uri link) async {
    links.add(link);
    if (!installed) return false;
    if (!opens) throw PlatformException(code: 'open');
    return true;
  }
}

void main() {
  late TestEnv env;
  late _FakeLauncher launcher;

  setUp(() async {
    env = await TestEnv.create(prefsValues: {'onboarding_complete_v1': true});
    launcher = _FakeLauncher();
    PackageInfo.setMockInitialValues(
      appName: 'Trayzero',
      packageName: 'app.cleartray',
      version: '1.2.3',
      buildNumber: '4',
      buildSignature: '',
    );
  });
  tearDown(() => env.dispose());

  Future<void> pump(
    WidgetTester tester,
    String app, {
    String? helper = _helper,
  }) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: AssistantConnectApp(helperPath: helper),
        ),
      ),
      env: env,
      extraOverrides: [
        assistantSetupLauncherProvider.overrideWithValue(launcher),
      ],
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('assistant-app-$app')));
    await tester.pumpAndSettle();
  }

  /// Loading the icon asset is real I/O.
  Future<void> press(WidgetTester tester, String label) async {
    await tester.runAsync(() async {
      await tester.tap(find.text(label));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
  }

  final json = mcpServersJson(_helper);
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);
  final windows = TargetPlatformVariant.only(TargetPlatform.windows);
  final linux = TargetPlatformVariant.only(TargetPlatform.linux);

  testWidgets('Claude Code and Codex: one command to copy', (tester) async {
    final copied = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text']);
        }
        return null;
      },
    );
    await pump(tester, 'claudeCode');
    final command = claudeCodeCommand(_helper, SetupShell.posix);
    expect(find.text(command), findsOneWidget);
    await tester.tap(find.text('Copy'));
    await tester.pump();
    expect(copied, [command]);

    await tester.tap(find.byKey(const ValueKey('assistant-app-codex')));
    await tester.pumpAndSettle();
    expect(find.text(codexCommand(_helper, SetupShell.posix)), findsOneWidget);
    expect(find.textContaining('ChatGPT desktop app'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  }, variant: mac);

  testWidgets('Windows names the shells only when they differ', (tester) async {
    await pump(tester, 'codex', helper: r'C:\Program Files\T\trayzero-mcp.exe');
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('PowerShell'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await pump(tester, 'codex', helper: r'C:\$T\trayzero-mcp.exe');
    expect(find.text('Copy'), findsNWidgets(2));
    expect(find.text('PowerShell'), findsOneWidget);
    expect(find.text('cmd'), findsOneWidget);
  }, variant: windows);

  testWidgets('another app: the config entry', (tester) async {
    await pump(tester, 'other');
    expect(find.text(json), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  }, variant: mac);

  testWidgets('no helper: nothing to copy or install, in every tab', (
    tester,
  ) async {
    await pump(tester, 'claudeCode', helper: null);
    for (final app in ['claudeCode', 'codex', 'claudeDesktop', 'cursor']) {
      await tester.tap(find.byKey(ValueKey('assistant-app-$app')));
      await tester.pumpAndSettle();
      expect(find.textContaining("helper wasn't found"), findsOneWidget);
      expect(find.text('Copy'), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
    }
  }, variant: mac);

  group('Claude Desktop', () {
    const install = 'Install in Claude Desktop';

    testWidgets('saves the bundle and opens it', (tester) async {
      await pump(tester, 'claudeDesktop');
      expect(find.text(json), findsNothing);
      await press(tester, install);

      expect(launcher.opened, [launcher.savesTo]);
      final manifest =
          jsonDecode(
                utf8.decode(
                  ZipDecoder()
                      .decodeBytes(launcher.bundles.single)
                      .findFile('manifest.json')!
                      .readBytes()!,
                ),
              )
              as Map;
      expect(manifest['version'], '1.2.3');
      expect(manifest['server'], containsPair('mcp_config', isA<Map>()));
      expect(
        find.text('Claude Desktop is opening. Confirm there to finish.'),
        findsOneWidget,
      );

      // The setup by hand stays a press away.
      await tester.tap(find.text('Set up by hand'));
      await tester.pumpAndSettle();
      expect(find.text(json), findsOneWidget);
      expect(find.textContaining('claude_desktop_config.json'), findsOneWidget);
    }, variant: mac);

    testWidgets('not installed: says so, asks for no file, shows by hand', (
      tester,
    ) async {
      launcher.installed = false;
      await pump(tester, 'claudeDesktop');
      await press(tester, install);
      expect(
        find.textContaining("Claude Desktop wasn't found"),
        findsOneWidget,
      );
      expect(launcher.bundles, isEmpty);
      expect(find.text(json), findsOneWidget);

      // Installed meanwhile: the same button works.
      launcher.installed = true;
      await press(tester, install);
      expect(launcher.opened, hasLength(1));
      expect(find.textContaining("wasn't found"), findsNothing);
    }, variant: mac);

    testWidgets('canceling the save dialog leaves the page as it was', (
      tester,
    ) async {
      launcher.savesTo = null;
      await pump(tester, 'claudeDesktop');
      await press(tester, install);
      expect(launcher.opened, isEmpty);
      expect(find.text(json), findsNothing);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
    }, variant: mac);

    testWidgets('a file that cannot be saved or opened is explained', (
      tester,
    ) async {
      launcher.saveError = const FileSystemException('full');
      await pump(tester, 'claudeDesktop');
      await press(tester, install);
      expect(find.textContaining("couldn't be saved"), findsOneWidget);
      expect(find.text(json), findsOneWidget);

      launcher
        ..saveError = null
        ..opens = false;
      await press(tester, install);
      expect(find.textContaining("couldn't open it"), findsOneWidget);
    }, variant: mac);

    testWidgets('a result does not show under another app', (tester) async {
      launcher
        ..hold = Completer()
        ..opens = false;
      await pump(tester, 'claudeDesktop');
      await press(tester, install);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const ValueKey('assistant-app-cursor')));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        launcher.hold!.complete();
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      expect(launcher.opened, hasLength(1));
      expect(find.textContaining("couldn't open it"), findsNothing);
      expect(find.text(json), findsNothing);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
    }, variant: mac);

    testWidgets('by hand only on Linux', (tester) async {
      await pump(tester, 'claudeDesktop');
      expect(find.text(install), findsNothing);
      expect(find.text(json), findsOneWidget);
    }, variant: linux);
  });

  group('Cursor', () {
    testWidgets('opens the install link', (tester) async {
      await pump(tester, 'cursor');
      await press(tester, 'Add to Cursor');
      expect(launcher.links, [cursorInstallLink(_helper)]);
      expect(
        find.text('Cursor is opening. Confirm there to finish.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Set up by hand'));
      await tester.pumpAndSettle();
      expect(find.text('Add this to ~/.cursor/mcp.json.'), findsOneWidget);
    }, variant: mac);

    for (final (name, installed) in [
      ('not installed', false),
      ('link refused', true),
    ]) {
      testWidgets('$name: says so and shows the setup by hand', (tester) async {
        launcher
          ..installed = installed
          ..opens = false;
        await pump(tester, 'cursor');
        await press(tester, 'Add to Cursor');
        expect(find.textContaining("Cursor wasn't found"), findsOneWidget);
        expect(find.text(json), findsOneWidget);
      }, variant: mac);
    }
  });
}

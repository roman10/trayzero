import 'package:cleartray/application/updates/update_controller.dart';
import 'package:cleartray/core/app_updates.dart';
import 'package:cleartray/features/common/update_notice.dart';
import 'package:cleartray/features/search/command_palette_controller.dart';
import 'package:cleartray/features/settings/feedback_links.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:cleartray/features/settings/settings_screen.dart';
import 'package:cleartray/features/settings/settings_tiles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../support/harness.dart';

final _now = DateTime(2026, 12, 10, 9);

AppRelease _release(int build, {bool critical = false, Uri? notes}) =>
    AppRelease(
      version: '1.1.$build',
      build: build,
      downloadUrl: Uri.parse(
        'https://github.com/roman10/trayzero/releases/download/v$build/'
        'Trayzero-Setup.exe',
      ),
      releaseNotesUrl: notes,
      critical: critical,
    );

class _Feed implements UpdateFeed {
  List<AppRelease> result = const [];
  Object? error;
  int calls = 0;

  @override
  Future<List<AppRelease>> releases(UpdateOs os) async {
    calls++;
    if (error != null) throw error!;
    return result;
  }
}

class _Native implements NativeUpdater {
  bool automatic = true;
  int checks = 0;
  final set = <bool>[];

  @override
  Future<bool> getAutomaticChecks() async => automatic;
  @override
  Future<void> setAutomaticChecks(bool enabled) async {
    set.add(enabled);
    automatic = enabled;
  }

  @override
  Future<void> checkNow() async => checks++;
}

void main() {
  late TestEnv env;
  late _Feed feed;
  late _Native native;
  late InMemoryUpdatePreferences prefs;
  late List<Uri> opened;

  setUp(() async {
    env = await TestEnv.create(now: _now);
    feed = _Feed();
    native = _Native();
    prefs = InMemoryUpdatePreferences();
    opened = [];
  });
  tearDown(() => env.dispose());

  List<Override> overrides(UpdateOs? os) => [
    updateOsProvider.overrideWithValue(os),
    updateFeedProvider.overrideWithValue(feed),
    nativeUpdaterProvider.overrideWithValue(native),
    updatePreferencesProvider.overrideWithValue(prefs),
    installedAppProvider.overrideWithValue(
      () async => const InstalledApp(version: '1.0.10', build: 62),
    ),
    packageInfoProvider.overrideWith(
      (ref) async => PackageInfo(
        appName: 'Trayzero',
        packageName: 'app.cleartray',
        version: '1.0.10',
        buildNumber: '62',
      ),
    ),
    externalLinkLauncherProvider.overrideWithValue((uri) async {
      opened.add(uri);
      return true;
    }),
  ];

  Future<void> pumpSettings(WidgetTester tester, UpdateOs? os) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(
      tester,
      const SettingsScreen(),
      env: env,
      extraOverrides: overrides(os),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpHost(WidgetTester tester, {bool arch = false}) async {
    await pumpApp(
      tester,
      const UpdateNoticeHost(child: Scaffold(body: SizedBox.expand())),
      env: env,
      extraOverrides: [
        ...overrides(arch ? UpdateOs.linux : UpdateOs.windows),
        packageManagedUpdatesProvider.overrideWithValue(arch),
      ],
    );
    await tester.pump();
  }

  group('Settings', () {
    testWidgets(
      'Windows: switch and Check for updates with the running version',
      (tester) async {
        await pumpSettings(tester, UpdateOs.windows);
        expect(find.text('Check for updates automatically'), findsOneWidget);
        expect(find.text('1.0.10 (build 62)'), findsWidgets);

        await tester.tap(find.text('Check for updates automatically'));
        await tester.pumpAndSettle();
        expect(prefs.load().automatic, isFalse);

        feed.result = [_release(62)];
        await tester.tap(find.byKey(const ValueKey('settings_check_updates')));
        await tester.pumpAndSettle();
        expect(feed.calls, 1);
        expect(find.text('You’re up to date'), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    testWidgets(
      'a failed check says so',
      (tester) async {
        feed.error = Exception('offline');
        await pumpSettings(tester, UpdateOs.linux);
        await tester.tap(find.byKey(const ValueKey('settings_check_updates')));
        await tester.pumpAndSettle();
        expect(
          find.text('Couldn’t check for updates. Try again later.'),
          findsOneWidget,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.linux),
    );

    testWidgets(
      'macOS: the rows drive Sparkle',
      (tester) async {
        native.automatic = false;
        await pumpSettings(tester, UpdateOs.macos);
        final toggle = find.widgetWithText(
          SwitchListTile,
          'Check for updates automatically',
        );
        expect(tester.widget<SwitchListTile>(toggle).value, isFalse);

        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(native.set, [true]);

        await tester.tap(find.byKey(const ValueKey('settings_check_updates')));
        await tester.pumpAndSettle();
        expect(native.checks, 1);
        expect(feed.calls, 0);
        expect(find.byType(SnackBar), findsNothing);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets('phones show no update rows', (tester) async {
      await pumpSettings(tester, null);
      expect(find.text('Check for updates automatically'), findsNothing);
      expect(find.text('Check for updates'), findsNothing);
    });
  });

  group('notice', () {
    testWidgets('Arch links to upgrade notes without offering a deb', (
      tester,
    ) async {
      final notes = Uri.parse(
        'https://github.com/roman10/trayzero/releases/tag/linux-v1.1.70-70',
      );
      feed.result = [_release(70, notes: notes)];
      await pumpHost(tester, arch: true);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold)),
      );
      await container.read(updateControllerProvider.notifier).checkNow();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('update_notice_download')),
        findsNothing,
      );
      await tester.tap(find.text('Release notes'));
      await tester.pumpAndSettle();
      expect(opened, [notes]);
    });

    testWidgets('a manual check shows the notice; Download opens the setup', (
      tester,
    ) async {
      feed.result = [_release(70), _release(62)];
      await pumpHost(tester);
      expect(find.byKey(updateNoticeKey), findsNothing);

      final context = tester.element(find.byType(Scaffold));
      final container = ProviderScope.containerOf(context);
      await container.read(updateControllerProvider.notifier).checkNow();
      await tester.pumpAndSettle();
      expect(find.byKey(updateNoticeKey), findsOneWidget);
      expect(find.text('Trayzero 1.1.70 is available'), findsOneWidget);

      await tester.tap(find.text('Release notes'));
      await tester.pumpAndSettle();
      expect(opened.last, desktopDownloadPage);

      await tester.tap(find.byKey(const ValueKey('update_notice_download')));
      await tester.pumpAndSettle();
      expect(opened.last, _release(70).downloadUrl);
      expect(find.byKey(updateNoticeKey), findsNothing);
    });

    testWidgets('the automatic check after launch shows it; Later snoozes', (
      tester,
    ) async {
      feed.result = [_release(70)];
      await pumpHost(tester);
      env.clock.advance(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(find.byKey(updateNoticeKey), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('update_notice_later')));
      await tester.pumpAndSettle();
      expect(find.byKey(updateNoticeKey), findsNothing);
      expect(prefs.load().snoozedUntil, isNotNull);
    });

    testWidgets('Skip this version remembers the build', (tester) async {
      feed.result = [_release(70)];
      await pumpHost(tester);
      env.clock.advance(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('update_notice_skip')));
      await tester.pumpAndSettle();
      expect(find.byKey(updateNoticeKey), findsNothing);
      expect(prefs.load().skippedBuild, 70);
    });

    testWidgets('a critical update offers neither Skip nor Later', (
      tester,
    ) async {
      feed.result = [
        _release(
          70,
          critical: true,
          notes: Uri.parse('https://trayzero.app/releases/1.1.70'),
        ),
      ];
      await prefs.save(const UpdatePreferencesState(skippedBuild: 70));
      await pumpHost(tester);
      env.clock.advance(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(find.byKey(updateNoticeKey), findsOneWidget);
      expect(
        find.text(
          'This update fixes an important problem. Please install it soon.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('update_notice_skip')), findsNothing);
      expect(find.byKey(const ValueKey('update_notice_later')), findsNothing);

      await tester.tap(find.text('Release notes'));
      await tester.pumpAndSettle();
      expect(opened.last, Uri.parse('https://trayzero.app/releases/1.1.70'));

      await tester.tap(find.byKey(const ValueKey('update_notice_download')));
      await tester.pumpAndSettle();
      expect(find.byKey(updateNoticeKey), findsOneWidget);
    });

    testWidgets('automatic checks off: nothing is fetched', (tester) async {
      await prefs.save(const UpdatePreferencesState(automatic: false));
      feed.result = [_release(70)];
      await pumpHost(tester);
      env.clock.advance(const Duration(days: 2));
      await tester.pumpAndSettle();
      expect(feed.calls, 0);
      expect(find.byKey(updateNoticeKey), findsNothing);
    });
  });

  test('the command palette offers Check for updates only on desktop', () {
    final l = lookupAppLocalizations(const Locale('en'));
    List<String> ids(bool canCheck) => [
      for (final e in paletteActionEntries(
        l,
        reviewInProgress: false,
        canSync: false,
        captureShortcut: null,
        canCheckForUpdates: canCheck,
      ))
        e.id,
    ];
    expect(ids(true), contains('act:updates'));
    expect(ids(false), isNot(contains('act:updates')));
    final entry = filterPaletteEntries(
      paletteActionEntries(
        l,
        reviewInProgress: false,
        canSync: false,
        captureShortcut: null,
        canCheckForUpdates: true,
      ),
      'update',
    ).single;
    expect(entry.choice, isA<PaletteCheckForUpdates>());
  });
}

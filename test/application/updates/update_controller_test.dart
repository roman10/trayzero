import 'package:cleartray/application/updates/update_controller.dart';
import 'package:cleartray/core/app_updates.dart';
import 'package:cleartray/core/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 10, 9);

AppRelease _release(int build, {bool critical = false}) => AppRelease(
  version: '1.$build.0',
  build: build,
  downloadUrl: Uri.parse('https://github.com/roman10/trayzero/a-$build.exe'),
  critical: critical,
);

class _Feed implements UpdateFeed {
  List<AppRelease> result = const [];
  Object? error;
  int calls = 0;
  final asked = <UpdateOs>[];

  @override
  Future<List<AppRelease>> releases(UpdateOs os) async {
    calls++;
    asked.add(os);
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
  late FakeClock clock;
  late _Feed feed;
  late _Native native;
  late InMemoryUpdatePreferences prefs;

  setUp(() {
    clock = FakeClock(_now);
    feed = _Feed();
    native = _Native();
    prefs = InMemoryUpdatePreferences();
  });

  ProviderContainer container({
    UpdateOs? os = UpdateOs.windows,
    bool withFeed = true,
    bool withNative = true,
    InstalledApp installed = const InstalledApp(version: '1.74.0', build: 74),
  }) {
    final c = ProviderContainer(
      overrides: [
        updateOsProvider.overrideWithValue(os),
        clockProvider.overrideWithValue(clock),
        updatePreferencesProvider.overrideWithValue(prefs),
        installedAppProvider.overrideWithValue(() async => installed),
        if (withFeed) updateFeedProvider.overrideWithValue(feed),
        if (withNative) nativeUpdaterProvider.overrideWithValue(native),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  group('versions', () {
    test('compares dotted versions numerically', () {
      expect(compareVersions('1.0.10', '1.0.9'), greaterThan(0));
      expect(compareVersions('1.0', '1.0.0'), 0);
      expect(compareVersions('1.2.0', '1.10.0'), lessThan(0));
      expect(compareVersions('2.0.0+5', '2.0.0'), 0);
    });

    test('compares by build, or by version without one', () {
      expect(
        isNewer(_release(75), const InstalledApp(version: '9', build: 74)),
        isTrue,
      );
      expect(
        isNewer(_release(74), const InstalledApp(version: '0', build: 74)),
        isFalse,
      );
      expect(
        isNewer(_release(80), const InstalledApp(version: '1.79.0')),
        isTrue,
      );
      expect(
        isNewer(_release(80), const InstalledApp(version: '1.80.0')),
        isFalse,
      );
    });

    test('newestOf picks the highest build', () {
      expect(newestOf([_release(74), _release(80), _release(77)])!.build, 80);
      expect(newestOf(const []), isNull);
    });
  });

  group('mode', () {
    test('phones and builds without a feed check nothing', () async {
      for (final c in [
        container(os: null),
        container(os: UpdateOs.windows, withFeed: false),
        container(os: UpdateOs.macos, withNative: false),
      ]) {
        final controller = c.read(updateControllerProvider.notifier);
        expect(c.read(updateControllerProvider).mode, UpdateMode.none);
        await controller.start();
        await controller.runAutomaticCheck();
        expect(await controller.checkNow(), isA<UpToDate>());
        clock.advance(const Duration(days: 3));
        await pumpEventQueue();
      }
      expect(feed.calls, 0);
      expect(native.checks, 0);
    });

    test('macOS hands everything to Sparkle', () async {
      final c = container(os: UpdateOs.macos);
      final controller = c.read(updateControllerProvider.notifier);
      native.automatic = false;
      await controller.start();
      expect(c.read(updateControllerProvider).mode, UpdateMode.native);
      expect(c.read(updateControllerProvider).automatic, isFalse);

      await controller.setAutomatic(true);
      expect(native.set, [true]);
      expect(await controller.checkNow(), isA<UpdateCheckHandedOff>());
      expect(native.checks, 1);

      clock.advance(const Duration(days: 2));
      await pumpEventQueue();
      expect(feed.calls, 0);
      expect(c.read(updateControllerProvider).notice, isNull);
    });
  });

  group('feed mode', () {
    test('checks after the launch delay, then at most once a day', () async {
      feed.result = [_release(74)];
      final c = container(os: UpdateOs.linux);
      await c.read(updateControllerProvider.notifier).start();
      expect(feed.calls, 0);

      clock.advance(const Duration(seconds: 30));
      await pumpEventQueue();
      expect(feed.calls, 1);
      expect(feed.asked, [UpdateOs.linux]);
      expect(prefs.load().lastCheck, _now.add(const Duration(seconds: 30)));

      for (var hour = 0; hour < 23; hour++) {
        clock.advance(const Duration(hours: 1));
        await pumpEventQueue();
      }
      expect(feed.calls, 1);
      clock.advance(const Duration(hours: 1));
      await pumpEventQueue();
      expect(feed.calls, 2);
    });

    test('a recent check from an earlier launch is not repeated', () async {
      await prefs.save(
        UpdatePreferencesState(
          lastCheck: _now.subtract(const Duration(hours: 2)),
        ),
      );
      final c = container();
      await c.read(updateControllerProvider.notifier).start();
      clock.advance(const Duration(minutes: 1));
      await pumpEventQueue();
      expect(feed.calls, 0);
    });

    test('the off switch stops automatic checks but not manual ones', () async {
      feed.result = [_release(80)];
      final c = container();
      final controller = c.read(updateControllerProvider.notifier);
      await controller.start();
      await controller.setAutomatic(false);
      expect(prefs.load().automatic, isFalse);
      clock.advance(const Duration(days: 2));
      await pumpEventQueue();
      expect(feed.calls, 0);

      final result = await controller.checkNow();
      expect(result, isA<UpdateAvailable>());
      expect(feed.calls, 1);
      expect(c.read(updateControllerProvider).notice!.build, 80);
    });

    test('offers a newer build and says up to date otherwise', () async {
      final c = container();
      final controller = c.read(updateControllerProvider.notifier);
      feed.result = [_release(74), _release(70)];
      expect(await controller.checkNow(), isA<UpToDate>());
      expect(c.read(updateControllerProvider).notice, isNull);

      feed.result = [_release(74), _release(80)];
      final result = await controller.checkNow();
      expect((result as UpdateAvailable).release.build, 80);
      expect(c.read(updateControllerProvider).notice!.build, 80);
    });

    test(
      'a failed check reports the failure and records the attempt',
      () async {
        feed.error = Exception('offline');
        final c = container();
        final controller = c.read(updateControllerProvider.notifier);
        expect(await controller.checkNow(), isA<UpdateCheckFailed>());
        expect(c.read(updateControllerProvider).checking, isFalse);
        expect(prefs.load().lastCheck, _now);
      },
    );

    test('Skip this version silences that build only', () async {
      feed.result = [_release(80)];
      final c = container();
      final controller = c.read(updateControllerProvider.notifier);
      await controller.runAutomaticCheck();
      expect(c.read(updateControllerProvider).notice!.build, 80);

      await controller.skipNotice();
      expect(c.read(updateControllerProvider).notice, isNull);
      expect(prefs.load().skippedBuild, 80);

      clock.advance(const Duration(days: 1));
      await controller.runAutomaticCheck();
      expect(c.read(updateControllerProvider).notice, isNull);

      feed.result = [_release(81)];
      clock.advance(const Duration(days: 1));
      await controller.runAutomaticCheck();
      expect(c.read(updateControllerProvider).notice!.build, 81);
    });

    test('Later snoozes the notice for a day', () async {
      feed.result = [_release(80)];
      final c = container();
      final controller = c.read(updateControllerProvider.notifier);
      await controller.runAutomaticCheck();
      await controller.snoozeNotice();
      expect(prefs.load().snoozedUntil, _now.add(const Duration(days: 1)));

      // A manual check still shows it.
      await controller.checkNow();
      expect(c.read(updateControllerProvider).notice, isNotNull);
      controller.hideNotice();
      expect(c.read(updateControllerProvider).notice, isNull);

      clock.advance(const Duration(days: 1));
      await controller.runAutomaticCheck();
      expect(c.read(updateControllerProvider).notice!.build, 80);
    });

    test('Later returns at the next daily check, however late it is clicked',
        () async {
      feed.result = [_release(80)];
      final c = container();
      final controller = c.read(updateControllerProvider.notifier);
      await controller.runAutomaticCheck();
      clock.advance(const Duration(hours: 5));
      await controller.snoozeNotice();
      expect(prefs.load().snoozedUntil, _now.add(const Duration(days: 1)));

      clock.advance(const Duration(hours: 19));
      await controller.runAutomaticCheck();
      expect(c.read(updateControllerProvider).notice!.build, 80);
    });

    test('a critical release ignores skip and snooze', () async {
      await prefs.save(
        UpdatePreferencesState(
          skippedBuild: 80,
          snoozedUntil: _now.add(const Duration(days: 1)),
        ),
      );
      feed.result = [_release(80, critical: true)];
      final c = container();
      final controller = c.read(updateControllerProvider.notifier);
      await controller.runAutomaticCheck();
      expect(c.read(updateControllerProvider).notice!.critical, isTrue);

      await controller.skipNotice();
      await controller.snoozeNotice();
      controller.hideNotice();
      expect(c.read(updateControllerProvider).notice, isNotNull);
      expect(prefs.load().skippedBuild, 80);
    });

    test('turning automatic checks back on checks if one is due', () async {
      await prefs.save(const UpdatePreferencesState(automatic: false));
      feed.result = [_release(80)];
      final c = container();
      final controller = c.read(updateControllerProvider.notifier);
      await controller.start();
      expect(c.read(updateControllerProvider).automatic, isFalse);
      await controller.setAutomatic(true);
      await pumpEventQueue();
      expect(feed.calls, 1);
      expect(c.read(updateControllerProvider).notice, isNotNull);
    });
  });
}

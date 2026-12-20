import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_updates.dart';
import '../../core/clock.dart';

/// Who checks for updates on this platform.
enum UpdateMode {
  /// Phones (the stores update the app), or a build without a feed.
  none,

  /// Sparkle on macOS: it checks, shows and installs; Dart forwards settings.
  native,

  /// Windows and Linux: this controller reads the appcast and shows a notice.
  feed,
}

@immutable
class UpdateState {
  const UpdateState({
    required this.mode,
    this.loaded = false,
    this.automatic = true,
    this.checking = false,
    this.notice,
  });

  final UpdateMode mode;

  /// Whether [automatic] holds the saved value yet.
  final bool loaded;
  final bool automatic;
  final bool checking;

  /// The release the "new version available" notice offers (feed mode only).
  final AppRelease? notice;

  UpdateState copyWith({
    bool? loaded,
    bool? automatic,
    bool? checking,
    AppRelease? Function()? notice,
  }) => UpdateState(
    mode: mode,
    loaded: loaded ?? this.loaded,
    automatic: automatic ?? this.automatic,
    checking: checking ?? this.checking,
    notice: notice == null ? this.notice : notice(),
  );
}

/// What "Check for updates" found.
sealed class UpdateCheckResult {
  const UpdateCheckResult();
}

class UpToDate extends UpdateCheckResult {
  const UpToDate();
}

class UpdateAvailable extends UpdateCheckResult {
  const UpdateAvailable(this.release);
  final AppRelease release;
}

class UpdateCheckFailed extends UpdateCheckResult {
  const UpdateCheckFailed(this.error);
  final Object error;
}

/// Sparkle took over and shows the result itself.
class UpdateCheckHandedOff extends UpdateCheckResult {
  const UpdateCheckHandedOff();
}

/// Automatic and manual desktop update checks.
///
/// In feed mode it checks at most once a day: [startupDelay] after [start],
/// then looks again every [tickInterval] whether a day has passed since the
/// last check (so a computer that slept still checks soon after it wakes).
class UpdateController extends StateNotifier<UpdateState> {
  UpdateController({
    required UpdateMode mode,
    required this.os,
    required this.clock,
    required this.preferences,
    required this.installedApp,
    this.feed,
    this.native,
    this.startupDelay = const Duration(seconds: 30),
    this.tickInterval = const Duration(hours: 1),
  }) : super(UpdateState(mode: mode));

  final UpdateOs? os;
  final Clock clock;
  final UpdatePreferences preferences;
  final Future<InstalledApp> Function() installedApp;
  final UpdateFeed? feed;
  final NativeUpdater? native;
  final Duration startupDelay;
  final Duration tickInterval;

  static const checkInterval = Duration(days: 1);
  static const snoozeFor = Duration(days: 1);

  bool _started = false;
  void Function()? _cancelTimer;
  Future<UpdateCheckResult>? _running;

  /// Loads the saved switch and, in feed mode, schedules automatic checks.
  /// Safe to call more than once.
  Future<void> start() async {
    if (_started || state.mode == UpdateMode.none) return;
    _started = true;
    // Widgets call this from initState; change state only after the build.
    await Future<void>.value();
    if (!mounted) return;
    await _load();
    if (state.mode == UpdateMode.feed && mounted) {
      _schedule(startupDelay);
    }
  }

  Future<void> _load() async {
    bool automatic;
    if (state.mode == UpdateMode.native) {
      try {
        automatic = await native!.getAutomaticChecks();
      } catch (error) {
        debugPrint('[updates] Sparkle settings unavailable: $error');
        automatic = state.automatic;
      }
    } else {
      automatic = preferences.load().automatic;
    }
    if (mounted) state = state.copyWith(loaded: true, automatic: automatic);
  }

  void _schedule(Duration after) {
    _cancelTimer?.call();
    _cancelTimer = clock.scheduleAt(clock.now().add(after), () {
      if (!mounted) return;
      _schedule(tickInterval);
      unawaited(runAutomaticCheck());
    });
  }

  /// Checks if automatic checks are on and the last was a day ago or more.
  @visibleForTesting
  Future<void> runAutomaticCheck() async {
    if (state.mode != UpdateMode.feed) return;
    final saved = preferences.load();
    if (!saved.automatic) return;
    final last = saved.lastCheck;
    if (last != null && clock.now().difference(last) < checkInterval) return;
    await _check(manual: false);
  }

  /// "Check for updates": checks now, whatever the switch and the last check.
  Future<UpdateCheckResult> checkNow() async {
    switch (state.mode) {
      case UpdateMode.none:
        return const UpToDate();
      case UpdateMode.native:
        try {
          await native!.checkNow();
          return const UpdateCheckHandedOff();
        } catch (error) {
          return UpdateCheckFailed(error);
        }
      case UpdateMode.feed:
        return _check(manual: true);
    }
  }

  Future<UpdateCheckResult> _check({required bool manual}) {
    // One request at a time; a manual check during an automatic one shares it
    // but still shows what it found.
    final running = _running;
    if (running != null) {
      return manual
          ? running.then((result) {
              if (result is UpdateAvailable && mounted) {
                state = state.copyWith(notice: () => result.release);
              }
              return result;
            })
          : running;
    }
    final check = _fetch(manual: manual);
    _running = check;
    return check.whenComplete(() => _running = null);
  }

  Future<UpdateCheckResult> _fetch({required bool manual}) async {
    if (mounted) state = state.copyWith(checking: true);
    final now = clock.now();
    UpdateCheckResult result;
    try {
      final releases = await feed!.releases(os!);
      final installed = await installedApp();
      final newest = newestOf(releases);
      result = newest != null && isNewer(newest, installed)
          ? UpdateAvailable(newest)
          : const UpToDate();
    } catch (error) {
      debugPrint('[updates] Check failed: $error');
      result = UpdateCheckFailed(error);
    }
    var saved = preferences.load();
    // Recorded even when the check failed, so a feed that is down is not
    // asked again before tomorrow.
    saved = saved.copyWith(lastCheck: now);
    try {
      await preferences.save(saved);
    } catch (error) {
      debugPrint('[updates] Could not save the last check: $error');
    }
    if (!mounted) return result;
    final notice = switch (result) {
      UpdateAvailable(:final release)
          when manual || shouldNotify(release, saved, now) =>
        release,
      // Nothing newer: an older notice no longer applies.
      UpToDate() => null,
      _ => state.notice,
    };
    state = state.copyWith(checking: false, notice: () => notice);
    return result;
  }

  /// The Settings switch.
  Future<void> setAutomatic(bool enabled) async {
    if (state.mode == UpdateMode.none) return;
    final previous = state.automatic;
    state = state.copyWith(automatic: enabled);
    try {
      if (state.mode == UpdateMode.native) {
        await native!.setAutomaticChecks(enabled);
      } else {
        await preferences.save(preferences.load().copyWith(automatic: enabled));
      }
    } catch (error) {
      debugPrint('[updates] Could not save the switch: $error');
      if (mounted) state = state.copyWith(automatic: previous);
      return;
    }
    if (enabled && state.mode == UpdateMode.feed) {
      unawaited(runAutomaticCheck());
    }
  }

  /// "Skip this version": no automatic notice for this build again.
  Future<void> skipNotice() async {
    final release = state.notice;
    if (release == null || release.critical) return;
    state = state.copyWith(notice: () => null);
    await preferences.save(
      preferences.load().copyWith(skippedBuild: release.build),
    );
  }

  /// "Later": no automatic notice until the next daily check.
  Future<void> snoozeNotice() async {
    final release = state.notice;
    if (release == null || release.critical) return;
    state = state.copyWith(notice: () => null);
    final saved = preferences.load();
    // End the snooze at the next daily check. Counting a full day from the
    // click would outlast it, and that check would be suppressed too.
    final now = clock.now();
    final nextCheck = saved.lastCheck?.add(checkInterval);
    await preferences.save(
      saved.copyWith(
        snoozedUntil: nextCheck != null && nextCheck.isAfter(now)
            ? nextCheck
            : now.add(snoozeFor),
      ),
    );
  }

  /// After Download: the notice has done its job for this session. A critical
  /// notice stays until the update is installed.
  void hideNotice() {
    if (state.notice?.critical ?? true) return;
    state = state.copyWith(notice: () => null);
  }

  @override
  void dispose() {
    _cancelTimer?.call();
    super.dispose();
  }
}

/// The highest build among [releases].
AppRelease? newestOf(Iterable<AppRelease> releases) {
  AppRelease? newest;
  for (final release in releases) {
    if (newest == null || release.build > newest.build) newest = release;
  }
  return newest;
}

/// Whether [release] is newer than [installed]: by build number, or by
/// version where the platform reports no build.
bool isNewer(AppRelease release, InstalledApp installed) {
  final build = installed.build;
  if (build != null) return release.build > build;
  return compareVersions(release.version, installed.version) > 0;
}

/// Compares dotted versions numerically (`1.0.10` > `1.0.9`); a missing or
/// unreadable part counts as 0.
int compareVersions(String a, String b) {
  List<int> parts(String v) => [
    for (final part in v.split('+').first.split('.'))
      int.tryParse(part.trim()) ?? 0,
  ];
  final left = parts(a);
  final right = parts(b);
  for (var i = 0; i < left.length || i < right.length; i++) {
    final l = i < left.length ? left[i] : 0;
    final r = i < right.length ? right[i] : 0;
    if (l != r) return l.compareTo(r);
  }
  return 0;
}

/// Whether an automatic check shows [release]: always when critical,
/// otherwise unless skipped or snoozed.
bool shouldNotify(
  AppRelease release,
  UpdatePreferencesState saved,
  DateTime now,
) {
  if (release.critical) return true;
  if (saved.skippedBuild == release.build) return false;
  final snoozed = saved.snoozedUntil;
  return snoozed == null || !now.isBefore(snoozed);
}

final updateControllerProvider =
    StateNotifierProvider<UpdateController, UpdateState>((ref) {
      final os = ref.watch(updateOsProvider);
      final feed = ref.watch(updateFeedProvider);
      final native = ref.watch(nativeUpdaterProvider);
      final mode = switch (os) {
        UpdateOs.macos when native != null => UpdateMode.native,
        UpdateOs.windows || UpdateOs.linux when feed != null => UpdateMode.feed,
        _ => UpdateMode.none,
      };
      return UpdateController(
        mode: mode,
        os: os,
        clock: ref.watch(clockProvider),
        preferences: ref.watch(updatePreferencesProvider),
        installedApp: ref.watch(installedAppProvider),
        feed: feed,
        native: native,
      );
    });

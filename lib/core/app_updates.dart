import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Desktop update checking. One Sparkle-format appcast at
/// [appcastUrl] lists every desktop release; binaries live on GitHub.
///
/// - macOS: Sparkle does the whole update ([NativeUpdater]); Dart only
///   forwards the Settings switch and "Check for updates".
/// - Windows and Linux: [UpdateFeed] reads the appcast and the app shows a
///   "new version available" notice that opens the download.
/// - iOS and Android: nothing; the stores update the app.

/// The update feed. Fetched with no identifiers and no query string.
final appcastUrl = Uri.parse('https://trayzero.app/updates/appcast.xml');

/// Where a release is downloaded or explained when the feed names no notes.
final desktopDownloadPage = Uri.parse('https://trayzero.app/download');

/// The desktop systems the feed has releases for (`sparkle:os`).
enum UpdateOs {
  macos,
  windows,
  linux;

  /// The system Trayzero runs on, or null where stores do the updating.
  static UpdateOs? forPlatform(TargetPlatform platform) => switch (platform) {
    TargetPlatform.macOS => UpdateOs.macos,
    TargetPlatform.windows => UpdateOs.windows,
    TargetPlatform.linux => UpdateOs.linux,
    _ => null,
  };
}

/// Packages managed outside the Ubuntu installer use the release notes
/// for upgrade instructions instead of offering the appcast's .deb.
final packageManagedUpdatesProvider = Provider<bool>((ref) => false);

/// One release for one system, as the appcast lists it.
@immutable
class AppRelease {
  const AppRelease({
    required this.version,
    required this.build,
    required this.downloadUrl,
    this.releaseNotesUrl,
    this.critical = false,
  });

  /// x.y.z (`sparkle:shortVersionString`).
  final String version;

  /// The build number (`sparkle:version`), the +N of the pubspec version.
  final int build;
  final Uri downloadUrl;
  final Uri? releaseNotesUrl;

  /// Shown so that it cannot be skipped or put off.
  final bool critical;

  @override
  bool operator ==(Object other) =>
      other is AppRelease &&
      other.version == version &&
      other.build == build &&
      other.downloadUrl == downloadUrl &&
      other.releaseNotesUrl == releaseNotesUrl &&
      other.critical == critical;

  @override
  int get hashCode =>
      Object.hash(version, build, downloadUrl, releaseNotesUrl, critical);

  @override
  String toString() => 'AppRelease($version+$build, critical: $critical)';
}

/// Reads the published releases for one system. Throws when the feed cannot
/// be fetched or read at all; skips single items it cannot read.
abstract interface class UpdateFeed {
  Future<List<AppRelease>> releases(UpdateOs os);
}

/// Sparkle on macOS, over the `app.trayzero/updates` channel.
abstract interface class NativeUpdater {
  Future<bool> getAutomaticChecks();
  Future<void> setAutomaticChecks(bool enabled);

  /// Sparkle shows its own window with the result.
  Future<void> checkNow();
}

/// The running app's version.
@immutable
class InstalledApp {
  const InstalledApp({required this.version, this.build});

  /// x.y.z
  final String version;

  /// Null when the platform reports no readable build number.
  final int? build;
}

/// What the update checker remembers between launches (Windows and Linux).
@immutable
class UpdatePreferencesState {
  const UpdatePreferencesState({
    this.automatic = true,
    this.lastCheck,
    this.skippedBuild,
    this.snoozedUntil,
  });

  /// Automatic checks are on unless the person turned them off.
  final bool automatic;
  final DateTime? lastCheck;

  /// "Skip this version": no automatic notice for this build.
  final int? skippedBuild;

  /// "Remind me later": no automatic notice before this time.
  final DateTime? snoozedUntil;

  UpdatePreferencesState copyWith({
    bool? automatic,
    DateTime? lastCheck,
    int? skippedBuild,
    DateTime? snoozedUntil,
  }) => UpdatePreferencesState(
    automatic: automatic ?? this.automatic,
    lastCheck: lastCheck ?? this.lastCheck,
    skippedBuild: skippedBuild ?? this.skippedBuild,
    snoozedUntil: snoozedUntil ?? this.snoozedUntil,
  );
}

abstract interface class UpdatePreferences {
  UpdatePreferencesState load();
  Future<void> save(UpdatePreferencesState state);
}

/// Default for tests and previews; `main()` overrides it with the
/// SharedPreferences-backed store.
class InMemoryUpdatePreferences implements UpdatePreferences {
  InMemoryUpdatePreferences([this._state = const UpdatePreferencesState()]);
  UpdatePreferencesState _state;
  @override
  UpdatePreferencesState load() => _state;
  @override
  Future<void> save(UpdatePreferencesState state) async => _state = state;
}

/// The system to check for, from the running platform. Null on phones.
final updateOsProvider = Provider<UpdateOs?>(
  (ref) => kIsWeb ? null : UpdateOs.forPlatform(defaultTargetPlatform),
);

/// Null until the app wires the real feed, so tests never reach the network
/// and the checker stays off unless a test opts in.
final updateFeedProvider = Provider<UpdateFeed?>((ref) => null);

/// Null until the macOS app wires Sparkle (see [updateFeedProvider]).
final nativeUpdaterProvider = Provider<NativeUpdater?>((ref) => null);

final updatePreferencesProvider = Provider<UpdatePreferences>(
  (ref) => InMemoryUpdatePreferences(),
);

/// Reads the running app's version.
final installedAppProvider = Provider<Future<InstalledApp> Function()>(
  (ref) =>
      () async => const InstalledApp(version: '0.0.0'),
);

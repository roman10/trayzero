import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'appearance_preferences.dart';

class AppIconState {
  const AppIconState({
    required this.supported,
    this.followsSystem = false,
    this.palette = AppPalette.amber,
  });
  final bool supported;
  final bool followsSystem;
  final AppPalette palette;
}

/// Icon selection is independent of app color and excluded from task backups.
/// Mobile reads OS state. macOS restores a process-local Dock override.
abstract class AppIconGateway {
  Future<AppIconState> load();
  Future<AppIconState> setIcon(AppPalette palette);
}

abstract class DockIconGateway implements AppIconGateway {
  Future<AppIconState> resetDockIcon();
  Future<bool> copyIconAndOpenFinder();
}

class UnsupportedAppIconGateway implements AppIconGateway {
  const UnsupportedAppIconGateway();
  @override
  Future<AppIconState> load() async => const AppIconState(supported: false);
  @override
  Future<AppIconState> setIcon(AppPalette palette) async => load();
}

final appIconGatewayProvider = Provider<AppIconGateway>(
  (ref) => const UnsupportedAppIconGateway(),
);

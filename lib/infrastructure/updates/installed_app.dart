import 'dart:io';

import 'package:package_info_plus/package_info_plus.dart';

import '../../core/app_updates.dart';

/// Only the Arch recipe installs this marker alongside the executable.
bool isArchPackage() =>
    Platform.isLinux &&
    File.fromUri(
      File(Platform.resolvedExecutable).uri.resolve('.arch-package'),
    ).existsSync();

/// The running app's version and build (Windows reads them from the
/// executable's `1.2.3+45` product version, Linux from `version.json`).
Future<InstalledApp> readInstalledApp() async {
  final info = await PackageInfo.fromPlatform();
  return InstalledApp(
    version: info.version,
    build: int.tryParse(info.buildNumber.trim()),
  );
}

import 'package:package_info_plus/package_info_plus.dart';

import '../../core/app_updates.dart';

/// The running app's version and build (Windows reads them from the
/// executable's `1.2.3+45` product version, Linux from `version.json`).
Future<InstalledApp> readInstalledApp() async {
  final info = await PackageInfo.fromPlatform();
  return InstalledApp(
    version: info.version,
    build: int.tryParse(info.buildNumber.trim()),
  );
}

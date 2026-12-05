import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<Directory> getAppDataDirectory() {
  if (Platform.isMacOS || Platform.isWindows || Platform.isLinux) {
    return getApplicationSupportDirectory();
  }
  return getApplicationDocumentsDirectory();
}

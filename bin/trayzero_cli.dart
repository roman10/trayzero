import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cleartray/cli/app_connection.dart';
import 'package:cleartray/cli/trayzero_cli.dart';

/// The `trayzero` command (ADR 0028). The Linux build compiles it to
/// `trayzero-cli` beside the app, which runs it when given arguments. On macOS
/// it is in the app's `Contents/Helpers`, started by `trayzero` there.
Future<void> main(List<String> args) async {
  final folder = File(Platform.resolvedExecutable).parent.path;
  // A Dev or QA build names its helper apart (desktop/app_identity.cmake).
  final testHelper = File('$folder/trayzero-mcp-qa');
  final helper = testHelper.existsSync()
      ? testHelper.path
      : '$folder/trayzero-mcp';
  final version = _version(folder);
  final env = Platform.environment;

  // A reader such as `head` may stop before the end; that is not a failure.
  unawaited(stdout.done.catchError((Object _) => exit(CliExit.ok)));

  final int code;
  try {
    code = await TrayzeroCli(
      connect: () => McpTrayzeroApp.start(helper, version: version),
      out: stdout,
      err: stderr,
      version: version,
      color:
          stdout.hasTerminal &&
          (env['NO_COLOR'] ?? '').isEmpty &&
          env['TERM'] != 'dumb',
    ).run(args);
    await stdout.flush();
    await stderr.flush();
  } on FileSystemException {
    // The same, met while writing: nothing else here writes to a file.
    exit(CliExit.ok);
  }
  // At once: the helper may take a moment to end.
  exit(code);
}

/// The version of the app in [folder]. The macOS build compiles it in; on
/// Linux Flutter writes it into the app's assets.
String _version(String folder) {
  const built = String.fromEnvironment('TRAYZERO_VERSION');
  if (built.isNotEmpty) return built;
  try {
    final file = File('$folder/data/flutter_assets/version.json');
    final info = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    return '${info['version']}+${info['build_number']}';
  } on Exception {
    return 'unknown';
  }
}

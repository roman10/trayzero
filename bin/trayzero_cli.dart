import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cleartray/cli/app_connection.dart';
import 'package:cleartray/cli/trayzero_cli.dart';

/// The `trayzero` command (ADR 0028). The Linux build compiles it to
/// `trayzero-cli` beside the app, which runs it when given arguments.
Future<void> main(List<String> args) async {
  final folder = File(Platform.resolvedExecutable).parent.path;
  final version = _version(folder);
  final env = Platform.environment;

  // A reader such as `head` may stop before the end; that is not a failure.
  unawaited(stdout.done.catchError((Object _) => exit(CliExit.ok)));

  final code = await TrayzeroCli(
    connect: () =>
        McpTrayzeroApp.start('$folder/trayzero-mcp', version: version),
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
  // At once: the helper may take a moment to end.
  exit(code);
}

/// The version of the app in [folder], which Flutter writes into its assets.
String _version(String folder) {
  try {
    final file = File('$folder/data/flutter_assets/version.json');
    final info = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    return '${info['version']}+${info['build_number']}';
  } on Exception {
    return 'unknown';
  }
}

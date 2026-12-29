import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';

// What each AI app needs to start the `trayzero-mcp` helper (ADR 0023 §2),
// built from the helper's path in the running app.

/// Dev and QA builds name their helper apart, so that connecting one does not
/// replace the everyday server.
String _serverName(String helper) =>
    RegExp(r'[/\\]trayzero-mcp-qa(\.exe)?$').hasMatch(helper)
    ? 'trayzero_qa'
    : 'trayzero';

/// A command line the person may paste into.
enum SetupShell {
  /// sh, bash, zsh and fish.
  posix('Terminal'),
  powerShell('PowerShell'),
  commandPrompt('cmd');

  const SetupShell(this.label);

  /// Names the shell where a platform needs more than one command.
  final String label;

  static List<SetupShell> of(TargetPlatform platform) =>
      platform == TargetPlatform.windows
      ? const [powerShell, commandPrompt]
      : const [posix];

  /// [path] as one argument, whatever characters it has.
  String quote(String path) => switch (this) {
    posix => "'${path.replaceAll("'", r"'\''")}'",
    // Double quotes when nothing in them is special, so that PowerShell and
    // cmd share one command. PowerShell also reads typographic quotes as
    // quotes.
    powerShell when !path.contains(RegExp('[\$`“-„]')) => '"$path"',
    powerShell =>
      "'${path.replaceAllMapped(RegExp("['‘-‛]"), (m) => '${m[0]}${m[0]}')}'",
    // A Windows path cannot contain a double quote. `%NAME%` cannot be
    // escaped at the prompt, and stays as it is unless NAME is a variable.
    commandPrompt => '"$path"',
  };

  /// `--`, which ends the app's own options. npm installs `claude` and
  /// `codex` as PowerShell scripts, and PowerShell drops a bare `--` before a
  /// script sees it; a quoted one gets through. cmd passes on either.
  String get _endOfOptions => this == posix ? '--' : '"--"';
}

String claudeCodeCommand(String helper, SetupShell shell) =>
    'claude mcp add --scope user ${_serverName(helper)} '
    '${shell._endOfOptions} ${shell.quote(helper)}';

String codexCommand(String helper, SetupShell shell) =>
    'codex mcp add ${_serverName(helper)} '
    '${shell._endOfOptions} ${shell.quote(helper)}';

/// The `mcpServers` entry that apps with a JSON settings file read.
String mcpServersJson(String helper) =>
    const JsonEncoder.withIndent('  ').convert({
      'mcpServers': {
        _serverName(helper): {'command': helper},
      },
    });

/// Cursor's documented install link: the server's `mcp.json` entry as base64
/// JSON. Cursor is now called Grok Build and keeps the `cursor:` scheme.
/// https://docs.grok.com/build/agents-window/mcp/install-links
Uri cursorInstallLink(String helper) {
  final json = jsonEncode({
    'type': 'stdio',
    'command': helper,
    'args': const <String>[],
  });
  // ASCII only: the documented `btoa` encoding has no UTF-8 step, so a reader
  // may take the bytes for Latin-1. JSON escapes read the same either way.
  final config = json.replaceAllMapped(
    RegExp(r'[^\x00-\x7F]'),
    (m) => '\\u${m[0]!.codeUnitAt(0).toRadixString(16).padLeft(4, '0')}',
  );
  return Uri(
    scheme: 'cursor',
    host: 'anysphere.cursor-deeplink',
    path: '/mcp/install',
    queryParameters: {
      'name': _serverName(helper),
      'config': base64Encode(ascii.encode(config)),
    },
  );
}

const claudeDesktopBundleName = 'Trayzero.mcpb';

/// Claude Desktop installs MCP bundles on macOS and Windows.
/// https://claude.com/docs/connectors/building/mcpb
bool claudeDesktopTakesBundles(TargetPlatform platform) =>
    platform == TargetPlatform.macOS || platform == TargetPlatform.windows;

/// Relative to the bundle, and required. The helper cannot be copied here: it
/// finds Trayzero by its own location. Claude Desktop runs `mcp_config`.
const _entryPoint = 'server/README.txt';

/// The `manifest.json` of Trayzero's MCP bundle, spec 0.3.
/// https://github.com/modelcontextprotocol/mcpb/blob/main/MANIFEST.md
Map<String, Object?> claudeDesktopManifest({
  required String helper,
  required String version,
  required TargetPlatform platform,
}) => {
  'manifest_version': '0.3',
  'name': _serverName(helper),
  'display_name': _serverName(helper) == 'trayzero'
      ? 'Trayzero'
      : 'Trayzero QA',
  'version': version,
  'description':
      'Read your Trayzero lists, capture to your Inbox, and suggest changes '
      'you review first.',
  'long_description':
      'Connects Claude to the Trayzero app on this computer. Trayzero asks '
      'you to allow Claude the first time, and you choose its access there. '
      'What Claude reads goes to Anthropic.',
  'author': {'name': 'Trayzero', 'url': 'https://trayzero.app'},
  'homepage': 'https://trayzero.app',
  'icon': 'icon.png',
  'server': {
    'type': 'binary',
    'entry_point': _entryPoint,
    'mcp_config': {'command': helper, 'args': const <String>[]},
  },
  'tools_generated': true,
  'privacy_policies': ['https://trayzero.app/privacy'],
  'compatibility': {
    'platforms': [platform == TargetPlatform.windows ? 'win32' : 'darwin'],
  },
};

/// Trayzero's MCP bundle: a zip with the manifest, [icon] (PNG) and a note in
/// place of a server, which is the helper installed with Trayzero.
Uint8List claudeDesktopBundle({
  required String helper,
  required String version,
  required TargetPlatform platform,
  required Uint8List icon,
}) {
  final manifest = const JsonEncoder.withIndent('  ').convert(
    claudeDesktopManifest(helper: helper, version: version, platform: platform),
  );
  final note =
      'This extension runs the trayzero-mcp helper installed with Trayzero:\n'
      '\n$helper\n\n'
      'If you move Trayzero, install the extension again from its AI '
      'assistants settings.\n';
  return ZipEncoder().encodeBytes(
    Archive()
      ..add(ArchiveFile.bytes('manifest.json', utf8.encode(manifest)))
      ..add(ArchiveFile.bytes('icon.png', icon))
      ..add(ArchiveFile.bytes(_entryPoint, utf8.encode(note))),
  );
}

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:cleartray/application/assistant/assistant_setup.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

const _installed = '/Applications/Trayzero.app/Contents/Helpers/trayzero-mcp';
const _windows = r'C:\Program Files\Trayzero\trayzero-mcp.exe';

/// Paths that break naive quoting or encoding.
const _awkward = [
  _installed,
  _windows,
  '/Users/jo/My Apps/Trayzero.app/Contents/Helpers/trayzero-mcp',
  "/Users/jo/Jo's apps/trayzero-mcp",
  '/Users/jo/"quoted"/trayzero-mcp',
  r'/Users/jo/back\slash/trayzero-mcp',
  r'/Users/jo/$HOME `id` $(id) !! * & ; #/trayzero-mcp',
  '/Users/jo/Café 应用 🗂️/trayzero-mcp',
  '/Users/jo/a+b=c?d%20e/trayzero-mcp',
];

void main() {
  test('Windows and Linux test builds register separately', () {
    for (final helper in [
      '/home/jo/bundle/trayzero-mcp-qa',
      r'C:\src\Debug\trayzero-mcp-qa.exe',
    ]) {
      expect(jsonDecode(mcpServersJson(helper))['mcpServers'].keys, [
        'trayzero_qa',
      ], reason: helper);
    }
    for (final helper in ['/opt/trayzero/trayzero-mcp', _windows]) {
      expect(jsonDecode(mcpServersJson(helper))['mcpServers'].keys, [
        'trayzero',
      ], reason: helper);
    }
  });

  test('macOS QA setup keeps the everyday server registration intact', () {
    const qa = '/tmp/Trayzero.app/Contents/Helpers/trayzero-mcp-qa';
    expect(
      codexCommand(qa, SetupShell.posix),
      "codex mcp add trayzero_qa -- '$qa'",
    );
    expect(
      claudeCodeCommand(qa, SetupShell.posix),
      contains('user trayzero_qa '),
    );
    expect(jsonDecode(mcpServersJson(qa))['mcpServers'].keys, ['trayzero_qa']);
    expect(cursorInstallLink(qa).queryParameters['name'], 'trayzero_qa');
    final manifest = claudeDesktopManifest(
      helper: qa,
      version: '1',
      platform: TargetPlatform.macOS,
    );
    expect(manifest['name'], 'trayzero_qa');
    expect(manifest['display_name'], 'Trayzero QA');
  });

  group('quoting', () {
    test('a POSIX shell reads each path back as one argument', () {
      for (final path in _awkward) {
        final out = Process.runSync('/bin/sh', [
          '-c',
          'printf "%s|" ${SetupShell.posix.quote(path)}',
        ], stdoutEncoding: utf8);
        expect(out.stdout, '$path|');
      }
    }, skip: Platform.isWindows);

    test('each platform offers its own shells', () {
      expect(SetupShell.of(TargetPlatform.macOS), [SetupShell.posix]);
      expect(SetupShell.of(TargetPlatform.linux), [SetupShell.posix]);
      expect(SetupShell.of(TargetPlatform.windows), [
        SetupShell.powerShell,
        SetupShell.commandPrompt,
      ]);
    });

    test('PowerShell and cmd agree on an ordinary path', () {
      for (final path in [_windows, r"C:\Users\Jo's\Café\trayzero-mcp.exe"]) {
        expect(SetupShell.powerShell.quote(path), '"$path"');
        expect(SetupShell.commandPrompt.quote(path), '"$path"');
      }
    });

    test('PowerShell expands nothing in a path', () {
      expect(
        SetupShell.powerShell.quote(r"C:\Jo's $env:X `n\t.exe"),
        r"'C:\Jo''s $env:X `n\t.exe'",
      );
      // Typographic quotes end a string in PowerShell too.
      expect(
        SetupShell.powerShell.quote('C:\\\u201CJo\u2019s\u201D\\t.exe'),
        "'C:\\\u201CJo\u2019\u2019s\u201D\\t.exe'",
      );
    });
  });

  test('commands keep -- before the path, quoted on Windows', () {
    expect(
      claudeCodeCommand(_installed, SetupShell.posix),
      "claude mcp add --scope user trayzero -- '$_installed'",
    );
    expect(
      codexCommand(_installed, SetupShell.posix),
      "codex mcp add trayzero -- '$_installed'",
    );
    for (final shell in SetupShell.of(TargetPlatform.windows)) {
      expect(
        claudeCodeCommand(_windows, shell),
        'claude mcp add --scope user trayzero "--" "$_windows"',
      );
      expect(
        codexCommand(_windows, shell),
        'codex mcp add trayzero "--" "$_windows"',
      );
    }
  });

  test('the JSON entry carries the path exactly', () {
    for (final path in _awkward) {
      expect(jsonDecode(mcpServersJson(path)), {
        'mcpServers': {
          'trayzero': {'command': path},
        },
      });
    }
  });

  test('the Cursor link decodes back to the same config', () {
    for (final path in _awkward) {
      final link = cursorInstallLink(path).toString();
      expect(
        link,
        startsWith(
          'cursor://anysphere.cursor-deeplink/mcp/install'
          '?name=trayzero&config=',
        ),
      );
      // `+`, `/` and `=` are escaped, so no reader takes `+` for a space.
      final raw = link.split('config=').last;
      expect(raw, matches(RegExp(r'^[A-Za-z0-9%]+$')));
      final bytes = base64Decode(Uri.decodeComponent(raw));
      for (final text in [utf8.decode(bytes), latin1.decode(bytes)]) {
        expect(jsonDecode(text), {
          'type': 'stdio',
          'command': path,
          'args': <String>[],
        });
      }
    }
  });

  group('Claude Desktop bundle', () {
    final icon = File('assets/icon/trayzero-1024.png').readAsBytesSync();

    Map<String, Uint8List> unzip(
      String helper, [
      TargetPlatform platform = TargetPlatform.macOS,
    ]) => {
      for (final file in ZipDecoder().decodeBytes(
        claudeDesktopBundle(
          helper: helper,
          version: '1.2.3',
          platform: platform,
          icon: icon,
        ),
        verify: true,
      ))
        file.name: file.readBytes()!,
    };

    test('holds the manifest and the files it names, not the helper', () {
      final files = unzip(_installed);
      expect(files.keys, ['manifest.json', 'icon.png', 'server/README.txt']);
      expect(files['icon.png'], icon);
      expect(utf8.decode(files['server/README.txt']!), contains(_installed));

      final manifest = jsonDecode(utf8.decode(files['manifest.json']!)) as Map;
      // Required by spec 0.3.
      expect(manifest['manifest_version'], '0.3');
      expect(manifest['name'], 'trayzero');
      expect(manifest['version'], '1.2.3');
      expect(manifest['description'], isNotEmpty);
      expect(manifest['author'], containsPair('name', 'Trayzero'));
      expect(files, contains(manifest['icon']));
      final server = manifest['server'] as Map;
      expect(server['type'], 'binary');
      expect(files, contains(server['entry_point']));
      expect(server['mcp_config'], {'command': _installed, 'args': isEmpty});
      expect(manifest['compatibility'], {
        'platforms': ['darwin'],
      });
    });

    test('runs the helper at its exact path', () {
      for (final path in _awkward) {
        final manifest =
            jsonDecode(utf8.decode(unzip(path)['manifest.json']!)) as Map;
        expect(
          ((manifest['server'] as Map)['mcp_config'] as Map)['command'],
          path,
        );
      }
    });

    test('is for the computer it was made on', () {
      final manifest =
          jsonDecode(
                utf8.decode(
                  unzip(_windows, TargetPlatform.windows)['manifest.json']!,
                ),
              )
              as Map;
      expect(manifest['compatibility'], {
        'platforms': ['win32'],
      });
      expect(claudeDesktopTakesBundles(TargetPlatform.macOS), isTrue);
      expect(claudeDesktopTakesBundles(TargetPlatform.windows), isTrue);
      expect(claudeDesktopTakesBundles(TargetPlatform.linux), isFalse);
    });
  });
}

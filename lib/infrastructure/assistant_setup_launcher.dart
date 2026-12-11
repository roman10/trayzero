import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:file_selector_windows/file_selector_windows.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../application/assistant/assistant_setup.dart';

final assistantSetupLauncherProvider = Provider<AssistantSetupLauncher>(
  (_) => const AssistantSetupLauncher(),
);

/// Hands a setup to the AI app it is for (ADR 0023 §2).
class AssistantSetupLauncher {
  const AssistantSetupLauncher();

  static const _channel = MethodChannel('app.trayzero/assistant_setup');

  /// Windows has no reliable lookup, so there opening the file tells.
  Future<bool> claudeDesktopInstalled() async =>
      !Platform.isMacOS ||
      await _channel.invokeMethod<bool>('claudeDesktopInstalled') == true;

  /// Saves [bundle] where the person chooses; null if they cancel.
  ///
  /// The macOS sandbox lets the app write freely only in its own container,
  /// which macOS keeps other apps from reading without a prompt.
  Future<String?> saveBundle(Uint8List bundle, {required String title}) async {
    var path = Platform.isWindows
        ? await FileSelectorWindows().getSavePath(
            suggestedName: claudeDesktopBundleName,
          )
        : await FilePicker.saveFile(
            dialogTitle: title,
            fileName: claudeDesktopBundleName,
            type: FileType.custom,
            allowedExtensions: const ['mcpb'],
            lockParentWindow: true,
          );
    if (path == null) return null;
    // The Windows dialog keeps a name typed without the extension Claude
    // Desktop goes by.
    if (Platform.isWindows && !path.toLowerCase().endsWith('.mcpb')) {
      path = '$path.mcpb';
    }
    await File(path).writeAsBytes(bundle, flush: true);
    return path;
  }

  /// Whether Claude Desktop took the saved bundle.
  Future<bool> openInClaudeDesktop(String path) async => Platform.isMacOS
      ? await _channel.invokeMethod<bool>('openInClaudeDesktop', path) == true
      : await launchUrl(Uri.file(path));

  /// Opens an install [link]; false when no app handles it.
  Future<bool> openLink(Uri link) async =>
      await canLaunchUrl(link) &&
      await launchUrl(link, mode: LaunchMode.externalApplication);
}

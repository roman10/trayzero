import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform_capabilities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../capture/menu_bar_capture.dart';
import 'settings_tiles.dart';

/// Settings for capture from anywhere (ADR 0024): the menu-bar icon and the
/// global capture shortcut. macOS only.
class MenuBarCaptureSettingsGroup extends ConsumerWidget {
  const MenuBarCaptureSettingsGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isDesktop || defaultTargetPlatform != TargetPlatform.macOS) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(menuBarCaptureProvider);
    final registered = ref.watch(captureHotkeyRegisteredProvider);
    final controller = ref.read(menuBarCaptureProvider.notifier);
    final shortcut = settings.hotkey.label(l10n);
    return SettingsGroup(
      label: l10n.quickCaptureSettingsGroup,
      children: [
        SettingsSwitchRow(
          icon: Icons.inbox_outlined,
          title: l10n.showInMenuBar,
          subtitle: l10n.showInMenuBarDescription,
          value: settings.showInMenuBar,
          onChanged: controller.setShowInMenuBar,
        ),
        SettingsSwitchRow(
          icon: Icons.keyboard_command_key,
          title: l10n.captureShortcut,
          subtitle: settings.hotkeyEnabled && registered == false
              ? l10n.captureShortcutUnavailable(shortcut)
              : l10n.captureShortcutDescription(shortcut),
          value: settings.hotkeyEnabled,
          onChanged: controller.setHotkeyEnabled,
        ),
        if (settings.hotkeyEnabled)
          SettingsRow(
            icon: Icons.keyboard_outlined,
            title: l10n.changeCaptureShortcut,
            trailingText: shortcut,
            onTap: () => _recordShortcut(context, ref),
          ),
      ],
    );
  }

  Future<void> _recordShortcut(BuildContext context, WidgetRef ref) async {
    final hotkey = await showDialog<CaptureHotkey>(
      context: context,
      builder: (_) => const _RecordShortcutDialog(),
    );
    if (hotkey != null) {
      await ref.read(menuBarCaptureProvider.notifier).setHotkey(hotkey);
    }
  }
}

/// Waits for the native recorder, which takes the next key press with ⌘, ⌥
/// or ⌃ (Esc cancels) before Flutter sees it.
class _RecordShortcutDialog extends StatefulWidget {
  const _RecordShortcutDialog();

  @override
  State<_RecordShortcutDialog> createState() => _RecordShortcutDialogState();
}

class _RecordShortcutDialogState extends State<_RecordShortcutDialog> {
  bool _done = false;

  @override
  void initState() {
    super.initState();
    unawaited(_record());
  }

  Future<void> _record() async {
    CaptureHotkey? hotkey;
    try {
      hotkey = CaptureHotkey.fromMap(
        await menuBarCaptureChannel.invokeMapMethod<Object?, Object?>(
          'recordShortcut',
        ),
      );
    } on MissingPluginException {
      // No native recorder: leave the dialog to its buttons.
      return;
    } on PlatformException {
      hotkey = null;
    }
    _close(hotkey);
  }

  void _close(CaptureHotkey? hotkey) {
    if (_done || !mounted) return;
    _done = true;
    Navigator.of(context).pop(hotkey);
  }

  void _cancelRecording() {
    unawaited(
      menuBarCaptureChannel
          .invokeMethod<void>('cancelRecording')
          .catchError((Object _) {}),
    );
  }

  @override
  void dispose() {
    // Barrier taps close the dialog without the buttons.
    if (!_done) _cancelRecording();
    _done = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.recordShortcutTitle),
      content: Text(l10n.recordShortcutBody),
      actions: [
        TextButton(
          onPressed: () {
            _cancelRecording();
            _close(CaptureHotkey.defaultHotkey);
          },
          child: Text(l10n.useDefaultShortcut),
        ),
        TextButton(
          onPressed: () {
            _cancelRecording();
            _close(null);
          },
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
      ],
    );
  }
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/appearance_preferences.dart';
import '../../core/platform_capabilities.dart';
import '../../l10n/gen/app_localizations.dart';
import 'adaptive_fab.dart';
import '../search/command_palette.dart' show openCommandPalette;
import 'desktop_capture_scope.dart';

const _commandSearch = SingleActivator(
  LogicalKeyboardKey.keyF,
  meta: true,
  includeRepeats: false,
);

const _commandCapture = SingleActivator(
  LogicalKeyboardKey.keyN,
  meta: true,
  includeRepeats: false,
);

const _commandPalette = SingleActivator(
  LogicalKeyboardKey.keyK,
  meta: true,
  includeRepeats: false,
);

const _controlPalette = SingleActivator(
  LogicalKeyboardKey.keyK,
  control: true,
  includeRepeats: false,
);

const _controlSearch = SingleActivator(
  LogicalKeyboardKey.keyF,
  control: true,
  includeRepeats: false,
);

const _controlCapture = SingleActivator(
  LogicalKeyboardKey.keyN,
  control: true,
  includeRepeats: false,
);

bool _usesControl(TargetPlatform platform) =>
    platform == TargetPlatform.windows || platform == TargetPlatform.linux;

SingleActivator searchShortcut(TargetPlatform platform) =>
    isDesktop && _usesControl(platform) ? _controlSearch : _commandSearch;

/// Desktop: open the command palette (⌘K / Ctrl+K).
SingleActivator commandPaletteShortcut(TargetPlatform platform) =>
    isDesktop && _usesControl(platform) ? _controlPalette : _commandPalette;

SingleActivator captureShortcut(TargetPlatform platform) =>
    isDesktop && _usesControl(platform) ? _controlCapture : _commandCapture;

SingleActivator _command(LogicalKeyboardKey key, bool control) =>
    SingleActivator(
      key,
      meta: !control,
      control: control,
      includeRepeats: false,
    );

/// Desktop: complete the focused Item (⌘↩ / Ctrl+Enter).
SingleActivator completeItemShortcut(TargetPlatform platform) =>
    _command(LogicalKeyboardKey.enter, isDesktop && _usesControl(platform));

/// Save a form whose multi-line field takes plain Enter as a line break
/// (⌘↩ / Ctrl+Enter).
SingleActivator submitShortcut(TargetPlatform platform) =>
    _command(LogicalKeyboardKey.enter, isDesktop && _usesControl(platform));

/// Desktop: trash the focused Item. The first entry is the one to label.
/// ⌘⌫ (and ⌘⌦) on macOS, Ctrl+Delete (and Ctrl+Backspace) elsewhere.
List<SingleActivator> trashItemShortcuts(TargetPlatform platform) {
  final control = isDesktop && _usesControl(platform);
  final keys = control
      ? const [LogicalKeyboardKey.delete, LogicalKeyboardKey.backspace]
      : const [LogicalKeyboardKey.backspace, LogicalKeyboardKey.delete];
  return [for (final key in keys) _command(key, control)];
}

/// Desktop: undo the most recent app action offered by an Undo snackbar.
SingleActivator undoShortcut(TargetPlatform platform) =>
    _command(LogicalKeyboardKey.keyZ, isDesktop && _usesControl(platform));

/// Desktop: what [event] does to the text size, if anything: ⌘+, ⌘− and ⌘0,
/// Ctrl elsewhere.
///
/// Not [SingleActivator]s, as where + is depends on the keyboard: Shift with
/// =, a key of its own, or the number pad. = alone counts too, as in
/// browsers. Holding a key repeats it.
TextSizeChange? textSizeChangeFor(KeyEvent event, TargetPlatform platform) {
  if (!isDesktop || event is KeyUpEvent) return null;
  final keyboard = HardwareKeyboard.instance;
  final control = _usesControl(platform);
  if (keyboard.isAltPressed ||
      keyboard.isControlPressed != control ||
      keyboard.isMetaPressed == control) {
    return null;
  }
  return switch (event.logicalKey) {
    LogicalKeyboardKey.equal ||
    LogicalKeyboardKey.add ||
    LogicalKeyboardKey.numpadAdd => TextSizeChange.bigger,
    LogicalKeyboardKey.minus ||
    LogicalKeyboardKey.numpadSubtract => TextSizeChange.smaller,
    LogicalKeyboardKey.digit0 ||
    LogicalKeyboardKey.numpad0 => TextSizeChange.reset,
    _ => event.character == '+' ? TextSizeChange.bigger : null,
  };
}

/// "⌘+" on macOS, "Ctrl++" elsewhere.
String textSizeShortcutLabel(TextSizeChange change, TargetPlatform platform) {
  final key = switch (change) {
    TextSizeChange.bigger => '+',
    TextSizeChange.smaller => '−',
    TextSizeChange.reset => '0',
  };
  return '${_usesControl(platform) ? 'Ctrl+' : '⌘'}$key';
}

/// Whether the platform's command modifier (⌘ or Ctrl) is held, for
/// modifier-clicks on desktop.
bool isCommandModifierPressed(TargetPlatform platform) =>
    isDesktop && _usesControl(platform)
    ? HardwareKeyboard.instance.isControlPressed
    : HardwareKeyboard.instance.isMetaPressed;

/// Refocus the search field if the active route already shows Search.
class FocusSearchIntent extends Intent {
  const FocusSearchIntent();
}

/// The Return key's glyph. Not ↩ (U+21A9): Flutter draws that from the
/// emoji font on macOS, as a blue tile, even with a text variation selector.
const returnKeyGlyph = '⏎';

/// A compact label for [shortcut]: "⌘⏎" on macOS, "Ctrl+Enter" elsewhere.
String shortcutLabel(SingleActivator shortcut) {
  final control = shortcut.control;
  final key = switch (shortcut.trigger) {
    LogicalKeyboardKey.enter => control ? 'Enter' : returnKeyGlyph,
    LogicalKeyboardKey.backspace => control ? 'Backspace' : '⌫',
    LogicalKeyboardKey.delete => control ? 'Del' : '⌦',
    final other => other.keyLabel,
  };
  return '${control ? 'Ctrl+' : '⌘'}$key';
}

String _shortcutLabel(SingleActivator shortcut) => shortcutLabel(shortcut);

String? _shortcutHint(BuildContext context, SingleActivator shortcut) {
  final platform = Theme.of(context).platform;
  if (platform != TargetPlatform.iOS && !isDesktop) {
    return null;
  }

  final media = MediaQuery.of(context);
  final scale = math.max(1.0, media.textScaler.scale(12) / 12);
  // Leave room for the glyph in the fixed-height capture button and preserve
  // the compact controls on narrow windows and short landscape phones.
  if (scale > (isDesktop ? adaptiveFabMaxTextScale : 2) ||
      media.size.shortestSide < 600 * scale) {
    return null;
  }
  return _shortcutLabel(shortcut);
}

/// Search in a page's actions. On phones and tablets it runs [onPressed]
/// (the Search screen, ⌘F). On desktop it is the command palette (⌘K), as in
/// the sidebar window's bar, so the button reads the same at every width.
class SearchShortcutButton extends ConsumerWidget {
  const SearchShortcutButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final platform = Theme.of(context).platform;
    final shortcut = isDesktop
        ? commandPaletteShortcut(platform)
        : searchShortcut(platform);
    final hint = _shortcutHint(context, shortcut);
    final l10n = AppLocalizations.of(context);
    final label = isDesktop ? l10n.commandPaletteTitle : l10n.search;
    const icon = Icon(Icons.search);
    return IconButton(
      tooltip: isDesktop && hint == null
          ? '$label (${_shortcutLabel(shortcut)})'
          : label,
      onPressed: isDesktop
          ? () => openCommandPalette(
              context,
              ref,
              router: GoRouter.of(context),
            )
          : onPressed,
      icon: hint == null
          ? icon
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [icon, const SizedBox(width: 4), _Glyph(hint)],
            ),
    );
  }
}

/// The floating Capture button. Hidden where the desktop toolbar shows its
/// capture field (see [DesktopCaptureScope]).
class CaptureShortcutButton extends StatelessWidget {
  const CaptureShortcutButton({
    required this.heroTag,
    required this.onPressed,
    this.extended = false,
    super.key,
  });

  final String heroTag;
  final VoidCallback onPressed;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    if (DesktopCaptureScope.isActive(context)) return const SizedBox.shrink();
    final capture = AppLocalizations.of(context).capture;
    final shortcut = captureShortcut(Theme.of(context).platform);
    final hint = _shortcutHint(context, shortcut);
    const icon = Icon(Icons.add);

    final button = extended
        ? AdaptiveExtendedFab(
            heroTag: heroTag,
            onPressed: onPressed,
            icon: icon,
            label: capture,
            labelWidget: hint == null
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(capture),
                      const SizedBox(width: 8),
                      _Glyph(hint),
                    ],
                  ),
          )
        : FloatingActionButton(
            heroTag: heroTag,
            onPressed: onPressed,
            tooltip: isDesktop && hint == null
                ? '$capture (${_shortcutLabel(shortcut)})'
                : capture,
            child: hint == null
                ? icon
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [icon, _Glyph(hint)],
                  ),
          );
    return isDesktop && extended && hint == null
        ? Tooltip(
            message: '$capture (${_shortcutLabel(shortcut)})',
            child: button,
          )
        : button;
  }
}

class _Glyph extends StatelessWidget {
  const _Glyph(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    hint: text,
    excludeSemantics: true,
    child: Text(
      text,
      textDirection: TextDirection.ltr,
      style: const TextStyle(fontSize: 12, height: 1),
    ),
  );
}

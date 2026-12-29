import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/appearance_controller.dart';
import '../../core/appearance_preferences.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/keyboard_shortcut_actions.dart';

/// Desktop: the size of the app's text and icons (ADR 0035), also changed
/// from the keyboard, the View menu and the command palette.
class TextSizeSettings extends ConsumerStatefulWidget {
  const TextSizeSettings({super.key});

  @override
  ConsumerState<TextSizeSettings> createState() => _TextSizeSettingsState();
}

class _TextSizeSettingsState extends ConsumerState<TextSizeSettings> {
  /// The step under a drag. It applies on release: applying it at once would
  /// resize the slider, and so move it away, under the pointer.
  int? _dragged;

  Future<void> _save(Future<bool> write) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!await write) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.appearanceSaveFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(appearanceProvider.notifier);
    final saved = ref.watch(appearanceProvider.select((a) => a.textSize));
    final shown = _dragged ?? saved;
    final percent = NumberFormat.percentPattern(
      Localizations.localeOf(context).toString(),
    );
    String format(int size) => percent.format(size / 100);

    VoidCallback? change(TextSizeChange change) =>
        textSizeAfter(saved, change) == null
        ? null
        : () => _save(controller.changeTextSize(change));

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.textSizeDescription(
              textSizeShortcutLabel(TextSizeChange.bigger, theme.platform),
              textSizeShortcutLabel(TextSizeChange.smaller, theme.platform),
            ),
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                tooltip: l10n.textSizeSmaller,
                onPressed: change(TextSizeChange.smaller),
                icon: const Icon(Icons.text_decrease, size: 18),
              ),
              Expanded(
                child: Semantics(
                  label: l10n.textSizeLabel,
                  child: Slider(
                    value: textSizePercents.indexOf(shown).toDouble(),
                    max: textSizePercents.length - 1,
                    divisions: textSizePercents.length - 1,
                    semanticFormatterCallback: (step) =>
                        format(textSizePercents[step.round()]),
                    onChanged: (step) => setState(
                      () => _dragged = textSizePercents[step.round()],
                    ),
                    onChangeEnd: (step) {
                      setState(() => _dragged = null);
                      final size = textSizePercents[step.round()];
                      if (size != saved) _save(controller.setTextSize(size));
                    },
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.textSizeBigger,
                onPressed: change(TextSizeChange.bigger),
                icon: const Icon(Icons.text_increase, size: 18),
              ),
            ],
          ),
          // Below the slider, where neither changes the other's width.
          Row(
            children: [
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  format(shown),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              TextButton(
                onPressed: change(TextSizeChange.reset),
                child: Text(l10n.textSizeReset),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

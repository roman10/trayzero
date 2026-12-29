import 'package:material_ui/material_ui.dart';

import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';

/// The icon that marks something an AI assistant added (ADR 0023 §7).
const addedByIcon = Icons.auto_awesome_outlined;

/// Whether a list shows [item]'s "Added by" label: only while it waits in
/// the Inbox. Clarifying hides the label and keeps the record.
bool showsAddedBy(Item item) =>
    item.addedBy != null && item.status == ItemStatus.inbox;

/// A small "Added by Claude Code" chip.
class AddedByChip extends StatelessWidget {
  const AddedByChip({
    required this.app,
    this.maxWidth = 200,
    this.nameOnly = false,
    super.key,
  });

  final String app;
  final double maxWidth;

  /// Shows only the app's name, where room is short. The tooltip and screen
  /// readers have the whole text.
  final bool nameOnly;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = AppLocalizations.of(context).addedByLabel(app);
    return Tooltip(
      message: text,
      excludeFromSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: scheme.tertiaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(addedByIcon, size: 12, color: scheme.onTertiaryContainer),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  nameOnly ? app : text,
                  semanticsLabel: nameOnly ? text : null,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: scheme.onTertiaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

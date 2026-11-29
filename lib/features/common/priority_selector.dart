import 'package:flutter/material.dart';

import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import 'localized_entity_labels.dart';

class PrioritySelector extends StatelessWidget {
  const PrioritySelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ActionPriority? value;
  final ValueChanged<ActionPriority?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      children: [
        for (final priority in ActionPriority.values)
          ChoiceChip(
            label: Text(priority.localizedLabel(l)),
            selected: priority == value,
            onSelected: (selected) => onChanged(selected ? priority : null),
          ),
      ],
    );
  }
}

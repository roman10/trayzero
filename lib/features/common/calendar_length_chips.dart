import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../l10n/gen/app_localizations.dart';
import 'localized_duration.dart';

/// Lengths offered for a timed Calendar item, whose time estimate is how
/// long it lasts (ADR 0019). Shorter task-sized estimates stay on the
/// ordinary time estimate chips.
const calendarLengthPresets = [15, 30, 60, 120, 180];

/// The longest length "Other" accepts: a timed slot of a whole day. Longer
/// commitments are All day items.
const calendarLengthMaxMinutes = 24 * 60;

/// A timed Calendar item's length: the presets, the current length when it
/// is none of them, and "Other" to type a number of minutes. Tapping the
/// selected chip clears the length (one hour by default).
class CalendarLengthChips extends StatelessWidget {
  const CalendarLengthChips({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final current = value;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final mins in [
          ...calendarLengthPresets,
          if (current != null && !calendarLengthPresets.contains(current))
            current,
        ])
          ChoiceChip(
            label: Text(localizedDurationShort(mins, l10n)),
            selected: current == mins,
            onSelected: (sel) => onChanged(sel ? mins : null),
          ),
        ActionChip(
          key: const Key('calendar-length-other'),
          avatar: const Icon(Icons.edit_outlined, size: 18),
          label: Text(l10n.calendarLengthOther),
          onPressed: () async {
            final mins = await askCalendarLengthMinutes(context, current);
            if (mins != null) onChanged(mins);
          },
        ),
      ],
    );
  }
}

/// Asks for a length in whole minutes, 1 to [calendarLengthMaxMinutes].
/// Null when cancelled.
Future<int?> askCalendarLengthMinutes(BuildContext context, int? initial) =>
    showDialog<int>(
      context: context,
      builder: (_) => _MinutesDialog(initial: initial),
    );

class _MinutesDialog extends StatefulWidget {
  const _MinutesDialog({this.initial});

  final int? initial;

  @override
  State<_MinutesDialog> createState() => _MinutesDialogState();
}

class _MinutesDialogState extends State<_MinutesDialog> {
  late final _text = TextEditingController(
    text: widget.initial?.toString() ?? '',
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  int? get _minutes {
    final mins = int.tryParse(_text.text.trim());
    return mins != null && mins > 0 && mins <= calendarLengthMaxMinutes
        ? mins
        : null;
  }

  void _submit() {
    final mins = _minutes;
    if (mins != null) Navigator.pop(context, mins);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final typed = _text.text.trim().isNotEmpty;
    final valid = _minutes != null;
    return AlertDialog(
      title: Text(l10n.calendarLengthOtherTitle),
      content: TextField(
        key: const Key('calendar-length-minutes'),
        controller: _text,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          errorText: typed && !valid
              ? l10n.calendarLengthOtherError(calendarLengthMaxMinutes)
              : null,
        ),
        textInputAction: TextInputAction.done,
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: valid ? _submit : null, child: Text(l10n.ok)),
      ],
    );
  }
}

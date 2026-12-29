import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';

/// "All day": a Calendar item for a day rather than a time (ADR 0019). On,
/// the item is scheduled at local midnight, the date-only convention.
class AllDaySwitch extends StatelessWidget {
  const AllDaySwitch({required this.value, required this.onChanged, super.key});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      secondary: const Icon(Icons.wb_sunny_outlined),
      title: Text(l10n.allDaySwitch),
      subtitle: Text(l10n.allDaySwitchHelp),
      value: value,
      onChanged: onChanged,
    );
  }
}

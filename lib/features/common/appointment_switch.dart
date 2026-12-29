import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';

/// "Just show up": marks a Calendar item as attendance only, so it completes
/// itself once over instead of turning overdue (ADR 0016).
class AppointmentSwitch extends StatelessWidget {
  const AppointmentSwitch({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      secondary: const Icon(Icons.event_available_outlined),
      title: Text(l10n.appointmentSwitch),
      subtitle: Text(l10n.appointmentSwitchHelp),
      value: value,
      onChanged: onChanged,
    );
  }
}

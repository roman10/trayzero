import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gen/app_localizations.dart';
import 'project_picker.dart';

/// The Projects page's New project button in the desktop page bar. When
/// the bar is short of room it shows only its + ([iconOnly]), with the
/// label as its tooltip.
class NewProjectBarButton extends ConsumerWidget {
  const NewProjectBarButton({this.iconOnly = false, super.key});

  final bool iconOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    void create() => showNewProjectSheet(context, ref);
    if (iconOnly) {
      return IconButton(
        key: const Key('projects-new-project'),
        tooltip: l10n.newProject,
        icon: const Icon(Icons.add),
        onPressed: create,
      );
    }
    return TextButton.icon(
      key: const Key('projects-new-project'),
      onPressed: create,
      icon: const Icon(Icons.add, size: 18),
      label: Text(l10n.newProject),
    );
  }
}

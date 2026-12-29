import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/desktop_menu.dart';
import '../common/undo_snack_bar.dart';
import 'projects_table_state.dart';

/// The menu of an active project's row: its next action, and the ways to put
/// the project aside. The row's "more" button, a secondary click and the
/// context-menu key open the same one.
List<PopupMenuEntry<VoidCallback>> projectRowMenuItems(
  BuildContext context,
  WidgetRef ref,
  Project project, {
  required bool blank,
  required VoidCallback onAddNextAction,
}) {
  final l10n = AppLocalizations.of(context);
  PopupMenuEntry<VoidCallback> park(String label, ProjectStatus status) =>
      AppMenuItem<VoidCallback>(
        value: () => parkProject(context, ref, project, status),
        child: Text(label),
      );
  return [
    if (blank) ...[
      AppMenuItem<VoidCallback>(
        value: onAddNextAction,
        child: Text(l10n.addNextActionTitle),
      ),
      AppMenuDivider<VoidCallback>(),
    ],
    park(l10n.batchMoveToSomeday, ProjectStatus.someday),
    park(l10n.projectPutOnHold, ProjectStatus.onHold),
    park(l10n.projectMarkDone, ProjectStatus.done),
  ];
}

/// Puts [project] into [status] and offers Undo, which restores the status
/// it had. When the project's row has the next-action field open, the next
/// project without a next action gets it, as after saving.
Future<void> parkProject(
  BuildContext context,
  WidgetRef ref,
  Project project,
  ProjectStatus status,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  // Read up front: the row is gone once the project leaves the list, and
  // Undo outlives it.
  final change = ref.read(changeProjectStatusProvider);
  final table = ref.read(projectsTableProvider.notifier);
  final editing = ref.read(projectsTableProvider).editingId == project.id;
  final next = editing ? table.blankAfter(project.id) : null;
  final previous = project.status;
  final snackBar = undoSnackBar(
    context,
    message: l10n.projectStatusChanged(status.name),
    onUndo: () => change(project.id, previous),
  );
  await change(project.id, status);
  if (editing) table.advance(project.id, next);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(snackBar);
}

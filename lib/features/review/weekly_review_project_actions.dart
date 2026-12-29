import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/undo_snack_bar.dart';

/// Whether [project] was marked reviewed during the session that began at
/// [startedAt].
bool projectReviewedInSession(Project project, DateTime? startedAt) =>
    startedAt != null &&
    project.lastReviewedAt != null &&
    !project.lastReviewedAt!.isBefore(startedAt);

/// Changes a project's status from the review and offers Undo. The project
/// leaves the list once the status changes, so the snackbar and its
/// callback must not depend on the caller's widget staying alive.
Future<void> changeReviewProjectStatus(
  BuildContext context,
  WidgetRef ref,
  Project project,
  ProjectStatus status,
) async {
  final change = ref.read(changeProjectStatusProvider);
  final l = AppLocalizations.of(context);
  final snackBar = undoSnackBar(
    context,
    message: status == ProjectStatus.done
        ? l.completed
        : l.projectStatusChanged(status.name),
    onUndo: () => change(project.id, project.status),
  );
  final messenger = ScaffoldMessenger.of(context);
  await change(project.id, status);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(snackBar);
}

import 'package:flutter/material.dart';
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

/// Changes a project's status from the Projects step. Closing a project is
/// hard to spot as a mistake right beside "On hold", so it offers Undo. The
/// project leaves the list once the status changes, so the snackbar and its
/// callback must not depend on the caller's widget staying alive.
Future<void> changeReviewProjectStatus(
  BuildContext context,
  WidgetRef ref,
  Project project,
  ProjectStatus status,
) async {
  final change = ref.read(changeProjectStatusProvider);
  final snackBar = status == ProjectStatus.done
      ? undoSnackBar(
          context,
          message: AppLocalizations.of(context).completed,
          onUndo: () => change(project.id, project.status),
        )
      : null;
  final messenger = ScaffoldMessenger.of(context);
  await change(project.id, status);
  if (snackBar != null) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }
}

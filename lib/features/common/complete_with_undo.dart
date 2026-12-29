import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/complete_item.dart';
import '../../application/find_project_needing_next_step.dart';
import '../../application/providers.dart';
import '../../application/settle_reminders.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../projects/next_step_prompt_sheet.dart';
import 'item_list_selection.dart';
import 'play_haptic.dart';
import 'undo_snack_bar.dart';

/// Items whose completion is still being saved, so a second press on the same
/// control neither completes nor buzzes again.
final _completing = <String>{};

/// Completes [itemId] and shows an "Undo" snackbar. Undo fully reverses the
/// completion — including deleting any recurrence instance that completing
/// the item just spawned — and restores it to the list it came from.
///
/// When the item was the last open step of an active project, a sheet then
/// asks what comes next (see [showNextStepPrompt]). A list that asks in place
/// passes [onNeedsNextStep] instead, which gets the project and no sheet
/// opens.
///
/// [onCompleted] receives the feedback lifetime after a successful completion.
/// It can schedule follow-up work once Undo has finished.
///
/// Use this from list screens (review / engage / project detail) in place of
/// calling `completeItemProvider` directly, so completion is never silent.
///
/// The haptic plays at once, the snackbar shows as soon as the completion is
/// saved, and the reminders follow after it; Undo waits for them before it
/// re-arms its own.
///
/// Beside the desktop inspector, completing the open item first moves the
/// inspector on (see [runItemListAction]).
Future<void> completeWithUndo(
  BuildContext context,
  WidgetRef ref,
  String itemId, {
  void Function(Future<void> settled)? onCompleted,
  void Function(Project project)? onNeedsNextStep,
}) async {
  if (!_completing.add(itemId)) return;
  try {
    playCompletionHaptic(ref);
    await runItemListAction(
      context,
      ref,
      itemId,
      (_) => _completeWithUndo(
        context,
        ref,
        itemId,
        onCompleted: onCompleted,
        onNeedsNextStep: onNeedsNextStep,
      ),
      removesItem: true,
    );
  } finally {
    _completing.remove(itemId);
  }
}

Future<void> _completeWithUndo(
  BuildContext context,
  WidgetRef ref,
  String itemId, {
  void Function(Future<void> settled)? onCompleted,
  void Function(Project project)? onNeedsNextStep,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final route = ModalRoute.of(context);
  final l10n = AppLocalizations.of(context);
  // The snackbar can outlive its list screen. Resolve providers before
  // awaiting or navigating so no callback reads a disposed WidgetRef.
  final undo = ref.read(undoCompleteProvider);
  final findProjectNeedingNextStep = ref.read(
    findProjectNeedingNextStepProvider,
  );
  final changeProjectStatus = ref.read(changeProjectStatusProvider);
  final complete = ref.read(completeItemProvider);
  final nextStep = await ref.read(findNextProjectStepProvider).before(itemId);
  final completion = await complete.write(itemId);
  // Saved: from here on the item can be reopened and completed again.
  _completing.remove(itemId);
  if (completion == null) return;
  Future<void> reconcile() =>
      settleReminders(() => complete.reconcileReminders(completion));
  Item? nextUp;
  try {
    nextUp = await nextStep();
  } catch (e) {
    // Only the snackbar's wording is at stake; the completion is saved.
    debugPrint('[complete] next step lookup FAILED: $e');
  }
  if (!context.mounted) return reconcile();
  final spawnedId = completion.successor?.id;
  // Its first step is a database read, so the snackbar is up before the
  // notification plugin is asked anything.
  final reminders = reconcile();
  String? closedProjectId;
  messenger.hideCurrentSnackBar();
  final bar = messenger.showSnackBar(
    undoSnackBar(
      context,
      message: nextUp == null
          ? l10n.completed
          : l10n.completedNextUp(nextUp.title),
      onUndo: () async {
        final reopened = await undo.writeMany({itemId: spawnedId});
        try {
          // The step is open again, so the project the prompt closed is not.
          final projectId = closedProjectId;
          if (projectId != null) {
            await changeProjectStatus(projectId, ProjectStatus.active);
          }
        } finally {
          await reminders;
          await settleReminders(() => undo.reconcileReminders(reopened));
        }
      },
    ),
  );
  onCompleted?.call(bar.closed.then((_) {}));
  // A recurring step just spawned its next occurrence: still an open step.
  if (spawnedId != null) return;
  if (onNeedsNextStep != null) {
    final needed = await findProjectNeedingNextStep(itemId);
    if (needed != null && context.mounted) onNeedsNextStep(needed.project);
    return;
  }
  closedProjectId = await promptForNextStep(
    navigator,
    route,
    findProjectNeedingNextStep,
    itemId,
  );
}

/// Asks what comes next when [itemId] was the last open step of an active
/// project. Uses [navigator] rather than the caller's context, which is often
/// a list row that disappears with the completed item. Skipped when [route]
/// is no longer on top, e.g. while an earlier prompt is still showing.
///
/// Returns the project's id when the user closed the project from the prompt.
Future<String?> promptForNextStep(
  NavigatorState navigator,
  ModalRoute<dynamic>? route,
  FindProjectNeedingNextStep findProjectNeedingNextStep,
  String itemId,
) async {
  final needed = await findProjectNeedingNextStep(itemId);
  if (needed == null || !navigator.mounted || !(route?.isCurrent ?? true)) {
    return null;
  }
  final result = await showNextStepPrompt(
    navigator.context,
    project: needed.project,
    contextId: needed.completed.contextId,
  );
  return result == NextStepPromptResult.completedProject
      ? needed.project.id
      : null;
}

/// Batch variant of [completeWithUndo]: completes every id in [itemIds] as one
/// save (all of them, or none if it fails) and shows a single "Undo" snackbar
/// that reverses the whole batch, including any recurrence instances the
/// completions spawned.
Future<void> completeManyWithUndo(
  BuildContext context,
  WidgetRef ref,
  List<String> itemIds,
) async {
  if (itemIds.isEmpty) return;
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final complete = ref.read(completeItemProvider);
  // Resolved up front so Undo still works if this screen is gone by then.
  final undo = ref.read(undoCompleteProvider);
  var completed = const <WrittenCompletion>[];
  late final Future<void> reminders;
  SnackBar buildUndo(int count) => undoSnackBar(
    context,
    message: l10n.completedItemsSnackbar(count),
    onUndo: () async {
      final reopened = await undo.writeMany({
        for (final c in completed) c.original.id: c.successor?.id,
      });
      await reminders;
      await settleReminders(() => undo.reconcileReminders(reopened));
    },
  );
  final originalSnackBar = buildUndo(itemIds.length);
  playCompletionHaptic(ref);
  completed = await complete.writeMany(itemIds);
  if (completed.isEmpty) return;
  reminders = settleReminders(() => complete.reconcileManyReminders(completed));
  if (!messenger.mounted) return;
  final snackBar = context.mounted && completed.length != itemIds.length
      ? buildUndo(completed.length)
      : originalSnackBar;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(snackBar);
}

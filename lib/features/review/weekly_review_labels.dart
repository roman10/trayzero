import '../../domain/entities/entities.dart';
import '../../domain/project_movement.dart';
import '../../l10n/gen/app_localizations.dart';
import 'weekly_review_controller.dart';

String weeklyReviewStepTitle(AppLocalizations l, WeeklyReviewStep step) =>
    switch (step) {
      WeeklyReviewStep.capture => l.reviewStep1Title,
      WeeklyReviewStep.inbox => l.reviewStep2Title,
      WeeklyReviewStep.actions => l.reviewStep3Title,
      WeeklyReviewStep.waiting => l.reviewStep4Title,
      WeeklyReviewStep.projects => l.reviewStep5Title,
      WeeklyReviewStep.calendar => l.reviewStep6Title,
      WeeklyReviewStep.someday => l.reviewStep7Title,
    };

String weeklyReviewStepBody(AppLocalizations l, WeeklyReviewStep step) =>
    switch (step) {
      WeeklyReviewStep.capture => l.reviewStep1Body,
      WeeklyReviewStep.inbox => l.reviewStep2Body,
      WeeklyReviewStep.actions => l.reviewStep3Body,
      WeeklyReviewStep.waiting => l.reviewStep4Body,
      WeeklyReviewStep.projects => l.reviewStep5Body,
      WeeklyReviewStep.calendar => l.reviewStep6Body,
      WeeklyReviewStep.someday => l.reviewStep7Body,
    };

/// What the Projects step says about one project, and whether it is the
/// stalled one (an active project with no next action).
({String text, bool stalled}) weeklyReviewProjectState(
  AppLocalizations l,
  ReviewProject entry,
) {
  final p = entry.project;
  final stalled =
      p.status == ProjectStatus.active &&
      entry.movement == ProjectMovement.stalled;
  final text = switch (p.status) {
    ProjectStatus.active =>
      stalled
          ? l.projectMissingNextAction
          : entry.movement == ProjectMovement.awaiting
          ? l.weeklyReviewProjectAwaiting
          : l.weeklyReviewProjectMoving,
    ProjectStatus.onHold => l.projectSectionOnHold,
    ProjectStatus.someday => l.somedayMaybe,
    ProjectStatus.done => l.done,
    ProjectStatus.dropped => l.projectStatusDropped,
  };
  return (text: text, stalled: stalled);
}

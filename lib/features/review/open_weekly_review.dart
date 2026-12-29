import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/maybe_request_app_review.dart';
import '../../application/review_prompt_scheduler.dart';
import '../../l10n/gen/app_localizations.dart';

/// Opens the Weekly Review above the current page and, once it is finished,
/// confirms it. Shared by the Review screen's card and the desktop sidebar.
Future<void> openWeeklyReview(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final finished = await context.push<bool>('/review/weekly');
  if (!context.mounted || finished != true) return;
  final route = ModalRoute.of(context);
  final scheduler = ref.read(reviewPromptSchedulerProvider);
  final bar = ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(l.reviewCompleteSnackbar)));
  scheduler.schedule(
    ReviewMoment.weeklyReviewFinished,
    settled: bar.closed.then((_) {}),
    isRelevant: () => context.mounted && (route?.isCurrent ?? false),
  );
}

/// Discarding a session loses its place, so it is confirmed first. Changes
/// already made to items and projects are kept either way.
Future<bool> confirmWeeklyReviewStartOver(BuildContext context) async {
  final l = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l.weeklyReviewStartOverTitle),
      content: Text(l.weeklyReviewStartOverBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l.weeklyReviewStartOver),
        ),
      ],
    ),
  );
  return confirmed == true;
}

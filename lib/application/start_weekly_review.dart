import '../core/clock.dart';
import '../core/id_generator.dart';
import '../data/repositories/review_repository.dart';
import '../domain/entities/entities.dart';

/// Days an unfinished Weekly Review stays resumable. After that its place is
/// stale (the lists it walked have moved on), so the next start is fresh.
const weeklyReviewResumeDays = 7;

/// Sessions started before this are too old to resume. Measured from local
/// midnight so the answer only changes at midnight, in step with the
/// date-driven Review tab.
DateTime weeklyReviewStaleBefore(DateTime now) => now.isUtc
    ? DateTime.utc(now.year, now.month, now.day - weeklyReviewResumeDays)
    : DateTime(now.year, now.month, now.day - weeklyReviewResumeDays);

/// Whether [review] is an unfinished Weekly Review recent enough to resume.
bool isResumableWeeklyReview(ReviewLog review, DateTime now) =>
    review.type == ReviewType.weekly &&
    review.completedAt == null &&
    !review.startedAt.isBefore(weeklyReviewStaleBefore(now));

final class StartWeeklyReview {
  StartWeeklyReview({
    required this.reviews,
    required this.clock,
    required this.ids,
  });
  final ReviewRepository reviews;
  final Clock clock;
  final IdGenerator ids;

  /// Resumes the recent unfinished session, or starts a fresh one. With
  /// [startOver], any unfinished session is discarded first; items and
  /// projects changed during it keep those changes.
  Future<ReviewLog> call({bool startOver = false}) {
    final now = clock.now();
    return reviews.startOrResume(
      ReviewLog(id: ids.newId(), type: ReviewType.weekly, startedAt: now),
      staleBefore: weeklyReviewStaleBefore(now),
      startOver: startOver,
    );
  }
}

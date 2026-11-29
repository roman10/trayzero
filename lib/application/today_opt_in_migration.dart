import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/db/database.dart';
import '../domain/entities/entities.dart';

/// Pref key behind `todayEnabledProvider`.
const todayEnabledPrefKey = 'today_enabled';

/// One-time default for the Today opt-in (ADR 0007). Today shipped always on
/// in 1.0.8; it later became opt-in and off by default. Anyone who already used
/// it keeps it: an Item was ever starred (`focused_at` survives completion), a
/// daily plan was finished, or Today was the last Do view. Everyone else, and
/// every fresh install, starts with it off.
///
/// Runs before anything reads the setting. Once the pref exists it never runs
/// again, so a later choice in More is never overridden.
Future<void> migrateTodayOptIn(SharedPreferences prefs, AppDatabase db) async {
  if (prefs.containsKey(todayEnabledPrefKey)) return;
  final used =
      prefs.getString('do_view') == 'today' ||
      await _anyFocused(db) ||
      await _anyDailyPlan(db);
  await prefs.setBool(todayEnabledPrefKey, used);
}

Future<bool> _anyFocused(AppDatabase db) async {
  final row =
      await (db.selectOnly(db.items)
            ..addColumns([db.items.id])
            ..where(db.items.focusedAt.isNotNull())
            ..limit(1))
          .getSingleOrNull();
  return row != null;
}

Future<bool> _anyDailyPlan(AppDatabase db) async {
  final row =
      await (db.selectOnly(db.reviews)
            ..addColumns([db.reviews.id])
            ..where(
              db.reviews.type.equals(ReviewType.daily.name) &
                  db.reviews.completedAt.isNotNull(),
            )
            ..limit(1))
          .getSingleOrNull();
  return row != null;
}

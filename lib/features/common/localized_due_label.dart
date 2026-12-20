import 'package:intl/intl.dart';

import '../../core/due_status.dart';
import '../../domain/day_horizon.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import 'localized_dates.dart';

/// Preserve calendar-day classification while displaying every date/time in
/// the selected app language. [dateOnly] (`Item.dueIsDate`) says whether
/// [dueAt] has no time to show.
String localizedDueChipLabel(
  DateTime dueAt,
  DateTime now,
  AppLocalizations l10n, {
  required bool dateOnly,
  bool deadline = false,
  bool use24h = false,
}) {
  final status = dueStatusOf(dueAt, now);
  switch (status.phase) {
    case DuePhase.overdue:
      return l10n.dueOverdueDays(status.dayDelta.abs());
    case DuePhase.today:
      return dateOnly
          ? l10n.dueToday
          : l10n.dueTodayAt(
              localizedTimeFormat(l10n, use24h: use24h).format(dueAt),
            );
    case DuePhase.upcoming:
      final format = DateFormat.MMMd(l10n.dateLocaleName);
      final date = (dateOnly ? format : dayWithTime(format, use24h: use24h))
          .format(dueAt);
      return deadline ? l10n.dueByDate(date) : date;
  }
}

/// How late an open Calendar [item] is at [now] ("since yesterday", "5 days
/// late", "since 9:00 AM" for one timed earlier today), or null when it is
/// not late (see [isLateCalendarItem]). A repeating item reads "Missed since
/// Dec 10": completing it skips the missed repeats (ADR 0030), so the days
/// are not a growing debt.
String? localizedLatenessLabel(
  Item item,
  DateTime now,
  AppLocalizations l10n, {
  bool use24h = false,
}) {
  if (!isLateCalendarItem(item, now)) return null;
  final due = item.dueAt!;
  final days = dueStatusOf(due, now).dayDelta;
  if (days == 0) {
    return l10n.dueSinceTime(
      localizedTimeFormat(l10n, use24h: use24h).format(due),
    );
  }
  if (days == -1) return l10n.dueSinceYesterday;
  if (item.recurrence != null) {
    final locale = l10n.dateLocaleName;
    // The year only once the day alone could mean a later one.
    final yearAgo = DateTime(now.year - 1, now.month, now.day + 1);
    final format = due.isBefore(yearAgo)
        ? DateFormat.yMMMd(locale)
        : DateFormat.MMMd(locale);
    return l10n.dueMissedSince(format.format(due));
  }
  return l10n.dueDaysLate(days.abs());
}

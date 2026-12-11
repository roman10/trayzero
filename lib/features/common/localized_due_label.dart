import 'package:intl/intl.dart';

import '../../core/due_status.dart';
import '../../domain/day_horizon.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import 'localized_dates.dart';

/// Preserve calendar-day classification and the date-only midnight convention,
/// while displaying every date/time in the selected app language.
String localizedDueChipLabel(
  DateTime dueAt,
  DateTime now,
  AppLocalizations l10n, {
  bool deadline = false,
}) {
  final status = dueStatusOf(dueAt, now);
  final hasTime = dueAt.hour != 0 || dueAt.minute != 0;
  switch (status.phase) {
    case DuePhase.overdue:
      return l10n.dueOverdueDays(status.dayDelta.abs());
    case DuePhase.today:
      return hasTime
          ? l10n.dueTodayAt(DateFormat.jm(l10n.dateLocaleName).format(dueAt))
          : l10n.dueToday;
    case DuePhase.upcoming:
      final format = DateFormat.MMMd(l10n.dateLocaleName);
      final date = (hasTime ? format.add_jm() : format).format(dueAt);
      return deadline ? l10n.dueByDate(date) : date;
  }
}

/// How late an open Calendar [item] is at [now] ("since yesterday", "5 days
/// late", "since 9:00 AM" for one timed earlier today), or null when it is
/// not late (see [isLateCalendarItem]).
String? localizedLatenessLabel(Item item, DateTime now, AppLocalizations l10n) {
  if (!isLateCalendarItem(item, now)) return null;
  final due = item.dueAt!;
  final days = dueStatusOf(due, now).dayDelta;
  if (days == 0) {
    return l10n.dueSinceTime(DateFormat.jm(l10n.dateLocaleName).format(due));
  }
  if (days == -1) return l10n.dueSinceYesterday;
  return l10n.dueDaysLate(days.abs());
}

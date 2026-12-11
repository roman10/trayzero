import '../../domain/time_estimate.dart';
import '../../l10n/gen/app_localizations.dart';

/// Compact duration for display: "45 min", "2 h", "1 h 57 min".
String localizedDurationShort(int minutes, AppLocalizations l) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return l.minutesShort(rest);
  if (rest == 0) return l.durationHoursShort(hours);
  return l.durationHoursMinutesShort(hours, rest);
}

/// The tightest duration, for desktop list columns and the Time filter:
/// "45m", "2h", "1h 57m" in English; each language keeps its own
/// abbreviation where a bare letter would not read as time.
String localizedDurationCompact(int minutes, AppLocalizations l) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return l.minutesCompact(rest);
  if (rest == 0) return l.durationHoursCompact(hours);
  return l.durationHoursMinutesCompact(hours, rest);
}

/// Duration spelled out for screen readers: "1 hour 57 minutes".
String localizedDurationSpoken(int minutes, AppLocalizations l) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return [
    if (hours > 0) l.durationHoursLong(hours),
    if (rest > 0 || hours == 0) l.durationMinutesLong(rest),
  ].join(' ');
}

/// The quiet "≈ 1 h 57 min · 1 without estimate" summary of Today's open
/// starred tasks, with its screen-reader form. Null when no counted task has
/// an estimate: a total of "0 min" says nothing.
({String text, String spoken})? estimateTotalLabel(
  EstimateTotal total,
  AppLocalizations l,
) {
  if (!total.hasEstimate) return null;
  final without = total.withoutEstimate > 0
      ? l.todayWithoutEstimate(total.withoutEstimate)
      : null;
  return (
    text: [
      '≈ ${localizedDurationShort(total.minutes, l)}',
      ?without,
    ].join(' · '),
    spoken: [
      l.todayEstimateTotal(localizedDurationSpoken(total.minutes, l)),
      ?without,
    ].join(', '),
  );
}

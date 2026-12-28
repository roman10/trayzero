import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../domain/calendar_slot.dart' show isStartOfDay;
import '../../l10n/gen/app_localizations.dart';

export '../../domain/calendar_slot.dart' show isStartOfDay;

extension LocalizedDateLocale on AppLocalizations {
  /// intl has zh_TW date symbols, but no zh_Hant symbols. Its automatic
  /// language fallback would display Simplified Chinese weekdays instead.
  String get dateLocaleName => localeName == 'zh_Hant' ? 'zh_TW' : localeName;
}

/// Whether the device is set to show times on a 24-hour clock.
bool use24HourOf(BuildContext context) =>
    MediaQuery.alwaysUse24HourFormatOf(context);

/// A time of day in the app language, on the 24-hour clock when [use24h].
DateFormat localizedTimeFormat(AppLocalizations l10n, {bool use24h = false}) =>
    use24h
    ? DateFormat.Hm(l10n.dateLocaleName)
    : DateFormat.jm(l10n.dateLocaleName);

/// [day] followed by a time of day, on the 24-hour clock when [use24h].
DateFormat dayWithTime(DateFormat day, {bool use24h = false}) =>
    use24h ? day.add_Hm() : day.add_jm();

/// A captured date for a Clarify answer: weekday, month and day, with its time
/// unless it [isDate] alone.
String localizedCapturedDate(
  BuildContext context,
  DateTime d, {
  required bool isDate,
}) {
  final day = DateFormat.MMMEd(AppLocalizations.of(context).dateLocaleName);
  return (isDate ? day : dayWithTime(day, use24h: use24HourOf(context)))
      .format(d);
}

/// Defer/start date for display: weekday + month + day (year only when it
/// isn't the current one), plus the time only when one was actually chosen.
/// Midnight normally represents a date-only value. Pass [alwaysShowTime]
/// when the value is known to have a time, as for a due that is not
/// `Item.dueIsDate`, so a chosen midnight shows too.
String localizedDeferLabel(
  DateTime d,
  AppLocalizations l10n, {
  DateTime? now,
  bool alwaysShowTime = false,
  bool use24h = false,
}) {
  final sameYear = d.year == (now ?? DateTime.now()).year;
  final format = sameYear
      ? DateFormat.MMMEd(l10n.dateLocaleName)
      : DateFormat.yMMMEd(l10n.dateLocaleName);
  return (!alwaysShowTime && isStartOfDay(d)
          ? format
          : dayWithTime(format, use24h: use24h))
      .format(d);
}

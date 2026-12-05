import 'package:intl/intl.dart';

import '../../domain/calendar_slot.dart' show isStartOfDay;
import '../../l10n/gen/app_localizations.dart';

export '../../domain/calendar_slot.dart' show isStartOfDay;

extension LocalizedDateLocale on AppLocalizations {
  /// intl has zh_TW date symbols, but no zh_Hant symbols. Its automatic
  /// language fallback would display Simplified Chinese weekdays instead.
  String get dateLocaleName => localeName == 'zh_Hant' ? 'zh_TW' : localeName;
}

/// Defer/start date for display: weekday + month + day (year only when it
/// isn't the current one), plus the time only when one was actually chosen.
/// Midnight normally represents a date-only value. Pass [alwaysShowTime]
/// when the user explicitly chose a time, including midnight.
String localizedDeferLabel(
  DateTime d,
  AppLocalizations l10n, {
  DateTime? now,
  bool alwaysShowTime = false,
}) {
  final sameYear = d.year == (now ?? DateTime.now()).year;
  final format = sameYear
      ? DateFormat.MMMEd(l10n.dateLocaleName)
      : DateFormat.yMMMEd(l10n.dateLocaleName);
  return (!alwaysShowTime && isStartOfDay(d) ? format : format.add_jm()).format(
    d,
  );
}

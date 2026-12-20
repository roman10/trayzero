/// Calendar dates: the day a date-only value is on, the same day in every
/// time zone (ADR 0032).
///
/// The app works with local [DateTime]s. A date-only value (an all-day
/// Calendar item, a due or start date without a time, a Project's due date,
/// a repeat's end date) is the local midnight of its day, and only its year,
/// month and day mean anything. These helpers turn it into the day itself,
/// `YYYY-MM-DD`, which is what is stored, backed up and synced, and back into
/// this device's local midnight of that day.
library;

/// The `YYYY-MM-DD` of [local]'s local day.
String isoDateOf(DateTime local) {
  final d = local.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';
}

final _isoDate = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// This device's local midnight of the day [iso] (`YYYY-MM-DD`) names, or
/// null when [iso] is not such a day.
DateTime? localMidnightOf(String iso) {
  final m = _isoDate.firstMatch(iso);
  if (m == null) return null;
  final year = int.parse(m.group(1)!);
  final month = int.parse(m.group(2)!);
  final day = int.parse(m.group(3)!);
  final midnight = DateTime(year, month, day);
  // Reject days that roll over (2026-02-30).
  if (midnight.year != year || midnight.month != month || midnight.day != day) {
    return null;
  }
  return midnight;
}

/// True when [d] is exactly local midnight: how a value the app makes from a
/// date picker looks, and how values from apps before ADR 0032 marked a date
/// without a time.
bool isLocalMidnight(DateTime d) =>
    d.hour == 0 &&
    d.minute == 0 &&
    d.second == 0 &&
    d.millisecond == 0 &&
    d.microsecond == 0;

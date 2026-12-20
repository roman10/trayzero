/// When a deferred item's "Ready:" reminder should actually fire.
///
/// `deferUntil` plays two roles: it gates list visibility (an item is hidden
/// from Next Actions until `deferUntil <= now`) and it anchors the "Ready:"
/// notification. For a *no-time* defer we want the item visible from the
/// start of its day but the nudge to arrive at a humane configured hour, so
/// the two are decoupled here.
///
/// A [dateOnly] defer (the Item says so, ADR 0032) is shifted to
/// [surfaceMinutes] minutes past local midnight of its day, in the zone the
/// device is in. Any other `deferUntil` carries an explicit time the user
/// chose (e.g. from the item-edit date+time picker) and is returned
/// unchanged, even when it falls on midnight here. Without [dateOnly], a
/// value at local midnight counts as a date, as a date picker gives it.
DateTime deferReminderAt(
  DateTime deferUntil,
  int surfaceMinutes, {
  bool? dateOnly,
}) {
  final isDate = dateOnly ??
      (deferUntil.hour == 0 &&
          deferUntil.minute == 0 &&
          deferUntil.second == 0 &&
          deferUntil.millisecond == 0 &&
          deferUntil.microsecond == 0);
  if (!isDate) return deferUntil;
  return DateTime(
    deferUntil.year,
    deferUntil.month,
    deferUntil.day,
    surfaceMinutes ~/ 60,
    surfaceMinutes % 60,
  );
}

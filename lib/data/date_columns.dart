/// The one place that turns a stored date or moment into the local
/// [DateTime] the app works with, and back (ADR 0032).
///
/// Each value is two columns: an instant (`due_at`, Unix seconds, as every
/// version has stored it) and its day (`due_date`, `YYYY-MM-DD`):
///
/// - day set: a date-only value on that day, read as this device's local
///   midnight of it, wherever the device is. The instant holds the local
///   midnight where it was saved, for versions that predate the day column.
/// - day null: the instant is a moment, read in this device's zone.
/// - day empty ([fromOlderVersion]): a version before schema v37 wrote the
///   instant and sync delivered it. It is read as those versions read it:
///   a date when it falls on local midnight here.
library;

import '../domain/calendar_date.dart';

/// The day column's value for an instant another version wrote without it.
const fromOlderVersion = '';

/// A value read from its two columns.
typedef StoredDate = ({DateTime? at, bool? dateOnly});

/// Reads [instant] and [day] (see the library comment). [dateOnly] is the
/// stored answer, or null when only the value itself can tell (written by an
/// older version). With [snapToDay] (an all-day Calendar item) the value is
/// always its local day's midnight.
StoredDate readStoredDate(
  DateTime? instant,
  String? day, {
  bool snapToDay = false,
}) {
  final midnight = day == null || day == fromOlderVersion
      ? null
      : localMidnightOf(day);
  if (midnight != null) return (at: midnight, dateOnly: true);
  if (instant == null) return (at: null, dateOnly: null);
  final local = instant.toLocal();
  if (snapToDay) {
    return (at: DateTime(local.year, local.month, local.day), dateOnly: true);
  }
  // A day this version cannot read is treated like one from an older
  // version rather than lost.
  return (at: local, dateOnly: day == null ? false : null);
}

/// The two columns for [at]: a date-only value's day and its local midnight
/// here, or a moment and no day.
({DateTime? instant, String? day}) storedDateOf(DateTime? at, bool dateOnly) {
  if (at == null) return (instant: null, day: null);
  if (!dateOnly) return (instant: at, day: null);
  final local = at.toLocal();
  return (
    instant: DateTime(local.year, local.month, local.day),
    day: isoDateOf(local),
  );
}

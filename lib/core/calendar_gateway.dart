import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A calendar known to the device.
class CalendarInfo {
  const CalendarInfo({
    required this.id,
    required this.name,
    this.accountName,
    this.writable = true,
  });
  final String id;
  final String name;
  final String? accountName;
  final bool writable;
  String get displayName => accountName == null || accountName!.isEmpty
      ? name
      : '$name · $accountName';
}

enum CalendarFrequency { daily, weekly, monthly, yearly }

/// Platform-agnostic recurrence description attached to a mirrored event so
/// the system calendar generates the whole series natively (one repeating
/// event) instead of one dated event per occurrence. Kept free of
/// `device_calendar` types — the gateway impl translates it to an RRULE.
///
/// Mirrors the structure of the domain `RecurrenceRule` + end condition;
/// the [until]/[count] pair is mutually exclusive (the `Item` invariant
/// guarantees it, and iCalendar forbids UNTIL+COUNT together).
class CalendarRecurrence {
  const CalendarRecurrence({
    required this.frequency,
    this.interval = 1,
    this.byWeekdays = const [],
    this.monthlyWeek,
    this.monthlyWeekday,
    this.monthDay,
    this.until,
    this.count,
  });

  final CalendarFrequency frequency;
  final int interval;

  /// Weekly: weekdays the event repeats on, `DateTime.monday`(1)..
  /// `DateTime.sunday`(7). Empty = the start date's own weekday.
  final List<int> byWeekdays;

  /// Monthly "Nth weekday": which week (1..4, or -1 = last) and which
  /// weekday (1..7). Both null = repeat on the start date's day-of-month.
  final int? monthlyWeek;
  final int? monthlyWeekday;

  /// Month-end series only: the day (29..31) the app returns to after a
  /// short month (`RecurrenceRule.intendedDay`), which can differ from the
  /// start date's day. Null for every other series.
  final int? monthDay;

  /// End condition. At most one is non-null.
  final DateTime? until;
  final int? count;
}

/// An event to mirror out to a device calendar. [id] is the platform event
/// id when updating an existing event; null asks the gateway to create a
/// new one and report back the id it was assigned. [recurrence], when set,
/// makes the gateway write a single repeating event.
class CalendarEventDraft {
  const CalendarEventDraft({
    required this.calendarId,
    required this.title,
    required this.start,
    required this.end,
    this.id,
    this.description,
    this.recurrence,
    this.allDay = false,
  });
  final String calendarId;
  final String? id;
  final String title;
  final String? description;
  final DateTime start;
  final DateTime end;
  final CalendarRecurrence? recurrence;

  /// An all-day event on [start]'s local date; [end] is then ignored and the
  /// gateway writes the single day in each platform's own convention.
  final bool allDay;
}

/// An event read back from a device calendar.
class CalendarEventView {
  const CalendarEventView({
    required this.id,
    required this.title,
    this.start,
    this.end,
    this.allDay = false,
  });
  final String id;
  final String title;

  /// Local start. For an [allDay] event, local midnight of its first day.
  final DateTime? start;
  final DateTime? end;
  final bool allDay;
}

/// Platform-agnostic system-calendar port.
///
/// The concrete impl lives in
/// `lib/infrastructure/device_calendar_gateway.dart` and wraps
/// `device_calendar` (including timezone conversion). Tests use an in-memory
/// fake. This indirection is what lets the sync service be unit-tested and
/// keeps `device_calendar`'s `TZDateTime` types out of the feature code.
abstract class CalendarGateway {
  Future<bool> requestPermissions();

  /// Read-only permission check. Automatic runs must never prompt.
  Future<bool> hasPermissions();

  /// Returns an empty list only when the device query succeeds with no
  /// calendars. Provider failures throw so callers can offer recovery.
  Future<List<CalendarInfo>> listCalendars();

  /// Create or update [draft]. Returns the platform event id (the existing
  /// one when [CalendarEventDraft.id] was supplied, or a freshly assigned
  /// one when it was null), or null if the write failed.
  Future<String?> upsertEvent(CalendarEventDraft draft);

  /// Which of [eventIds] still exist in [calendarId], in one query. Null when
  /// the lookup failed, so callers keep their ids and let the write decide.
  ///
  /// [upsertEvent] cannot detect an event removed in the calendar app: Android
  /// reports success for an update of a missing row, iOS reports a failure.
  Future<Set<String>?> existingEventIds({
    required String calendarId,
    required Iterable<String> eventIds,
  });

  /// True only when deletion or absence is confirmed. False retains local
  /// ownership so transient permission/provider failures can be retried.
  Future<bool> deleteEvent({
    required String calendarId,
    required String eventId,
  });

  Future<List<CalendarEventView>> eventsInRange({
    required String calendarId,
    required DateTime from,
    required DateTime to,
  });
}

final calendarGatewayProvider = Provider<CalendarGateway>((ref) {
  throw UnimplementedError('calendarGatewayProvider must be overridden');
});

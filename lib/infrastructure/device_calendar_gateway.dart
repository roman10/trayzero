import 'package:device_calendar/device_calendar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/calendar_gateway.dart';

/// Default [CalendarGateway] backed by `device_calendar`.
///
/// All `device_calendar` / `TZDateTime` types are confined to this file.
/// Times are converted using `tz.local`, which is configured at startup by
/// `configureLocalTimeZone()` (see `lib/infrastructure/time_zone.dart`);
/// without that, `tz.local` is UTC and mirrored events land at the wrong
/// wall-clock time.
/// The start and end `device_calendar` wants for a one-day all-day event on
/// [day]'s date: both are [day]'s local midnight.
///
/// The plugin (4.3.3, `createOrUpdateEvent`) treats an all-day end as the
/// event's last day, inclusive, and does the platform conversion itself: on
/// Android it moves both ends to UTC midnight and adds a day to the end, as
/// CalendarContract requires; on iOS it keeps local midnights and EventKit
/// reads the end's date as the last day. Passing the next midnight as the end
/// therefore published a two-day event.
@visibleForTesting
(tz.TZDateTime, tz.TZDateTime) allDayEventBounds(DateTime day) {
  final midnight = tz.TZDateTime(tz.local, day.year, day.month, day.day);
  return (midnight, midnight);
}

class DeviceCalendarGateway implements CalendarGateway {
  final DeviceCalendarPlugin _plugin = DeviceCalendarPlugin();

  /// Android only, see `CalendarEventsChannel.kt`.
  @visibleForTesting
  static const eventsChannel = MethodChannel('app.cleartray/calendar_events');

  @override
  Future<bool> hasPermissions() async {
    final result = await _plugin.hasPermissions();
    return result.isSuccess && (result.data ?? false);
  }

  @override
  Future<bool> requestPermissions() async {
    // Trust an existing grant first: avoids a redundant prompt when the user
    // taps "Grant"/"Retry" again, and sidesteps the Android quirk where a
    // fresh requestPermissions() can report the pre-grant state.
    final has = await _plugin.hasPermissions();
    if (has.isSuccess && (has.data ?? false)) return true;
    final res = await _plugin.requestPermissions();
    if (res.isSuccess && (res.data ?? false)) return true;
    // The Android grant can land a tick after the dialog returns; re-check
    // before concluding it was denied.
    final recheck = await _plugin.hasPermissions();
    return recheck.isSuccess && (recheck.data ?? false);
  }

  @override
  Future<List<CalendarInfo>> listCalendars() async {
    var res = await _plugin.retrieveCalendars();
    // device_calendar on Android intermittently returns an empty list on the
    // first call right after the permission grant propagates to the system
    // CalendarProvider. A single retry after a short delay reliably picks the
    // calendars up. Only retry the genuinely-empty case — leave real errors
    // alone so they surface rather than masquerading as "no calendars".
    if (res.isSuccess && (res.data?.isEmpty ?? true)) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      res = await _plugin.retrieveCalendars();
    }
    if (!res.isSuccess) {
      throw StateError(
        'Device calendar lookup failed (codes: '
        '${res.errors.map((e) => e.errorCode).join(',')})',
      );
    }
    return (res.data ?? const <Calendar>[])
        .where((c) => (c.id ?? '').isNotEmpty)
        .map(
          (c) => CalendarInfo(
            id: c.id!,
            name: c.name ?? c.id ?? 'Unnamed',
            accountName: c.accountName,
            writable: c.isReadOnly != true,
          ),
        )
        .toList();
  }

  @override
  Future<String?> upsertEvent(CalendarEventDraft draft) async {
    final (start, end) = draft.allDay
        ? allDayEventBounds(draft.start)
        : (
            tz.TZDateTime.from(draft.start, tz.local),
            tz.TZDateTime.from(draft.end, tz.local),
          );
    final event = Event(
      draft.calendarId,
      eventId: draft.id,
      title: draft.title,
      description: draft.description,
      start: start,
      end: end,
      allDay: draft.allDay,
      // device_calendar 4.3.3 always writes STATUS on Android, null when
      // unset, and CalendarProvider2 rejects every update whose STATUS is
      // null (upstream issue #467). Inserts don't hit that check.
      status: EventStatus.Confirmed,
      recurrenceRule: draft.recurrence == null
          ? null
          : toDeviceRecurrence(draft.recurrence!, draft.start),
    );
    final res = await _plugin.createOrUpdateEvent(event);
    if (res?.isSuccess ?? false) return res!.data;
    return null;
  }

  /// Translate the platform-agnostic [CalendarRecurrence] into a
  /// `device_calendar` RRULE. [start] supplies the day-of-month / weekday
  /// anchor when the recurrence doesn't specify one explicitly.
  @visibleForTesting
  RecurrenceRule toDeviceRecurrence(CalendarRecurrence r, DateTime start) {
    final freq = switch (r.frequency) {
      CalendarFrequency.daily => RecurrenceFrequency.Daily,
      CalendarFrequency.weekly => RecurrenceFrequency.Weekly,
      CalendarFrequency.monthly => RecurrenceFrequency.Monthly,
      CalendarFrequency.yearly => RecurrenceFrequency.Yearly,
    };
    // 1..7 (Mon..Sun) → DayOfWeek (Monday..Sunday, 0-indexed).
    DayOfWeek dow(int weekday) => DayOfWeek.values[weekday - 1];

    List<DayOfWeek>? daysOfWeek;
    int? dayOfMonth;
    MonthOfYear? monthOfYear;
    WeekNumber? weekOfMonth;

    switch (r.frequency) {
      case CalendarFrequency.weekly:
        daysOfWeek = (r.byWeekdays.isEmpty ? [start.weekday] : r.byWeekdays)
            .map(dow)
            .toList();
      case CalendarFrequency.monthly:
        if (r.monthlyWeek != null && r.monthlyWeekday != null) {
          weekOfMonth = r.monthlyWeek == -1 || r.monthlyWeek! >= 5
              ? WeekNumber.Last
              : WeekNumber.values[r.monthlyWeek! - 1];
          daysOfWeek = [dow(r.monthlyWeekday!)];
        } else {
          // Neither platform takes a list of days or BYSETPOS here, so only
          // the 31st is exact: -1 is the month's last day, as the app clamps.
          // A 29th/30th skips months too short for it in the calendar.
          final day = r.monthDay ?? start.day;
          dayOfMonth = day == 31 ? -1 : day;
        }
      case CalendarFrequency.yearly:
        // 29 Feb: the last day of February, which is what the app lands on.
        if (r.monthDay == 29) {
          monthOfYear = MonthOfYear.Feburary;
          dayOfMonth = -1;
        }
      case CalendarFrequency.daily:
        break;
    }

    return RecurrenceRule(
      freq,
      interval: r.interval,
      endDate: r.until,
      totalOccurrences: r.count,
      daysOfWeek: daysOfWeek,
      dayOfMonth: dayOfMonth,
      monthOfYear: monthOfYear,
      weekOfMonth: weekOfMonth,
    );
  }

  @override
  Future<Set<String>?> existingEventIds({
    required String calendarId,
    required Iterable<String> eventIds,
  }) async {
    final ids = eventIds.toList();
    if (ids.isEmpty) return {};
    // On Android the plugin reads every occurrence of a repeating event there
    // will ever be, which takes minutes; on iOS it looks each id up.
    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        final found = await eventsChannel.invokeListMethod<String>('existing', {
          'calendarId': calendarId,
          'eventIds': ids,
        });
        return found?.toSet();
      } on PlatformException {
        return null;
      }
    }
    final res = await _plugin.retrieveEvents(
      calendarId,
      RetrieveEventsParams(eventIds: ids),
    );
    if (!res.isSuccess || res.data == null) return null;
    return {
      for (final e in res.data!)
        if (e.eventId != null) e.eventId!,
    };
  }

  @override
  Future<bool> deleteEvent({
    required String calendarId,
    required String eventId,
  }) async {
    final res = await _plugin.deleteEvent(calendarId, eventId);
    if (res.isSuccess && (res.data ?? false)) return true;
    // Users can remove the event in their calendar app. Confirm absence;
    // unsuccessful lookups still retain ownership for a later retry.
    final remaining = await existingEventIds(
      calendarId: calendarId,
      eventIds: [eventId],
    );
    return remaining != null && remaining.isEmpty;
  }

  @override
  Future<List<CalendarEventView>> eventsInRange({
    required String calendarId,
    required DateTime from,
    required DateTime to,
  }) async {
    final res = await _plugin.retrieveEvents(
      calendarId,
      RetrieveEventsParams(startDate: from, endDate: to),
    );
    if (!res.isSuccess) throw StateError('Calendar event lookup failed');
    return (res.data ?? const <Event>[])
        .where((e) => e.eventId != null)
        .map(
          (e) => CalendarEventView(
            id: e.eventId!,
            title: e.title ?? '',
            // The plugin hands back an all-day start as midnight in the
            // event's own zone; its date, not the instant, is the day.
            start: e.allDay == true && e.start != null
                ? DateTime(e.start!.year, e.start!.month, e.start!.day)
                : e.start?.toLocal(),
            end: e.end?.toLocal(),
            allDay: e.allDay ?? false,
          ),
        )
        .toList();
  }
}

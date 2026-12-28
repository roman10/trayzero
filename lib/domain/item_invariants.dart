import 'calendar_slot.dart';
import 'entities/entities.dart';
import 'today_focus.dart';

/// An explicit filing decision reopens completed work. Calendar commitments
/// require a date; callers must obtain it before changing the destination.
Item changeItemStatus(Item item, ItemStatus status, {DateTime? dueAt}) {
  final due = dueAt ?? item.dueAt;
  if (status == ItemStatus.calendar && due == null) {
    throw ArgumentError('Calendar items require a due date');
  }
  return enforceItemInvariants(
    item.copyWith(
      status: status,
      dueAt: dueAt,
      dueDateOnly: dueAt == null ? null : false,
      clearDeferUntil:
          status == ItemStatus.calendar && item.status != ItemStatus.calendar,
      // A newly picked date and time is a timed slot (ADR 0019).
      isAllDay: status == ItemStatus.calendar && dueAt != null ? false : null,
      clearCompletedAt:
          status != ItemStatus.done && status != ItemStatus.trashed,
      clearPreviousStatus:
          status != ItemStatus.done && status != ItemStatus.trashed,
    ),
  );
}

/// Moves a Calendar item to [day], keeping what else its date says: a timed
/// one its local wall-clock time, also across a clock change, and a date
/// without a time stays one (ADR 0019, ADR 0032). The repeat rule is untouched
/// and counts from the new day, as when the date is changed in the editor.
Item moveCalendarItemToDay(Item item, DateTime day) {
  assert(item.status == ItemStatus.calendar);
  final dateOnly = item.dueIsDate;
  final time = item.dueAt;
  return item.copyWith(
    dueAt: dateOnly || time == null
        ? startOfDay(day)
        : DateTime(
            day.year,
            day.month,
            day.day,
            time.hour,
            time.minute,
            time.second,
          ),
    dueDateOnly: dateOnly,
  );
}

/// Takes a Calendar item off the calendar (issue #18): it becomes a Next
/// action with no date. Everything that only means something on a scheduled
/// item goes with the date — All day, Just show up, and the repeat, which
/// with no date to advance would silently end the series on completion.
/// [restoreSchedule] undoes it.
Item unscheduleCalendarItem(Item item) {
  assert(item.status == ItemStatus.calendar);
  return enforceItemInvariants(
    item.copyWith(
      status: ItemStatus.nextAction,
      clearDueAt: true,
      isAllDay: false,
      isAppointment: false,
      clearRecurrence: true,
      recurrenceInterval: 1,
    ),
  );
}

/// Puts back on [current] what [unscheduleCalendarItem] took from [before],
/// leaving every other field as it is now, so edits made since are kept.
Item restoreSchedule(Item current, Item before) => enforceItemInvariants(
  current.copyWith(
    status: before.status,
    dueAt: before.dueAt,
    dueDateOnly: before.dueDateOnly,
    clearDueAt: before.dueAt == null,
    clearDeferUntil: true,
    isAllDay: before.isAllDay,
    isAppointment: before.isAppointment,
    recurrence: before.recurrence,
    clearRecurrence: before.recurrence == null,
    recurrenceInterval: before.recurrenceInterval,
    recurrenceUntil: before.recurrenceUntil,
    clearRecurrenceUntil: before.recurrenceUntil == null,
    recurrenceCount: before.recurrenceCount,
    clearRecurrenceCount: before.recurrenceCount == null,
    recurrenceDoneCount: before.recurrenceDoneCount,
    recurrenceByWeekdays: before.recurrenceByWeekdays,
    recurrenceMonthlyWeek: before.recurrenceMonthlyWeek,
    recurrenceMonthlyWeekday: before.recurrenceMonthlyWeekday,
    clearRecurrenceMonthlyNth: before.recurrenceMonthlyWeek == null,
    recurrenceMonthDay: before.recurrenceMonthDay,
    clearRecurrenceMonthDay: before.recurrenceMonthDay == null,
  ),
);

/// Every persistence invariant, applied at the write chokepoints
/// (`ItemRepository.upsert`, `SaveItem`, reminder re-arm). Adds the Today
/// focus rule (ADR 0007): moving an Item to Inbox, Someday, Reference, Trash,
/// or a Project row drops its focus, so it can never linger in Today. An
/// Item without a Project has no section (ADR 0015). An all-day Calendar
/// Item's date is local midnight (ADR 0019), which is how its day is read
/// in any zone (ADR 0032).
Item enforceItemInvariants(Item item) {
  final focused = item.focusedAt != null && !canHoldFocus(item.status)
      ? item.copyWith(clearFocusedAt: true)
      : item;
  final sectioned = focused.projectId == null && focused.sectionId != null
      ? focused.copyWith(clearSection: true)
      : focused;
  final due = sectioned.dueAt;
  return isAllDayCalendarItem(sectioned) && !isStartOfDay(due!)
      ? sectioned.copyWith(dueAt: startOfDay(due))
      : sectioned;
}

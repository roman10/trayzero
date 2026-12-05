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

/// Every persistence invariant, applied at the write chokepoints
/// (`ItemRepository.upsert`, `SaveItem`, reminder re-arm). Adds the Today
/// focus rule (ADR 0007): moving an Item to Inbox, Someday, Reference, Trash,
/// or a Project row drops its focus, so it can never linger in Today. An
/// Item without a Project has no section (ADR 0015). An all-day Calendar
/// Item's date is local midnight (ADR 0019).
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

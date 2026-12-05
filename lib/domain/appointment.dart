import 'calendar_slot.dart';
import 'entities/entities.dart';

/// True when [item] is an appointment that was completed after it started,
/// i.e. it happened. Its published event is history worth keeping. One
/// completed before its start was cancelled, so its event is removed.
bool isAttendedAppointment(Item item) =>
    item.isAppointment &&
    item.status == ItemStatus.done &&
    item.previousStatus == ItemStatus.calendar &&
    item.dueAt != null &&
    item.completedAt != null &&
    !item.completedAt!.isBefore(item.dueAt!);

/// True when [item] is an open appointment whose slot has ended by [now]: it
/// is waiting to be completed automatically. Its published event is neither
/// rewritten nor deleted in the meantime, so the completion can hand it to a
/// repeating successor or keep it as history.
bool isEndedAppointment(Item item, DateTime now) =>
    item.isAppointment &&
    item.status == ItemStatus.calendar &&
    item.completedAt == null &&
    item.dueAt != null &&
    !calendarSlotEnd(item)!.isAfter(now);

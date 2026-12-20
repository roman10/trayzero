import '../core/clock.dart';
import '../data/repositories/item_repository.dart';
import '../domain/appointment.dart';
import '../domain/calendar_slot.dart';
import 'complete_item.dart';

/// Completes every appointment (ADR 0016) that has ended, so attendance-only
/// Calendar items never show as overdue. Run on launch and resume.
///
/// Each completion is dated at the appointment's end and goes through
/// [CompleteItem], so reminders are cancelled and a repeating appointment
/// advances. A series that was not opened for several cycles catches up
/// occurrence by occurrence until its next one lies in the future.
final class CompletePastAppointments {
  CompletePastAppointments({
    required ItemRepository items,
    required CompleteItem completeItem,
    required Clock clock,
  }) : _items = items,
       _completeItem = completeItem,
       _clock = clock;

  final ItemRepository _items;
  final CompleteItem _completeItem;
  final Clock _clock;
  Future<int>? _running;

  /// Returns how many occurrences were completed. Overlapping calls (launch
  /// and an immediate resume) share one run.
  Future<int> call() => _running ??= _run().whenComplete(() => _running = null);

  Future<int> _run() async {
    var completed = 0;
    // Bounded so a malformed series can never spin: a daily appointment
    // missed for over a year stops here and finishes on the next run.
    for (var pass = 0; pass < 400; pass++) {
      // Slots differ in length (time estimate, all day), so fetch every
      // started appointment and keep the ones whose own slot has ended.
      final now = _clock.now();
      final started = await _items.openAppointmentsStartedBefore(now);
      var progressed = false;
      for (final item in started.where((i) => isEndedAppointment(i, now))) {
        final ended = calendarSlotEnd(item)!;
        // Every occurrence took place, so none is skipped as missed.
        final completion = await _completeItem.complete(
          item.id,
          at: ended,
          catchUp: false,
        );
        if (completion != null) {
          completed++;
          progressed = true;
        }
      }
      // Nothing left, or only rows another writer already finished.
      if (!progressed) break;
    }
    return completed;
  }
}

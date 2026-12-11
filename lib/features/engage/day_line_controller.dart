import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/clock.dart';
import '../../application/current_time.dart';
import '../../domain/calendar_slot.dart';
import '../../domain/day_horizon.dart';
import '../../domain/entities/entities.dart';

/// The wall clock to the minute, for the day line's "now" marker and its
/// "N min until X" window. [currentTimeProvider] only moves at midnight, so
/// this wakes at every minute boundary through the injected [Clock]. Only
/// the day line and "show what fits" watch it.
class MinuteClock extends AutoDisposeNotifier<DateTime> {
  void Function()? _cancel;

  @override
  DateTime build() {
    ref.onDispose(() => _cancel?.call());
    final now = ref.read(clockProvider).now();
    _schedule(now);
    return now;
  }

  void _tick() {
    final now = ref.read(clockProvider).now();
    state = now;
    _schedule(now);
  }

  void _schedule(DateTime now) {
    _cancel?.call();
    final next = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute + 1,
    );
    _cancel = ref.read(clockProvider).scheduleAt(next, _tick);
  }
}

final minuteClockProvider = NotifierProvider.autoDispose<MinuteClock, DateTime>(
  MinuteClock.new,
);

/// Calendar items timed today and already completed: the day line keeps them,
/// struck through.
final _doneTodayCalendarProvider = StreamProvider.autoDispose<List<Item>>((
  ref,
) {
  final day = ref.watch(currentTimeProvider.select(startOfDay));
  return ref
      .watch(itemRepositoryProvider)
      .watchCompletedCalendar(
        from: day,
        to: DateTime(day.year, day.month, day.day + 1),
      );
});

/// Today's Calendar band laid out for the day line, at the current minute.
final dayHorizonProvider = Provider.autoDispose<DayHorizon>((ref) {
  final band = ref.watch(engageCalendarBandProvider);
  return buildDayHorizon(
    band,
    ref.watch(minuteClockProvider),
    done: ref.watch(_doneTodayCalendarProvider).valueOrNull ?? const [],
  );
});

/// How many Calendar items Do's Due group holds beside the day line (see
/// [buildDueGroup]): the "N due" in the Next actions header.
final doDueCountProvider = Provider.autoDispose<int>((ref) {
  final band = ref.watch(engageCalendarBandProvider);
  return buildDueGroup(
    band,
    ref.watch(dayHorizonProvider),
    ref.watch(minuteClockProvider),
    rulerShown: true,
  ).count;
});

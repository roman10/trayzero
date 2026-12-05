import 'package:cleartray/application/process_inbox_decision.dart';
import 'package:cleartray/features/process/process_inbox_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final date = DateTime(2026, 12, 8, 10);

  test('a Calendar filing is an action unless Just show up is on', () {
    final state = ProcessInboxState(
      calendarDate: (date: date, fromCapture: false),
    );
    expect(
      (state.detailDecision() as ToCalendarDecision).isAppointment,
      isFalse,
    );
    expect(
      (state.copyWith(appointment: true).detailDecision() as ToCalendarDecision)
          .isAppointment,
      isTrue,
    );
  });

  test('All day files the Calendar date as all day; off by default', () {
    final state = ProcessInboxState(
      calendarDate: (date: date, fromCapture: true),
    );
    final timed = state.detailDecision() as ToCalendarDecision;
    expect(timed.isAllDay, isFalse);
    expect(timed.dueAt, date);
    expect(timed.keepsCapturedSchedule, isTrue);

    final allDay =
        state
                .copyWith(
                  calendarDate: (
                    date: DateTime(2026, 12, 8),
                    fromCapture: true,
                  ),
                  calendarAllDay: true,
                )
                .detailDecision()
            as ToCalendarDecision;
    expect(allDay.isAllDay, isTrue);
    expect(allDay.dueAt, DateTime(2026, 12, 8));
  });
}

import 'package:cleartray/application/process_inbox_decision.dart';
import 'package:cleartray/domain/entities/entities.dart';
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

  test('the appointment door counts two steps: the question and details', () {
    final appointment = ProcessInboxState(
      step: ProcessStep.detail,
      calendarDate: (date: date, fromCapture: false),
      appointment: true,
    );
    expect(appointment.stepIndex, 1);
    expect(appointment.stepCount, 2);
    expect(appointment.canGoBack, isTrue);

    final day = appointment.copyWith(appointment: false);
    expect(day.stepCount, ProcessStep.values.length);
    expect(day.stepIndex, ProcessStep.values.length - 1);
  });

  test('a next action repeats on its deadline or defer date only', () {
    const none = ProcessInboxState(
      step: ProcessStep.detail,
      recurrence: Recurrence.weekly,
      replaceRecurrence: true,
    );
    expect(none.hasRepeatAnchor, isFalse);
    expect(none.copyWith(dueAt: date).hasRepeatAnchor, isTrue);
    expect(none.copyWith(defer: date).hasRepeatAnchor, isTrue);

    final due =
        none.copyWith(dueAt: date).detailDecision() as ToNextActionDecision;
    expect(due.dueAt, date);
    expect(due.recurrence, Recurrence.weekly);
    expect(due.replaceRecurrence, isTrue);
  });
}

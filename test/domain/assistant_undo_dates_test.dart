import 'dart:convert';

import 'package:cleartray/domain/assistant/assistant_undo.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

// A logged Undo puts a date back on its day after a change of time zone
// (ADR 0032).
void main() {
  final may10 = DateTime(2026, 5, 10);
  Item item({DateTime? due, bool? dueDateOnly, DateTime? defer}) => Item(
    id: 'a',
    title: 'a',
    status: ItemStatus.nextAction,
    dueAt: due,
    dueDateOnly: dueDateOnly,
    deferUntil: defer,
    createdAt: may10,
    updatedAt: may10,
  );

  /// The step as logged where each date's midnight was [shift] away.
  AssistantFieldStep reread(AssistantFieldStep step, Duration shift) {
    final json = jsonDecode(step.encode()) as Map<String, Object?>;
    for (final side in ['before', 'after']) {
      final values = json[side]! as Map<String, Object?>;
      for (final (at, day) in [('due', 'dueDay'), ('defer', 'deferDay')]) {
        if (values[day] is String) {
          values[at] = (values[at]! as int) + shift.inMilliseconds;
        }
      }
    }
    return AssistantUndoStep.decode(jsonEncode(json)) as AssistantFieldStep;
  }

  test('a date comes back on its day, a moment at its instant', () {
    final step = reread(
      AssistantFieldStep(
        item(due: may10, defer: may10),
        item(due: DateTime(2026, 5, 11, 9), defer: DateTime(2026, 5, 9)),
      ),
      const Duration(hours: -9),
    );
    expect((step.before.dueAt, step.before.dueIsDate), (may10, true));
    expect((step.before.deferUntil, step.before.deferIsDate), (may10, true));
    expect(step.after.dueAt, DateTime(2026, 5, 11, 9));
    expect(step.after.dueIsDate, isFalse);
  });

  test('a moment at midnight here stays a moment', () {
    final step = reread(
      AssistantFieldStep(item(due: may10, dueDateOnly: false), item()),
      Duration.zero,
    );
    expect((step.before.dueAt, step.before.dueIsDate), (may10, false));
  });

  test('a step logged without days reads as before', () {
    final json =
        jsonDecode(AssistantFieldStep(item(due: may10), item()).encode())
            as Map<String, Object?>;
    (json['before']! as Map<String, Object?>).remove('dueDay');
    final step =
        AssistantUndoStep.decode(jsonEncode(json)) as AssistantFieldStep;
    expect((step.before.dueAt, step.before.dueIsDate), (may10, true));
  });
}

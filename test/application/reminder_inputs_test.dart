import 'package:cleartray/application/reminder_inputs.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final base = Item(
    id: 'i1',
    title: 'Call Bob',
    notes: 'n',
    status: ItemStatus.calendar,
    dueAt: DateTime(2026, 6, 1, 9),
    deferUntil: DateTime(2026, 5, 30),
    createdAt: DateTime(2026, 5, 1),
    updatedAt: DateTime(2026, 5, 1),
  );

  test('identical item: no reconcile', () {
    expect(reminderInputsChanged(base, base.copyWith()), isFalse);
  });

  test('fields reminders do not read: no reconcile', () {
    final other = base.copyWith(
      contextId: 'c',
      areaId: 'a',
      projectId: 'p',
      timeEstimateMinutes: 45,
      isTwoMin: true,
      updatedAt: DateTime(2026, 6),
    );
    expect(reminderInputsChanged(base, other), isFalse);
  });

  final changes = <String, Item>{
    'status': base.copyWith(status: ItemStatus.done),
    'completedAt': base.copyWith(completedAt: DateTime(2026, 5, 2)),
    'dueAt': base.copyWith(dueAt: DateTime(2026, 6, 1, 10)),
    'deferUntil': base.copyWith(deferUntil: DateTime(2026, 5, 31)),
    'isAllDay': base.copyWith(isAllDay: true),
    'title': base.copyWith(title: 'Call Rob'),
    'notes (dated item)': base.copyWith(notes: 'changed'),
  };
  changes.forEach((name, next) {
    test('$name change reconciles', () {
      expect(reminderInputsChanged(base, next), isTrue);
    });
  });

  test('clearing dueAt reconciles', () {
    expect(
      reminderInputsChanged(base, base.copyWith(clearDueAt: true)),
      isTrue,
    );
  });

  test('clearing deferUntil reconciles', () {
    expect(
      reminderInputsChanged(base, base.copyWith(clearDeferUntil: true)),
      isTrue,
    );
  });

  test('notes of an undated item are not a reminder input', () {
    final undated = base.copyWith(clearDueAt: true);
    expect(
      reminderInputsChanged(undated, undated.copyWith(notes: 'x')),
      isFalse,
    );
    expect(
      reminderInputsChanged(undated, undated.copyWith(clearNotes: true)),
      isFalse,
    );
  });

  test('null and empty notes are the same body', () {
    final empty = base.copyWith(notes: '');
    final none = base.copyWith(clearNotes: true);
    expect(reminderInputsChanged(empty, none), isFalse);
  });
}

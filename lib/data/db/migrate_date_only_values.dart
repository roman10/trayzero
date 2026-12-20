import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/calendar_date.dart';
import 'database.dart';

/// Date columns paired with the day columns schema v37 adds (ADR 0032), by
/// table: instant column to day column.
const datePairColumns = {
  'items': itemDatePairs,
  'projects': projectDatePairs,
};

const itemDatePairs = {
  'due_at': 'due_date',
  'defer_until': 'defer_date',
  'recurrence_until': 'recurrence_until_date',
};

const projectDatePairs = {'due_at': 'due_date'};

/// v36 → v37: gives every date-only value its day (ADR 0032).
///
/// Before v37 a date-only value was the local midnight of its day where it
/// was saved, and "date-only" was read off the value: midnight here. The
/// upgrade reads each value in this device's zone now, as the app showed it
/// just before, so nothing a person sees changes: an all-day Calendar item
/// or a repeat's end date is the local day of its instant, and a due date
/// (off Calendar), start date or Project due date at local midnight is that
/// day. Everything else stays a moment. A value an earlier trip already
/// moved is not told apart from one saved that way.
///
/// Only empty day columns are written, so running it again changes nothing.
/// Sync's field clocks give each day column the clock of its instant
/// column, so a day another device sent before this device had the column
/// (held back until an update, ADR 0020 §6) wins only if it is as new as
/// the instant this device holds. The writes are not captured: every device
/// converts its own rows, the way it showed them.
Future<void> migrateDateOnlyValues(AppDatabase db) async {
  final items = await db
      .customSelect(
        'SELECT id, status, previous_status, is_all_day, due_at, '
        'defer_until, recurrence_until FROM items WHERE (due_at IS NOT NULL AND due_date IS NULL) '
        'OR (defer_until IS NOT NULL AND defer_date IS NULL) '
        'OR (recurrence_until IS NOT NULL AND recurrence_until_date IS NULL)',
      )
      .get();
  for (final row in items) {
    // As `Item.isFromCalendar`. All day is dormant on other lists.
    final status = row.read<String>('status');
    final onCalendar = status == 'calendar' ||
        ((status == 'done' || status == 'trashed') &&
            row.readNullable<String>('previous_status') == 'calendar');
    final allDay = onCalendar && row.read<bool>('is_all_day');
    final due = _local(row.readNullable<int>('due_at'));
    final defer = _local(row.readNullable<int>('defer_until'));
    final until = _local(row.readNullable<int>('recurrence_until'));
    final dueDate = due != null &&
            (allDay || (!onCalendar && isLocalMidnight(due)))
        ? isoDateOf(due)
        : null;
    final deferDate =
        defer != null && isLocalMidnight(defer) ? isoDateOf(defer) : null;
    final untilDate = until == null ? null : isoDateOf(until);
    if (dueDate == null && deferDate == null && untilDate == null) continue;
    await db.customUpdate(
      'UPDATE items SET '
      'due_date = COALESCE(due_date, ?), '
      'defer_date = COALESCE(defer_date, ?), '
      'recurrence_until_date = COALESCE(recurrence_until_date, ?) '
      'WHERE id = ?',
      variables: [
        Variable<String>(dueDate),
        Variable<String>(deferDate),
        Variable<String>(untilDate),
        Variable<String>(row.read<String>('id')),
      ],
    );
  }

  final projects = await db
      .customSelect(
        'SELECT id, due_at FROM projects '
        'WHERE due_at IS NOT NULL AND due_date IS NULL',
      )
      .get();
  for (final row in projects) {
    final due = _local(row.read<int>('due_at'))!;
    if (!isLocalMidnight(due)) continue;
    await db.customUpdate(
      'UPDATE projects SET due_date = ? WHERE id = ?',
      variables: [
        Variable<String>(isoDateOf(due)),
        Variable<String>(row.read<String>('id')),
      ],
    );
  }

  final states = await db
      .customSelect(
        'SELECT table_name, row_id, field_clocks FROM sync_rows '
        "WHERE table_name IN ('items', 'projects')",
      )
      .get();
  for (final row in states) {
    final pairs = datePairColumns[row.read<String>('table_name')]!;
    final clocks =
        jsonDecode(row.read<String>('field_clocks')) as Map<String, Object?>;
    final copied = {
      for (final MapEntry(key: instant, value: day) in pairs.entries)
        if (clocks.containsKey(instant) && !clocks.containsKey(day))
          day: clocks[instant],
    };
    if (copied.isEmpty) continue;
    await db.customUpdate(
      'UPDATE sync_rows SET field_clocks = ? '
      'WHERE table_name = ? AND row_id = ?',
      variables: [
        Variable<String>(jsonEncode({...clocks, ...copied})),
        Variable<String>(row.read<String>('table_name')),
        Variable<String>(row.read<String>('row_id')),
      ],
    );
  }
}

/// Drift stores a DateTime as Unix seconds.
DateTime? _local(int? seconds) => seconds == null
    ? null
    : DateTime.fromMillisecondsSinceEpoch(seconds * 1000);

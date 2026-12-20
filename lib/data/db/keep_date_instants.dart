import 'package:drift/drift.dart';

import 'migrate_date_only_values.dart' show datePairColumns;

/// [row] as an update of a stored row of [table] that leaves a date's instant
/// as it is when the row already holds the same day (ADR 0032).
///
/// A row is saved whole, and the instant of a date is local midnight where it
/// was saved. Without this, editing only the title of a date saved in another
/// zone would rewrite its instant, and sync would send the date as changed
/// now, over a newer one this device has not seen yet. A day that is new,
/// changed or from an older version (empty) is written with its instant.
Insertable<D> keepingDateInstants<D>(
  TableInfo<Table, D> table,
  Insertable<D> row,
) {
  final values = row.toColumns(false);
  for (final MapEntry(key: instant, value: day)
      in datePairColumns[table.actualTableName]!.entries) {
    final newInstant = values[instant];
    final newDay = values[day];
    if (newInstant == null || newDay == null) continue;
    // Unqualified: in UPDATE and ON CONFLICT DO UPDATE, the stored row. A
    // null new day (a moment, or no date) never equals it.
    final storedDay = CustomExpression<String>('"$day"');
    final storedInstant = CustomExpression<DateTime>('"$instant"');
    values[instant] = CaseWhenExpression<DateTime>(
      cases: [
        CaseWhen(
          storedInstant.isNotNull() &
              storedDay.equalsExp(newDay as Expression<String>),
          then: storedInstant,
        ),
      ],
      orElse: newInstant as Expression<DateTime>,
    );
  }
  return RawValuesInsertable(values);
}

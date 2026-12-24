import 'package:collection/collection.dart';
import 'package:drift/drift.dart';

/// Goes up each time the device changes time zone; see [rereadAllRows].
int _zoneGeneration = 0;

/// Makes every watched query deliver its rows again, changed or not. A
/// `DateTime` keeps the clock time of the zone it was made in, yet equals one
/// for the same instant made after the device moved, so without this open
/// screens would show the old zone's times until a restart (ADR 0032).
void rereadAllRows(GeneratedDatabase db) {
  _zoneGeneration++;
  db.markTablesUpdated(db.allTables);
}

extension _DistinctInZone<T> on Stream<T> {
  Stream<T> _distinctInZone(bool Function(T, T) equals) =>
      map((value) => (_zoneGeneration, value))
          .distinct((a, b) => a.$1 == b.$1 && equals(a.$2, b.$2))
          .map((tagged) => tagged.$2);
}

/// Drift re-runs a watched query after every write to any table it reads and
/// emits the result even when it is unchanged, so one saved Item would
/// otherwise rebuild every list on screen. These drop such repeats.
extension DistinctRows<T> on Stream<List<T>> {
  /// Skips results whose rows equal the previous ones. Only for rows with
  /// value equality: Drift data classes (`ItemRow`, ...), not `TypedResult`
  /// or `QueryRow`.
  Stream<List<T>> distinctRows() =>
      _distinctInZone(const ListEquality<Object?>().equals);
}

extension DistinctValue<T> on Stream<T> {
  /// Skips values deeply equal to the previous one: for maps, lists and
  /// primitives built from aggregate queries.
  Stream<T> distinctDeep() =>
      _distinctInZone(const DeepCollectionEquality().equals);
}

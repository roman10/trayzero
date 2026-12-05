import 'package:collection/collection.dart';

/// Drift re-runs a watched query after every write to any table it reads and
/// emits the result even when it is unchanged, so one saved Item would
/// otherwise rebuild every list on screen. These drop such repeats.
extension DistinctRows<T> on Stream<List<T>> {
  /// Skips results whose rows equal the previous ones. Only for rows with
  /// value equality: Drift data classes (`ItemRow`, ...), not `TypedResult`
  /// or `QueryRow`.
  Stream<List<T>> distinctRows() =>
      distinct((a, b) => const ListEquality<Object?>().equals(a, b));
}

extension DistinctValue<T> on Stream<T> {
  /// Skips values deeply equal to the previous one: for maps, lists and
  /// primitives built from aggregate queries.
  Stream<T> distinctDeep() =>
      distinct((a, b) => const DeepCollectionEquality().equals(a, b));
}

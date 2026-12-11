import '../../domain/entities/entities.dart';

/// Rows a sync wrote or removed, by table: what changed on this device, for
/// device effects such as reminders and attachment files.
final class SyncChanges {
  final Map<String, Set<String>> written = {};
  final Map<String, Set<String>> removed = {};

  /// Items as this device held them before the sync, for the items the
  /// incoming changes name: null for one it did not hold. Lets device
  /// effects skip an item whose relevant fields did not change, as when a
  /// snapshot is read again or another device edits only tags or order. An
  /// item changed only by a repair has no entry: treat it as changed.
  final Map<String, Item?> itemsBefore = {};

  bool get isEmpty =>
      written.values.every((ids) => ids.isEmpty) &&
      removed.values.every((ids) => ids.isEmpty);
  bool get isNotEmpty => !isEmpty;

  Set<String> get tables => {...written.keys, ...removed.keys};

  void wrote(String table, String rowId) {
    (written[table] ??= {}).add(rowId);
    removed[table]?.remove(rowId);
  }

  void removedRow(String table, String rowId) {
    (removed[table] ??= {}).add(rowId);
    written[table]?.remove(rowId);
  }
}

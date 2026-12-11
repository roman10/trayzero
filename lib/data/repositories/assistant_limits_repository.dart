import 'package:drift/drift.dart';

import '../../domain/assistant/assistant_limits.dart';
import '../../domain/entities/entities.dart';
import '../db/database.dart';
import '../db/distinct_rows.dart';
import '../mappers.dart';

/// What the person hid from every AI assistant on this device (ADR 0023 §6).
/// In the database rather than the preferences, so it is read in the same
/// transaction as the data it limits, and a failed read fails the call.
class AssistantLimitsRepository {
  AssistantLimitsRepository(this._db);
  final AppDatabase _db;

  static const _includeNotes = 'include_notes';

  SimpleSelectStatement<$AssistantHiddenAreasTable, AssistantHiddenAreaRow>
  get _hidden =>
      _db.select(_db.assistantHiddenAreas)
        ..orderBy([(t) => OrderingTerm.asc(t.name)]);

  SimpleSelectStatement<$AssistantSettingsTable, AssistantSettingRow>
  get _notes =>
      _db.select(_db.assistantSettings)
        ..where((t) => t.name.equals(_includeNotes));

  Future<AssistantLimits> get() async => AssistantLimits(
    hiddenAreas: _areas(await _hidden.get()),
    includeNotes: _included(await _notes.getSingleOrNull()),
  );

  Stream<List<HiddenArea>> watchHiddenAreas() =>
      _hidden.watch().distinctRows().map(_areas);

  Stream<bool> watchIncludeNotes() =>
      _notes.watchSingleOrNull().map(_included).distinct();

  Future<void> hide(Area area) => _db
      .into(_db.assistantHiddenAreas)
      .insertOnConflictUpdate(
        AssistantHiddenAreasCompanion.insert(areaId: area.id, name: area.name),
      );

  /// Shows [area] to assistants again, whether it was hidden by id or name.
  Future<void> show(Area area) => _db.transaction(() async {
    for (final h in _areas(await _hidden.get())) {
      if (isAreaHidden(area, [h])) await _remove(h);
    }
  });

  /// Lets go of a hidden Area that no longer exists, which shows what has no
  /// Area again. An Area that took its name stays hidden, now for itself.
  Future<void> forget(HiddenArea lost) => _db.transaction(() async {
    for (final row in await _db.select(_db.areas).get()) {
      final area = row.toEntity();
      if (isAreaHidden(area, [lost])) await hide(area);
    }
    await _remove(lost);
  });

  Future<void> _remove(HiddenArea hidden) => (_db.delete(
    _db.assistantHiddenAreas,
  )..where((t) => t.areaId.equals(hidden.id))).go();

  Future<void> setIncludeNotes(bool include) => _db
      .into(_db.assistantSettings)
      .insertOnConflictUpdate(
        AssistantSettingsCompanion.insert(
          name: _includeNotes,
          value: '$include',
        ),
      );

  static List<HiddenArea> _areas(List<AssistantHiddenAreaRow> rows) => [
    for (final r in rows) (id: r.areaId, name: r.name),
  ];

  /// On until the person turns it off. A value that cannot be read is off.
  static bool _included(AssistantSettingRow? row) =>
      row == null || row.value == 'true';
}

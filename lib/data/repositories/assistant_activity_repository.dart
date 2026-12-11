import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/assistant/assistant_activity.dart';
import '../../domain/assistant/assistant_client.dart';
import '../../domain/assistant/assistant_undo.dart';
import '../db/database.dart';

/// What AI assistants did on this device (ADR 0023 §7). Device-local.
class AssistantActivityRepository {
  AssistantActivityRepository(this._db);
  final AppDatabase _db;

  /// Entries from [since] on, newest first, at most [limit].
  Stream<List<AssistantActivity>> watch({
    required DateTime since,
    int? limit,
  }) => _db
      .customSelect(
        'SELECT a.*, EXISTS (SELECT 1 FROM assistant_undo_steps s '
        'WHERE s.activity_id = a.id) AS has_steps '
        'FROM assistant_activity a WHERE a.at >= ? '
        'ORDER BY a.at DESC, a.id DESC LIMIT ?',
        variables: [Variable(since), Variable(limit ?? -1)],
        readsFrom: {_db.assistantActivities, _db.assistantUndoSteps},
      )
      .watch()
      .map((rows) => [for (final row in rows) _entry(row)]);

  Future<AssistantActivity?> get(int id) async {
    final row = await _db
        .customSelect(
          'SELECT a.*, EXISTS (SELECT 1 FROM assistant_undo_steps s '
          'WHERE s.activity_id = a.id) AS has_steps '
          'FROM assistant_activity a WHERE a.id = ?',
          variables: [Variable(id)],
        )
        .getSingleOrNull();
    return row == null ? null : _entry(row);
  }

  Future<int> add(
    AssistantClientKey key,
    String tool, {
    required DateTime at,
    required AssistantActivityState state,
    AssistantActivityDetail detail = const AssistantActivityDetail(),
    int calls = 1,
  }) => _db
      .into(_db.assistantActivities)
      .insert(
        AssistantActivitiesCompanion.insert(
          clientKey: key.value,
          tool: tool,
          at: at,
          state: state.name,
          detail: jsonEncode(detail.toJson()),
          calls: Value(calls),
        ),
      );

  /// Counts more reads into entry [id].
  Future<void> setCalls(
    int id, {
    required int calls,
    required DateTime at,
    required AssistantActivityDetail detail,
  }) => (_db.update(_db.assistantActivities)..where((t) => t.id.equals(id)))
      .write(
        AssistantActivitiesCompanion(
          calls: Value(calls),
          at: Value(at),
          detail: Value(jsonEncode(detail.toJson())),
        ),
      );

  Future<void> setState(
    int id,
    AssistantActivityState state,
    AssistantActivityDetail detail,
  ) => (_db.update(_db.assistantActivities)..where((t) => t.id.equals(id)))
      .write(
        AssistantActivitiesCompanion(
          state: Value(state.name),
          detail: Value(jsonEncode(detail.toJson())),
        ),
      );

  /// Throws when entry [id] is gone.
  Future<void> addStep(int id, AssistantUndoStep step) => _db
      .into(_db.assistantUndoSteps)
      .insert(
        AssistantUndoStepsCompanion.insert(activityId: id, step: step.encode()),
      );

  /// What undoing entry [id] takes, oldest first.
  Future<List<AssistantUndoStep>> steps(int id) async {
    final rows =
        await (_db.select(_db.assistantUndoSteps)
              ..where((t) => t.activityId.equals(id))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    return [for (final r in rows) AssistantUndoStep.decode(r.step)];
  }

  Future<void> removeSteps(int id) => (_db.delete(
    _db.assistantUndoSteps,
  )..where((t) => t.activityId.equals(id))).go();

  /// Deletes entries from before [before], then the oldest beyond
  /// [maxEntries]: reads first, since an entry that wrote holds its Undo.
  Future<void> purge({required DateTime before, required int maxEntries}) =>
      _db.transaction(() async {
        await (_db.delete(
          _db.assistantActivities,
        )..where((t) => t.at.isSmallerThanValue(before))).go();
        await _db.customUpdate(
          'DELETE FROM assistant_activity WHERE id IN ('
          'SELECT id FROM assistant_activity '
          "ORDER BY (state = 'read') ASC, at DESC, id DESC "
          'LIMIT -1 OFFSET ?)',
          variables: [Variable(maxEntries)],
          updates: {_db.assistantActivities, _db.assistantUndoSteps},
          updateKind: UpdateKind.delete,
        );
      });

  Future<void> clear() => _db.delete(_db.assistantActivities).go();

  AssistantActivity _entry(QueryRow row) {
    final state =
        AssistantActivityState.values.asNameMap()[row.read<String>('state')] ??
        AssistantActivityState.read;
    final key = row.read<String>('client_key').split('\n');
    Object? detail;
    try {
      detail = jsonDecode(row.read<String>('detail'));
    } on FormatException {
      // Shown without its details.
    }
    return AssistantActivity(
      id: row.read<int>('id'),
      key: AssistantClientKey(
        key.first,
        key.length == 1 ? null : key.skip(1).join('\n'),
      ),
      tool: row.read<String>('tool'),
      at: row.read<DateTime>('at'),
      state: state,
      calls: row.read<int>('calls'),
      detail: AssistantActivityDetail.fromJson(detail),
      canUndo:
          state == AssistantActivityState.applied &&
          row.read<bool>('has_steps'),
    );
  }
}

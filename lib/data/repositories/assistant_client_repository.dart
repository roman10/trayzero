import 'package:drift/drift.dart';

import '../../domain/assistant/assistant_client.dart';
import '../db/database.dart';
import '../db/distinct_rows.dart';

/// Approved AI assistant apps on this device (ADR 0023 §3). Device-local.
class AssistantClientRepository {
  AssistantClientRepository(this._db);
  final AppDatabase _db;

  /// Every approved app, most recently used first.
  Stream<List<AssistantClient>> watchAll() {
    final query = _db.select(_db.assistantClients)
      ..orderBy([
        (t) => OrderingTerm.desc(t.lastUsedAt),
        (t) => OrderingTerm.desc(t.approvedAt),
      ]);
    return query.watch().distinctRows().map(
      (rows) => rows.map(_toEntity).toList(),
    );
  }

  Future<AssistantClient?> get(AssistantClientKey key) async {
    final row = await (_db.select(
      _db.assistantClients,
    )..where((t) => t.clientKey.equals(key.value))).getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  Future<void> save(AssistantClient client) => _db
      .into(_db.assistantClients)
      .insertOnConflictUpdate(
        AssistantClientsCompanion.insert(
          clientKey: client.key.value,
          name: client.key.name,
          parentPath: Value(client.key.parentPath),
          access: client.access.name,
          approvedAt: client.approvedAt,
          lastUsedAt: Value(client.lastUsedAt),
          asksFirst: Value(client.asksFirst),
        ),
      );

  /// An app that loses the right to change items asks again once it is given
  /// back.
  Future<void> setAccess(AssistantClientKey key, AssistantAccess access) =>
      (_db.update(
        _db.assistantClients,
      )..where((t) => t.clientKey.equals(key.value))).write(
        AssistantClientsCompanion(
          access: Value(access.name),
          asksFirst: access.allows(AssistantAccess.change)
              ? const Value.absent()
              : const Value(true),
        ),
      );

  /// Sets whether the person reviews the changes of [key], or of every app
  /// that can change items now. An app approved later asks.
  Future<void> setAsksFirst(bool asks, {AssistantClientKey? key}) =>
      (_db.update(_db.assistantClients)..where(
            (t) => Expression.and([
              if (key != null) t.clientKey.equals(key.value),
              if (!asks) t.access.equals(AssistantAccess.change.name),
            ], ifEmpty: const Constant(true)),
          ))
          .write(AssistantClientsCompanion(asksFirst: Value(asks)));

  Future<void> touch(AssistantClientKey key, DateTime at) =>
      (_db.update(_db.assistantClients)
            ..where((t) => t.clientKey.equals(key.value)))
          .write(AssistantClientsCompanion(lastUsedAt: Value(at)));

  Future<void> delete(AssistantClientKey key) => (_db.delete(
    _db.assistantClients,
  )..where((t) => t.clientKey.equals(key.value))).go();

  static AssistantClient _toEntity(AssistantClientRow row) => AssistantClient(
    key: AssistantClientKey(row.name, row.parentPath),
    access:
        AssistantAccess.values.asNameMap()[row.access] ?? AssistantAccess.read,
    approvedAt: row.approvedAt,
    lastUsedAt: row.lastUsedAt,
    asksFirst: row.asksFirst,
  );
}

import 'package:drift/drift.dart';

import '../../domain/context_names.dart';
import '../mappers.dart';
import 'database.dart';

/// Merges contexts with exactly the same name into one
/// ([planDuplicateContextMerge]): their Items, and the Projects they are the
/// default of, move to the survivor and the other contexts are deleted. Runs
/// once in the v22 → v23 upgrade and inside every restore, so a backup that
/// already holds duplicates collapses too.
///
/// Reads whole `contexts` rows, unchanged since v1, and only the Items'
/// `context_id` and the Projects' `default_context_id` (added before it in
/// the same upgrade). A later migration that adds a `contexts` column must
/// run before it. Idempotent.
Future<void> mergeDuplicateContexts(AppDatabase db) async {
  final contexts = await db.select(db.contexts).get();
  if (contexts.length < 2) return;
  final count = db.items.id.count();
  final counted = db.selectOnly(db.items)
    ..addColumns([db.items.contextId, count])
    ..where(db.items.contextId.isNotNull())
    ..groupBy([db.items.contextId]);
  final itemCounts = {
    for (final row in await counted.get())
      row.read(db.items.contextId)!: row.read(count)!,
  };
  final merges = planDuplicateContextMerge(
    contexts.map((r) => r.toEntity()),
    itemCounts,
  );
  if (merges.isEmpty) return;
  await db.batch((b) {
    for (final MapEntry(key: from, value: into) in merges.entries) {
      // Like deleting a context, this leaves updatedAt alone.
      b.update(
        db.items,
        ItemsCompanion(contextId: Value(into)),
        where: (t) => t.contextId.equals(from),
      );
      b.update(
        db.projects,
        ProjectsCompanion(defaultContextId: Value(into)),
        where: (t) => t.defaultContextId.equals(from),
      );
      b.deleteWhere(db.contexts, (t) => t.id.equals(from));
    }
  });
}

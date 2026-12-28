import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../../domain/entities/entities.dart';
import '../../domain/import/import_plan.dart';
import '../db/database.dart';
import '../db/migrate_date_only_values.dart' show datePairColumns;

/// A snapshot of one successful import, kept so the latest import from each
/// source can still be undone after its result screen closes (ADR 0008).
/// SQLite commits it alongside the rows. Store only digests for edit
/// detection, so notes are never copied to history; task titles are kept
/// only for Mindwtr, whose receipt lists them.
class ImportHistory {
  const ImportHistory(
    this.source,
    this.importedAt,
    this.titlesByStatus,
    this.hashes,
  );

  final ImportSourceApp source;
  final DateTime importedAt;
  final Map<ItemStatus, List<String>> titlesByStatus;
  final Map<ImportRowGroup, Map<String, String>> hashes;

  String encode() => jsonEncode({
    // First, so [sourceOf] can tell the source from the head alone.
    'source': source.name,
    'at': importedAt.millisecondsSinceEpoch,
    'titles': {for (final e in titlesByStatus.entries) e.key.name: e.value},
    'hashes': {for (final e in hashes.entries) e.key.name: e.value},
  });

  /// Enough leading characters of an encoded history for [sourceOf].
  static const headLength = 64;

  /// The source of an encoded history from its first [headLength]
  /// characters, without decoding the (possibly large) rest. Histories from
  /// before every source kept one have no source and are Mindwtr's. Null
  /// for a source this version doesn't know.
  static ImportSourceApp? sourceOf(String head) {
    final match = _sourceHead.matchAsPrefix(head);
    if (match == null) return ImportSourceApp.mindwtr;
    return ImportSourceApp.values.asNameMap()[match.group(1)];
  }

  static final _sourceHead = RegExp(r'\{"source":"(\w+)"');

  factory ImportHistory.decode(String encoded) {
    final json = jsonDecode(encoded) as Map<String, dynamic>;
    final titles = json['titles'] as Map<String, dynamic>;
    final hashes = json['hashes'] as Map<String, dynamic>;
    final source = json['source'] as String?;
    return ImportHistory(
      source == null
          ? ImportSourceApp.mindwtr
          : ImportSourceApp.values.byName(source),
      DateTime.fromMillisecondsSinceEpoch(json['at'] as int),
      {
        for (final e in titles.entries)
          ItemStatus.values.byName(e.key): List<String>.from(e.value as List),
      },
      {
        // Groups added later are absent from older receipts.
        for (final group in ImportRowGroup.values)
          group: Map<String, String>.from(hashes[group.name] as Map? ?? {}),
      },
    );
  }
}

enum ImportRowGroup {
  items('items'),
  projects('projects'),
  projectSections('project_sections'),
  areas('areas'),
  contexts('contexts'),
  tags('tags');

  const ImportRowGroup(this.table);
  final String table;
}

final _dayColumns = {
  for (final pairs in datePairColumns.values) ...pairs.values,
};

/// Hash the persisted representation rather than the input: e.g. SQLite
/// timestamp precision can differ from a CSV's timestamps. Include edits
/// outside the item row (labels, attachments, and section filings).
/// Columns in [ignoring] are left out.
Future<Map<ImportRowGroup, Map<String, String>>> importRowHashes(
  AppDatabase db,
  Map<ImportRowGroup, List<String>> ids, {
  Set<String> ignoring = const {},
}) async {
  final result = <ImportRowGroup, Map<String, String>>{};
  for (final group in ImportRowGroup.values) {
    final hashes = result[group] = {};
    final keys = ids[group] ?? const [];
    for (var start = 0; start < keys.length; start += 500) {
      final chunk = keys.sublist(start, min(keys.length, start + 500));
      final variables = [for (final id in chunk) Variable.withString(id)];
      final slots = List.filled(chunk.length, '?').join(',');
      final links = <String, List<Object?>>{};
      if (group == ImportRowGroup.items) {
        // Ticks, titles and order all count: each is someone's work. Items
        // without a checklist hash as they did before there were any.
        for (final row
            in await db
                .customSelect(
                  'SELECT item_id, id, title, done, sort_order '
                  'FROM checklist_items WHERE item_id IN ($slots) '
                  'ORDER BY item_id, sort_order, id',
                  variables: variables,
                )
                .get()) {
          final fields = Map.of(row.data);
          (links[fields.remove('item_id')! as String] ??= []).add([
            'checklist_items',
            ...fields.values,
          ]);
        }
        for (final (table, column) in [
          ('item_tags', 'tag_id'),
          ('attachments', 'id'),
          ('reference_filings', 'section_id'),
          ('someday_filings', 'section_id'),
        ]) {
          final rows = await db
              .customSelect(
                'SELECT item_id, $column FROM $table WHERE item_id IN ($slots) ORDER BY item_id, $column',
                variables: variables,
              )
              .get();
          for (final row in rows) {
            (links[row.read<String>('item_id')] ??= []).add([
              table,
              row.read<String>(column),
            ]);
          }
        }
      }
      final rows = await db
          .customSelect(
            'SELECT * FROM ${group.table} WHERE id IN ($slots)',
            variables: variables,
          )
          .get();
      for (final row in rows) {
        final id = row.read<String>('id');
        // Calendar sync and search indexing are device bookkeeping.
        final fields = Map.of(row.data)
          ..remove('calendar_event_id')
          ..remove('search_text')
          ..removeWhere((column, _) => ignoring.contains(column));
        // Rows imported before sections existed hash without the column.
        if (fields['section_id'] == null) fields.remove('section_id');
        // Likewise Projects from before default contexts (ADR 0027).
        if (fields['default_context_id'] == null) {
          fields.remove('default_context_id');
        }
        // Keep pre-v35 import and assistant Undo receipts valid. A real
        // change to either execution setting must still invalidate Undo.
        if (fields['phased'] == 0) fields.remove('phased');
        if (fields['one_at_a_time'] == 0) fields.remove('one_at_a_time');
        // The v37 upgrade fills in the day columns (ADR 0032), so older
        // receipts must hash without them. Edits still count: another day
        // has another instant, and saving stamps updated_at (a capture's
        // digest ignores that, so misses a day becoming its 12:00 AM).
        _dayColumns.forEach(fields.remove);
        final encoded = jsonEncode([fields, links[id]]);
        hashes[id] = sha256.convert(utf8.encode(encoded)).toString();
      }
    }
  }
  return result;
}

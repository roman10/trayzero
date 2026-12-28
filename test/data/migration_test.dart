import 'dart:io';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/search_text.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/db/migrate_date_only_values.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/assistant_client_repository.dart';
import 'package:cleartray/data/repositories/assistant_limits_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/list_section_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/review_repository.dart';
import 'package:cleartray/data/repositories/tag_repository.dart';
import 'package:cleartray/data/sync/sync_store.dart';
import 'package:cleartray/domain/assistant/assistant_client.dart';
import 'package:cleartray/domain/entities/entities.dart';
import '../support/pre_sync_schema.dart';

/// Opens older SQLite schemas through the same Drift migration used by the app.
void main() {
  test('failed first launch rolls back the schema and can retry', () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    // Force a failure after creation has already written tables.
    raw.execute('CREATE TABLE unrelated (value TEXT)');
    raw.execute('CREATE INDEX items_project_id ON unrelated (value)');
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    final first = open();
    await expectLater(
      first.customSelect('SELECT 1').get(),
      throwsA(isA<SqliteException>()),
    );
    await first.close();
    expect(raw.userVersion, 0);
    expect(
      raw.select("SELECT name FROM sqlite_master WHERE name = 'items'"),
      isEmpty,
    );
    raw.execute('DROP INDEX items_project_id');
    final retry = open();
    addTearDown(retry.close);
    expect(await retry.select(retry.items).get(), isEmpty);
    expect(raw.userVersion, retry.schemaVersion);
    expect(raw.select('SELECT * FROM unrelated'), isEmpty);
  });

  test(
    'v14 upgrade adds Item Areas, indexes, widget receipts, sequential '
    'projects and project sections and preserves user data',
    () async {
      final directory = await Directory.systemTemp.createTemp('migration_v14_');
      addTearDown(() => directory.delete(recursive: true));
      final file = await File('test/fixtures/migrations/v14.sqlite').copy(
        '${directory.path}/cleartray.sqlite',
      );
      final raw = sqlite3.open(file.path, mode: OpenMode.readOnly);
      addTearDown(raw.dispose);
      expect(raw.select('PRAGMA user_version').single['user_version'], 14);

      const newSchemaEntries = {
        'index:items_project_id',
        'index:items_status_completed_at',
        'table:inbox_widget_receipts',
        'index:sqlite_autoindex_inbox_widget_receipts_1',
        'index:inbox_widget_successor',
        'table:reference_sections',
        'table:reference_filings',
        'index:sqlite_autoindex_reference_sections_1',
        'index:sqlite_autoindex_reference_filings_1',
        'trigger:inbox_widget_reopened',
        'trigger:inbox_widget_successor_edited',
        'table:project_sections',
        'index:sqlite_autoindex_project_sections_1',
        'index:project_sections_project_id',
        // v26: sync engine (ADR 0020).
        'table:sync_state',
        'table:sync_outbox',
        'table:sync_rows',
        'index:sqlite_autoindex_sync_rows_1',
        'table:sync_log',
        'table:sync_peers',
        'index:sqlite_autoindex_sync_peers_1',
        'table:sync_parked',
        'table:sqlite_sequence', // the first AUTOINCREMENT tables
        'table:id_aliases',
        'index:sqlite_autoindex_id_aliases_1',
        // v28: attachment files with device sync.
        'table:attachment_file_removals',
        'index:sqlite_autoindex_attachment_file_removals_1',
        // v29: housekeeping of the sync bookkeeping.
        'table:sync_blob_candidates',
        'index:sqlite_autoindex_sync_blob_candidates_1',
        // v31: approved AI assistant apps (ADR 0023).
        'table:assistant_clients',
        'index:sqlite_autoindex_assistant_clients_1',
        // v32: limits and activity of AI assistants.
        'table:assistant_hidden_areas',
        'index:sqlite_autoindex_assistant_hidden_areas_1',
        'table:assistant_settings',
        'index:sqlite_autoindex_assistant_settings_1',
        'table:assistant_activity',
        'table:assistant_undo_steps',
        'index:assistant_undo_steps_activity',
        'trigger:assistant_hidden_area_renamed',
        // v33: sections in Someday / Maybe (ADR 0025).
        'table:someday_sections',
        'table:someday_filings',
        'index:sqlite_autoindex_someday_sections_1',
        'index:sqlite_autoindex_someday_filings_1',
        // v38: the space a device left (ADR 0020 §9).
        'table:sync_away',
        // v39: checklists (ADR 0037).
        'table:checklist_items',
        'index:sqlite_autoindex_checklist_items_1',
        'index:checklist_items_item_id',
      };
      final tables = [
        for (final row in raw.select(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%' ORDER BY name",
        ))
          row['name'] as String,
      ];
      Map<String, String?> schemaOf(Database db) => {
        for (final row in db.select(
          'SELECT type, name, sql FROM sqlite_master ORDER BY name',
        ))
          '${row['type']}:${row['name']}': row['sql'] as String?,
      };
      Map<String, List<Map<String, Object?>>> snapshot() => {
        for (final table in tables)
          table: [
            for (final row in raw.select(
              'SELECT rowid AS _rowid, * FROM "$table" ORDER BY rowid',
            ))
              Map.of(row),
          ],
      };
      final rowsBefore = snapshot();
      final schemaBefore = schemaOf(raw);
      expect(schemaBefore.keys.toSet().intersection(newSchemaEntries), isEmpty);

      // Keep the fixture representative of every v14 table and column.
      for (final entry in rowsBefore.entries) {
        final table = entry.key;
        expect(entry.value, isNotEmpty, reason: '$table has fixture rows');
        for (final column in raw.select('PRAGMA table_info("$table")')) {
          final name = column['name'] as String;
          final values = entry.value.map((row) => row[name]);
          expect(values, contains(isNotNull), reason: '$table.$name has a value');
          if (column['notnull'] == 0 && column['pk'] == 0) {
            expect(values, contains(isNull), reason: '$table.$name has a null');
          }
        }
      }

      // Open the copy with the same background SQLite executor as the app.
      final migrated = AppDatabase.forTesting(
        NativeDatabase.createInBackground(file),
      );
      try {
        final completedAt = DateTime.fromMillisecondsSinceEpoch(1794994200000);
        final repo = ItemRepository(migrated, FakeClock(completedAt));
        expect(
          (await repo.watchForProject('p').first).single.title,
          'Visit the Café',
        );
        expect((await repo.getById('b'))!.completedAt, completedAt);
        expect(await repo.watchProjectStatusCounts().first, {
          'p': {ItemStatus.nextAction: 1},
        });
      } finally {
        await migrated.close();
      }

      expect(
        raw.select('PRAGMA user_version').single['user_version'],
        migrated.schemaVersion,
      );
      final rowsAfter = snapshot();
      for (final item in rowsAfter['items']!) {
        expect(item, containsPair('area_id', null));
        item.remove('area_id');
        expect(item, containsPair('priority', null));
        item.remove('priority');
        // v22: every existing Item is in no project section.
        expect(item, containsPair('section_id', null));
        item.remove('section_id');
        // v24: every existing Calendar item stays an action (ADR 0016).
        expect(item, containsPair('is_appointment', 0));
        item.remove('is_appointment');
        // v25: every existing Calendar item keeps its time (ADR 0019).
        expect(item, containsPair('is_all_day', 0));
        item.remove('is_all_day');
        // v30: Today keeps its starred order until a drag (ADR 0021).
        expect(item, containsPair('focus_rank', null));
        item.remove('focus_rank');
        // v31: everything already there was added by the person (ADR 0023).
        expect(item, containsPair('added_by', null));
        item.remove('added_by');
        // v37: each date-only value gets its day, read here (ADR 0032).
        final allDay = item['is_all_day'] == 1;
        final onCalendar = item['status'] == 'calendar';
        expect(
          item.remove('due_date'),
          _expectedDay(
            item['due_at'],
            (local) => allDay || (!onCalendar && _isMidnight(local)),
          ),
        );
        expect(
          item.remove('defer_date'),
          _expectedDay(item['defer_until'], _isMidnight),
        );
        expect(
          item.remove('recurrence_until_date'),
          _expectedDay(item['recurrence_until'], (_) => true),
        );
      }
      for (final batch in rowsAfter['import_batches']!) {
        expect(batch, containsPair('mindwtr_receipt', null));
        batch.remove('mindwtr_receipt');
      }
      // v28: attachments are hashed when device sync next runs.
      for (final attachment in rowsAfter['attachments']!) {
        expect(attachment, containsPair('content_hash', null));
        expect(attachment, containsPair('file_extension', null));
        expect(attachment, containsPair('local_hash', null));
        attachment
          ..remove('content_hash')
          ..remove('file_extension')
          ..remove('local_hash');
      }
      // v21 adds `projects.sequential`; every existing project is parallel.
      for (final project in rowsAfter['projects']!) {
        expect(project, containsPair('sequential', 0));
        project.remove('sequential');
        expect(project, containsPair('added_by', null));
        project.remove('added_by');
        // v34: no project has a default context.
        expect(project, containsPair('default_context_id', null));
        project.remove('default_context_id');
        expect(project.remove('phased'), 0);
        expect(
          project.remove('due_date'),
          _expectedDay(project['due_at'], _isMidnight),
        );
      }
      expect(rowsAfter, rowsBefore);
      final schemaAfter = schemaOf(raw);
      // The sync capture triggers are generated from the schema; the
      // comparison with a fresh database below checks them.
      expect(
        schemaAfter.keys.toSet().difference(schemaBefore.keys.toSet())
          ..removeWhere((key) => key.startsWith('trigger:sync_capture_')),
        newSchemaEntries,
      );
      expect(
        Map.of(schemaAfter)
          ..removeWhere(
            (key, _) =>
                newSchemaEntries.contains(key) ||
                key.startsWith('trigger:sync_capture_'),
          )
          ..remove('table:items')
          ..remove('table:import_batches')
          ..remove('table:projects')
          ..remove('table:attachments'),
        schemaBefore
          ..remove('table:items')
          ..remove('table:import_batches')
          ..remove('table:projects')
          ..remove('table:attachments'),
      );
      expect(raw.select('PRAGMA foreign_key_check'), isEmpty);
      expect(raw.select('PRAGMA integrity_check').single.values.single, 'ok');

      final fresh = sqlite3.openInMemory();
      addTearDown(fresh.dispose);
      final freshDb = AppDatabase.forTesting(
        NativeDatabase.opened(fresh, closeUnderlyingOnClose: false),
      );
      try {
        await freshDb.customSelect('SELECT 1').get();
      } finally {
        await freshDb.close();
      }
      expect(
        fresh.select('PRAGMA table_info(items)'),
        raw.select('PRAGMA table_info(items)'),
      );
      expect(
        fresh.select('PRAGMA table_info(attachments)'),
        raw.select('PRAGMA table_info(attachments)'),
      );
      expect(
        fresh.select('PRAGMA foreign_key_list(items)'),
        raw.select('PRAGMA foreign_key_list(items)'),
      );
      expect(
        fresh.select('PRAGMA table_info(import_batches)'),
        raw.select('PRAGMA table_info(import_batches)'),
      );
      expect(
        fresh.select('PRAGMA table_info(projects)'),
        raw.select('PRAGMA table_info(projects)'),
      );
      expect(
        schemaOf(fresh)
          ..remove('table:items')
          ..remove('table:import_batches')
          ..remove('table:projects'),
        schemaAfter
          ..remove('table:items')
          ..remove('table:import_batches')
          ..remove('table:projects'),
      );
    },
  );

  test(
    'v19 upgrade retains duplicate detection for older import batches',
    () async {
      final raw = sqlite3.openInMemory();
      addTearDown(raw.dispose);
      AppDatabase open() => AppDatabase.forTesting(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
      );
      final seed = open();
      await seed.into(seed.importBatches).insert(
        ImportBatchesCompanion.insert(
          id: 'earlier',
          fingerprint: 'original-export',
        ),
      );
      await seed.close();
      dropSyncEngine(raw);
      raw.execute('ALTER TABLE import_batches DROP COLUMN mindwtr_receipt');
      raw.execute('PRAGMA user_version = 19');

      final upgraded = open();
      addTearDown(upgraded.close);
      final batch = await upgraded.select(upgraded.importBatches).getSingle();
      expect(batch.id, 'earlier');
      expect(batch.fingerprint, 'original-export');
      expect(batch.receipt, isNull);
    },
  );

  test('v20 → v21 adds sequential projects, defaulting to parallel', () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    final now = DateTime(2026, 11, 28, 8);
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    final seed = open();
    await ProjectRepository(seed).upsert(
      Project(
        id: 'p',
        title: 'Garage',
        status: ProjectStatus.active,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await seed.close();
    dropSyncEngine(raw);
    raw.execute('ALTER TABLE projects DROP COLUMN sequential');
    raw.execute('PRAGMA user_version = 20');

    final migrated = open();
    addTearDown(migrated.close);
    final projects = ProjectRepository(migrated);
    final project = (await projects.getById('p'))!;
    expect(project.title, 'Garage');
    expect(project.sequential, isFalse);

    await projects.setSequential('p', true, now);
    expect((await projects.getById('p'))!.sequential, isTrue);
    expect(
      raw.select('PRAGMA user_version').first['user_version'],
      migrated.schemaVersion,
    );
  });

  test('v26 → v27 recreates the never-used sync_state', () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    final seed = open();
    await seed.select(seed.syncState).get(); // Opens it at the current schema.
    await seed.close();
    // A v26 sync_state, with the capture triggers that name it in place.
    final triggers = [
      for (final row in raw.select(
        "SELECT name, sql FROM sqlite_master WHERE type = 'trigger' "
        "AND name LIKE 'sync_capture_%'",
      ))
        (row['name'] as String, row['sql'] as String),
    ];
    for (final (name, _) in triggers) {
      raw.execute('DROP TRIGGER "$name"');
    }
    raw.execute('DROP TABLE sync_state');
    raw.execute(
      'CREATE TABLE sync_state (id INTEGER NOT NULL PRIMARY KEY, '
      'device_id TEXT NOT NULL, enabled INTEGER NOT NULL, '
      'applying INTEGER NOT NULL DEFAULT 0, hlc TEXT NOT NULL)',
    );
    for (final (_, sql) in triggers) {
      raw.execute(sql);
    }
    raw.execute('PRAGMA user_version = 26');

    final migrated = open();
    addTearDown(migrated.close);
    expect(await migrated.select(migrated.syncState).get(), isEmpty);
    final columns = {
      for (final row in raw.select('PRAGMA table_info(sync_state)'))
        row['name'] as String,
    };
    expect(columns, containsAll(['space_id', 'device_name', 'location']));
    expect(
      raw.select('PRAGMA user_version').first['user_version'],
      migrated.schemaVersion,
    );
  });

  test('v27 → v28 adds attachment hashes, keeping attachments', () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    final seed = open();
    await seed.select(seed.attachments).get(); // Opens at the current schema.
    await seed.close();
    // A v27 attachments table: without the new columns. The capture
    // triggers name every column, and are reinstalled on open.
    for (final row in raw.select(
      "SELECT name FROM sqlite_master WHERE type = 'trigger' "
      "AND name LIKE 'sync_capture_%'",
    )) {
      raw.execute('DROP TRIGGER "${row['name']}"');
    }
    raw.execute('ALTER TABLE attachments DROP COLUMN content_hash');
    raw.execute('ALTER TABLE attachments DROP COLUMN file_extension');
    raw.execute('ALTER TABLE attachments DROP COLUMN local_hash');
    raw.execute('DROP TABLE attachment_file_removals');
    raw.execute(
      'INSERT INTO items (id, title, status, created_at, updated_at) '
      "VALUES ('i1', 'Dentist', 'inbox', 0, 0)",
    );
    raw.execute(
      'INSERT INTO attachments (id, item_id, kind, path, created_at) '
      "VALUES ('a1', 'i1', 'image', 'attachments/i1/a1.jpg', 0)",
    );
    raw.execute('PRAGMA user_version = 27');

    final migrated = open();
    addTearDown(migrated.close);
    final rows = await migrated.select(migrated.attachments).get();
    expect(rows.single.path, 'attachments/i1/a1.jpg');
    expect(rows.single.contentHash, isNull);
    expect(rows.single.localHash, isNull);
    expect(await migrated.select(migrated.attachmentFileRemovals).get(), isEmpty);
    expect(
      raw.select('PRAGMA user_version').first['user_version'],
      migrated.schemaVersion,
    );
  });

  test('v28 → v29 adds peer clocks, keeping what a device applied', () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    final seed = open();
    await seed.select(seed.syncPeers).get(); // Opens at the current schema.
    await seed.close();
    raw.execute('ALTER TABLE sync_peers DROP COLUMN applied_hlc');
    raw.execute('DROP TABLE sync_blob_candidates');
    raw.execute('ALTER TABLE sync_state DROP COLUMN forgotten');
    raw.execute("INSERT INTO sync_peers (device_id, applied_seq) VALUES ('b', 7)");
    raw.execute('PRAGMA user_version = 28');

    final migrated = open();
    addTearDown(migrated.close);
    final peers = await migrated.select(migrated.syncPeers).get();
    expect(peers.single.deviceId, 'b');
    expect(peers.single.appliedSeq, 7);
    expect(peers.single.appliedHlc, isNull);
    expect(await migrated.select(migrated.syncBlobCandidates).get(), isEmpty);
    expect(
      raw.select('PRAGMA user_version').first['user_version'],
      migrated.schemaVersion,
    );
  });

  test('v29 → v30 adds the manual Today order, keeping Today as starred',
      () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    final seed = open();
    final now = DateTime(2026, 12, 6, 8);
    final seedItems = ItemRepository(seed, FakeClock(now));
    for (final id in ['b', 'a']) {
      await seedItems.upsert(Item(
        id: id,
        title: id,
        status: ItemStatus.nextAction,
        createdAt: now,
        updatedAt: now,
      ));
    }
    await seedItems.setFocusedAt({
      'b': now,
      'a': now.add(const Duration(minutes: 1)),
    });
    await seed.close();
    // The capture triggers name every column; opening reinstalls them.
    for (final row in raw.select(
      "SELECT name FROM sqlite_master WHERE type = 'trigger' "
      "AND name LIKE 'sync_capture_%'",
    )) {
      raw.execute('DROP TRIGGER "${row['name']}"');
    }
    raw.execute('ALTER TABLE items DROP COLUMN focus_rank');
    raw.execute('PRAGMA user_version = 29');

    final migrated = open();
    addTearDown(migrated.close);
    final focused = await ItemRepository(
      migrated,
      FakeClock(now),
    ).getFocused(since: now);
    expect(focused.map((i) => i.id), ['b', 'a']);
    expect(focused.map((i) => i.focusRank), [null, null]);
    expect(
      raw.select('PRAGMA user_version').first['user_version'],
      migrated.schemaVersion,
    );
    // Same column order as a fresh install.
    expect(
      raw.select('PRAGMA table_info(items)').last['name'],
      'focus_rank',
    );
  });

  test('v30 → v31 adds added_by and assistant grants, keeping every row',
      () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    final seed = open();
    final now = DateTime(2026, 12, 8, 9);
    await ItemRepository(seed, FakeClock(now)).upsert(Item(
      id: 'a',
      title: 'Call the dentist',
      status: ItemStatus.inbox,
      createdAt: now,
      updatedAt: now,
    ));
    await ProjectRepository(seed).upsert(Project(
      id: 'p',
      title: 'Move house',
      status: ProjectStatus.active,
      createdAt: now,
      updatedAt: now,
    ));
    await seed.close();
    // The capture triggers name every column; opening reinstalls them.
    for (final row in raw.select(
      "SELECT name FROM sqlite_master WHERE type = 'trigger' "
      "AND name LIKE 'sync_capture_%'",
    )) {
      raw.execute('DROP TRIGGER "${row['name']}"');
    }
    raw
      ..execute('ALTER TABLE items DROP COLUMN added_by')
      ..execute('ALTER TABLE projects DROP COLUMN phased')
      ..execute('ALTER TABLE projects DROP COLUMN added_by')
      ..execute('ALTER TABLE projects DROP COLUMN default_context_id')
      ..execute('DROP TABLE assistant_clients')
      ..execute('PRAGMA user_version = 30');

    final migrated = open();
    addTearDown(migrated.close);
    final item = await ItemRepository(migrated, FakeClock(now)).getById('a');
    expect(item!.title, 'Call the dentist');
    expect(item.addedBy, isNull);
    expect((await ProjectRepository(migrated).getById('p'))!.addedBy, isNull);
    expect(await migrated.select(migrated.assistantClients).get(), isEmpty);
    expect(
      raw.select('PRAGMA user_version').first['user_version'],
      migrated.schemaVersion,
    );
    // Same column order as a fresh install.
    expect(raw.select('PRAGMA table_info(items)').last['name'], 'added_by');
    // default_context_id (v34) follows it, as on a fresh install.
    expect(
      raw
          .select('PRAGMA table_info(projects)')
          .map((c) => c['name'])
          .toList()
          .reversed
          .take(3),
      ['phased', 'default_context_id', 'added_by'],
    );
  });

  test('v31 → v32 adds assistant limits and activity; approved apps keep '
      'asking', () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    Map<String, String?> schema() => {
      for (final row in raw.select(
        "SELECT name, sql FROM sqlite_master WHERE name LIKE 'assistant%'",
      ))
        row['name'] as String: row['sql'] as String?,
    };
    final seed = open();
    final now = DateTime(2026, 12, 8, 9);
    const key = AssistantClientKey('claude-code', '/bin/claude');
    await AssistantClientRepository(seed).save(
      AssistantClient(
        key: key,
        access: AssistantAccess.change,
        approvedAt: now,
        lastUsedAt: now,
      ),
    );
    await AreaRepository(seed).upsert(const Area(id: 'h', name: 'Health'));
    await seed.close();
    final fresh = schema();
    raw
      ..execute('DROP TRIGGER assistant_hidden_area_renamed')
      ..execute('DROP TABLE assistant_undo_steps')
      ..execute('DROP TABLE assistant_activity')
      ..execute('DROP TABLE assistant_settings')
      ..execute('DROP TABLE assistant_hidden_areas')
      ..execute('ALTER TABLE assistant_clients DROP COLUMN asks_first')
      ..execute('PRAGMA user_version = 31');

    final migrated = open();
    addTearDown(migrated.close);
    final client = (await AssistantClientRepository(migrated).get(key))!;
    expect(client.access, AssistantAccess.change);
    expect(client.lastUsedAt, now);
    expect(client.asksFirst, isTrue);
    final limits = AssistantLimitsRepository(migrated);
    expect((await limits.get()).hiddenAreas, isEmpty);
    expect((await limits.get()).includeNotes, isTrue);
    expect(
      raw.select('PRAGMA user_version').first['user_version'],
      migrated.schemaVersion,
    );
    // The same tables as on a fresh install, and the same trigger.
    expect(schema().keys, unorderedEquals(fresh.keys));
    for (final name in fresh.keys.where((n) => n != 'assistant_clients')) {
      expect(schema()[name], fresh[name], reason: name);
    }
    await limits.hide(const Area(id: 'h', name: 'Health'));
    await AreaRepository(migrated).upsert(const Area(id: 'h', name: 'Body'));
    expect((await limits.get()).hiddenAreas.single.name, 'Body');
  });

  test('v32 → v33 adds Someday sections; every Someday item is in none',
      () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    Map<String, String?> schema() => {
      for (final row in raw.select(
        "SELECT name, sql FROM sqlite_master WHERE name LIKE '%someday%' "
        "AND name NOT LIKE 'sync_capture_%'",
      ))
        row['name'] as String: row['sql'] as String?,
    };
    final seed = open();
    final now = DateTime(2026, 12, 9, 9);
    await ItemRepository(seed, FakeClock(now)).upsert(Item(
      id: 's',
      title: 'Learn the cello',
      status: ItemStatus.someday,
      createdAt: now,
      updatedAt: now,
    ));
    await seed.close();
    final fresh = schema();
    expect(fresh, isNotEmpty);
    for (final row in raw.select(
      "SELECT name FROM sqlite_master WHERE type = 'trigger' "
      "AND name LIKE 'sync_capture_%'",
    )) {
      raw.execute('DROP TRIGGER "${row['name']}"');
    }
    raw
      ..execute('DROP TABLE someday_filings')
      ..execute('DROP TABLE someday_sections')
      ..execute('PRAGMA user_version = 32');

    final migrated = open();
    addTearDown(migrated.close);
    final item = await ItemRepository(migrated, FakeClock(now)).getById('s');
    expect(item!.status, ItemStatus.someday);
    final sections = SomedaySectionRepository(migrated);
    expect(await sections.watchSections().first, isEmpty);
    expect(await sections.watchFilings().first, isEmpty);
    expect(
      raw.select('PRAGMA user_version').first['user_version'],
      migrated.schemaVersion,
    );
    expect(schema(), fresh);
    await sections.file('s', await sections.create('Music'));
    expect(await sections.watchFilings().first, {'s': 'music'});
  });

  test('v33 → v34 adds the default context; every project has none',
      () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    List<Object?> columns() => [
      for (final row in raw.select('PRAGMA table_info(projects)')) row['name'],
    ];
    final seed = open();
    final now = DateTime(2026, 12, 17, 9);
    await ContextRepository(seed).upsert(const GtdContext(
      id: 'errands',
      name: '@errands',
      icon: 'label',
      color: 1,
    ));
    await ProjectRepository(seed).upsert(Project(
      id: 'p',
      title: 'Paint the hallway',
      status: ProjectStatus.active,
      addedBy: 'Claude Code',
      createdAt: now,
      updatedAt: now,
    ));
    await seed.close();
    final fresh = columns();
    for (final row in raw.select(
      "SELECT name FROM sqlite_master WHERE type = 'trigger' "
      "AND name LIKE 'sync_capture_%'",
    )) {
      raw.execute('DROP TRIGGER "${row['name']}"');
    }
    raw
      ..execute('ALTER TABLE projects DROP COLUMN due_date')
      ..execute('ALTER TABLE projects DROP COLUMN phased')
      ..execute('ALTER TABLE project_sections DROP COLUMN one_at_a_time')
      ..execute('ALTER TABLE projects DROP COLUMN default_context_id')
      ..execute('PRAGMA user_version = 33');

    final migrated = open();
    addTearDown(migrated.close);
    final projects = ProjectRepository(migrated);
    final project = (await projects.getById('p'))!;
    expect(project.title, 'Paint the hallway');
    expect(project.addedBy, 'Claude Code');
    expect(project.phased, isFalse);
    expect(project.defaultContextId, isNull);
    expect(
      raw.select('PRAGMA user_version').first['user_version'],
      migrated.schemaVersion,
    );
    expect(columns(), fresh);
    await projects.upsert(project.copyWith(defaultContextId: 'errands'));
    expect((await projects.getById('p'))!.defaultContextId, 'errands');
  });

  test('v35 → v36 records when changes are made, keeping those waiting to '
      'sync', () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    List<Object?> columns() => [
      for (final row in raw.select('PRAGMA table_info(sync_outbox)'))
        row['name'],
    ];
    final now = DateTime(2026, 12, 20, 9);
    final seed = open();
    Map<String, String?> triggers() => {
      for (final row in raw.select(
        "SELECT name, sql FROM sqlite_master WHERE type = 'trigger' "
        "AND name LIKE 'sync_capture_%'",
      ))
        row['name'] as String: row['sql'] as String?,
    };
    await SyncStore(seed).enable(
      deviceId: 'phone',
      spaceId: 'space',
      deviceName: 'Phone',
      location: const FolderLocation(handle: 'h', label: 'Sync'),
    );
    final fresh = columns();
    final freshTriggers = triggers();
    await seed.close();
    // As v35 left it: triggers without the time, and changes waiting.
    for (final name in freshTriggers.keys) {
      raw.execute('DROP TRIGGER "$name"');
    }
    raw
      ..execute('DELETE FROM sync_outbox')
      ..execute('ALTER TABLE sync_outbox DROP COLUMN changed_at')
      ..execute(
        'INSERT INTO sync_outbox (table_name, row_id, kind, changed_columns) '
        "VALUES ('items', 'i1', 'insert', NULL), "
        "('items', 'i1', 'update', 'title')",
      )
      ..execute('PRAGMA user_version = 35');

    final before = DateTime.now().millisecondsSinceEpoch;
    final migrated = open();
    addTearDown(migrated.close);
    final waiting = await (migrated.select(
      migrated.syncOutbox,
    )..orderBy([(o) => OrderingTerm.asc(o.seq)])).get();
    final after = DateTime.now().millisecondsSinceEpoch;
    expect(
      waiting.map((o) => (o.entity, o.rowId, o.kind, o.changedColumns)),
      [('items', 'i1', 'insert', null), ('items', 'i1', 'update', 'title')],
    );
    for (final o in waiting) {
      expect(o.changedAt, inInclusiveRange(before, after));
    }
    expect(
      raw.select('PRAGMA user_version').first['user_version'],
      migrated.schemaVersion,
    );
    expect(columns(), fresh);
    expect(triggers(), freshTriggers);

    // The reinstalled triggers record the time.
    await ItemRepository(
      migrated,
      FakeClock(now),
    ).upsert(Item(
      id: 'i2',
      title: 'After the update',
      status: ItemStatus.inbox,
      createdAt: now,
      updatedAt: now,
    ));
    final recorded = await (migrated.select(
      migrated.syncOutbox,
    )..where((o) => o.rowId.equals('i2'))).getSingle();
    expect(recorded.changedAt, greaterThanOrEqualTo(before));
  });

  test('v39 → v40 keeps what a merged tag link was sent as; other rows '
      'withhold nothing', () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    final seed = open();
    await seed.customSelect('SELECT 1').get();
    await seed.close();
    const at = '1781000000000-0000-phone';
    raw
      ..execute('ALTER TABLE sync_rows DROP COLUMN withheld')
      ..execute(
        'INSERT INTO items (id, title, status, created_at, updated_at) '
        "VALUES ('i1', 'Post office', 'nextAction', 1, 1)",
      )
      ..execute(
        "INSERT INTO tags (id, name, created_at) VALUES ('t-a', 'errands', 1)",
      )
      // Sent as a link to t-b, which has merged into t-a.
      ..execute("INSERT INTO item_tags (item_id, tag_id) VALUES ('i1', 't-a')")
      ..execute(
        'INSERT INTO id_aliases (table_name, from_id, to_id) '
        "VALUES ('tags', 't-b', 't-a')",
      )
      ..execute(
        'INSERT INTO sync_rows (table_name, row_id, hlc, deleted) VALUES '
        "('items', 'i1', '$at', 0), ('tags', 't-a', '$at', 0), "
        "('item_tags', 'i1' || char(31) || 't-b', '$at', 0)",
      )
      ..execute('PRAGMA user_version = 39');

    final migrated = open();
    addTearDown(migrated.close);
    final states = await migrated.select(migrated.syncRows).get();
    expect(
      {for (final s in states) s.rowId: s.withheld},
      {
        'i1': null,
        't-a': null,
        'i1\u001ft-b': '{"item_id":"i1","tag_id":"t-b"}',
      },
    );
    expect(await migrated.select(migrated.itemTags).get(), hasLength(1));
  });

  test('v38 → v39 adds checklists and leaves notes as they are', () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    final seed = open();
    await SyncStore(seed).enable(
      deviceId: 'phone',
      spaceId: 'space',
      deviceName: 'Phone',
      location: const FolderLocation(handle: 'h', label: 'Sync'),
    );
    final now = DateTime(2026, 12, 20);
    final clock = FakeClock(now);
    await ItemRepository(seed, clock).upsert(
      Item(
        id: 'i1',
        title: 'Pack',
        notes: '[ ] Socks',
        status: ItemStatus.nextAction,
        createdAt: now,
        updatedAt: now,
      ),
    );
    Set<String> schema() => {
      for (final row in raw.select('SELECT name, sql FROM sqlite_master'))
        '${row['name']}: ${row['sql']}',
    };
    final fresh = schema();
    await seed.close();
    for (final row in raw.select(
      "SELECT name FROM sqlite_master WHERE type = 'trigger' "
      "AND sql LIKE '%checklist_items%'",
    )) {
      raw.execute('DROP TRIGGER "${row['name']}"');
    }
    raw
      ..execute('DROP TABLE checklist_items')
      ..execute('PRAGMA user_version = 38');

    final migrated = open();
    addTearDown(migrated.close);
    final item = await ItemRepository(migrated, clock).getById('i1');
    expect(item!.notes, '[ ] Socks');
    expect(await migrated.select(migrated.checklistItems).get(), isEmpty);
    expect(schema(), fresh);
    final outbox = await migrated.select(migrated.syncOutbox).get();
    expect(outbox.map((o) => o.entity), isNot(contains('checklist_items')));
  });

  test('v37 → v38 adds the space a device left; sync and waiting changes '
      'stay as they were', () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    Map<String, String?> triggers() => {
      for (final row in raw.select(
        "SELECT name, sql FROM sqlite_master WHERE type = 'trigger' "
        "AND name LIKE 'sync_capture_%'",
      ))
        row['name'] as String: row['sql'] as String?,
    };
    final seed = open();
    await SyncStore(seed).enable(
      deviceId: 'phone',
      spaceId: 'space',
      deviceName: 'Phone',
      location: const FolderLocation(handle: 'h', label: 'Sync'),
    );
    final freshTriggers = triggers();
    await seed.close();
    // As v37 left it: triggers that know nothing of leaving, and a change
    // waiting.
    for (final name in freshTriggers.keys) {
      raw.execute('DROP TRIGGER "$name"');
    }
    raw
      ..execute('DROP TABLE sync_away')
      ..execute('DELETE FROM sync_outbox')
      ..execute(
        'INSERT INTO sync_outbox '
        '(table_name, row_id, kind, changed_columns, changed_at) '
        "VALUES ('items', 'i1', 'update', 'title', 1781000000000)",
      )
      ..execute('PRAGMA user_version = 37');

    final migrated = open();
    addTearDown(migrated.close);
    expect(await migrated.select(migrated.syncAway).get(), isEmpty);
    final waiting = await migrated.select(migrated.syncOutbox).get();
    expect(
      waiting.map((o) => (o.rowId, o.kind, o.changedColumns, o.changedAt)),
      [('i1', 'update', 'title', 1781000000000)],
    );
    expect((await SyncStore(migrated).state())?.deviceId, 'phone');
    expect(
      raw.select('PRAGMA user_version').first['user_version'],
      migrated.schemaVersion,
    );
    expect(triggers(), freshTriggers);
  });

  test('v36 → v37 gives each date-only value its day, read in this zone, '
      'and keeps every instant', () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    List<Object?> columns(String table) => [
      for (final row in raw.select('PRAGMA table_info($table)')) row['name'],
    ];
    final seed = open();
    await SyncStore(seed).enable(
      deviceId: 'phone',
      spaceId: 'space',
      deviceName: 'Phone',
      location: const FolderLocation(handle: 'h', label: 'Sync'),
    );
    final freshItems = columns('items');
    final freshProjects = columns('projects');
    await seed.close();
    for (final row in raw.select(
      "SELECT name FROM sqlite_master WHERE type = 'trigger' "
      "AND name LIKE 'sync_capture_%'",
    )) {
      raw.execute('DROP TRIGGER "${row['name']}"');
    }
    raw
      ..execute('DELETE FROM sync_outbox')
      ..execute('ALTER TABLE items DROP COLUMN due_date')
      ..execute('ALTER TABLE items DROP COLUMN defer_date')
      ..execute('ALTER TABLE items DROP COLUMN recurrence_until_date')
      ..execute('ALTER TABLE projects DROP COLUMN due_date');
    int s(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;
    final created = s(DateTime(2026, 5, 1, 9));
    // As v36 stored them: local midnight where saved, read off the value.
    final rows = <String, (String, int, int?, int?, int?)>{
      'all-day': ('calendar', 1, s(DateTime(2026, 5, 10)), null, null),
      // Moved by an earlier trip: kept on the day it shows.
      'all-day-moved': ('calendar', 1, s(DateTime(2026, 5, 9, 17)), null, null),
      'timed-midnight': ('calendar', 0, s(DateTime(2026, 5, 10)), null, null),
      'dates': (
        'nextAction',
        0,
        s(DateTime(2026, 5, 10)),
        s(DateTime(2026, 5, 8)),
        s(DateTime(2026, 6, 30)),
      ),
      'times': (
        'nextAction',
        0,
        s(DateTime(2026, 5, 10, 15)),
        s(DateTime(2026, 5, 8, 8)),
        s(DateTime(2026, 6, 30, 13)),
      ),
      // All day is dormant off Calendar: the time must survive.
      'was-all-day': (
        'nextAction', 1, s(DateTime(2026, 5, 10, 15)), null, null,
      ),
      'none': ('inbox', 0, null, null, null),
    };
    for (final MapEntry(key: id, value: (status, allDay, due, defer, until))
        in rows.entries) {
      raw.execute(
        'INSERT INTO items (id, title, status, is_all_day, due_at, '
        'defer_until, recurrence, recurrence_until, created_at, updated_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          id, id, status, allDay, due, defer,
          until == null ? null : 'daily', until, created, created,
        ],
      );
    }
    raw.execute(
      'INSERT INTO projects (id, title, status, due_at, created_at, '
      "updated_at) VALUES ('p-date', 'Move', 'active', ?, ?, ?), "
      "('p-time', 'Launch', 'active', ?, ?, ?)",
      [
        s(DateTime(2026, 5, 10)), created, created,
        s(DateTime(2026, 5, 10, 15)), created, created,
      ],
    );
    raw
      ..execute(
        'INSERT INTO sync_rows (table_name, row_id, hlc, deleted, '
        "field_clocks) VALUES ('items', 'dates', 'h0', 0, "
        """'{"due_at":"h2","defer_until":"h3","title":"h4"}'), """
        "('projects', 'p-date', 'h0', 0, '{\"due_at\":\"h5\"}')",
      )
      ..execute('PRAGMA user_version = 36');
    Map<String, Object?> instants() => {
      for (final row in raw.select(
        'SELECT id, due_at, defer_until, recurrence_until FROM items',
      ))
        row['id'] as String: [
          row['due_at'], row['defer_until'], row['recurrence_until'],
        ],
    };
    final instantsBefore = instants();

    final migrated = open();
    addTearDown(migrated.close);
    final items = ItemRepository(migrated, FakeClock(DateTime(2026, 5, 1)));
    await items.getById('none');
    expect(
      raw.select('PRAGMA user_version').first['user_version'],
      migrated.schemaVersion,
    );
    expect(columns('items'), freshItems);
    expect(columns('projects'), freshProjects);
    Map<String, List<Object?>> days() => {
      for (final row in raw.select(
        'SELECT id, due_date, defer_date, recurrence_until_date FROM items',
      ))
        row['id'] as String: [
          row['due_date'], row['defer_date'], row['recurrence_until_date'],
        ],
    };
    final expected = {
      'all-day': ['2026-05-10', null, null],
      'all-day-moved': ['2026-05-09', null, null],
      'timed-midnight': [null, null, null],
      'dates': ['2026-05-10', '2026-05-08', '2026-06-30'],
      'times': [null, null, '2026-06-30'],
      'was-all-day': [null, null, null],
      'none': [null, null, null],
    };
    expect(days(), expected);
    expect(
      {
        for (final row in raw.select('SELECT id, due_date FROM projects'))
          row['id']: row['due_date'],
      },
      {'p-date': '2026-05-10', 'p-time': null},
    );
    // Instants are untouched, so nothing is sent for the conversion.
    expect(instants(), instantsBefore);
    expect(raw.select('SELECT * FROM sync_outbox'), isEmpty);
    // A day takes its instant's field clock.
    expect(
      {
        for (final row in raw.select(
          'SELECT row_id, field_clocks FROM sync_rows',
        ))
          row['row_id']: row['field_clocks'],
      },
      {
        'dates':
            '{"due_at":"h2","defer_until":"h3","title":"h4",'
            '"due_date":"h2","defer_date":"h3"}',
        'p-date': '{"due_at":"h5","due_date":"h5"}',
      },
    );
    // What the app reads is what it showed before.
    final moved = (await items.getById('all-day-moved'))!;
    expect(moved.dueAt, DateTime(2026, 5, 9));
    final timed = (await items.getById('timed-midnight'))!;
    expect(timed.dueAt, DateTime(2026, 5, 10));
    expect(timed.dueIsDate, isFalse);
    final dates = (await items.getById('dates'))!;
    expect(dates.dueIsDate && dates.deferIsDate, isTrue);
    final wasAllDay = (await items.getById('was-all-day'))!;
    expect(wasAllDay.dueAt, DateTime(2026, 5, 10, 15));
    expect(wasAllDay.dueIsDate, isFalse);
    final times = (await items.getById('times'))!;
    expect(times.dueIsDate || times.deferIsDate, isFalse);
    expect(times.dueAt, DateTime(2026, 5, 10, 15));

    // Running it again changes nothing.
    await migrateDateOnlyValues(migrated);
    expect(days(), expected);
  });

  test('v22 → v23 merges contexts listed twice by a restore', () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    final now = DateTime(2026, 11, 29, 8);
    final edited = DateTime(2026, 11, 1);
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    final seed = open();
    // A 1.0.10 restore onto a fresh install: the seeded copies beside the
    // backup's, which carry the user's Items and customizations.
    await ContextRepository(seed).upsertAll(const [
      GtdContext(id: 'seed-home', name: '@home', icon: 'home', color: 1,
          sortOrder: 3),
      GtdContext(id: 'backup-home', name: '@home', icon: 'cottage', color: 7,
          sortOrder: 3),
      // Both untouched: the lower id wins the tie.
      GtdContext(id: 'seed-phone', name: '@phone', icon: 'phone', color: 2),
      GtdContext(id: 'backup-phone', name: '@phone', icon: 'phone', color: 2),
      // Not exactly the same name, so not merged.
      GtdContext(id: 'upper-home', name: '@Home', icon: 'label', color: 3),
      GtdContext(id: 'garage', name: '@garage', icon: 'label', color: 4),
    ]);
    final items = ItemRepository(seed, FakeClock(now));
    Item item(String id, String? contextId) => Item(
      id: id,
      title: id,
      status: ItemStatus.nextAction,
      contextId: contextId,
      createdAt: edited,
      updatedAt: edited,
    );
    await items.upsertAll([
      item('fix-gate', 'backup-home'),
      item('water-plants', 'backup-home'),
      item('added-after-restore', 'seed-home'),
      item('recased', 'upper-home'),
      item('sweep', 'garage'),
      item('loose', null),
    ]);
    await ProjectRepository(seed).upsert(Project(
      id: 'hall',
      title: 'Paint the hallway',
      status: ProjectStatus.active,
      createdAt: edited,
      updatedAt: edited,
    ));
    await seed.close();
    dropSyncEngine(raw);
    // The merge also repoints Projects' default contexts, a column v22 did
    // not have.
    raw.execute('ALTER TABLE projects DROP COLUMN default_context_id');
    raw.execute('PRAGMA user_version = 22');

    final migrated = open();
    addTearDown(migrated.close);
    final hall = await ProjectRepository(migrated).getById('hall');
    expect(hall!.title, 'Paint the hallway');
    expect(hall.defaultContextId, isNull);
    final contexts = {
      for (final c in await ContextRepository(migrated).all()) c.id: c,
    };
    expect(contexts.keys.toSet(),
        {'backup-home', 'backup-phone', 'upper-home', 'garage'});
    final home = contexts['backup-home']!;
    expect([home.name, home.icon, home.color, home.sortOrder],
        ['@home', 'cottage', 7, 3]);
    final upgraded = ItemRepository(migrated, FakeClock(now));
    final contextOf = {
      for (final i in await upgraded.allRestorable()) i.id: i.contextId,
    };
    expect(contextOf, {
      'fix-gate': 'backup-home',
      'water-plants': 'backup-home',
      'added-after-restore': 'backup-home',
      'recased': 'upper-home',
      'sweep': 'garage',
      'loose': null,
    });
    expect((await upgraded.getById('added-after-restore'))!.updatedAt, edited);
    expect(
      raw.select('PRAGMA user_version').first['user_version'],
      migrated.schemaVersion,
    );
  });

  test(
    'v13 → v14 adds persistent import history without changing items',
    () async {
      final raw = sqlite3.openInMemory();
      addTearDown(raw.dispose);
      AppDatabase open() => AppDatabase.forTesting(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
      );
      final seed = open();
      final now = DateTime(2026, 11, 3);
      await ItemRepository(seed, FakeClock(now)).upsert(
        Item(
          id: 'keep',
          title: 'Existing task',
          status: ItemStatus.inbox,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await seed.close();
      dropSyncEngine(raw);
      raw.execute('DROP TABLE import_batches');
      raw.execute('PRAGMA user_version = 13');
      final migrated = open();
      addTearDown(migrated.close);
      expect(
        (await ItemRepository(migrated, FakeClock(now)).getById('keep'))!.title,
        'Existing task',
      );
      await migrated
          .into(migrated.importBatches)
          .insert(
            ImportBatchesCompanion.insert(id: 'batch', fingerprint: 'digest'),
          );
      expect(
        (await migrated.select(migrated.importBatches).get())
            .single
            .fingerprint,
        'digest',
      );
      expect(
        raw.select(
          "SELECT name FROM sqlite_master WHERE type = 'index' AND name = 'import_batches_fingerprint'",
        ),
        hasLength(1),
      );
    },
  );

  test('v11 → v12 adds Today focus and project review without touching rows',
      () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    final now = DateTime(2026, 10, 26, 8);
    AppDatabase open() => AppDatabase.forTesting(
          NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
        );
    final seed = open();
    await ItemRepository(seed, FakeClock(now)).upsert(Item(
      id: 'a',
      title: 'Call Bob',
      status: ItemStatus.nextAction,
      projectId: 'p',
      createdAt: now,
      updatedAt: now,
    ));
    await ProjectRepository(seed).upsert(Project(
      id: 'p',
      title: 'Garage',
      status: ProjectStatus.active,
      createdAt: now,
      updatedAt: now,
    ));
    await seed.close();
    dropSyncEngine(raw);
    raw.execute('ALTER TABLE items DROP COLUMN focused_at');
    raw.execute('ALTER TABLE projects DROP COLUMN last_reviewed_at');
    raw.execute('DROP TABLE item_tags');
    raw.execute('DROP TABLE tags');
    raw.execute('DROP TABLE import_batches');
    raw.execute('PRAGMA user_version = 11');

    final migrated = open();
    addTearDown(migrated.close);
    final items = ItemRepository(migrated, FakeClock(now));
    final projects = ProjectRepository(migrated);
    final item = (await items.getById('a'))!;
    expect(item.title, 'Call Bob');
    expect(item.focusedAt, isNull);
    final project = (await projects.getById('p'))!;
    expect(project.title, 'Garage');
    expect(project.lastReviewedAt, isNull);

    // The new columns are writable after the upgrade.
    await items.setFocusedAt({'a': now});
    await projects.markReviewed('p', now);
    expect((await items.getById('a'))!.focusedAt, now);
    expect((await projects.getById('p'))!.lastReviewedAt, now);
    expect(
      raw.select('PRAGMA user_version').first['user_version'],
      migrated.schemaVersion,
    );
  });

  test('v12 → v13 adds tags without touching rows', () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    final now = DateTime(2026, 10, 27, 8);
    AppDatabase open() => AppDatabase.forTesting(
          NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
        );
    final seed = open();
    await ItemRepository(seed, FakeClock(now)).upsert(Item(
      id: 'a',
      title: 'Ask Alice about the budget',
      status: ItemStatus.nextAction,
      createdAt: now,
      updatedAt: now,
    ));
    await seed.close();
    dropSyncEngine(raw);
    raw.execute('DROP TABLE item_tags');
    raw.execute('DROP TABLE tags');
    raw.execute('DROP TABLE import_batches');
    raw.execute('PRAGMA user_version = 12');

    final migrated = open();
    addTearDown(migrated.close);
    final items = ItemRepository(migrated, FakeClock(now));
    final tags = TagRepository(migrated);
    expect((await items.getById('a'))!.title, 'Ask Alice about the budget');
    expect(await tags.all(), isEmpty);

    // The new tables, their index, and the cascade are in place.
    await tags.upsert(
      const Tag(id: 't', name: 'Alice', isPerson: true),
      createdAt: now,
    );
    await tags.replaceItemTags({
      'a': ['t'],
    });
    expect(await tags.tagIdsFor('a'), ['t']);
    expect(
      raw.select(
        "SELECT name FROM sqlite_master WHERE name = 'item_tags_tag_id'",
      ),
      hasLength(1),
    );
    await items.delete('a');
    expect(await tags.allItemTagIds(), isEmpty);
    expect(raw.select('PRAGMA user_version').first['user_version'],
        migrated.schemaVersion);
  });

  test(
    'v10 reviews migrate with their history intact and can resume after reopening',
    () async {
      final raw = sqlite3.openInMemory();
      addTearDown(raw.dispose);
      final now = DateTime(2026, 5, 14);
      AppDatabase open() => AppDatabase.forTesting(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
      );
      final seed = open();
      final reviews = ReviewRepository(seed);
      await reviews.insert(
        ReviewLog(
          id: 'unfinished',
          type: ReviewType.weekly,
          startedAt: now,
          notes: 'original note',
        ),
      );
      await reviews.insert(
        ReviewLog(
          id: 'finished',
          type: ReviewType.weekly,
          startedAt: now.subtract(const Duration(days: 7)),
          completedAt: now,
        ),
      );
      await seed.close();
      dropSyncEngine(raw);
      raw.execute('ALTER TABLE items DROP COLUMN focused_at');
      raw.execute('ALTER TABLE projects DROP COLUMN last_reviewed_at');
      raw.execute('ALTER TABLE reviews DROP COLUMN current_step');
      raw.execute('DROP TABLE item_tags');
      raw.execute('DROP TABLE tags');
      raw.execute('DROP TABLE import_batches');
      raw.execute('PRAGMA user_version = 10');
      final migrated = open();
      final repo = ReviewRepository(migrated);
      final pending = await repo.watchIncompleteWeekly().first;
      expect(pending!.id, 'unfinished');
      expect(pending.currentStep, WeeklyReviewStep.capture);
      expect(pending.startedAt, now);
      expect(pending.notes, 'original note');
      expect(
        (await repo.all()).singleWhere((r) => r.id == 'finished').completedAt,
        now,
      );
      await repo.saveStep('unfinished', WeeklyReviewStep.projects);
      await migrated.close();
      final reopened = open();
      addTearDown(reopened.close);
      expect(
        (await ReviewRepository(
          reopened,
        ).watchIncompleteWeekly().first)!.currentStep,
        WeeklyReviewStep.projects,
      );
      expect(await ReviewRepository(reopened).all(), hasLength(2));
    },
  );

  test('failed v6 upgrade rolls back its schema and data and can be retried',
      () async {
    final directory = await Directory.systemTemp.createTemp('schema_retry_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/cleartray.sqlite');
    final raw = sqlite3.open(file.path);
    addTearDown(raw.dispose);
    AppDatabase open() =>
        AppDatabase.forTesting(NativeDatabase.createInBackground(file));

    final now = DateTime(2026, 5, 14);
    final dueDate = DateTime(2026, 5, 20, 9);

    // 1. Bring the shared handle up to the current schema and seed it the way
    //    a real user's data would look. The 'cal' row is seeded as a calendar
    //    item so its `dueAt` survives the seed upsert's invariant; step 2
    //    rewrites it into the pre-v8 invalid shape (a next action with a
    //    stray `dueAt`) that the v7→v8 migration must repair.
    final seedDb = AppDatabase.forTesting(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false));
    final seedRepo = ItemRepository(seedDb, FakeClock(now));
    await seedRepo.upsert(Item(
      id: 'a',
      title: 'Visit the Café',
      notes: 'near São Paulo',
      status: ItemStatus.nextAction,
      createdAt: now,
      updatedAt: now,
    ));
    await seedRepo.upsert(Item(
      id: 'cal',
      title: 'Email the lawyer',
      status: ItemStatus.calendar,
      dueAt: dueDate,
      createdAt: now,
      updatedAt: now,
    ));
    // Two project actions to prove the v8→v9 `projectSortOrder` add is
    // non-destructive and that the all-zero default reproduces the previous
    // createdAt-ascending project order.
    await seedRepo.upsert(Item(
      id: 'pa1',
      title: 'First step',
      status: ItemStatus.nextAction,
      projectId: 'proj',
      createdAt: now,
      updatedAt: now,
    ));
    await seedRepo.upsert(Item(
      id: 'pa2',
      title: 'Second step',
      status: ItemStatus.nextAction,
      projectId: 'proj',
      createdAt: now.add(const Duration(days: 1)),
      updatedAt: now,
    ));
    await seedDb.close(); // leaves `raw` open
    dropSyncEngine(raw);

    // 2. Rewind that same database to the pre-v7 on-disk shape: drop the
    //    columns added since (search_text @v7, project_sort_order @v9),
    //    downgrade 'cal' to a next action still carrying its `dueAt` (the
    //    legacy state v8 retires), and reset the schema version.
    raw.execute('ALTER TABLE items DROP COLUMN search_text');
    raw.execute('ALTER TABLE items DROP COLUMN project_sort_order');
    raw.execute(
      "UPDATE items SET status = 'nextAction', calendar_event_id = 'event' "
      "WHERE id = 'cal'",
    );
    raw.execute('DROP TABLE calendar_mirrors');
    raw.execute('ALTER TABLE items DROP COLUMN focused_at');
    raw.execute('ALTER TABLE projects DROP COLUMN last_reviewed_at');
    raw.execute('ALTER TABLE reviews DROP COLUMN current_step');
    raw.execute('DROP TABLE item_tags');
    raw.execute('DROP TABLE tags');
    raw.execute('DROP TABLE import_batches');
    raw.execute('DROP INDEX items_project_id');
    raw.execute('DROP INDEX items_status_completed_at');
    raw.execute('PRAGMA user_version = 6');

    // Fail after the schema changes and search backfill have run.
    raw.execute('''
      CREATE TRIGGER fail_upgrade BEFORE UPDATE OF due_at ON items
      BEGIN
        SELECT RAISE(ABORT, 'injected migration failure');
      END
    ''');
    List<Map<String, Object?>> snapshot(String sql) =>
        raw.select(sql).map((row) => Map.of(row)).toList();
    const schemaSql = 'SELECT * FROM sqlite_master ORDER BY name';
    const itemsSql = 'SELECT rowid, * FROM items ORDER BY rowid';
    final schemaBefore = snapshot(schemaSql);
    final itemsBefore = snapshot(itemsSql);

    final failing = open();
    try {
      await expectLater(
        failing.customSelect('SELECT 1').get(),
        throwsA(
          predicate<Object>(
            (error) => error.toString().contains('injected migration failure'),
          ),
        ),
      );
    } finally {
      await failing.close();
    }
    expect(raw.select('PRAGMA user_version').single['user_version'], 6);
    expect(snapshot(schemaSql), schemaBefore);
    expect(snapshot(itemsSql), itemsBefore);

    raw.execute('DROP TRIGGER fail_upgrade');
    final migrated = open();
    addTearDown(migrated.close);
    final repo = ItemRepository(migrated, FakeClock(now));

    // v6 → v7: pre-existing accented rows are searchable post-migration.
    expect((await repo.search('cafe')).single.id, 'a',
        reason: 'accented title folded by the backfill');
    expect((await repo.search('sao paulo')).single.id, 'a',
        reason: 'notes were folded into searchText too');

    // v7 → v8: the stray next-action dueAt is retired into the defer anchor,
    // preserving the user's date rather than discarding it.
    final cal = await repo.getById('cal');
    expect(cal!.status, ItemStatus.nextAction);
    expect(cal.dueAt, isNull, reason: 'hard dueAt retired from a next action');
    expect(cal.deferUntil, dueDate,
        reason: 'date preserved as the defer anchor by the v7→v8 migration');

    final originalColumns = itemsBefore.first.keys.map((name) => '"$name"');
    final expectedItems = [
      for (final row in itemsBefore)
        if (row['id'] == 'cal')
          {...row, 'due_at': null, 'defer_until': row['due_at']}
        else
          row,
    ];
    expect(
      snapshot('SELECT ${originalColumns.join(', ')} FROM items ORDER BY rowid'),
      expectedItems,
    );

    // v8 → v9: the additive `projectSortOrder` column is non-destructive.
    // No rows lost, every pre-existing field preserved, and the all-zero
    // default reproduces the previous createdAt-ascending project order.
    final all = await migrated.select(migrated.items).get();
    expect(all.map((r) => r.id).toSet(), {'a', 'cal', 'pa1', 'pa2'},
        reason: 'no rows lost across the full v6→v9 upgrade');
    final pa1 = await repo.getById('pa1');
    final pa2 = await repo.getById('pa2');
    expect(pa1!.title, 'First step');
    expect(pa1.projectId, 'proj');
    expect(pa1.createdAt, now, reason: 'pre-existing fields untouched');
    expect(pa1.projectSortOrder, 0, reason: 'addColumn default backfill');
    expect(pa2!.projectSortOrder, 0);
    final projActions = await repo.watchForProject('proj').first;
    expect(projActions.map((e) => e.id), ['pa1', 'pa2'],
        reason: 'all-zero projectSortOrder falls back to createdAt ASC — '
            'identical to the pre-v9 project ordering');

    final mirror = raw.select('SELECT * FROM calendar_mirrors').single;
    expect(mirror['event_id'], 'event');
    expect(mirror['item_id'], 'cal');
    expect(raw.select('PRAGMA foreign_key_check'), isEmpty);
    expect(raw.select('PRAGMA integrity_check').single.values.single, 'ok');

    // Pinned to the current schemaVersion, not a literal, so this stays
    // green as later migrations are added on top.
    expect(raw.select('PRAGMA user_version').first['user_version'],
        migrated.schemaVersion,
        reason: 'schema fully upgraded to current version');
  });

  test('resumes a legacy upgrade with changes already committed', () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.dispose);
    AppDatabase open() => AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    final seed = open();
    await seed.customSelect('SELECT 1').get();
    await seed.close();
    dropSyncEngine(raw);

    // Model an older migrator interrupted after its schema changes and
    // backfills, but before it could update user_version.
    raw.execute('DROP INDEX items_project_id');
    raw.execute('DROP INDEX items_status_completed_at');
    raw.execute('PRAGMA user_version = 6');
    raw.execute('''
      INSERT INTO items (
        id, title, status, created_at, updated_at, defer_until, search_text,
        calendar_event_id
      ) VALUES ('a', 'Visit the Café', 'nextAction', 1, 2, 3, ?, 'event')
    ''', [searchTextFor('Visit the Café', null)]);
    raw.execute('''
      INSERT INTO calendar_mirrors (calendar_id, event_id, item_id, is_current)
      VALUES ('', 'event', 'a', 0)
    ''');
    final rowsBefore = raw
        .select('SELECT rowid, * FROM items')
        .map(Map.of)
        .toList();
    final mirrorsBefore = raw
        .select('SELECT rowid, * FROM calendar_mirrors')
        .map(Map.of)
        .toList();

    final migrated = open();
    addTearDown(migrated.close);
    await migrated.customSelect('SELECT 1').get();

    expect(
      raw.select('PRAGMA user_version').single['user_version'],
      migrated.schemaVersion,
    );
    expect(
      raw.select('SELECT rowid, * FROM items').map(Map.of).toList(),
      rowsBefore,
    );
    expect(
      raw.select('SELECT rowid, * FROM calendar_mirrors').map(Map.of).toList(),
      mirrorsBefore,
    );
    expect(raw.select('PRAGMA foreign_key_check'), isEmpty);
    expect(raw.select('PRAGMA integrity_check').single.values.single, 'ok');
  });
}

bool _isMidnight(DateTime d) =>
    d.hour == 0 && d.minute == 0 && d.second == 0 && d.millisecond == 0;

/// The day the v37 upgrade gives a stored instant (Unix seconds) when
/// [isDate] says the value is a date, read in this process's zone.
String? _expectedDay(Object? seconds, bool Function(DateTime) isDate) {
  if (seconds == null) return null;
  final local = DateTime.fromMillisecondsSinceEpoch((seconds as int) * 1000);
  if (!isDate(local)) return null;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${local.year}-${two(local.month)}-${two(local.day)}';
}

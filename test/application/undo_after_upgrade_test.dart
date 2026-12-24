import 'dart:convert';

import 'package:cleartray/application/assistant/assistant_changes.dart';
import 'package:cleartray/application/import_from_app.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/assistant/assistant_undo.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/import/import_plan.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../support/assistant_fakes.dart';
import '../support/harness.dart';

/// Undo of what 1.0.12 (schema v33) did, after the upgrade to this version.
void main() {
  final now = DateTime(2026, 12, 14, 10);
  late Database raw;
  late TestEnv env;

  AppDatabase open() => AppDatabase.forTesting(
    NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
  );

  setUp(() async {
    raw = sqlite3.openInMemory();
    env = await TestEnv.create(now: now);
  });
  tearDown(() async {
    await env.dispose();
    raw.dispose();
  });

  Map<String, Object?> days(String table, String column) => {
    for (final row in raw.select('SELECT title, $column AS day FROM $table'))
      row['title'] as String: row['day'],
  };

  group('an import', () {
    late AppDatabase db;
    late ImportFromApp import;
    late ImportReceipt saved;

    ImportFromApp importInto(AppDatabase db) => env
        .container([databaseProvider.overrideWithValue(db)])
        .read(importFromAppProvider);

    setUp(() async {
      final old = open();
      await importInto(old)(
        ImportPlan(
          source: ImportSourceApp.todoist,
          projects: [
            ImportedProject(
              title: 'Move house',
              dueAt: DateTime(2027, 1, 31),
              sections: const ['Packing'],
            ),
          ],
          items: [
            ImportedItem(
              title: 'All day',
              project: 'Move house',
              section: 'Packing',
              tags: const ['errands', 'boxes'],
              dueAt: DateTime(2026, 12, 24),
            ),
            ImportedItem(title: 'Timed', dueAt: DateTime(2026, 12, 24, 15)),
            ImportedItem(
              title: 'Due day',
              status: ItemStatus.inbox,
              dueAt: DateTime(2026, 12, 23),
            ),
            ImportedItem(title: 'Starts', deferUntil: DateTime(2026, 12, 20)),
            ImportedItem(
              title: 'Repeats',
              dueAt: DateTime(2026, 12, 15, 8),
              repeat: ImportedRepeat(
                frequency: Recurrence.daily,
                until: DateTime(2027, 2, 1),
              ),
            ),
            const ImportedItem(title: 'Undated'),
          ],
          warnings: const {},
        ),
      );
      await old.close();
      _downgradeToV33(raw);
      // The receipt as 1.0.12 wrote it.
      final batch = raw.select('SELECT * FROM import_batches').single;
      final receipt =
          jsonDecode(batch['mindwtr_receipt'] as String)
              as Map<String, Object?>;
      const tables = {'projectSections': 'project_sections'};
      receipt['hashes'] = {
        for (final MapEntry(key: group, value: hashes)
            in (receipt['hashes']! as Map<String, Object?>).entries)
          group: {
            for (final id in (hashes! as Map<String, Object?>).keys)
              id: _hashOf1012(raw, tables[group] ?? group, id),
          },
      };
      raw.execute('UPDATE import_batches SET mindwtr_receipt = ?', [
        jsonEncode(receipt),
      ]);

      db = open();
      import = importInto(db);
      saved = (await import.latestImport(ImportSourceApp.todoist))!;
      // The upgrade really gave the dates their days.
      expect(days('items', 'due_date'), {
        'All day': '2026-12-24',
        'Timed': null,
        'Due day': '2026-12-23',
        'Starts': null,
        'Repeats': null,
        'Undated': null,
      });
      expect(days('items', 'defer_date')['Starts'], '2026-12-20');
      expect(days('items', 'recurrence_until_date')['Repeats'], '2027-02-01');
      expect(days('projects', 'due_date'), {'Move house': '2027-01-31'});
    });
    tearDown(() => db.close());

    test('is undone completely', () async {
      expect(await import.undo(saved), 0);
      for (final table in [
        'items',
        'projects',
        'project_sections',
        'contexts',
        'tags',
        'import_batches',
      ]) {
        expect(raw.select('SELECT * FROM $table'), isEmpty, reason: table);
      }
    });

    test('keeps the rows whose date was edited since', () async {
      env.clock.advance(const Duration(minutes: 1));
      final items = ItemRepository(db, env.clock);
      Future<Item> titled(String title) async => (await items.getById(
        raw.select('SELECT id FROM items WHERE title = ?', [title]).single['id']
            as String,
      ))!;
      final save = env
          .container([databaseProvider.overrideWithValue(db)])
          .read(saveItemProvider);
      await save(
        (await titled('Timed')).copyWith(dueAt: DateTime(2026, 12, 28, 15)),
      );
      // To 12:00 AM of the same day: the instant stays, only the day goes.
      final dueDay = await titled('Due day');
      await save(dueDay.copyWith(dueAt: dueDay.dueAt, dueDateOnly: false));
      expect(days('items', 'due_date')['Due day'], isNull);
      final project = raw.select('SELECT id, due_at FROM projects').single;
      await ProjectRepository(db).updateDetails(
        project['id'] as String,
        title: 'Move house',
        areaId: null,
        dueAt: DateTime(2027, 1, 31),
        dueDateOnly: false,
        now: env.clock.now(),
      );
      expect(
        raw.select('SELECT due_at, due_date FROM projects').single.values,
        [project['due_at'], null],
      );

      expect(await import.undo(saved), 2);
      expect(days('items', 'due_date').keys, {'Timed', 'Due day'});
      expect(days('projects', 'due_date').keys, {'Move house'});
    });
  });

  group("an assistant's", () {
    late AppDatabase db;
    late AssistantChanges changes;
    late ItemRepository items;

    Item item(
      String id, {
      ItemStatus status = ItemStatus.nextAction,
      String? projectId,
      DateTime? dueAt,
      DateTime? deferUntil,
      DateTime? completedAt,
      bool isAllDay = false,
    }) => Item(
      id: id,
      title: id,
      status: status,
      projectId: projectId,
      dueAt: dueAt,
      deferUntil: deferUntil,
      completedAt: completedAt,
      previousStatus: completedAt == null ? null : ItemStatus.calendar,
      isAllDay: isAllDay,
      recurrence: isAllDay ? Recurrence.weekly : null,
      createdAt: now,
      updatedAt: now,
    );

    /// Saves [project] and [rows], then upgrades the database from v33.
    /// Returns the step [record] made of them in between, read back from its
    /// logged form.
    Future<AssistantUndoStep> upgraded(
      List<Item> rows,
      AssistantUndoStep Function() record, {
      Project? project,
    }) async {
      final old = open();
      if (project != null) await ProjectRepository(old).upsert(project);
      await ItemRepository(old, env.clock).upsertAll(rows);
      await old.close();
      _downgradeToV33(raw);
      final step = record();
      db = open();
      addTearDown(db.close);
      items = ItemRepository(db, env.clock);
      changes = assistantChangesFor(db, env.clock);
      env.clock.advance(const Duration(minutes: 1));
      return AssistantUndoStep.decode(step.encode());
    }

    Future<AssistantUndoStep> projectCreated() => upgraded(
      [
        item('undated', projectId: 'p'),
        item('starts', projectId: 'p', deferUntil: DateTime(2026, 12, 20)),
      ],
      () => AssistantProjectStep(
        'p',
        projectHash: _hashOf1012(raw, 'projects', 'p'),
        actionHashes: {
          for (final id in ['undated', 'starts'])
            id: _hashOf1012(raw, 'items', id),
        },
      ),
      project: Project(
        id: 'p',
        title: 'Launch site',
        status: ProjectStatus.active,
        createdAt: now,
        updatedAt: now,
      ),
    );

    test('new project is removed with its actions', () async {
      final step = await projectCreated();
      expect((await changes.undo([step])).kept, 0);
      expect(raw.select('SELECT * FROM items'), isEmpty);
      expect(raw.select('SELECT * FROM projects'), isEmpty);
    });

    test('new project stays with an action given another date', () async {
      final step = await projectCreated();
      await items.upsert(
        (await items.getById(
          'starts',
        ))!.copyWith(deferUntil: DateTime(2026, 12, 21)),
      );
      expect((await changes.undo([step])).kept, 1);
      expect(days('items', 'defer_date'), {'starts': '2026-12-21'});
      expect(raw.select('SELECT * FROM projects'), hasLength(1));
    });

    test('captures go to Trash, except one given another date', () async {
      const ids = ['undated', 'timed', 'starts', 'edited'];
      final step = await upgraded(
        [
          item('undated', status: ItemStatus.inbox),
          item(
            'timed',
            status: ItemStatus.inbox,
            dueAt: DateTime(2026, 12, 18, 9),
          ),
          for (final id in ['starts', 'edited'])
            item(
              id,
              status: ItemStatus.inbox,
              deferUntil: DateTime(2026, 12, 20),
            ),
        ],
        () => AssistantCaptureStep({
          for (final id in ids)
            id: _hashOf1012(
              raw,
              'items',
              id,
              ignoring: {'updated_at', 'sort_order'},
            ),
        }),
      );
      await items.upsert(
        (await items.getById(
          'edited',
        ))!.copyWith(deferUntil: DateTime(2026, 12, 21)),
      );
      final undone = await changes.undo([step]);
      expect(undone.kept, 1);
      expect(
        undone.trashed.map((i) => i.id),
        unorderedEquals(['undated', 'timed', 'starts']),
      );
      expect((await items.getById('edited'))!.status, ItemStatus.inbox);
    });

    test('completion of a repeating day is reopened', () async {
      final step = await upgraded(
        [
          item(
            'done',
            status: ItemStatus.done,
            dueAt: DateTime(2026, 12, 14),
            completedAt: now,
            isAllDay: true,
          ),
          item(
            'next',
            status: ItemStatus.calendar,
            dueAt: DateTime(2026, 12, 21),
            isAllDay: true,
          ),
        ],
        () => AssistantCompletionStep(
          'done',
          completedAt: now,
          successorId: 'next',
          successorHash: _hashOf1012(raw, 'items', 'next'),
        ),
      );
      expect((await changes.undo([step])).kept, 0);
      expect(await items.getById('next'), isNull);
      expect((await items.getById('done'))!.status, ItemStatus.calendar);
    });
  });
}

/// Makes [raw] a database as 1.0.12 left it.
void _downgradeToV33(Database raw) {
  for (final row in raw.select(
    "SELECT name FROM sqlite_master WHERE type = 'trigger' "
    "AND name LIKE 'sync_capture_%'",
  )) {
    raw.execute('DROP TRIGGER "${row['name']}"');
  }
  for (final (table, column) in [
    ('items', 'due_date'),
    ('items', 'defer_date'),
    ('items', 'recurrence_until_date'),
    ('projects', 'due_date'),
    ('projects', 'phased'),
    ('projects', 'default_context_id'),
    ('project_sections', 'one_at_a_time'),
    ('sync_outbox', 'changed_at'),
  ]) {
    raw.execute('ALTER TABLE $table DROP COLUMN $column');
  }
  raw.execute('PRAGMA user_version = 33');
}

/// The digest 1.0.12's `importRowHashes` kept of a row. Receipts with it are
/// on people's devices, so it must not follow changes to the app's.
String _hashOf1012(
  Database raw,
  String table,
  String id, {
  Set<String> ignoring = const {},
}) {
  final fields =
      Map<String, Object?>.of(
          raw.select('SELECT * FROM $table WHERE id = ?', [id]).single,
        )
        ..remove('calendar_event_id')
        ..remove('search_text')
        ..removeWhere((column, _) => ignoring.contains(column));
  if (fields['section_id'] == null) fields.remove('section_id');
  final links = [
    if (table == 'items')
      for (final (link, column) in [
        ('item_tags', 'tag_id'),
        ('attachments', 'id'),
        ('reference_filings', 'section_id'),
        ('someday_filings', 'section_id'),
      ])
        for (final row in raw.select(
          'SELECT $column FROM $link WHERE item_id = ? ORDER BY $column',
          [id],
        ))
          [link, row[column]],
  ];
  final encoded = jsonEncode([fields, links.isEmpty ? null : links]);
  return sha256.convert(utf8.encode(encoded)).toString();
}

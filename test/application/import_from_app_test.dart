import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:cleartray/application/import_from_app.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/db/merge_duplicate_contexts.dart';
import 'package:cleartray/data/mappers.dart';
import 'package:cleartray/data/repositories/import_history.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/import/import_choice.dart';
import 'package:cleartray/domain/import/import_plan.dart';
import 'package:cleartray/features/engage/engage_controller.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

List<int> _fixture(String name) =>
    File('test/fixtures/import/$name').readAsBytesSync();

List<int> _zip(Map<String, String> files) {
  final archive = Archive();
  files.forEach((name, text) {
    final bytes = utf8.encode(text);
    archive.addFile(ArchiveFile(name, bytes.length, bytes));
  });
  return ZipEncoder().encode(archive);
}

void main() {
  late TestEnv env;
  late ImportFromApp import;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 10, 26, 10));
    import = env.container().read(importFromAppProvider);
  });
  tearDown(() => env.dispose());

  Future<List<Item>> allItems() async => [
    for (final row in await env.db.select(env.db.items).get()) row.toEntity(),
  ];

  test(
    'Google Tasks previews, preserves Done dates and undoes only new rows',
    () async {
      final plan = import.parseFile(
        ImportSourceApp.googleTasks,
        fileName: 'Tasks.json',
        bytes: _fixture('google_tasks.json'),
      );
      final preview = await import.preview(plan);
      expect(preview.total, 2);
      expect(preview.byStatus, {ItemStatus.inbox: 1, ItemStatus.done: 1});
      expect(preview.projects, isEmpty);
      final first = await import(plan);
      final second = await import(plan);
      final items = await allItems();
      expect(items, hasLength(4));
      expect(
        items.firstWhere((i) => i.status == ItemStatus.inbox).dueAt,
        DateTime(2026, 11, 5),
      );
      final done = items.firstWhere((i) => i.status == ItemStatus.done);
      expect(done.completedAt!.toUtc(), DateTime.utc(2026, 10, 21, 12, 30));
      expect(done.notes, contains('Subtask of: Buy groceries'));
      expect(
        items.firstWhere((i) => i.status == ItemStatus.inbox).notes,
        'Bring bags\n\nList: Home',
      );
      await import.undo(second);
      expect(
        (await allItems()).map((i) => i.id).toSet(),
        first.itemIds.toSet(),
      );
      expect(await import.wasImported(plan), isTrue);
      await import.undo(first);
      expect(await allItems(), isEmpty);
      expect(await import.wasImported(plan), isFalse);
    },
  );

  test(
    'enabling priorities after Mindwtr import puts the older high action first',
    () async {
      final container = env.container();
      expect(
        container.read(actionPriorityModeProvider),
        ActionPriorityMode.disabled,
      );
      final plan = import.parseFile(
        ImportSourceApp.mindwtr,
        fileName: 'priorities.csv',
        bytes: utf8.encode(
          'Title,Status,Contexts,Energy,ID,Priority,Created At\n'
          'Tidy shelf,next,@desk,low,newer,low,2026-10-20T10:00:00Z\n'
          'Send renewal,next,@desk,low,older,high,2026-10-01T10:00:00Z',
        ),
      );
      await import(plan);
      final loaded = Completer<List<Item>>();
      container.listen(filteredNextActionsProvider, (_, value) {
        if (!loaded.isCompleted) value.whenData(loaded.complete);
      }, fireImmediately: true);
      final actions = await loaded.future;
      expect(actions.map((item) => item.title), ['Tidy shelf', 'Send renewal']);
      expect(actions.map((item) => item.priority), [
        ActionPriority.low,
        ActionPriority.high,
      ]);

      await container
          .read(actionPriorityModeProvider.notifier)
          .setEnabled(true);
      final sorted = container.read(filteredNextActionsProvider).requireValue;
      expect(sorted.map((item) => item.title), ['Send renewal', 'Tidy shelf']);
    },
  );

  test(
    'Mindwtr workflow export appends ordered actions and stops on the final Friday',
    () async {
      final c = env.container();
      final items = c.read(itemRepositoryProvider);
      final now = env.clock.now();
      await c
          .read(projectRepositoryProvider)
          .upsert(
            Project(
              id: 'release',
              title: 'Release notes',
              status: ProjectStatus.active,
              createdAt: now,
              updatedAt: now,
            ),
          );
      final plan = import.parseFile(
        ImportSourceApp.mindwtr,
        fileName: 'mindwtr_workflow.csv',
        bytes: _fixture('mindwtr_workflow.csv'),
      );
      final preview = await import.preview(plan);
      expect(preview.mindwtrDetails!.oneTime, isEmpty);

      // The transaction must use the latest order even if the project changes after preview.
      for (final pos in [7, 15]) {
        await items.upsert(
          Item(
            id: 'local-$pos',
            title: 'Local $pos',
            projectId: 'release',
            projectSortOrder: pos,
            status: ItemStatus.nextAction,
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
      await import(plan);
      final project = await items.watchForProject('release').first;
      expect(project.map((i) => (i.title, i.projectSortOrder)), [
        ('Local 7', 7),
        ('Local 15', 15),
        ('Draft release notes', 16),
        ('Approve release notes', 17),
        ('Publish release notes', 18),
      ]);
      final complete = c.read(completeItemProvider);
      var report = (await allItems()).singleWhere(
        (i) => i.title == 'Send Friday progress report',
      );
      for (final date in [
        DateTime(2026, 11, 27),
        DateTime(2026, 12, 4),
        DateTime(2026, 12, 11),
      ]) {
        expect(report.deferUntil, date);
        expect(report.recurrenceUntil, DateTime(2026, 12, 11));
        env.clock.setTo(date);
        final next = await complete(report.id);
        if (date.day == 11) {
          expect(next, isNull);
        } else {
          report = (await items.getById(next!))!;
        }
      }
    },
  );

  test(
    'Mindwtr project order is numeric with CSV order breaking ties',
    () async {
      await import(
        import.parseText(
          ImportSourceApp.mindwtr,
          'Title,Status,Contexts,Energy,ID,Project,Order\n'
          'Later,next,,,1,P,10\nFirst tie,next,,,2,P,2.5\nMissing,next,,,3,P,\n'
          'Second tie,next,,,4,P,2.5\nInvalid,next,,,5,P,invalid',
        ),
      );
      final project = (await allItems())
        ..sort((a, b) => a.projectSortOrder.compareTo(b.projectSortOrder));
      expect(project.map((i) => i.title), [
        'First tie',
        'Second tie',
        'Later',
        'Missing',
        'Invalid',
      ]);
    },
  );

  test('Mindwtr Renewals export matches projects within each area', () async {
    final container = env.container();
    final projects = container.read(projectRepositoryProvider);
    const work = Area(id: 'original-area', name: 'WORK');
    await container.read(areaRepositoryProvider).upsert(work);
    final now = env.clock.now();
    await projects.upsert(
      Project(
        id: 'original-work',
        status: ProjectStatus.active,
        title: 'renewals',
        areaId: work.id,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await projects.upsert(
      Project(
        id: 'no-area',
        status: ProjectStatus.active,
        title: 'Renewals',
        createdAt: now,
        updatedAt: now,
      ),
    );

    final plan = import.parseFile(
      ImportSourceApp.mindwtr,
      fileName: 'mindwtr_renewals.csv',
      bytes: _fixture('mindwtr_renewals.csv'),
    );
    final preview = await import.preview(plan);
    expect(
      preview.projects,
      unorderedEquals([
        (title: 'renewals', area: 'WORK', actions: 1, isNew: false),
        (title: 'Renewals', area: 'Personal', actions: 1, isNew: true),
      ]),
    );
    final receipt = await import(plan);
    final items = {for (final item in await allItems()) item.title: item};
    final lease = items['Renew studio lease']!;
    expect(lease.projectId, 'original-work');
    expect(lease.areaId, isNull);
    expect(lease.priority, ActionPriority.high);
    expect(lease.notes, 'Priority: urgent');
    final personal = (await projects.getById(receipt.projectIds.single))!;
    expect(personal.areaId, receipt.areaIds.single);
    expect(items['Renew library card']!.projectId, personal.id);
    expect(items['Approve print proof']!.projectId, isNull);
    expect((await import.preview(plan)).total, 0);
    await import.undo(receipt);
    expect(await projects.getById(personal.id), isNull);
    expect(await projects.getById('original-work'), isNotNull);
    expect(await projects.getById('no-area'), isNotNull);
  });

  test(
    'Mindwtr tasks left out in the checklist stay out when the file is re-read',
    () async {
      final csv = utf8.decode(_fixture('mindwtr_gtd.csv'));
      final plan = await import.withoutImported(
        import.parseText(ImportSourceApp.mindwtr, csv),
      );
      final water = plan.items.indexWhere((i) => i.title == 'Water plants');
      final draft = plan.items.indexWhere(
        (i) => i.title == 'Draft launch email',
      );
      final chosen = ImportChoice(plan).toggleItem(water).chosenPlan;
      expect((await import.preview(chosen)).total, plan.items.length - 1);
      // Another import adds one chosen task first, so the write re-reads the
      // file; the unticked task must not come back.
      await import(
        ImportChoice(plan).chooseAll(false).toggleItem(draft).chosenPlan,
      );
      final receipt = await import(chosen);
      final titles = (await allItems()).map((i) => i.title).toList();
      expect(titles, isNot(contains('Water plants')));
      expect(titles.where((t) => t == 'Draft launch email'), hasLength(1));
      expect(receipt.itemIds, hasLength(plan.items.length - 2));
      expect(plan.fingerprint, isNotNull);
      expect(await import.wasImported(plan), isTrue);
    },
  );

  test(
    'revised Mindwtr export adds only new IDs and undoes in reverse order',
    () async {
      final csv = utf8.decode(_fixture('mindwtr_gtd.csv'));
      final firstPlan = import.parseText(ImportSourceApp.mindwtr, csv);
      final revised = import.parseText(
        ImportSourceApp.mindwtr,
        '${csv.replaceFirst('Draft launch email', 'Renamed in Mindwtr')}\n'
        'Water plants,,next,,,,,,,,,,,,,,,0,new-id,2026-08-01T09:00:00.000Z,,',
      );
      // Preview can be stale when another import commits first.
      expect((await import.preview(revised)).total, 5);
      final original = await import(firstPlan);
      expect(original.lastReminderAt, DateTime(2026, 12, 1));
      await env.db.customStatement(
        "UPDATE items SET title = 'Local edit' WHERE title = 'Draft launch email'",
      );
      final edited = (await allItems()).singleWhere(
        (i) => i.title == 'Local edit',
      );
      await env.container().read(completeItemProvider)(edited.id);
      final preview = await import.preview(revised);
      expect(preview.total, 1);
      expect(preview.mindwtrDetails!.alreadyImported, 4);
      expect(preview.mindwtrDetails!.archived, ['Retired plan']);
      expect(preview.mindwtrDetails!.oneTime, isEmpty);
      expect(preview.projects, isEmpty);
      final results = await Future.wait([import(revised), import(revised)]);
      expect(results.map((r) => r.itemIds.length), unorderedEquals([0, 1]));
      expect(results.map((r) => r.lastReminderAt), everyElement(isNull));
      expect((await allItems()).map((i) => i.title), contains('Local edit'));
      final added = results.singleWhere((r) => r.itemIds.isNotEmpty);
      expect(added.titlesByStatus, {
        ItemStatus.nextAction: ['Water plants'],
      });
      // The clock is fixed, so commit order must break the tie.
      final reopened = env.container().read(importFromAppProvider);
      final latest = (await reopened.latestImport(ImportSourceApp.mindwtr))!;
      expect(latest.batchId, added.batchId);
      await expectLater(reopened.undo(original), throwsStateError);
      expect(await reopened.undo(latest), 0);
      expect(
        (await allItems()).map((i) => i.id),
        unorderedEquals(original.itemIds),
      );
      expect((await reopened.preview(revised)).total, 1);

      final previous = (await reopened.latestImport(ImportSourceApp.mindwtr))!;
      expect(previous.batchId, original.batchId);
      expect(await reopened.undo(previous), 1);
      final kept = (await allItems()).single;
      expect(kept.id, edited.id);
      expect(kept.title, 'Local edit');
      expect(kept.status, ItemStatus.done);
      expect(await reopened.latestImport(ImportSourceApp.mindwtr), isNull);
      expect((await reopened.preview(revised)).total, 4);
    },
  );

  test(
    'Mindwtr ready alerts use the configured hour and skip finished tasks',
    () async {
      final plan = import.parseText(
        ImportSourceApp.mindwtr,
        'Title,Status,Contexts,Energy,ID,Start Date,Due Date\n'
        'Deferred,next,,,1,2026-12-01,\n'
        'Finished,done,,,2,,2027-12-05',
      );
      final receipt = await import(plan);
      expect(receipt.lastReminderAt, DateTime(2026, 12, 1, 9));
      expect(env.scheduler.scheduled.map((notification) => notification.at), [
        receipt.lastReminderAt,
      ]);
    },
  );

  test(
    'saved mixed Mindwtr receipt uses current reminders from its batch',
    () async {
      final plan = import.parseFile(
        ImportSourceApp.mindwtr,
        fileName: 'mindwtr_mixed.csv',
        bytes: _fixture('mindwtr_mixed.csv'),
      );
      final original = await import(plan);
      final container = env.container();
      final reopened = container.read(importFromAppProvider);
      final items = container.read(itemRepositoryProvider);
      Future<DateTime?> savedReminder() async => (await reopened.latestImport(
        ImportSourceApp.mindwtr,
      ))!.lastReminderAt;

      // A task outside the batch must never cause a warning on this receipt.
      await items.upsert(anItem(dueAt: DateTime(2027, 1, 1)));
      expect(original.lastReminderAt, DateTime(2026, 12, 3, 9));
      expect(await savedReminder(), original.lastReminderAt);

      final batch = {for (final item in await allItems()) item.title: item};
      final quote = batch['Send the supplier quote']!;
      final budget = batch['Prepare December budget']!;
      final renewal = batch['Review renewal terms']!;
      final newDue = DateTime(2026, 12, 8, 15, 30);
      await items.upsert(
        quote.copyWith(status: ItemStatus.calendar, dueAt: newDue),
      );
      expect(await savedReminder(), newDue);

      await container.read(completeItemProvider)(quote.id);
      expect(await savedReminder(), DateTime(2026, 12, 3, 9));
      await container.read(trashItemProvider)(renewal.id);
      expect(await savedReminder(), DateTime(2026, 12, 1, 9));
      await items.delete(budget.id);
      expect(await savedReminder(), isNull);
    },
  );

  test(
    'reopened Mindwtr receipt preserves edited tasks, labels and attachments',
    () async {
      final plan = import.parseFile(
        ImportSourceApp.mindwtr,
        fileName: 'Mindwtr.csv',
        bytes: _fixture('mindwtr_gtd.csv'),
      );
      final first = await import(plan);
      final reopened = env.container().read(importFromAppProvider);
      final history = (await reopened.latestImport(ImportSourceApp.mindwtr))!;
      expect(history.history!.importedAt, env.clock.now());
      expect(history.titlesByStatus, first.titlesByStatus);
      expect(history.itemIds, unorderedEquals(first.itemIds));
      final db = env.db;
      // Organization edits need not touch the item timestamp.
      await db.customStatement(
        "UPDATE tags SET name = 'Personal label' WHERE id = ?",
        [first.tagIds.first],
      );
      await db.customStatement(
        'DELETE FROM item_tags WHERE item_id = '
        "(SELECT id FROM items WHERE title = 'Draft launch email')",
      );
      await db.customStatement(
        'INSERT INTO attachments (id,item_id,kind,path,created_at) '
        "SELECT 'a', id, 'file', 'user-file', 0 FROM items WHERE title = 'Sent receipt'",
      );
      await db.customStatement(
        "UPDATE items SET title = 'Local name' WHERE title = 'Water plants'",
      );
      expect(await reopened.undo(history), 3);
      expect(
        (await allItems()).map((i) => i.title),
        unorderedEquals(['Draft launch email', 'Sent receipt', 'Local name']),
      );
      expect((await db.select(db.attachments).get()).single.id, 'a');
      expect((await db.select(db.tags).get()).single.name, 'Personal label');
      expect(await reopened.latestImport(ImportSourceApp.mindwtr), isNull);

      final newBatch = await reopened(plan);
      expect(newBatch.titlesByStatus.values.single, ['Replace filter']);
      // A retained receipt can't delete a later import with the same IDs.
      await expectLater(reopened.undo(history), throwsStateError);
      expect(
        (await reopened.latestImport(ImportSourceApp.mindwtr))!.batchId,
        newBatch.batchId,
      );
      expect((await allItems()).length, 4);
    },
  );

  test(
    'every source keeps its own undoable receipt after the result closes',
    () async {
      final todoist = await import(
        import.parseFile(
          ImportSourceApp.todoist,
          fileName: 'Garage.csv',
          bytes: utf8.encode('TYPE,CONTENT\ntask,Paint\ntask,Sweep'),
        ),
      );
      expect(todoist.history!.source, ImportSourceApp.todoist);
      expect(todoist.titlesByStatus, isEmpty);
      final tickTick = await import(
        import.parseFile(
          ImportSourceApp.tickTick,
          fileName: 't.csv',
          bytes: _fixture('ticktick_backup.csv'),
        ),
      );
      await env.db.customStatement(
        "UPDATE items SET title = 'Paint the fence' WHERE title = 'Paint'",
      );

      final reopened = env.container().read(importFromAppProvider);
      expect(await reopened.latestImport(ImportSourceApp.mindwtr), isNull);
      // A later import from another source doesn't hide this one.
      final saved = (await reopened.latestImport(ImportSourceApp.todoist))!;
      expect(saved.batchId, todoist.batchId);
      expect(saved.itemIds, unorderedEquals(todoist.itemIds));
      expect(saved.projectIds, unorderedEquals(todoist.projectIds));
      expect(saved.history!.importedAt, env.clock.now());
      expect(saved.lastReminderAt, isNull);

      expect(await reopened.undo(saved), 1);
      final titles = (await allItems()).map((i) => i.title).toSet();
      expect(titles, contains('Paint the fence'));
      expect(titles, isNot(contains('Sweep')));
      expect(await reopened.latestImport(ImportSourceApp.todoist), isNull);
      expect(
        (await reopened.latestImport(ImportSourceApp.tickTick))!.batchId,
        tickTick.batchId,
      );
      await expectLater(reopened.undo(saved), throwsStateError);
    },
  );

  test('live sources without a file still get an undoable receipt', () async {
    const plan = ImportPlan(
      source: ImportSourceApp.appleReminders,
      projects: [],
      items: [
        ImportedItem(title: 'Buy milk'),
        ImportedItem(title: 'Call Bo'),
      ],
      warnings: {},
    );
    final receipt = await import(plan);
    expect(receipt.batchId, isNotNull);
    expect(await import.wasImported(plan), isFalse);
    final saved = (await env
        .container()
        .read(importFromAppProvider)
        .latestImport(ImportSourceApp.appleReminders))!;
    expect(saved.itemIds, unorderedEquals(receipt.itemIds));
    expect(await import.undo(saved), 0);
    expect(await allItems(), isEmpty);
    expect(await import.latestImport(ImportSourceApp.appleReminders), isNull);
  });

  test(
    'receipts saved before every source kept one reopen as Mindwtr',
    () async {
      final first = await import(
        import.parseFile(
          ImportSourceApp.mindwtr,
          fileName: 'Mindwtr.csv',
          bytes: _fixture('mindwtr_gtd.csv'),
        ),
      );
      // The installed version wrote Mindwtr receipts without a source.
      await env.db.customStatement(
        'UPDATE import_batches SET mindwtr_receipt = '
        "replace(mindwtr_receipt, '\"source\":\"mindwtr\",', '')",
      );
      final head =
          (await env.db.select(env.db.importBatches).getSingle()).receipt!;
      expect(head, startsWith('{"at":'));
      expect(await import.latestImport(ImportSourceApp.todoist), isNull);
      final saved = (await import.latestImport(ImportSourceApp.mindwtr))!;
      expect(saved.batchId, first.batchId);
      expect(saved.history!.source, ImportSourceApp.mindwtr);
      expect(saved.titlesByStatus, first.titlesByStatus);
      expect(await import.undo(saved), 0);
      expect(await allItems(), isEmpty);
    },
  );

  test('a receipt names its source in its first characters', () {
    final encoded = ImportHistory(
      ImportSourceApp.microsoftToDo,
      DateTime(2026),
      const {},
      {for (final group in ImportRowGroup.values) group: const {}},
    ).encode();
    String head(String s) => s.substring(0, ImportHistory.headLength);
    expect(
      ImportHistory.sourceOf(head(encoded)),
      ImportSourceApp.microsoftToDo,
    );
    expect(
      ImportHistory.sourceOf('{"at":1,"titles":{}'),
      ImportSourceApp.mindwtr,
    );
    expect(ImportHistory.sourceOf('{"source":"futureApp","at":1}'), isNull);
    expect(ImportHistory.decode(encoded).source, ImportSourceApp.microsoftToDo);
  });

  test(
    'a skipped Mindwtr file can be reviewed without creating a batch',
    () async {
      final plan = import.parseText(
        ImportSourceApp.mindwtr,
        'Title,Status,Contexts,Energy,ID\nRetired plan,archived,,,1',
      );
      expect((await import.preview(plan)).total, 0);
      expect(plan.mindwtrDetails!.archived, ['Retired plan']);
      await expectLater(import(plan), throwsA(isA<ImportFormatException>()));
      expect(await import.wasImported(plan), isFalse);
      expect(await allItems(), isEmpty);
    },
  );

  test(
    'duplicate history survives a new use case and renaming the file',
    () async {
      final bytes = _fixture('nirvana_export.csv');
      final plan = import.parseFile(
        ImportSourceApp.nirvana,
        fileName: 'a.csv',
        bytes: bytes,
      );
      expect(await import.wasImported(plan), isFalse);
      await import.preview(plan);
      expect(await import.wasImported(plan), isFalse);
      final receipt = await import(plan);
      final reopened = env.container().read(importFromAppProvider);
      final renamed = reopened.parseFile(
        ImportSourceApp.nirvana,
        fileName: 'b.csv',
        bytes: bytes,
      );
      expect(await reopened.wasImported(renamed), isTrue);
      final changed = reopened.parseText(
        ImportSourceApp.plainText,
        'Different task',
      );
      expect(await reopened.wasImported(changed), isFalse);
      await reopened.undo(receipt);
      expect(await reopened.wasImported(plan), isFalse);
    },
  );

  test('failed history write rolls back imported items too', () async {
    final plan = import.parseText(ImportSourceApp.plainText, 'Call Bob');
    await env.db.customStatement(
      "CREATE TRIGGER reject_import BEFORE INSERT ON import_batches BEGIN SELECT RAISE(ABORT, 'test failure'); END",
    );
    await expectLater(import(plan), throwsA(anything));
    expect(await allItems(), isEmpty);
    expect(await import.wasImported(plan), isFalse);
  });

  test(
    'renamed Todoist ZIP warns, but same CSV for another project does not',
    () async {
      final bytes = _zip({'Garage.csv': 'TYPE,CONTENT\ntask,Paint'});
      final plan = import.parseFile(
        ImportSourceApp.todoist,
        fileName: 'backup.zip',
        bytes: bytes,
      );
      await import(plan);
      expect(
        await import.wasImported(
          import.parseFile(
            ImportSourceApp.todoist,
            fileName: 'renamed.zip',
            bytes: bytes,
          ),
        ),
        isTrue,
      );
      final csv = utf8.encode('TYPE,CONTENT\ntask,Paint');
      await import(
        import.parseFile(
          ImportSourceApp.todoist,
          fileName: 'Garage.csv',
          bytes: csv,
        ),
      );
      expect(
        await import.wasImported(
          import.parseFile(
            ImportSourceApp.todoist,
            fileName: 'Kitchen.csv',
            bytes: csv,
          ),
        ),
        isFalse,
      );
    },
  );

  test(
    'merges with existing Contexts and Projects instead of duplicating',
    () async {
      final contexts = env.container().read(contextRepositoryProvider);
      final projects = env.container().read(projectRepositoryProvider);
      await contexts.upsert(
        const GtdContext(id: 'c1', name: '@Errands', icon: 'x', color: 0),
      );
      await projects.upsert(
        Project(
          id: 'p1',
          title: 'Write A Blogpost About TaskPaper',
          status: ProjectStatus.active,
          createdAt: env.clock.now(),
          updatedAt: env.clock.now(),
        ),
      );

      final plan = import.parseFile(
        ImportSourceApp.omniFocus,
        fileName: 'omnifocus.taskpaper',
        bytes: _fixture('omnifocus.taskpaper'),
      );
      final preview = await import.preview(plan);
      expect(preview.existingContexts, contains('@Errands'));
      expect(preview.newContexts, isNot(contains('@errands')));
      expect(
        preview.projects.where((p) => !p.isNew).map((p) => p.title),
        contains('Write A Blogpost About TaskPaper'),
      );

      final receipt = await import(plan);
      expect(receipt.projectIds, isNot(contains('p1')));
      expect(receipt.contextIds, isNot(contains('c1')));
      expect(await contexts.all(), hasLength(1 + receipt.contextIds.length));
      final names = (await contexts.all()).map((c) => c.name.toLowerCase());
      expect(names.toSet().length, names.length);

      final stamps = (await allItems()).singleWhere(
        (i) => i.title == 'Buy stamps',
      );
      expect(stamps.contextId, 'c1');
      expect(stamps.status, ItemStatus.inbox);
    },
  );

  test(
    'a second import of the same file reuses what the first created',
    () async {
      final bytes = _fixture('nirvana_export.csv');
      final first = await import(
        import.parseFile(
          ImportSourceApp.nirvana,
          fileName: 'n.csv',
          bytes: bytes,
        ),
      );
      final second = await import(
        import.parseFile(
          ImportSourceApp.nirvana,
          fileName: 'n.csv',
          bytes: bytes,
        ),
      );
      expect(first.projectIds, isNotEmpty);
      expect(second.projectIds, isEmpty);
      expect(second.contextIds, isEmpty);
    },
  );

  test('schedules reminders for dated items after the commit', () async {
    final plan = import.parseFile(
      ImportSourceApp.nirvana,
      fileName: 'n.csv',
      bytes: _fixture('nirvana_export.csv'),
    );
    final receipt = await import(plan);
    expect(receipt.remindersFailed, isFalse);
    expect(env.scheduler.scheduled, isNotEmpty);
  });

  test('skips reminder reconciliation for completed items', () async {
    final plan = import.parseFile(
      ImportSourceApp.googleTasks,
      fileName: 'Tasks.json',
      bytes: utf8.encode(
        jsonEncode({
          'kind': 'tasks#taskLists',
          'items': [
            {
              'kind': 'tasks#tasks',
              'id': 'l',
              'title': 'Home',
              'items': [
                {
                  'id': 'open',
                  'title': 'Open',
                  'status': 'needsAction',
                  'due': '2026-11-05T00:00:00Z',
                },
                {
                  'id': 'finished',
                  'title': 'Finished',
                  'status': 'completed',
                  'due': '2026-11-05T00:00:00Z',
                  'completed': '2026-10-21T12:30:00Z',
                },
              ],
            },
          ],
        }),
      ),
    );
    await import(plan);
    final items = await allItems();
    final done = items.singleWhere((i) => i.status == ItemStatus.done);
    final open = items.singleWhere((i) => i.status != ItemStatus.done);
    expect(done.dueAt ?? done.deferUntil, isNotNull);
    final touched = {
      ...env.scheduler.cancelled,
      for (final s in env.scheduler.scheduled) s.id,
    };
    for (final salt in [1, 2, 3]) {
      expect(touched, isNot(contains(notificationIdFor(done.id, salt))));
    }
    expect(
      touched.intersection({
        for (final salt in [1, 2, 3]) notificationIdFor(open.id, salt),
      }),
      isNotEmpty,
    );
  });

  test('Mindwtr sections merge into an existing project and Undo removes only '
      'the new ones (ADR 0015)', () async {
    final projects = env.container().read(projectRepositoryProvider);
    final sections = env.container().read(projectSectionRepositoryProvider);
    await projects.upsert(
      Project(
        id: 'p1',
        title: 'Website',
        status: ProjectStatus.active,
        createdAt: env.clock.now(),
        updatedAt: env.clock.now(),
      ),
    );
    await sections.create('p1', 'launch', id: 's-launch');
    final plan = import.parseText(
      ImportSourceApp.mindwtr,
      'Title,Status,Project,Section,Contexts,Energy,ID,Order\n'
      'Plan launch,next,Website,Launch,,,w1,0\n'
      'Write copy,next,Website,Copy,,,w2,0\n'
      'Ship it,next,Website,Launch,,,w3,1\n',
    );
    final receipt = await import(plan);
    final copy = (await sections.getForProject('p1')).last;
    expect(
      (await sections.getForProject('p1')).map((s) => (s.id, s.sortOrder)),
      [('s-launch', 0), (copy.id, 1)],
    );
    expect(copy.title, 'Copy');
    expect(receipt.sectionIds, [copy.id]);
    final byTitle = {for (final i in await allItems()) i.title: i};
    expect(byTitle['Plan launch']!.sectionId, 's-launch');
    expect(byTitle['Ship it']!.sectionId, 's-launch');
    expect(byTitle['Write copy']!.sectionId, copy.id);
    // Steps follow the sections' order, as the project screen lists them.
    expect(
      [
        for (final title in ['Plan launch', 'Ship it', 'Write copy'])
          byTitle[title]!.projectSortOrder,
      ],
      [0, 1, 2],
    );

    final reopened = env.container().read(importFromAppProvider);
    final history = (await reopened.latestImport(ImportSourceApp.mindwtr))!;
    expect(history.sectionIds, [copy.id]);
    await reopened.undo(history);
    expect(await allItems(), isEmpty);
    expect((await sections.getForProject('p1')).map((s) => s.id), ['s-launch']);
  });

  test('an older Mindwtr receipt without sections still decodes', () {
    final history = ImportHistory.decode(
      jsonEncode({
        'at': 0,
        'titles': <String, Object?>{},
        'hashes': {
          for (final group in [
            'items',
            'projects',
            'areas',
            'contexts',
            'tags',
          ])
            group: <String, String>{},
        },
      }),
    );
    expect(history.hashes[ImportRowGroup.projectSections], isEmpty);
  });

  test('undo removes only what the import created', () async {
    final items = env.container().read(itemRepositoryProvider);
    final contexts = env.container().read(contextRepositoryProvider);
    await items.upsert(
      Item(
        id: 'mine',
        title: 'Already here',
        status: ItemStatus.nextAction,
        createdAt: env.clock.now(),
        updatedAt: env.clock.now(),
      ),
    );

    final receipt = await import(
      import.parseFile(
        ImportSourceApp.tickTick,
        fileName: 't.csv',
        bytes: _fixture('ticktick_backup.csv'),
      ),
    );
    expect(receipt.contextIds, isNotEmpty);
    // The user files something of their own under an imported Context
    // before undoing, and makes another the default of their own Project:
    // those Contexts must survive.
    final kept = receipt.contextIds.first;
    final keptDefault = receipt.contextIds.last;
    expect(keptDefault, isNot(kept));
    await env
        .container()
        .read(projectRepositoryProvider)
        .upsert(
          Project(
            id: 'own',
            title: 'My project',
            status: ProjectStatus.active,
            defaultContextId: keptDefault,
            createdAt: env.clock.now(),
            updatedAt: env.clock.now(),
          ),
        );
    await items.upsert(
      Item(
        id: 'later',
        title: 'Filed after import',
        status: ItemStatus.nextAction,
        contextId: kept,
        createdAt: env.clock.now(),
        updatedAt: env.clock.now(),
      ),
    );

    await import.undo(receipt);
    expect(
      (await allItems()).map((i) => i.id),
      unorderedEquals(['mine', 'later']),
    );
    expect(
      (await env.container().read(projectRepositoryProvider).all()).map(
        (p) => (p.id, p.defaultContextId),
      ),
      [('own', keptDefault)],
    );
    expect(
      (await contexts.all()).map((c) => c.id),
      unorderedEquals([kept, keptDefault]),
    );
  });

  group('Mindwtr Undo after duplicate contexts were merged', () {
    // The import creates @phone. A 1.0.10 restore then added a second
    // @phone holding [calls] tasks, and the v23 upgrade merged the two.
    Future<(ImportReceipt, String)> importThenMergePhone(int calls) async {
      final first = await import(
        import.parseFile(
          ImportSourceApp.mindwtr,
          fileName: 'Mindwtr.csv',
          bytes: _fixture('mindwtr_gtd.csv'),
        ),
      );
      final contexts = env.container().read(contextRepositoryProvider);
      final imported = (await contexts.getById(first.contextIds.single))!;
      expect(imported.name, '@phone');
      await contexts.upsert(
        GtdContext(
          id: 'restored-phone',
          name: '@phone',
          icon: 'phone',
          color: 0,
          sortOrder: imported.sortOrder + 1,
        ),
      );
      final items = env.container().read(itemRepositoryProvider);
      for (var i = 0; i < calls; i++) {
        await items.upsert(
          Item(
            id: 'call-$i',
            title: 'Call $i',
            status: ItemStatus.nextAction,
            contextId: 'restored-phone',
            createdAt: env.clock.now(),
            updatedAt: env.clock.now(),
          ),
        );
      }
      await mergeDuplicateContexts(env.db);
      final reopened = env.container().read(importFromAppProvider);
      return (
        (await reopened.latestImport(ImportSourceApp.mindwtr))!,
        imported.id,
      );
    }

    test('keeps the imported context while merged tasks use it', () async {
      final (receipt, phone) = await importThenMergePhone(1);
      expect(
        (await env.container().read(contextRepositoryProvider).all()).map(
          (c) => c.id,
        ),
        [phone],
      );

      expect(await import.undo(receipt), 0);
      expect((await allItems()).map((i) => (i.id, i.contextId)), [
        ('call-0', phone),
      ]);
      expect(
        (await env.container().read(contextRepositoryProvider).all()).map(
          (c) => c.id,
        ),
        [phone],
      );
    });

    test('keeps imported tasks that moved to the surviving context', () async {
      final (receipt, _) = await importThenMergePhone(2);
      // The repointed import task counts as edited, like any other edit.
      expect(await import.undo(receipt), 1);
      final left = {for (final i in await allItems()) i.title: i.contextId};
      expect(left, {
        'Call 0': 'restored-phone',
        'Call 1': 'restored-phone',
        'Draft launch email': 'restored-phone',
      });
      expect(
        (await env.container().read(contextRepositoryProvider).all()).map(
          (c) => c.id,
        ),
        ['restored-phone'],
      );
    });
  });

  test(
    'source tags become tags and people; undo removes unused ones',
    () async {
      final manage = env.container().read(manageTagsProvider);
      final tags = env.container().read(tagRepositoryProvider);
      final kitchen = (await manage.obtain('kitchen'))!;
      final plan = import.parseText(
        ImportSourceApp.omniFocus,
        '- Budget @tags(Agendas : Alice, Kitchen)\n'
        '- Drill @tags(Agenda/Bob, Garage)\n',
      );
      final preview = await import.preview(plan);
      expect(preview.newTags, ['Alice', 'Bob', 'Garage']);
      expect(preview.existingTags, ['kitchen']);

      final receipt = await import(plan);
      final byName = {for (final t in await tags.all()) t.name: t};
      expect(byName.keys, ['Alice', 'Bob', 'Garage', 'kitchen']);
      expect(byName['Alice']!.isPerson, isTrue);
      expect(byName['Garage']!.isPerson, isFalse);
      final rows = await env.db.select(env.db.items).get();
      final budget = rows
          .map((r) => r.toEntity())
          .singleWhere((i) => i.title == 'Budget');
      expect(budget.notes, isNull);
      expect((await tags.tagIdsFor(budget.id)).toSet(), {
        byName['Alice']!.id,
        kitchen.id,
      });

      // Something of the user's now uses Garage, so undo keeps it.
      await env
          .container()
          .read(itemRepositoryProvider)
          .upsert(anItem(id: 'mine', status: ItemStatus.nextAction));
      await manage.setItemTags('mine', [byName['Garage']!.id]);

      await import.undo(receipt);
      expect((await tags.all()).map((t) => t.name), ['Garage', 'kitchen']);
    },
  );

  test('a Google Takeout ZIP imports without unzipping', () {
    final tasks = utf8.decode(_fixture('google_tasks.json'));
    for (final name in ['Takeout/Tasks/Tasks.json', 'Takeout/Tareas/T.json']) {
      final plan = import.parseFile(
        ImportSourceApp.googleTasks,
        fileName: 'takeout-001.zip',
        bytes: _zip({
          'Takeout/archive_browser.html': '<html></html>',
          'Takeout/other.json': '{"kind":"something else"}',
          name: tasks,
        }),
      );
      expect(plan.items, hasLength(2), reason: name);
    }
  });

  test('a Takeout ZIP without Tasks is unrecognized', () {
    expect(
      () => import.parseFile(
        ImportSourceApp.googleTasks,
        fileName: 'takeout.zip',
        bytes: _zip({'Takeout/other.json': '{"kind":"something else"}'}),
      ),
      throwsA(
        isA<ImportFormatException>().having(
          (e) => e.failure,
          'failure',
          ImportFailure.unrecognized,
        ),
      ),
    );
  });

  test('SplenDO reads a Google Tasks file as its own source', () async {
    final bytes = _fixture('google_tasks.json');
    final splendo = import.parseFile(
      ImportSourceApp.splendo,
      fileName: 'Tasks.json',
      bytes: bytes,
    );
    await import(splendo);
    expect(await import.latestImport(ImportSourceApp.splendo), isNotNull);
    expect(await import.latestImport(ImportSourceApp.googleTasks), isNull);
    // The same file from the Google Tasks page still warns.
    expect(
      await import.wasImported(
        import.parseFile(
          ImportSourceApp.googleTasks,
          fileName: 'Tasks.json',
          bytes: bytes,
        ),
      ),
      isTrue,
    );
  });

  test('a Todoist backup ZIP imports every project CSV', () async {
    final bytes = _zip({
      'Inbox.csv': 'TYPE,CONTENT,PRIORITY,INDENT,DATE\ntask,Call Ana,4,1,\n',
      'Garage [123].csv':
          'TYPE,CONTENT,PRIORITY,INDENT,DATE\ntask,Sweep,4,1,\n',
      'Someday.csv': 'TYPE,CONTENT,PRIORITY,INDENT,DATE\ntask,Kayak,4,1,\n',
      '__MACOSX/._Garage.csv': 'junk',
      'readme.txt': 'not a csv',
    });
    final plan = import.parseFile(
      ImportSourceApp.todoist,
      fileName: 'backup.zip',
      bytes: bytes,
    );
    await import(plan);
    final byTitle = {for (final i in await allItems()) i.title: i};
    expect(byTitle['Call Ana']!.status, ItemStatus.inbox);
    expect(byTitle['Kayak']!.status, ItemStatus.someday);
    expect(byTitle['Sweep']!.projectId, isNotNull);
    final project = await env
        .container()
        .read(projectRepositoryProvider)
        .getById(byTitle['Sweep']!.projectId!);
    expect(project!.title, 'Garage');
  });

  group('decoding and failures', () {
    test('UTF-16 with a byte-order mark decodes', () {
      final units = '﻿Call Mom\nÜ-Bahn\n'.codeUnits;
      final le = [
        for (final u in units) ...[u & 0xFF, u >> 8],
      ];
      final be = [
        for (final u in units) ...[u >> 8, u & 0xFF],
      ];
      // The BOM is the first code unit: FF FE / FE FF.
      expect(decodeImportText(le), 'Call Mom\nÜ-Bahn\n');
      expect(decodeImportText(be), 'Call Mom\nÜ-Bahn\n');
    });

    test('binary input is unreadable', () {
      expect(
        () => import.parseFile(
          ImportSourceApp.plainText,
          fileName: 'x.bin',
          bytes: _fixture('binary.bin'),
        ),
        throwsA(
          isA<ImportFormatException>().having(
            (e) => e.failure,
            'failure',
            ImportFailure.unreadable,
          ),
        ),
      );
    });

    test('a ZIP for a source that never exports one is unrecognized', () {
      expect(
        () => import.parseFile(
          ImportSourceApp.tickTick,
          fileName: 'x.zip',
          bytes: _zip({'a.csv': 'x'}),
        ),
        throwsA(
          isA<ImportFormatException>().having(
            (e) => e.failure,
            'failure',
            ImportFailure.unrecognized,
          ),
        ),
      );
    });

    test('empty or blank input has nothing to import', () {
      for (final source in ImportSourceApp.values) {
        expect(
          () => import.parseText(source, ' \n\t'),
          throwsA(
            isA<ImportFormatException>().having(
              (e) => e.failure,
              'failure',
              ImportFailure.noTasks,
            ),
          ),
          reason: source.name,
        );
      }
    });
  });
}

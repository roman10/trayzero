import 'dart:convert';

import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/assistant_limits_repository.dart';
import 'package:cleartray/data/repositories/checklist_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/data/repositories/tag_repository.dart';
import 'package:cleartray/data/sync/capture_triggers.dart';
import 'package:cleartray/data/sync/sync_space.dart';
import 'package:cleartray/data/sync/sync_store.dart';
import 'package:cleartray/data/sync/synced_schema.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/recurrence/recurrence_policy.dart';
import 'package:cleartray/domain/recurrence/successor_id.dart';
import 'package:cleartray/domain/sync/hlc.dart';
import 'package:cleartray/domain/sync/sync_op.dart';
import 'package:cleartray/domain/sync/sync_segment.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/assistant_fakes.dart';
import '../../support/sync_sim.dart';

void main() {
  late SimSpace space;
  setUp(() => space = SimSpace());
  tearDown(() => space.close());

  final day = DateTime(2026, 12, 6);
  Item item(String id, String title, {String? contextId}) => Item(
    id: id,
    title: title,
    status: ItemStatus.nextAction,
    contextId: contextId,
    createdAt: day,
    updatedAt: day,
  );
  GtdContext context(String id, String name) =>
      GtdContext(id: id, name: name, icon: 'label', color: 0xFF000000);

  ItemRepository items(SimDevice d) => ItemRepository(d.db, d.clock);

  Future<void> expectConverged() async {
    final first = await space.devices.first.syncedContent();
    for (final d in space.devices.skip(1)) {
      expect(await d.syncedContent(), first, reason: '${d.name} differs');
    }
  }

  /// Publishes a hand-made segment as device [device].
  Future<void> publish(
    String device,
    int seq,
    List<SyncOp> ops, {
    Map<String, int> deps = const {},
  }) async => (await SyncSpace.open(space.storage, space.key!)).publish(
    SyncSegment(device: device, seq: seq, dependencies: deps, ops: ops),
  );

  test('phase settings sync in both directions', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    final projects = ProjectRepository(a.db);
    await projects.upsert(Project(id: 'p', title: 'Launch', status: ProjectStatus.active,
      createdAt: day, updatedAt: day));
    final sections = ProjectSectionRepository(a.db);
    await sections.create('p', 'Prepare', id: 'a');
    await sections.create('p', 'Run', id: 'b');
    await space.settle();
    await projects.setMode('p', ProjectMode.phases, day);
    await ProjectSectionRepository(b.db).setOneAtATime('b', true);
    await space.settle();
    expect((await ProjectRepository(b.db).getById('p'))!.mode, ProjectMode.phases);
    expect((await sections.getForProject('p')).last.oneAtATime, isTrue);
    await expectConverged();
  });

  group('capture', () {
    test('records nothing until sync is turned on, then sends what the '
        'device already holds', () async {
      final a = await space.device('a', enable: false);
      await items(a).upsert(item('i1', 'Before sync'));
      expect(await a.db.select(a.db.syncOutbox).get(), isEmpty);

      await space.enable(a);
      final b = await space.device('b');
      await space.settle();

      expect((await items(b).getById('i1'))?.title, 'Before sync');
    });

    test('sends only changed columns and never device-local ones', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(item('i1', 'Call Bob'));
      await space.settle();

      await items(a).setCalendarEventId('i1', 'event-on-a');
      await items(a).upsert(
        (await items(a).getById('i1'))!.copyWith(title: 'Call Bob back'),
      );
      await a.sync();
      final opened = await SyncSpace.open(space.storage, space.key!);
      final segment = (await opened.segmentsAfter('a', 0)).last;
      expect(segment.ops.single.kind, SyncOpKind.update);
      expect(segment.ops.single.fields.keys, ['title']);

      await b.sync();
      final onB = (await items(b).getById('i1'))!;
      expect(onB.title, 'Call Bob back');
      expect(onB.calendarEventId, isNull);
      final searchable = await b.db
          .customSelect("SELECT search_text FROM items WHERE id = 'i1'")
          .getSingle();
      expect(searchable.read<String>('search_text'), contains('back'));
    });
  });

  group('stamped when made', () {
    test('the trigger records the wall clock with each change', () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await SyncStore(db).enable(
        deviceId: 'd',
        spaceId: 's',
        deviceName: 'Phone',
        location: const FolderLocation(handle: 'h', label: 'Sync'),
      );
      await db.delete(db.syncOutbox).go();
      final before = DateTime.now().millisecondsSinceEpoch;
      await ItemRepository(db, FakeClock(day)).upsert(item('i1', 'Now'));
      final after = DateTime.now().millisecondsSinceEpoch;

      final recorded = await db.select(db.syncOutbox).getSingle();
      expect(recorded.changedAt, inInclusiveRange(before, after));
    });

    test('an edit made offline loses to a later one sent before it', () async {
      final phone = await space.device('phone');
      final mac = await space.device('mac');
      await items(phone).upsert(item('i1', 'Draft'));
      await space.settle();
      final sunday = phone.clock.now();

      // Away from its host on Monday; the notes change comes from a
      // notification action, written without the repository.
      phone.clock.setTo(sunday.add(const Duration(days: 1)));
      await items(phone).upsert(
        (await items(phone).getById('i1'))!.copyWith(title: 'Monday'),
      );
      await phone.db.customStatement(
        "UPDATE items SET notes = 'Monday notes' WHERE id = 'i1'",
      );
      mac.clock.setTo(sunday.add(const Duration(days: 2)));
      await items(mac).upsert(
        (await items(mac).getById('i1'))!.copyWith(
          title: 'Tuesday',
          notes: 'Tuesday notes',
        ),
      );
      await mac.sync();
      phone.clock.setTo(sunday.add(const Duration(days: 3)));
      await space.settle();

      for (final d in space.devices) {
        final synced = (await items(d).getById('i1'))!;
        expect(synced.title, 'Tuesday', reason: d.name);
        expect(synced.notes, 'Tuesday notes', reason: d.name);
      }
      await expectConverged();
    });

    test('an edit made after reading a change still wins over it, even from '
        'a clock that runs ahead', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(item('i1', 'Draft'));
      await space.settle();

      b.clock.advance(const Duration(days: 1));
      await items(
        b,
      ).upsert((await items(b).getById('i1'))!.copyWith(title: 'From b'));
      await b.sync();
      await a.sync();
      a.clock.advance(const Duration(minutes: 1));
      await items(
        a,
      ).upsert((await items(a).getById('i1'))!.copyWith(title: 'From a'));
      await space.settle();

      expect((await items(b).getById('i1'))!.title, 'From a');
      await expectConverged();
    });

    test('each edit of a row made offline keeps its own time', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      final start = a.clock.now();
      // Both make one row (as two devices completing one repeating item
      // make one successor): a on Monday, b on Tuesday. a then changes its
      // notes on Wednesday, before it sends anything.
      a.clock.setTo(start.add(const Duration(days: 1)));
      await items(a).upsert(
        item('x', 'Monday on a').copyWith(notes: 'Monday notes'),
      );
      b.clock.setTo(start.add(const Duration(days: 2)));
      await items(b).upsert(
        item('x', 'Tuesday on b').copyWith(notes: 'Tuesday notes'),
      );
      a.clock.setTo(start.add(const Duration(days: 3)));
      await items(a).upsert(
        (await items(a).getById('x'))!.copyWith(notes: 'Wednesday notes'),
      );
      await b.sync();
      a.clock.setTo(start.add(const Duration(days: 4)));
      await space.settle();

      final merged = (await items(b).getById('x'))!;
      expect(merged.title, 'Tuesday on b');
      expect(merged.notes, 'Wednesday notes');
      await expectConverged();
    });

    test('stamps never go back, also when the clock does', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(item('i1', 'Draft'));
      await space.settle();

      a.clock.advance(const Duration(hours: 1));
      await items(
        a,
      ).upsert((await items(a).getById('i1'))!.copyWith(title: 'First'));
      await a.sync();
      // Set back by an hour and a half, after the first edit was sent.
      a.clock.advance(const Duration(minutes: -90));
      await items(
        a,
      ).upsert((await items(a).getById('i1'))!.copyWith(title: 'Second'));
      await items(a).upsert(item('i2', 'Made after'));
      await space.settle();

      final opened = await SyncSpace.open(space.storage, space.key!);
      final stamps = [
        for (final segment in await opened.segmentsAfter('a', 0))
          for (final op in segment.ops) op.hlc,
      ];
      for (var i = 1; i < stamps.length; i++) {
        expect(stamps[i] > stamps[i - 1], isTrue, reason: '${stamps[i]}');
      }
      expect((await items(b).getById('i1'))!.title, 'Second');
      await expectConverged();
    });
  });

  group('first drain', () {
    test('goes out in segments of bounded size', () async {
      final a = await space.device('a', enable: false, drainBatch: 10);
      for (var i = 0; i < 25; i++) {
        await items(a).upsert(item('i${i.toString().padLeft(2, '0')}', 'T$i'));
      }
      await space.enable(a);
      final b = await space.device('b');
      await space.settle();

      final opened = await SyncSpace.open(space.storage, space.key!);
      final segments = await opened.segmentsAfter('a', 0);
      expect(segments.map((s) => s.ops.length), [10, 10, 5]);
      expect(await a.store.unpublished(), isEmpty);
      expect(await items(b).allActive(), hasLength(25));
      await expectConverged();
    });

    test('a row changed across batches still converges', () async {
      final a = await space.device('a', drainBatch: 2);
      final b = await space.device('b');
      for (var i = 0; i < 5; i++) {
        await items(a).upsert(item('i$i', 'T$i'));
      }
      // Edit a row whose insert is in an earlier batch of the same drain.
      await items(
        a,
      ).upsert((await items(a).getById('i0'))!.copyWith(title: 'Edited'));
      await space.settle();

      expect((await items(b).getById('i0'))!.title, 'Edited');
      await expectConverged();
    });

    test('changes that cancel out do not stall the drain', () async {
      final a = await space.device('a', drainBatch: 1);
      await items(a).upsert(item('gone', 'Never sent'));
      await items(a).delete('gone');
      await items(a).upsert(item('kept', 'Sent'));
      final b = await space.device('b');
      await space.settle();

      expect(await items(b).getById('gone'), isNull);
      expect((await items(b).getById('kept'))!.title, 'Sent');
    });
  });

  group('merge', () {
    test('edits to different fields of one item both survive', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(item('i1', 'Plan trip'));
      await ContextRepository(a.db).upsert(context('c1', '@home'));
      await space.settle();

      await items(a).upsert(
        (await items(a).getById('i1'))!.copyWith(title: 'Plan Lisbon trip'),
      );
      await items(
        b,
      ).upsert((await items(b).getById('i1'))!.copyWith(contextId: 'c1'));
      await space.settle();

      final merged = (await items(b).getById('i1'))!;
      expect(merged.title, 'Plan Lisbon trip');
      expect(merged.contextId, 'c1');
      await expectConverged();
    });

    test('a manual Today order reaches other devices and merges with a '
        'star made there', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      for (final id in ['i1', 'i2', 'i3']) {
        await items(a).upsert(item(id, id));
      }
      await items(a).setFocusedAt({
        'i1': day,
        'i2': day.add(const Duration(minutes: 1)),
      });
      await space.settle();

      await items(a).setFocusRanks(['i2', 'i1']);
      await items(b).setFocusedAt({
        'i3': day.add(const Duration(minutes: 2)),
      }, resetRank: true);
      await space.settle();

      for (final d in [a, b]) {
        expect(
          [for (final i in await items(d).getFocused(since: day)) i.id],
          ['i2', 'i1', 'i3'],
          reason: d.name,
        );
      }
      await expectConverged();
    });

    test('the later edit of one field wins on every device', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(item('i1', 'Draft'));
      await space.settle();

      await items(b).upsert(
        (await items(b).getById('i1'))!.copyWith(title: 'From b, earlier'),
      );
      a.clock.advance(const Duration(minutes: 1));
      await items(a).upsert(
        (await items(a).getById('i1'))!.copyWith(title: 'From a, later'),
      );
      await b.sync();
      await space.settle();

      expect((await items(b).getById('i1'))!.title, 'From a, later');
      await expectConverged();
    });

    test('a delete wins over a concurrent edit', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(item('i1', 'Old idea'));
      await space.settle();

      await items(a).delete('i1');
      b.clock.advance(const Duration(minutes: 5));
      await items(
        b,
      ).upsert((await items(b).getById('i1'))!.copyWith(title: 'Edited later'));
      await space.settle();

      expect(await items(a).getById('i1'), isNull);
      expect(await items(b).getById('i1'), isNull);
      await expectConverged();
    });

    test('inserting a deleted row again brings it back everywhere', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      final original = item('i1', 'Undo me');
      await items(a).upsert(original);
      await space.settle();
      await items(a).delete('i1');
      await space.settle();
      expect(await items(b).getById('i1'), isNull);

      a.clock.advance(const Duration(seconds: 1));
      await items(a).upsert(original);
      await space.settle();

      expect((await items(b).getById('i1'))?.title, 'Undo me');
      await expectConverged();
    });

    test('a link saved again outlives an older delete heard of later, on '
        'every device', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      final c = await space.device('c');
      await items(a).upsert(item('i1', 'Plan trip'));
      final tags = TagRepository(a.db);
      await tags.upsert(const Tag(id: 't1', name: 'Travel'), createdAt: day);
      await tags.replaceItemTags({
        'i1': ['t1'],
      });
      await space.settle();

      // c removes the tag; later by the clocks, a saves the item's tags
      // again, keeping it (a delete and an insert of the link).
      c.clock.advance(const Duration(minutes: 5));
      await TagRepository(c.db).replaceItemTags({'i1': []});
      a.clock.advance(const Duration(minutes: 6));
      await tags.replaceItemTags({
        'i1': ['t1'],
      });
      // b takes a's insert of a link it holds; c's older delete comes after.
      await a.sync();
      await b.sync();
      await c.sync();
      await space.settle();

      for (final d in space.devices) {
        expect(
          await TagRepository(d.db).tagIdsFor('i1'),
          ['t1'],
          reason: d.name,
        );
      }
      await expectConverged();
    });

    group('checklists (ADR 0037)', () {
      ChecklistRepository lists(SimDevice d) => ChecklistRepository(
        d.db,
        FixedIdGenerator(['${d.name}-1', '${d.name}-2', '${d.name}-3']),
      );
      Future<List<(String, bool)>> shown(SimDevice d, String id) async => [
        for (final i in await lists(d).getForItem(id)) (i.title, i.done),
      ];

      test('ticks of different lines both arrive, and are found', () async {
        final a = await space.device('a');
        final b = await space.device('b');
        await items(a).upsert(item('i1', 'Pack'));
        final lines = await lists(a).add('i1', const [
          (title: 'Passport', done: false),
          (title: 'Tickets', done: false),
          (title: 'Crème', done: false),
        ]);
        await space.settle();
        expect((await items(b).search('creme')).single.id, 'i1');

        await lists(a).setDone(lines[0].id, true);
        await lists(b).setDone(lines[1].id, true);
        await lists(b).rename(lines[2].id, 'Zahnbürste');
        await space.settle();
        for (final d in [a, b]) {
          expect(await shown(d, 'i1'), [
            ('Passport', true),
            ('Tickets', true),
            ('Zahnbürste', false),
          ], reason: d.name);
          expect(await items(d).search('zahnburste'), hasLength(1));
          expect(await items(d).search('creme'), isEmpty);
        }
        await expectConverged();
      });

      test('a repeating item completed on two devices repeats it once', () async {
        final a = await space.device('a');
        final b = await space.device('b');
        await items(a).upsert(
          item(
            'rec',
            'Clean',
          ).copyWith(recurrence: Recurrence.weekly, deferUntil: day),
        );
        await lists(a).add('rec', const [
          (title: 'Kitchen', done: true),
          (title: 'Bath', done: false),
        ]);
        await space.settle();
        final next = recurrenceSuccessorId('rec');
        for (final d in [a, b]) {
          await items(d).completeWithSuccessor(
            'rec',
            d.clock.now(),
            (c) =>
                nextRecurrenceOf(c, completedAt: d.clock.now(), newId: next),
          );
        }
        await space.settle();
        for (final d in [a, b]) {
          expect(await shown(d, next), [('Kitchen', false), ('Bath', false)]);
        }
        await expectConverged();
      });

      test('a line added while another device deletes the task goes with it', () async {
        final a = await space.device('a');
        final b = await space.device('b');
        await items(a).upsert(item('i1', 'Pack'));
        await space.settle();
        await items(a).delete('i1');
        await lists(b).add('i1', const [(title: 'Late', done: false)]);
        await space.settle();
        for (final d in [a, b]) {
          expect(await d.db.select(d.db.checklistItems).get(), isEmpty);
        }
        await expectConverged();
      });
    });

    test('a repeating item\'s successor made again after Undo outlives the '
        'Undo heard of later', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      final c = await space.device('c');
      await items(a).upsert(
        item(
          'rec',
          'Water plants',
        ).copyWith(recurrence: Recurrence.weekly, deferUntil: day),
      );
      Future<void> complete(SimDevice d) => items(d).completeWithSuccessor(
        'rec',
        d.clock.now(),
        (current) => nextRecurrenceOf(
          current,
          completedAt: d.clock.now(),
          newId: recurrenceSuccessorId(current.id),
        ),
      );
      await complete(a);
      await space.settle();
      final successor = recurrenceSuccessorId('rec');

      // c takes the completion back (Undo deletes the successor); a, later
      // by the clocks, makes the same successor again.
      Future<void> undo(SimDevice d) async {
        await items(d).reopen('rec', d.clock.now());
        await items(d).delete(successor);
      }

      c.clock.advance(const Duration(minutes: 5));
      await undo(c);
      a.clock.advance(const Duration(minutes: 6));
      await undo(a);
      await complete(a);
      await a.sync();
      await b.sync();
      await c.sync();
      await space.settle();

      for (final d in space.devices) {
        expect(await items(d).getById(successor), isNotNull, reason: d.name);
      }
      await expectConverged();
    });

    test('an insert that lacks a column moves no clock of that column', () async {
      final a = await space.device('a');
      await items(a).upsert(item('i1', 'Plan trip'));
      await a.sync();
      final created = Hlc.parse(
        (await a.db
                .customSelect("SELECT hlc FROM sync_rows WHERE row_id = 'i1'")
                .getSingle())
            .read<String>('hlc'),
      );
      final row = (await a.db
              .customSelect("SELECT * FROM items WHERE id = 'i1'")
              .getSingle())
          .data;
      // From a version without `notes`: the row made again, later.
      await publish('old', 1, [
        SyncOp(
          table: 'items',
          rowId: 'i1',
          hlc: Hlc(created.millis + 6000, 0, 'old'),
          kind: SyncOpKind.insert,
          fields: {
            for (final c in SyncSchema.of(a.db).tables['items']!.syncedColumns)
              if (c != 'notes') c: row[c],
          },
        ),
      ]);
      await a.sync();
      // An edit of `notes` made before that insert, after the row's.
      await publish('other', 1, [
        SyncOp(
          table: 'items',
          rowId: 'i1',
          hlc: Hlc(created.millis + 3000, 0, 'other'),
          kind: SyncOpKind.update,
          fields: {'notes': 'Book the train'},
        ),
      ]);
      await a.sync();

      expect((await items(a).getById('i1'))!.notes, 'Book the train');
    });

    test('a field merge that breaks an Item invariant is repaired the same '
        'way everywhere', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(item('i1', 'Focus me'));
      await space.settle();

      await items(a).setFocusedAt({'i1': a.clock.now()});
      await items(b).upsert(
        (await items(b).getById('i1'))!.copyWith(status: ItemStatus.someday),
      );
      await space.settle();

      final merged = (await items(a).getById('i1'))!;
      expect(merged.status, ItemStatus.someday);
      expect(merged.focusedAt, isNull, reason: 'Someday cannot hold focus');
      await expectConverged();
    });

    test(
      'two devices completing one repeating item make one successor',
      () async {
        final a = await space.device('a');
        final b = await space.device('b');
        await items(a).upsert(
          item(
            'rec',
            'Water plants',
          ).copyWith(recurrence: Recurrence.weekly, deferUntil: day),
        );
        await space.settle();

        for (final d in [a, b]) {
          await items(d).completeWithSuccessor(
            'rec',
            d.clock.now(),
            (current) => nextRecurrenceOf(
              current,
              completedAt: d.clock.now(),
              newId: recurrenceSuccessorId(current.id),
            ),
          );
        }
        await space.settle();

        final open = await items(b).allActive();
        expect(open.map((i) => i.id), [recurrenceSuccessorId('rec')]);
        await expectConverged();
      },
    );
  });

  test('two devices completing a late repeating item on different days agree '
      'on one successor and one date', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    await items(a).upsert(
      item('rec', 'Water plants').copyWith(
        recurrence: Recurrence.daily,
        deferUntil: day.subtract(const Duration(days: 9)),
      ),
    );
    await space.settle();

    final dates = <DateTime?>{};
    for (final (d, at) in [
      (a, day),
      (b, day.add(const Duration(days: 2))),
    ]) {
      final done = await items(d).completeWithSuccessor(
        'rec',
        at,
        (current) => nextRecurrenceOf(
          current,
          completedAt: at,
          newId: recurrenceSuccessorId(current.id),
        ),
      );
      dates.add(done!.successor!.deferUntil);
    }
    expect(dates, hasLength(2), reason: 'each computed its own date');
    await space.settle();

    final open = (await items(a).allActive()).single;
    expect(open.id, recurrenceSuccessorId('rec'));
    expect(dates, contains(open.deferUntil));
    await expectConverged();
  });

  group('references', () {
    test('an item added to a project another device deleted leaves the '
        'project and its section', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await ProjectRepository(a.db).upsert(
        Project(
          id: 'p1',
          title: 'Move house',
          status: ProjectStatus.active,
          createdAt: day,
          updatedAt: day,
        ),
      );
      await ProjectSectionRepository(a.db).create('p1', 'Packing', id: 's1');
      await space.settle();

      await ProjectRepository(a.db).delete('p1');
      await items(b).upsert(
        item('i1', 'Buy boxes').copyWith(projectId: 'p1', sectionId: 's1'),
      );
      await space.settle();

      for (final d in space.devices) {
        final onDevice = (await items(d).getById('i1'))!;
        expect(onDevice.projectId, isNull);
        expect(onDevice.sectionId, isNull);
      }
      await expectConverged();
    });

    test('an item moved to another project on one device and into a '
        'section of its old project on another keeps no section', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      for (final id in ['p1', 'p2']) {
        await ProjectRepository(a.db).upsert(
          Project(
            id: id,
            title: id,
            status: ProjectStatus.active,
            createdAt: day,
            updatedAt: day,
          ),
        );
      }
      await ProjectSectionRepository(a.db).create('p1', 'Packing', id: 's1');
      await items(a).upsert(item('i1', 'Buy boxes').copyWith(projectId: 'p1'));
      await space.settle();

      await items(
        a,
      ).saveEdit((await items(a).getById('i1'))!.copyWith(projectId: 'p2'));
      await items(
        b,
      ).saveEdit((await items(b).getById('i1'))!.copyWith(sectionId: 's1'));
      await space.settle();

      for (final d in space.devices) {
        final onDevice = (await items(d).getById('i1'))!;
        expect(onDevice.projectId, 'p2', reason: d.name);
        expect(onDevice.sectionId, isNull, reason: d.name);
      }
      await expectConverged();
    });

    test('contexts created twice offline merge into the lowest id, also for '
        'items that still name the merged-away one', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await ContextRepository(b.db).upsert(context('ctx-b', '@home'));
      await items(b).upsert(item('y', 'Tidy', contextId: 'ctx-b'));
      await b.sync();

      await ContextRepository(a.db).upsert(context('ctx-a', '@home'));
      await a.sync(); // merges ctx-b into ctx-a

      // b has not seen the merge yet.
      await items(b).upsert(item('z', 'Vacuum', contextId: 'ctx-b'));
      await space.settle();

      for (final d in space.devices) {
        final contexts = await ContextRepository(d.db).all();
        expect(contexts.map((c) => c.id), ['ctx-a'], reason: d.name);
        expect((await items(d).getById('y'))!.contextId, 'ctx-a');
        expect((await items(d).getById('z'))!.contextId, 'ctx-a');
      }
      await expectConverged();
    });

    group('a project\'s default context', () {
      Project project({String? defaultContextId}) => Project(
        id: 'p',
        title: 'Paint the hallway',
        status: ProjectStatus.active,
        defaultContextId: defaultContextId,
        createdAt: day,
        updatedAt: day,
      );
      Future<String?> defaultOn(SimDevice d) async =>
          (await ProjectRepository(d.db).getById('p'))!.defaultContextId;

      test('syncs, and is cleared when its context was deleted elsewhere',
          () async {
        final a = await space.device('a');
        final b = await space.device('b');
        await ContextRepository(a.db).upsert(context('c1', '@errands'));
        await ContextRepository(a.db).upsert(context('c2', '@phone'));
        await ProjectRepository(
          a.db,
        ).upsert(project(defaultContextId: 'c1'));
        await space.settle();
        expect(await defaultOn(b), 'c1');

        // Offline, one device deletes the context another just chose.
        await ContextRepository(a.db).delete('c2');
        await ProjectRepository(b.db).updateDetails(
          'p',
          title: 'Paint the hallway',
          areaId: null,
          dueAt: null,
          now: day,
          defaultContextId: () => 'c2',
        );
        await space.settle();
        for (final d in space.devices) {
          expect(await defaultOn(d), isNull, reason: d.name);
        }
        await expectConverged();
      });

      test('follows a context merged into its duplicate', () async {
        final a = await space.device('a');
        final b = await space.device('b');
        await ContextRepository(b.db).upsert(context('ctx-b', '@home'));
        await ProjectRepository(
          b.db,
        ).upsert(project(defaultContextId: 'ctx-b'));
        await b.sync();
        await ContextRepository(a.db).upsert(context('ctx-a', '@home'));
        await space.settle();
        for (final d in space.devices) {
          expect(await defaultOn(d), 'ctx-a', reason: d.name);
        }
        await expectConverged();
      });

      test('is none for a project sent by a version without it', () async {
        final b = await space.device('b');
        await publish('z', 1, [
          SyncOp(
            table: 'projects',
            rowId: 'p',
            hlc: Hlc(day.millisecondsSinceEpoch, 1, 'z'),
            kind: SyncOpKind.insert,
            fields: {
              'id': 'p',
              'title': 'Paint the hallway',
              'status': 'active',
              'created_at': 1,
              'updated_at': 1,
            },
          ),
        ]);
        await b.sync();
        expect(await defaultOn(b), isNull);
      });
    });

    test('tags created twice offline merge and keep every link', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(item('y', 'Post office'));
      await items(a).upsert(item('z', 'Bank'));
      await space.settle();

      await TagRepository(b.db).upsert(
        const Tag(id: 't-b', name: 'Errands'),
        createdAt: day,
      );
      await TagRepository(b.db).replaceItemTags({
        'y': ['t-b'],
      });
      await b.sync();
      await TagRepository(a.db).upsert(
        const Tag(id: 't-a', name: 'errands'),
        createdAt: day,
      );
      await a.sync(); // merges t-b into t-a
      await TagRepository(b.db).replaceItemTags({
        'z': ['t-b'],
      });
      await space.settle();

      for (final d in space.devices) {
        expect((await TagRepository(d.db).all()).map((t) => t.id), ['t-a']);
        expect(await TagRepository(d.db).allItemTagIds(), {
          'y': ['t-a'],
          'z': ['t-a'],
        }, reason: d.name);
      }
      await expectConverged();
    });
  });

  group('links moved by a merge', () {
    test('removing one reaches devices that hold it under the old key', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(item('y', 'Post office'));
      await space.settle();
      await TagRepository(b.db).upsert(
        const Tag(id: 't-b', name: 'Errands'),
        createdAt: day,
      );
      await TagRepository(b.db).replaceItemTags({
        'y': ['t-b'],
      });
      await b.sync();
      await TagRepository(a.db).upsert(
        const Tag(id: 't-a', name: 'errands'),
        createdAt: day,
      );
      await space.settle(); // t-b merges into t-a; the link moves with it

      // The link now sits under t-a on both, but was sent under t-b. Remove
      // it on a, then on b.
      await TagRepository(a.db).replaceItemTags({'y': <String>[]});
      await space.settle();
      for (final d in space.devices) {
        expect(await TagRepository(d.db).allItemTagIds(), isEmpty, reason: d.name);
      }
      await TagRepository(b.db).replaceItemTags({
        'y': ['t-a'],
      });
      await space.settle();
      await TagRepository(b.db).replaceItemTags({'y': <String>[]});
      await space.settle();
      for (final d in space.devices) {
        expect(await TagRepository(d.db).allItemTagIds(), isEmpty, reason: d.name);
      }
      await expectConverged();
    });
  });

  // What the tables cannot show is kept with the merge state and shown again
  // when it can be, so devices agree whatever order changes came in (ADR
  // 0020 §3).
  group('what a merge hides is not lost', () {
    late SimDevice a;
    late SimDevice b;
    late SimDevice c;
    Future<void> threeDevices() async {
      a = await space.device('a');
      b = await space.device('b');
      c = await space.device('c');
    }

    void after(SimDevice d, int minutes) =>
        d.clock.advance(Duration(minutes: minutes));
    Future<void> tag(SimDevice d, String id, String name) => TagRepository(
      d.db,
    ).upsert(Tag(id: id, name: name), createdAt: day);
    Future<void> setTags(SimDevice d, String itemId, List<String> tagIds) =>
        TagRepository(d.db).replaceItemTags({itemId: tagIds});
    Future<void> insertAgain(SimDevice d, Item item) async {
      await items(d).delete(item.id);
      await items(d).upsert(item);
    }

    Future<void> expectEverywhere(
      Future<Object?> Function(SimDevice d) read,
      Object? expected,
    ) async {
      for (final d in space.devices) {
        expect(await read(d), expected, reason: d.name);
      }
      await expectConverged();
    }

    Project project(String id) => Project(
      id: id,
      title: id,
      status: ProjectStatus.active,
      createdAt: day,
      updatedAt: day,
    );

    test('a link added to an item deleted elsewhere is there on every device '
        'when a third made the item again', () async {
      await threeDevices();
      await items(a).upsert(item('i1', 'Water plants'));
      await tag(a, 't1', 'Garden');
      await space.settle();

      after(a, 1);
      await setTags(a, 'i1', ['t1']);
      after(c, 5);
      await items(c).delete('i1');
      after(b, 6);
      await insertAgain(b, item('i1', 'Water plants'));
      // c deletes the item, then hears of the link, then of the new insert.
      await a.sync();
      await c.sync();
      expect(await TagRepository(c.db).allItemTagIds(), isEmpty);
      // a holds the link when it hears of the delete.
      await a.sync();
      expect(await items(a).getById('i1'), isNull);
      await b.sync();
      await space.settle();

      await expectEverywhere((d) => TagRepository(d.db).tagIdsFor('i1'), [
        't1',
      ]);
    });

    test('so is a checklist line', () async {
      await threeDevices();
      await items(a).upsert(item('i1', 'Pack'));
      await space.settle();
      ChecklistRepository lists(SimDevice d) =>
          ChecklistRepository(d.db, FixedIdGenerator(['line']));

      after(a, 1);
      await lists(a).add('i1', const [(title: 'Crème', done: false)]);
      after(c, 5);
      await items(c).delete('i1');
      after(b, 6);
      await insertAgain(b, item('i1', 'Pack'));
      await a.sync();
      await c.sync();
      await a.sync();
      expect(await lists(a).getForItem('i1'), isEmpty);
      await b.sync();
      await space.settle();

      await expectEverywhere(
        (d) async => [for (final l in await lists(d).getForItem('i1')) l.title],
        ['Crème'],
      );
      for (final d in space.devices) {
        expect(await items(d).search('creme'), hasLength(1), reason: d.name);
      }
    });

    test('a link hidden with its item returns when this device makes the item '
        'again', () async {
      await threeDevices();
      await items(a).upsert(item('i1', 'Water plants'));
      await tag(a, 't1', 'Garden');
      await space.settle();

      await setTags(a, 'i1', ['t1']);
      after(c, 5);
      await items(c).delete('i1');
      await a.sync();
      await c.sync();
      after(c, 1);
      await items(c).upsert(item('i1', 'Water plants'));
      await space.settle();

      await expectEverywhere((d) => TagRepository(d.db).tagIdsFor('i1'), [
        't1',
      ]);
    });

    test('a device starting from a snapshot learns what is hidden', () async {
      space.snapshotEvery = 1;
      await threeDevices();
      await items(a).upsert(item('i1', 'Water plants'));
      await tag(a, 't1', 'Garden');
      await space.settle();
      await setTags(a, 'i1', ['t1']);
      after(c, 5);
      await items(c).delete('i1');
      await space.settle();
      await space.settle();

      final late = await space.device('late');
      await late.sync();
      expect(await items(late).getById('i1'), isNull);
      after(b, 10);
      await items(b).upsert(item('i1', 'Water plants'));
      await space.settle();

      await expectEverywhere((d) => TagRepository(d.db).tagIdsFor('i1'), [
        't1',
      ]);
    });

    test('a row deleted on two devices, one of which then starts from a '
        'snapshot, is forgotten everywhere', () async {
      space.snapshotEvery = 2;
      await threeDevices();
      await items(a).upsert(item('i1', 'Water plants'));
      await space.settle();

      // b deletes the item offline, after c did. By the time b syncs, it
      // starts from a snapshot that has c's delete.
      after(c, 1);
      await items(c).delete('i1');
      await c.sync();
      after(b, 2);
      await items(b).delete('i1');
      for (var i = 0; i < 6; i++) {
        await items(a).upsert(item('more$i', 'More'));
        await a.sync();
        await c.sync();
      }
      await b.sync();
      for (var i = 0; i < 3; i++) {
        await space.settle();
      }

      await expectEverywhere(
        (d) async => [
          for (final row in await d.db.select(d.db.syncRows).get())
            if (row.deleted) row.rowId,
        ],
        isEmpty,
      );
    });

    test('an edit later than both a delete and the insert after it survives '
        'when the insert comes last', () async {
      await threeDevices();
      await items(a).upsert(item('i1', 'Water plants'));
      await space.settle();

      after(c, 5);
      await items(c).delete('i1');
      after(b, 6);
      await insertAgain(b, item('i1', 'Water plants'));
      after(a, 7);
      await items(a).upsert(
        (await items(a).getById('i1'))!.copyWith(title: 'Water the garden'),
      );
      await a.sync();
      await c.sync(); // the edit, on a deleted row
      await b.sync(); // the edit, on the row made again
      await a.sync();
      await space.settle();

      await expectEverywhere(
        (d) async => (await items(d).getById('i1'))?.title,
        'Water the garden',
      );
    });

    test('a deleted row with a later edit is not forgotten while a device '
        'that has not read the edit can make the row again', () async {
      await threeDevices();
      await items(a).upsert(item('i1', 'Water plants'));
      await space.settle();

      after(c, 5);
      await items(c).delete('i1');
      after(a, 60);
      await items(a).upsert(
        (await items(a).getById('i1'))!.copyWith(title: 'Water the garden'),
      );
      await c.sync();
      await b.sync(); // reads the delete; the edit is not there yet
      await a.sync();
      await c.sync(); // now everyone has read the delete
      after(b, 6);
      await items(b).upsert(item('i1', 'Water plants'));
      await space.settle();

      await expectEverywhere(
        (d) async => (await items(d).getById('i1'))?.title,
        'Water the garden',
      );
    });

    test('Today focus is back on every device when the status that hid it '
        'gives way', () async {
      await threeDevices();
      await items(a).upsert(item('i1', 'Call the bank'));
      await space.settle();

      await items(a).setFocusedAt({'i1': a.clock.now()});
      after(b, 1);
      await items(b).upsert(
        (await items(b).getById('i1'))!.copyWith(status: ItemStatus.someday),
      );
      await b.sync();
      // a merges Someday, which cannot hold its focus.
      await a.sync();
      expect((await items(a).getById('i1'))!.focusedAt, isNull);
      // c edits the status without knowing of either, later by the clocks.
      after(c, 2);
      await items(c).markCompleted('i1', c.clock.now());
      await space.settle();

      final focused = (await items(c).getById('i1'))!.focusedAt;
      expect(focused, isNotNull);
      await expectEverywhere(
        (d) async => (await items(d).getById('i1'))!.focusedAt,
        focused,
      );
    });

    test('a status changed by someone who saw no focus leaves none', () async {
      await threeDevices();
      await items(a).upsert(item('i1', 'Call the bank'));
      await space.settle();
      await items(a).setFocusedAt({'i1': a.clock.now()});
      after(b, 1);
      await items(b).upsert(
        (await items(b).getById('i1'))!.copyWith(status: ItemStatus.someday),
      );
      await space.settle();

      after(c, 5);
      await items(c).upsert(
        (await items(c).getById('i1'))!.copyWith(status: ItemStatus.nextAction),
      );
      await space.settle();

      await expectEverywhere(
        (d) async => (await items(d).getById('i1'))!.focusedAt,
        null,
      );
    });

    test('an item filed in a project deleted elsewhere is in it again when '
        'the project is brought back', () async {
      await threeDevices();
      await ProjectRepository(a.db).upsert(project('p1'));
      await ProjectSectionRepository(a.db).create('p1', 'Packing', id: 's1');
      await items(a).upsert(item('i1', 'Buy boxes'));
      await space.settle();

      await items(a).saveEdit(
        (await items(a).getById('i1'))!.copyWith(projectId: 'p1'),
      );
      await ProjectSectionRepository(a.db).create('p1', 'Moving', id: 's2');
      after(b, 1);
      await ProjectRepository(b.db).delete('p1');
      await a.sync();
      await b.sync();
      await a.sync();
      for (final d in [a, b]) {
        expect((await items(d).getById('i1'))!.projectId, isNull);
        expect(await d.db.select(d.db.projectSections).get(), isEmpty);
      }
      after(b, 1);
      await ProjectRepository(b.db).upsert(project('p1')); // from a backup
      await space.settle();

      await expectEverywhere(
        (d) async => (await items(d).getById('i1'))!.projectId,
        'p1',
      );
      // b deleted the section it knew; the one a added since is back.
      await expectEverywhere(
        (d) async => [
          for (final s in await d.db.select(d.db.projectSections).get()) s.id,
        ],
        ['s2'],
      );
    });

    test('a link to a tag stays while one of two merged into it is there, '
        'whether its delete comes before or after the merge', () async {
      await threeDevices();
      await items(a).upsert(item('y', 'Post office'));
      await tag(a, 't-b', 'Errands');
      await setTags(a, 'y', ['t-b']);
      await space.settle();

      // Offline, b makes the tag again under its own id, and links it; c
      // takes the old link off.
      await b.db.customStatement(
        'INSERT INTO tags (id, name, created_at) '
        "SELECT 't-a', 'errands', created_at FROM tags WHERE id = 't-b'",
      );
      await b.db.customStatement(
        "INSERT INTO item_tags (item_id, tag_id) VALUES ('y', 't-a')",
      );
      after(c, 5);
      await setTags(c, 'y', []);
      await b.sync();
      await a.sync(); // merges t-b into t-a, then hears of the delete
      expect(await TagRepository(a.db).allItemTagIds(), {
        'y': ['t-a'],
      });
      await c.sync(); // deleted before it merges
      await space.settle();

      await expectEverywhere((d) => TagRepository(d.db).allItemTagIds(), {
        'y': ['t-a'],
      });
    });
  });

  group('delivery', () {
    test('a segment waits for the segments it depends on', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      final c = await space.device('c');
      await items(a).upsert(item('i1', 'From a'));
      await a.sync();
      await b.sync();
      await items(
        b,
      ).upsert((await items(b).getById('i1'))!.copyWith(title: 'Edited on b'));
      await b.sync();

      // c sees b's edit before a's insert has reached it.
      final hidden = Map.of(space.storage.files)
        ..removeWhere((path, _) => !path.startsWith('devices/a/'));
      space.storage.files.removeWhere((path, _) => hidden.containsKey(path));
      await c.sync();
      expect(await items(c).getById('i1'), isNull);
      expect(await c.db.select(c.db.syncParked).get(), isEmpty);

      space.storage.files.addAll(hidden);
      await c.sync();
      expect((await items(c).getById('i1'))!.title, 'Edited on b');
    });

    test('changes this version cannot store are parked, not lost', () async {
      final b = await space.device('b');
      final stamp = Hlc(DateTime(2026, 12, 6).millisecondsSinceEpoch, 0, 'z');
      await publish('z', 1, [
        SyncOp(
          table: 'items',
          rowId: 'i1',
          hlc: stamp,
          kind: SyncOpKind.insert,
          fields: {
            'id': 'i1',
            'title': 'From the future',
            'status': 'delegated', // a status this version does not know
            'created_at': 1,
            'updated_at': 1,
            'future_column': 'x',
          },
        ),
        SyncOp(
          table: 'future_table',
          rowId: 'f1',
          hlc: Hlc(stamp.millis, 1, 'z'),
          kind: SyncOpKind.insert,
          fields: {'id': 'f1'},
        ),
      ]);
      await b.sync();

      expect((await items(b).getById('i1'))!.title, 'From the future');
      final parked = [
        for (final r in await b.db.select(b.db.syncParked).get())
          SyncOp.fromJson(jsonDecode(r.payload)),
      ];
      expect(
        parked.map((op) => '${op.table}: ${(op.fields.keys.toList()..sort())}'),
        unorderedEquals([
          'items: [future_column, status]',
          'future_table: [id]',
        ]),
      );

      // Parked changes are kept across later syncs.
      await b.sync();
      expect(await b.db.select(b.db.syncParked).get(), hasLength(2));
    });

    test('a parked field applies once this version can store it', () async {
      final b = await space.device('b');
      await items(b).upsert(item('i1', 'Old title'));
      await b.sync();
      final stamp = Hlc(DateTime(2027).millisecondsSinceEpoch, 0, 'z');
      // As if parked by an older app version that did not know `title`.
      await b.db
          .into(b.db.syncParked)
          .insert(
            SyncParkedCompanion.insert(
              payload: jsonEncode(
                SyncOp(
                  table: 'items',
                  rowId: 'i1',
                  hlc: stamp,
                  kind: SyncOpKind.update,
                  fields: {'title': 'New title'},
                ).toJson(),
              ),
            ),
          );
      await b.sync();

      expect((await items(b).getById('i1'))!.title, 'New title');
      expect(await b.db.select(b.db.syncParked).get(), isEmpty);
    });

    test('an update for a row not yet received waits for its insert', () async {
      final b = await space.device('b');
      final t = DateTime(2026, 12, 6).millisecondsSinceEpoch;
      await publish('z', 1, [
        SyncOp(
          table: 'items',
          rowId: 'i1',
          hlc: Hlc(t, 5, 'z'),
          kind: SyncOpKind.update,
          fields: {'title': 'Renamed'},
        ),
      ]);
      await b.sync();
      expect(await b.db.select(b.db.syncParked).get(), hasLength(1));

      await publish('y', 1, [
        SyncOp(
          table: 'items',
          rowId: 'i1',
          hlc: Hlc(t, 1, 'y'),
          kind: SyncOpKind.insert,
          fields: {
            'id': 'i1',
            'title': 'Original',
            'created_at': 1,
            'updated_at': 1,
          },
        ),
      ]);
      await b.sync();

      expect((await items(b).getById('i1'))!.title, 'Renamed');
      expect(await b.db.select(b.db.syncParked).get(), isEmpty);
    });

    test('reports which rows remote changes wrote and removed', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(item('i1', 'One'));
      await items(a).upsert(item('i2', 'Two'));
      await a.sync();
      expect((await b.sync())!.changes.written['items'], {'i1', 'i2'});

      await items(a).delete('i2');
      await a.sync();
      final result = (await b.sync())!;
      expect(result.changes.removed['items'], {'i2'});
    });
  });

  test('capture triggers skip device-local columns and are reinstalled '
      'when they differ from the schema', () async {
    final a = await space.device('a');
    Future<Map<String, String>> triggers() async => {
      for (final r
          in await a.db
              .customSelect(
                "SELECT name, sql FROM sqlite_master WHERE type = 'trigger' "
                "AND name LIKE 'sync_capture_%'",
              )
              .get())
        r.read<String>('name'): r.read<String>('sql'),
    };
    final installed = await triggers();
    expect(installed.keys, contains('sync_capture_items_update'));
    expect(
      installed.values.where((sql) => sql.contains('calendar_event_id')),
      isEmpty,
    );

    await a.db.customStatement('DROP TRIGGER sync_capture_items_update');
    await installCaptureTriggers(a.db);
    expect(await triggers(), installed);
  });

  test('every foreign key between synced tables is declared as a sync '
      'reference with the same action', () async {
    final a = await space.device('a');
    final schema = SyncSchema.of(a.db);
    for (final table in schema.tables.values) {
      final keys = await a.db
          .customSelect('PRAGMA foreign_key_list("${table.name}")')
          .get();
      for (final fk in keys) {
        final column = fk.read<String>('from');
        final declared = table.references.where(
          (r) => r.column == column && r.parent == fk.read<String>('table'),
        );
        expect(declared, hasLength(1), reason: '${table.name}.$column');
        expect(
          declared.single.onMissing,
          fk.read<String>('on_delete') == 'CASCADE'
              ? OnMissingParent.delete
              : OnMissingParent.setNull,
          reason: '${table.name}.$column',
        );
      }
    }
  });

  test('an Area hidden from assistants on one device stays hidden there when '
      'another renames and deletes it (ADR 0023 §6)', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    const health = Area(id: 'h', name: 'Health');
    await AreaRepository(a.db).upsert(health);
    await items(a).upsert(item('i', 'Secret').copyWith(areaId: 'h'));
    final limits = AssistantLimitsRepository(a.db);
    await limits.hide(health);
    await space.settle();
    expect(
      (await AssistantLimitsRepository(b.db).get()).hiddenAreas,
      isEmpty,
    );
    Future<bool> seen() => assistantLibraryFor(a.db, a.clock).read(
      (sight) async => await sight.item('i') != null,
    );

    await AreaRepository(b.db).upsert(const Area(id: 'h', name: 'Body'));
    await space.settle();
    expect((await limits.get()).hiddenAreas.single.name, 'Body');
    expect(await seen(), isFalse);
    await AreaRepository(b.db).delete('h');
    await space.settle();
    expect((await items(a).getById('i'))!.areaId, isNull);
    expect(await seen(), isFalse);
  });

  test('who added an Item or Project syncs; assistant grants, limits and '
      'activity stay on the device (ADR 0023)', () async {
    final a = await space.device('a');
    final schema = SyncSchema.of(a.db);
    expect(schema['items']!.syncedColumns, contains('added_by'));
    expect(schema['projects']!.syncedColumns, contains('added_by'));
    for (final table in [
      'assistant_clients',
      'assistant_hidden_areas',
      'assistant_settings',
      'assistant_activity',
      'assistant_undo_steps',
    ]) {
      expect(schema[table], isNull, reason: table);
      final triggers = await a.db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'trigger' "
            "AND tbl_name = '$table'",
          )
          .get();
      expect(triggers, isEmpty, reason: table);
    }
  });
}

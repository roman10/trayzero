import 'dart:convert';

import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/sync/snapshot_export.dart';
import 'package:cleartray/data/sync/sync_space.dart';
import 'package:cleartray/data/sync/synced_schema.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/sync/hlc.dart';
import 'package:cleartray/domain/sync/sync_op.dart';
import 'package:cleartray/domain/sync/sync_segment.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';

import '../../support/sync_sim.dart';
import '../../support/zones.dart';

// ADR 0032 under device sync: a date travels as its day, a moment as its
// instant, the two columns of a date always together, and an instant sent
// alone (a version before the day column) is read as that version reads it.

void main() {
  late SimSpace space;
  setUp(() => space = SimSpace());
  tearDown(() => space.close());

  final now = DateTime(2026, 5, 1, 9);
  final may10 = DateTime(2026, 5, 10);
  final far = farZone(may10);
  ItemRepository items(SimDevice d) => ItemRepository(d.db, d.clock);

  Item item(
    String id,
    ItemStatus status, {
    DateTime? dueAt,
    DateTime? deferUntil,
    bool isAllDay = false,
  }) => Item(
    id: id,
    title: id,
    status: status,
    dueAt: dueAt,
    deferUntil: deferUntil,
    isAllDay: isAllDay,
    createdAt: now,
    updatedAt: now,
  );

  Future<Map<String, Object?>> raw(SimDevice d, String id) async => (await d.db
          .customSelect(
            'SELECT due_at, due_date, defer_until, defer_date FROM items '
            'WHERE id = ?',
            variables: [Variable<String>(id)],
          )
          .getSingle())
      .data;

  /// Changes [d]'s row as a device in [far] would have saved it: its own
  /// local midnights beside the same days. Captured, so it syncs.
  Future<void> savedIn(SimDevice d, String table, String id, String column) =>
      d.db.customUpdate(
        'UPDATE $table SET $column = ? WHERE id = ?',
        variables: [
          Variable<int>(secondsIn(far, 2026, 5, 10)),
          Variable<String>(id),
        ],
      );

  Future<List<SyncOp>> logged(SimDevice d) async => [
    for (final row in await d.db.select(d.db.syncLog).get())
      ...SyncSegment.decode(row.payload).ops,
  ];

  Future<void> publish(String device, int seq, List<SyncOp> ops) async =>
      (await SyncSpace.open(space.storage, space.key!)).publish(
        SyncSegment(device: device, seq: seq, dependencies: {}, ops: ops),
      );

  test('a date saved in another zone reaches this one on its day, and a '
      'moment at its instant', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    final timed = DateTime.utc(2026, 5, 10, 7).toLocal();
    await items(a).upsert(
      item('all-day', ItemStatus.calendar, dueAt: may10, isAllDay: true),
    );
    await items(a).upsert(
      item(
        'next',
        ItemStatus.nextAction,
        dueAt: may10,
        deferUntil: may10,
      ),
    );
    await items(a).upsert(item('timed', ItemStatus.calendar, dueAt: timed));
    await ProjectRepository(a.db).upsert(
      Project(
        id: 'p',
        title: 'Move',
        status: ProjectStatus.active,
        dueAt: may10,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await space.settle();
    // Device a is in [far] now, and saves again there.
    await savedIn(a, 'items', 'all-day', 'due_at');
    await savedIn(a, 'items', 'next', 'defer_until');
    await savedIn(a, 'projects', 'p', 'due_at');
    await space.settle();

    final allDay = (await items(b).getById('all-day'))!;
    expect(allDay.dueAt, may10);
    expect(allDay.dueIsDate, isTrue);
    final next = (await items(b).getById('next'))!;
    expect((next.dueAt, next.deferUntil), (may10, may10));
    expect(next.dueIsDate && next.deferIsDate, isTrue);
    expect((await ProjectRepository(b.db).getById('p'))!.dueAt, may10);
    final moment = (await items(b).getById('timed'))!;
    expect(moment.dueAt, timed);
    expect(moment.dueIsDate, isFalse);

    // The instant went with its day, though only the instant changed.
    final edits = (await logged(a)).where(
      (op) => op.kind == SyncOpKind.update,
    );
    expect(
      edits.map((op) => '${op.rowId}: ${(op.fields.keys.toList()..sort())}'),
      containsAll([
        'all-day: [due_at, due_date]',
        'next: [defer_date, defer_until]',
        'p: [due_at, due_date]',
      ]),
    );
    expect(await b.syncedContent(), await a.syncedContent());
  });

  test('an instant sent without its day comes from an older version: shown '
      'as it shows it, the same on every device, until saved again', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    await items(a).upsert(item('i1', ItemStatus.nextAction, dueAt: may10));
    await space.settle();
    final created = Hlc.parse(
      (await a.db
              .customSelect("SELECT hlc FROM sync_rows WHERE row_id = 'i1'")
              .getSingle())
          .read<String>('hlc'),
    );
    final may12 = DateTime(2026, 5, 12);
    final columns = SyncSchema.of(a.db).tables['items']!.syncedColumns;
    // 1.0.12 moves the date to 12 May, and adds an all-day item saved in
    // [far]: it knows no day columns.
    await publish('old', 1, [
      SyncOp(
        table: 'items',
        rowId: 'i1',
        hlc: Hlc(created.millis + 1000, 0, 'old'),
        kind: SyncOpKind.update,
        fields: {'due_at': may12.millisecondsSinceEpoch ~/ 1000},
      ),
      SyncOp(
        table: 'items',
        rowId: 'i2',
        hlc: Hlc(created.millis + 2000, 0, 'old'),
        kind: SyncOpKind.insert,
        fields: {
          for (final c in columns)
            if (!c.endsWith('_date'))
              c: switch (c) {
                'id' => 'i2',
                'title' => 'Holiday',
                'status' => 'calendar',
                'is_all_day' => 1,
                'due_at' => secondsIn(far, 2026, 5, 10),
                'created_at' || 'updated_at' => 1,
                'is_two_min' || 'is_appointment' => 0,
                'sort_order' || 'project_sort_order' => 0,
                'recurrence_interval' => 1,
                'recurrence_done_count' => 0,
                'search_text' => '',
                _ => null,
              },
        },
      ),
      SyncOp(
        table: 'items',
        rowId: 'i3',
        hlc: Hlc(created.millis + 3000, 0, 'old'),
        kind: SyncOpKind.insert,
        fields: {
          'id': 'i3',
          'title': 'No date',
          'status': 'inbox',
          'due_at': null,
          'created_at': 1,
          'updated_at': 1,
        },
      ),
    ]);
    await space.settle();

    for (final d in [a, b]) {
      expect((await raw(d, 'i1'))['due_date'], '');
      expect((await items(d).getById('i1'))!.dueAt, may12);
      expect((await items(d).getById('i1'))!.dueIsDate, isTrue);
      expect((await raw(d, 'i2'))['due_date'], '');
      // As 1.0.12 reads it here: the day its instant falls on.
      final local = DateTime.fromMillisecondsSinceEpoch(
        secondsIn(far, 2026, 5, 10) * 1000,
      );
      expect(
        (await items(d).getById('i2'))!.dueAt,
        DateTime(local.year, local.month, local.day),
      );
      expect((await raw(d, 'i3'))['due_date'], isNull);
    }
    expect(await b.syncedContent(), await a.syncedContent());

    // Saved again here, it gets its day, which every device takes.
    final i1 = (await items(b).getById('i1'))!;
    await items(b).upsert(i1.copyWith(title: 'Renamed'));
    await space.settle();
    expect((await raw(a, 'i1'))['due_date'], '2026-05-12');
    expect(await b.syncedContent(), await a.syncedContent());
  });

  // Device a is in [far], so the instants b holds are not b's midnights.
  Future<(SimDevice, SimDevice)> sharedDates() async {
    final a = await space.device('a');
    final b = await space.device('b');
    await items(a).upsert(
      item('i', ItemStatus.nextAction, dueAt: may10, deferUntil: may10)
          .copyWith(recurrence: Recurrence.weekly, recurrenceUntil: may10),
    );
    await ProjectRepository(a.db).upsert(
      Project(
        id: 'p',
        title: 'Move',
        status: ProjectStatus.active,
        dueAt: may10,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await space.settle();
    await savedIn(a, 'items', 'i', 'due_at');
    await savedIn(a, 'items', 'i', 'defer_until');
    await savedIn(a, 'items', 'i', 'recurrence_until');
    await savedIn(a, 'projects', 'p', 'due_at');
    await space.settle();
    expect((await raw(b, 'i'))['due_at'], secondsIn(far, 2026, 5, 10));
    return (a, b);
  }

  for (final (how, saveItem, saveProject) in [
    (
      'one at a time',
      (SimDevice d, Item i) => items(d).upsert(i),
      (SimDevice d, Project p) => ProjectRepository(d.db).upsert(p),
    ),
    (
      'in bulk and from Project details',
      (SimDevice d, Item i) => items(d).upsertAll([i]),
      (SimDevice d, Project p) => ProjectRepository(d.db).updateDetails(
        p.id,
        title: p.title,
        areaId: p.areaId,
        dueAt: p.dueAt,
        dueDateOnly: p.dueDateOnly,
        now: p.updatedAt,
      ),
    ),
    (
      'in bulk',
      (SimDevice d, Item i) => items(d).upsertAll([i]),
      (SimDevice d, Project p) => ProjectRepository(d.db).upsertAll([p]),
    ),
  ]) {
    test('renaming in another zone does not undo a newer date it has not '
        'seen: saved $how', () async {
      final (a, b) = await sharedDates();
      final may12 = DateTime(2026, 5, 12);

      a.clock.advance(const Duration(minutes: 5));
      await items(a).upsert(
        (await items(a).getById('i'))!.copyWith(
          dueAt: may12,
          deferUntil: may12,
          recurrenceUntil: may12,
        ),
      );
      final project = (await ProjectRepository(a.db).getById('p'))!;
      await ProjectRepository(a.db).upsert(project.copyWith(dueAt: may12));

      b.clock.advance(const Duration(minutes: 10));
      await saveItem(
        b,
        (await items(b).getById('i'))!.copyWith(title: 'Renamed'),
      );
      await saveProject(
        b,
        (await ProjectRepository(b.db).getById('p'))!.copyWith(
          title: 'Renamed too',
        ),
      );
      await space.settle();

      for (final d in [a, b]) {
        final i = (await items(d).getById('i'))!;
        expect(
          (i.title, i.dueAt, i.deferUntil, i.recurrenceUntil),
          ('Renamed', may12, may12, may12),
        );
        final p = (await ProjectRepository(d.db).getById('p'))!;
        expect((p.title, p.dueAt), ('Renamed too', may12));
      }
      expect(await b.syncedContent(), await a.syncedContent());
    });
  }

  test('a date set again to its day keeps the instant; a new day, a time and '
      'no date replace it', () async {
    final (_, b) = await sharedDates();
    int s(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;
    Future<List<Object?>> save(Item i) async {
      await items(b).upsert(i);
      final r = await raw(b, 'i');
      return [r['due_at'], r['due_date']];
    }

    final i = (await items(b).getById('i'))!;
    expect(await save(i), [secondsIn(far, 2026, 5, 10), '2026-05-10']);
    final may12 = DateTime(2026, 5, 12);
    expect(await save(i.copyWith(dueAt: may12)), [s(may12), '2026-05-12']);
    final timed = DateTime(2026, 5, 12, 15);
    expect(await save(i.copyWith(dueAt: timed)), [s(timed), null]);
    expect(await save(i.copyWith(dueAt: may12)), [s(may12), '2026-05-12']);
    expect(await save(i.copyWith(clearDueAt: true)), [null, null]);
  });

  test('a snapshot sends a date\'s instant and day together', () async {
    final a = await space.device('a');
    await items(a).upsert(item('i1', ItemStatus.nextAction, dueAt: may10));
    await a.sync();
    a.clock.advance(const Duration(minutes: 5));
    await savedIn(a, 'items', 'i1', 'due_at');
    await a.sync();
    final updates = (await SnapshotExport(a.db)()).where(
      (op) => op.rowId == 'i1' && op.kind == SyncOpKind.update,
    );
    expect(updates, isNotEmpty);
    for (final op in updates) {
      expect(op.fields.keys, containsAll(['due_at', 'due_date']));
    }
    // The applied state agrees: both columns carry one clock.
    final clocks = jsonDecode(
      (await a.db
              .customSelect(
                "SELECT field_clocks FROM sync_rows WHERE row_id = 'i1'",
              )
              .getSingle())
          .read<String>('field_clocks'),
    ) as Map<String, Object?>;
    expect(clocks['due_date'], clocks['due_at']);
  });
}

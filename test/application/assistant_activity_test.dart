import 'dart:async';

import 'package:cleartray/application/assistant/assistant_activity_log.dart';
import 'package:cleartray/application/assistant/assistant_approvals.dart';
import 'package:cleartray/application/assistant/assistant_changes.dart';
import 'package:cleartray/application/assistant/assistant_host.dart';
import 'package:cleartray/application/assistant/assistant_reviews.dart';
import 'package:cleartray/application/assistant/assistant_writes.dart';
import 'package:cleartray/application/restore_trashed_item.dart';
import 'package:cleartray/application/save_item.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/assistant_activity_repository.dart';
import 'package:cleartray/data/repositories/assistant_client_repository.dart';
import 'package:cleartray/data/repositories/assistant_limits_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/domain/assistant/assistant_activity.dart';
import 'package:cleartray/domain/assistant/assistant_client.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/recurrence/successor_id.dart';
import 'package:dart_mcp/client.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../support/assistant_fakes.dart';
import '../support/fakes.dart';

/// The activity log, its Undo, and changes made without asking, over MCP.
void main() {
  const codex = AssistantClientKey('Codex');
  final now = DateTime(2026, 12, 8, 10);

  late Database raw;
  late AppDatabase db;
  late FakeClock clock;
  late ItemRepository items;
  late ProjectRepository projects;
  late AssistantActivityRepository activity;
  late AssistantClientRepository clients;
  late AssistantLimitsRepository limits;
  late AssistantApprovals approvals;
  late AssistantActivityLog log;
  late AssistantWrites writes;
  late AssistantReviews reviews;
  late FakeNotificationScheduler scheduler;
  late FakeAssistantTransport transport;
  late AssistantHost host;
  late List<AssistantNotice> notices;
  late BesideEditor editor;
  final opened = <MCPClient>[];

  /// Starts the app over [raw], as after a restart.
  Future<void> start({Duration timeout = const Duration(minutes: 2)}) async {
    db = AppDatabase.forTesting(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    items = ItemRepository(db, clock);
    projects = ProjectRepository(db);
    activity = AssistantActivityRepository(db);
    clients = AssistantClientRepository(db);
    limits = AssistantLimitsRepository(db);
    approvals = AssistantApprovals();
    scheduler = FakeNotificationScheduler();
    final changes = assistantChangesFor(
      db,
      clock,
      scheduler: scheduler,
      idGenerator: FixedIdGenerator([for (var i = 0; i < 50; i++) 'made-$i']),
    );
    log = assistantLogFor(db, clock);
    writes = assistantWritesFor(db, clock, changes: changes, log: log);
    reviews = assistantReviewsFor(writes, timeout: timeout);
    transport = FakeAssistantTransport();
    notices = [];
    writes.notices.listen(notices.add);
    host = AssistantHost(
      transport: transport,
      tools: assistantToolsFor(db, clock),
      changes: () => changes,
      reviews: reviews,
      writes: writes,
      log: log,
      besideEditor: (id, write) => editor(id, write),
      clients: clients,
      approvals: approvals,
      clock: clock,
      isReady: () => true,
    );
    await host.start('/tmp/test.sock');
  }

  Future<void> stop() async {
    for (final c in opened) {
      await c.shutdown();
    }
    opened.clear();
    approvals.denyAll();
    await host.dispose();
    await log.flush();
    await pumpEventQueue();
    await db.close();
  }

  Future<void> restart() async {
    await stop();
    await start();
  }

  Future<void> item(
    String id, {
    ItemStatus status = ItemStatus.nextAction,
    String? notes,
    String? projectId,
    String? sectionId,
    String? contextId,
    String? areaId,
    DateTime? dueAt,
    DateTime? focusedAt,
    int order = 0,
    Recurrence? recurrence,
  }) => items.upsertAll([
    Item(
      id: id,
      title: 'Title $id',
      notes: notes,
      status: status,
      projectId: projectId,
      sectionId: sectionId,
      contextId: contextId,
      areaId: areaId,
      dueAt: dueAt,
      focusedAt: focusedAt,
      projectSortOrder: order,
      recurrence: recurrence,
      createdAt: now,
      updatedAt: now,
    ),
  ]);

  setUp(() async {
    raw = sqlite3.openInMemory();
    clock = FakeClock(now);
    editor = noEditor;
    await start();
    for (final id in ['a', 'b', 'c']) {
      await item(id);
    }
  });

  tearDown(() async {
    await stop();
    raw.dispose();
  });

  Future<ServerConnection> connect({bool asks = false}) async {
    await clients.save(
      AssistantClient(
        key: codex,
        access: AssistantAccess.change,
        approvedAt: now,
        asksFirst: asks,
      ),
    );
    final client = MCPClient(Implementation(name: 'test', version: '1'));
    opened.add(client);
    final connection = transport.connect(client);
    await initializeAs(connection, codex.name);
    return connection;
  }

  Future<List<AssistantActivity>> entries() async {
    await log.flush();
    return activity.watch(since: DateTime(2000)).first;
  }

  Future<Object?> change(
    ServerConnection c,
    List<Map<String, Object?>> changes,
  ) => callJson(c, 'change_items', {'changes': changes, 'reason': 'Because'});

  Map<String, Object?> rename(String id, String title) => {
    'type': 'rename',
    'id': id,
    'title': title,
  };

  Future<Item> get(String id) async => (await items.getById(id))!;

  List<Object?> results(Object? answer) => [
    for (final r in (answer! as Map)['results'] as List) (r as Map)['result'],
  ];

  group('reads', () {
    test('log what was asked, never what was found', () async {
      final c = await connect();
      await callJson(c, 'search', {'query': 'Title\u202E  a'});
      await callJson(c, 'get_item', {'id': 'a'});
      await callJson(c, 'get_item', {'id': 'nope'});
      final [item, search] = await entries();
      expect(search.tool, 'search');
      expect(search.key, codex);
      expect(search.state, AssistantActivityState.read);
      expect(search.canUndo, isFalse);
      // What an assistant wrote is made safe to show.
      expect(search.detail.asked, {'query': 'Title a'});
      // A call that failed read nothing.
      expect(item.detail.asked, {'id': 'a'});
      expect(item.calls, 1);
      final stored = raw.select('SELECT detail FROM assistant_activity');
      expect('$stored', isNot(contains('Title b')));
    });

    test(
      'paging and repeating share an entry; a later visit does not',
      () async {
        final c = await connect();
        for (var i = 0; i < 3; i++) {
          await callJson(c, 'list_items', {'view': 'next', 'limit': 1 + i});
        }
        for (final id in ['a', 'b', 'c']) {
          await callJson(c, 'get_item', {'id': id});
        }
        var all = await entries();
        expect(
          [for (final e in all) (e.tool, e.calls)],
          [('get_item', 3), ('list_items', 3)],
        );
        expect(all.last.detail.asked, {'view': 'next'});
        // Three different items: none is named.
        expect(all.first.detail.asked, isEmpty);

        clock.setTo(now.add(const Duration(hours: 1)));
        await callJson(c, 'list_items', {'view': 'next'});
        all = await entries();
        expect([for (final e in all) e.calls], [1, 3, 3]);
      },
    );

    test('a flood stays a few entries and a few writes', () async {
      final slow = assistantLogFor(
        db,
        clock,
        saveEvery: const Duration(hours: 1),
      );
      addTearDown(slow.dispose);
      final before =
          raw.select('SELECT total_changes() AS n').single['n'] as int;
      for (var i = 0; i < 1000; i++) {
        slow.read(codex, 'search', {'query': 'q$i'});
        slow.read(codex, 'list_items', {'view': 'next'});
      }
      await slow.flush();
      final all = await activity.watch(since: DateTime(2000)).first;
      expect(
        all.length,
        lessThanOrEqualTo(AssistantActivityLog.maxDifferent + 2),
      );
      expect(all.fold<int>(0, (n, e) => n + e.calls), 2000);
      final after =
          raw.select('SELECT total_changes() AS n').single['n'] as int;
      expect(after - before, lessThan(100));
    });

    test('are kept 30 days, and the Undo of writes before reads', () async {
      final old = now.subtract(const Duration(days: 31));
      await activity.add(
        codex,
        'search',
        at: old,
        state: AssistantActivityState.read,
      );
      final write = await activity.add(
        codex,
        'capture',
        at: now.subtract(const Duration(days: 29)),
        state: AssistantActivityState.applied,
      );
      for (var i = 0; i < 5; i++) {
        await activity.add(
          codex,
          'search',
          at: now,
          state: AssistantActivityState.read,
        );
      }
      await log.purge();
      expect(await entries(), hasLength(6));
      await activity.purge(before: old, maxEntries: 3);
      final left = await entries();
      expect(left, hasLength(3));
      expect(left.last.id, write);
    });

    test('clearing starts over', () async {
      final c = await connect();
      await callJson(c, 'list_areas');
      await callJson(c, 'list_areas');
      expect((await entries()).single.calls, 2);
      await log.clear();
      expect(await entries(), isEmpty);
      await callJson(c, 'list_areas');
      expect((await entries()).single.calls, 1);
    });

    test('work when the log does not', () async {
      final c = await connect();
      raw.execute('DROP TABLE assistant_undo_steps');
      raw.execute('DROP TABLE assistant_activity');
      expect(await callJson(c, 'get_item', {'id': 'a'}), isA<Map>());
      await log.flush();
    });
  });

  group('capture', () {
    Future<Object?> capture(ServerConnection c) => callJson(c, 'capture', {
      'items': [
        {'title': 'One'},
        {'title': 'Two', 'notes': 'Notes'},
      ],
    });

    test(
      'is undone into Trash, after a restart, except what was used',
      () async {
        await capture(await connect());
        await restart();
        final entry = (await entries()).single;
        expect(entry.tool, 'capture');
        expect(entry.detail.titles, ['One', 'Two']);
        expect(entry.canUndo, isTrue);
        final two = (await items.watchInbox().first).singleWhere(
          (i) => i.title == 'Two',
        );
        await items.upsert(two.copyWith(title: 'Two, really'));

        final undone = await writes.undo(entry.id);
        expect(undone.done, isTrue);
        expect(undone.kept, 1);
        expect(undone.trashed.single.title, 'One');
        expect(
          (await get(undone.trashed.single.id)).status,
          ItemStatus.trashed,
        );
        expect((await get(two.id)).status, ItemStatus.inbox);
        final after = (await entries()).single;
        expect(after.state, AssistantActivityState.partlyUndone);
        expect(after.detail.kept, 1);
        expect((await writes.undo(entry.id)).done, isFalse);
      },
    );

    test('can be undone again once its Items leave Trash', () async {
      await capture(await connect());
      final entry = (await entries()).single;
      final undone = await writes.undo(entry.id);
      expect(undone.trashed, hasLength(2));
      clock.setTo(now.add(const Duration(minutes: 1)));
      final restore = RestoreTrashedItem(
        items: items,
        saveItem: SaveItem(items: items, scheduler: scheduler, clock: clock),
      );
      for (final item in undone.trashed) {
        await restore(item);
      }
      await writes.restored(entry.id);
      expect((await entries()).single.canUndo, isTrue);
      expect((await writes.undo(entry.id)).trashed, hasLength(2));
    });

    test('does not happen without a record to undo it', () async {
      final c = await connect();
      raw.execute('DROP TABLE assistant_undo_steps');
      expect(await capture(c), (
        'error',
        'Trayzero could not keep what it needs to undo this, so it did '
            'nothing.',
      ));
      expect(await items.watchInbox().first, isEmpty);
    });
  });

  group('Undo from the log, after a restart', () {
    setUp(() async {
      final contexts = ContextRepository(db);
      for (final name in ['home', 'errands']) {
        await contexts.upsert(
          GtdContext(id: name, name: '@$name', icon: 'home', color: 0),
        );
      }
      for (final id in ['kitchen', 'garden']) {
        await projects.upsert(
          Project(
            id: id,
            title: id,
            status: ProjectStatus.active,
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
      await ProjectSectionRepository(
        db,
      ).create('kitchen', 'Walls', id: 'walls');
      await item(
        'full',
        status: ItemStatus.waiting,
        notes: 'Old notes',
        projectId: 'kitchen',
        sectionId: 'walls',
        contextId: 'home',
        dueAt: DateTime(2026, 12, 10, 9, 30),
        focusedAt: now.subtract(const Duration(days: 1)),
        order: 4,
        recurrence: Recurrence.weekly,
      );
      await item('next', projectId: 'kitchen', sectionId: 'walls', order: 5);
    });

    String row(String id) {
      final row = {
        ...raw.select('SELECT * FROM items WHERE id = ?', [id]).single,
      }..remove('updated_at');
      return '$row';
    }

    for (final (name, change_) in [
      ('complete', {'type': 'complete'}),
      ('move_to_someday', {'type': 'move_to_someday'}),
      ('move_to_next', {'type': 'move_to_next'}),
      ('set_context', {'type': 'set_context', 'context': 'errands'}),
      ('set_context to none', {'type': 'set_context', 'context': null}),
      ('set_project', {'type': 'set_project', 'project': 'garden'}),
      ('set_project to none', {'type': 'set_project', 'project': null}),
      (
        'set_dates',
        {'type': 'set_dates', 'due': '2026-12-20T10:00', 'defer': '2026-12-15'},
      ),
      ('rename', {'type': 'rename', 'title': 'New'}),
      ('set_notes', {'type': 'set_notes', 'notes': 'New notes'}),
      ('set_notes to none', {'type': 'set_notes', 'notes': null}),
      ('add_to_today', {'type': 'add_to_today'}),
      ('remove_from_today', {'type': 'remove_from_today'}),
    ]) {
      test('puts back $name exactly', () async {
        final before = row('full');
        final c = await connect();
        expect(
          results(
            await change(c, [
              {...change_, 'id': 'full'},
            ]),
          ),
          ['applied'],
        );
        expect(row('full'), isNot(before));
        await restart();
        final entry = (await entries()).single;
        expect(entry.detail.kind, change_['type']);
        expect(entry.detail.titles, ['Title full']);
        final undone = await writes.undo(entry.id);
        expect((undone.done, undone.kept), (true, 0));
        expect(row('full'), before);
        expect(await items.getById(recurrenceSuccessorId('full')), isNull);
        expect((await entries()).single.state, AssistantActivityState.undone);
        expect(await activity.steps(entry.id), isEmpty);
      });
    }

    test('leaves what the person edited, and says so', () async {
      final c = await connect();
      await change(c, [
        rename('a', 'New a'),
        {'type': 'set_notes', 'id': 'a', 'notes': 'N'},
        rename('b', 'New b'),
      ]);
      await restart();
      await items.upsert((await get('a')).copyWith(title: 'Mine'));
      final entry = (await entries()).single;
      final undone = await writes.undo(entry.id);
      expect((undone.done, undone.kept), (true, 1));
      expect((await get('a')).title, 'Mine');
      expect((await get('a')).notes, isNull);
      expect((await get('b')).title, 'Title b');
      final after = (await entries()).single;
      expect(after.state, AssistantActivityState.partlyUndone);
      expect(after.detail.kept, 1);
      expect(after.canUndo, isFalse);
    });

    test('keeps a next occurrence the person worked on', () async {
      final c = await connect();
      await change(c, [
        {'type': 'complete', 'id': 'full'},
      ]);
      await restart();
      final next = await get(recurrenceSuccessorId('full'));
      await items.upsert(next.copyWith(title: 'Mine'));
      final undone = await writes.undo((await entries()).single.id);
      expect(undone.kept, 1);
      expect((await get('full')).status, ItemStatus.done);
    });

    test('removes a created project and its unused actions', () async {
      final c = await connect();
      await callJson(c, 'create_project', {
        'title': 'Attic',
        'actions': ['Measure', 'Order'],
      });
      await restart();
      final entry = (await entries()).single;
      expect(entry.tool, 'create_project');
      expect(entry.detail.titles, ['Attic']);
      expect((await writes.undo(entry.id)).kept, 0);
      expect(await projects.getById('made-0'), isNull);
      expect(await items.getById('made-1'), isNull);
    });

    test('runs once, also when asked twice at the same time', () async {
      await change(await connect(), [rename('a', 'New')]);
      final id = (await entries()).single.id;
      final both = await Future.wait([writes.undo(id), writes.undo(id)]);
      expect([for (final u in both) u.done], [true, false]);
      // Changed to the same words by the person: still not undone again.
      await items.upsert((await get('a')).copyWith(title: 'New'));
      expect((await writes.undo(id)).done, isFalse);
      expect((await get('a')).title, 'New');
    });

    test('a step from another version changes nothing', () async {
      await change(await connect(), [rename('a', 'New')]);
      raw.execute('''UPDATE assistant_undo_steps SET step = '{"kind":"x"}' ''');
      final id = (await entries()).single.id;
      await expectLater(writes.undo(id), throwsFormatException);
      expect((await get('a')).title, 'New');
    });
  });

  group('a review', () {
    Future<AssistantReview> shown({int calls = 1}) async {
      while ((reviews.current?.calls.length ?? 0) < calls) {
        await pumpEventQueue();
      }
      return reviews.current!;
    }

    test('answered in part logs the numbers; its own Undo counts', () async {
      final c = await connect(asks: true);
      final answer = change(c, [rename('a', 'New a'), rename('b', 'New b')]);
      final review = await shown();
      final applied = await reviews.apply(review.calls, {
        review.proposals.first,
      }, besideEditor: noEditor);
      await answer;
      final entry = (await entries()).single;
      expect(entry.state, AssistantActivityState.applied);
      expect(
        (entry.detail.count, entry.detail.applied, entry.detail.declined),
        (2, 1, 1),
      );
      expect(entry.detail.reason, 'Because');
      expect(notices, isEmpty);

      expect(await applied.undo(), 0);
      expect((await get('a')).title, 'Title a');
      expect((await entries()).single.state, AssistantActivityState.undone);
      expect((await writes.undo(entry.id)).done, isFalse);
    });

    test('undone from the log is not undone again by its message', () async {
      final c = await connect(asks: true);
      final answer = change(c, [rename('a', 'New')]);
      final review = await shown();
      final applied = await reviews.apply(
        review.calls,
        review.proposals.toSet(),
        besideEditor: noEditor,
      );
      await answer;
      await writes.undo((await entries()).single.id);
      await items.upsert((await get('a')).copyWith(title: 'New'));
      await applied.undo();
      expect((await get('a')).title, 'New');
    });

    test('of several calls keeps an entry for each', () async {
      final c = await connect(asks: true);
      final first = change(c, [rename('a', 'One')]);
      await shown();
      final second = change(c, [rename('a', 'Two')]);
      await shown(calls: 2);
      final third = change(c, [rename('b', 'Three')]);
      final review = await shown(calls: 3);
      final applied = await reviews.apply(
        review.calls,
        review.proposals.take(2).toSet(),
        besideEditor: noEditor,
      );
      await Future.wait([first, second, third]);
      final all = await entries();
      expect(
        {for (final e in all) e.state},
        {AssistantActivityState.applied, AssistantActivityState.declined},
      );
      expect(all, hasLength(3));
      expect((await get('a')).title, 'Two');
      expect(await applied.undo(), 0);
      expect((await get('a')).title, 'Title a');
    });

    test(
      'that nobody answered, or that was taken back, leaves a trace',
      () async {
        await stop();
        await start(timeout: const Duration(milliseconds: 50));
        final c = await connect(asks: true);
        await change(c, [rename('a', 'New')]);
        expect((await entries()).single.state, AssistantActivityState.timedOut);

        unawaited(
          change(c, [rename('b', 'New')]).catchError((Object _) => null),
        );
        await shown();
        await host.disconnect(codex);
        await pumpEventQueue();
        final last = (await entries()).first;
        expect(last.state, AssistantActivityState.withdrawn);
        expect(last.detail.titles, ['Title b']);
        expect(last.canUndo, isFalse);
      },
    );

    test('is applied even if it cannot be logged, and can be undone', () async {
      final c = await connect(asks: true);
      raw.execute('DROP TABLE assistant_undo_steps');
      final answer = change(c, [rename('a', 'New')]);
      final review = await shown();
      final applied = await reviews.apply(
        review.calls,
        review.proposals.toSet(),
        besideEditor: noEditor,
      );
      expect(results(await answer), ['applied']);
      expect((await get('a')).title, 'New');
      expect(await applied.undo(), 0);
      expect((await get('a')).title, 'Title a');
    });

    test('skips what was hidden while it was open', () async {
      const health = Area(id: 'health', name: 'Health');
      await AreaRepository(db).upsert(health);
      await item('h', areaId: 'health', notes: 'N');
      await item('done-since', areaId: 'health');
      await projects.upsert(
        Project(
          id: 'hp',
          title: 'Diet',
          areaId: 'health',
          status: ProjectStatus.active,
          createdAt: now,
          updatedAt: now,
        ),
      );
      final c = await connect(asks: true);
      final answer = change(c, [
        rename('h', 'New'),
        {'type': 'complete', 'id': 'done-since'},
        {'type': 'set_project', 'id': 'a', 'project': 'Diet'},
        {'type': 'set_notes', 'id': 'b', 'notes': 'New'},
        rename('b', 'New b'),
      ]);
      final project = callJson(c, 'create_project', {
        'title': 'Run',
        'area': 'Health',
      });
      final review = await shown(calls: 2);
      await limits.hide(health);
      await limits.setIncludeNotes(false);
      await items.markCompleted('done-since', now);
      await reviews.apply(
        review.calls,
        review.proposals.toSet(),
        besideEditor: noEditor,
      );
      final all = [
        ...((await answer)! as Map)['results'] as List,
        ...((await project)! as Map)['results'] as List,
      ];
      expect(
        [for (final r in all) ((r as Map)['result'], r['reason'])],
        [
          // Nothing more than for an Item that is gone.
          ('skipped', 'This item was deleted meanwhile.'),
          ('skipped', 'This item was deleted meanwhile.'),
          ('skipped', 'This project no longer exists.'),
          (
            'skipped',
            'The person does not share notes with assistants, so notes cannot '
                'be replaced.',
          ),
          ('applied', null),
          ('skipped', 'This area no longer exists.'),
        ],
      );
      expect((await get('h')).title, 'Title h');
      expect((await get('a')).projectId, isNull);
    });
  });

  group('without asking', () {
    test(
      'changes are made at once, checked the same, logged and noticed',
      () async {
        final c = await connect();
        final answer = await change(c, [
          rename('a', 'New a'),
          rename('nope', 'New'),
          rename('b', 'New b'),
        ]);
        expect(results(answer), ['applied', 'invalid', 'applied']);
        expect((await get('a')).title, 'New a');
        expect(reviews.current, isNull);
        final entry = (await entries()).single;
        expect(entry.canUndo, isTrue);
        expect(notices.single, (key: codex, entry: entry.id, applied: 2));
      },
    );

    test('go beside an editor of the Item', () async {
      final beside = <String>[];
      editor = (id, write) {
        beside.add(id);
        return write();
      };
      await change(await connect(), [rename('a', 'New')]);
      expect(beside, ['a']);
    });

    test('nothing changes without a record to undo it', () async {
      final c = await connect();
      raw.execute('DROP TABLE assistant_undo_steps');
      await item('weekly', recurrence: Recurrence.weekly, dueAt: now);
      final answer = await change(c, [
        rename('a', 'New'),
        {'type': 'complete', 'id': 'weekly'},
      ]);
      expect(results(answer), ['skipped', 'skipped']);
      expect((await get('a')).title, 'Title a');
      expect((await get('weekly')).status, ItemStatus.nextAction);
      expect(await items.getById(recurrenceSuccessorId('weekly')), isNull);
      expect(scheduler.cancelled, isEmpty);
      expect(results(await callJson(c, 'create_project', {'title': 'P'})), [
        'skipped',
      ]);
      expect(await projects.all(), isEmpty);
      raw.execute('DROP TABLE assistant_activity');
      expect(await change(c, [rename('a', 'New')]), (
        'error',
        'Trayzero could not keep what it needs to undo this, so it did '
            'nothing.',
      ));
      expect(notices, isEmpty);
    });

    test('stops when the app loses its access halfway', () async {
      final c = await connect();
      editor = (id, write) async {
        await write();
        if (id == 'a') host.accessChanged(codex, AssistantAccess.read);
      };
      final answer = await change(c, [rename('a', 'New'), rename('b', 'New')]);
      expect(results(answer), ['applied', 'declined']);
      expect((await get('b')).title, 'Title b');
    });

    test('starts and ends with the setting, on a live session', () async {
      final c = await connect(asks: true);
      await clients.setAsksFirst(false, key: codex);
      expect(results(await change(c, [rename('a', 'New')])), ['applied']);
      await clients.setAsksFirst(true);
      final answer = change(c, [rename('b', 'New')]);
      final review = await reviews.changes.firstWhere((r) => r != null);
      reviews.decline(review!.calls);
      expect(results(await answer), ['declined']);
    });

    test('is only for apps that may change items now', () async {
      const reader = AssistantClientKey('Reader');
      await connect(asks: true);
      await clients.save(
        AssistantClient(
          key: reader,
          access: AssistantAccess.read,
          approvedAt: now,
        ),
      );
      await clients.setAsksFirst(false);
      expect((await clients.get(codex))!.changesUnattended, isTrue);
      expect((await clients.get(reader))!.asksFirst, isTrue);
      // Giving the right back does not bring it back unasked.
      await clients.setAccess(codex, AssistantAccess.read);
      await clients.setAccess(codex, AssistantAccess.change);
      expect((await clients.get(codex))!.asksFirst, isTrue);

      // A new approval asks, whatever was chosen for the app before.
      await clients.setAsksFirst(false);
      final approved = host.approve(codex);
      await pumpEventQueue();
      approvals.answer(approvals.pending.single, AssistantAccess.change);
      await approved;
      expect((await clients.get(codex))!.asksFirst, isTrue);
    });
  });
}

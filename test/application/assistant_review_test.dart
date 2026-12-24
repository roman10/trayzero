import 'dart:async';
import 'dart:convert';

import 'package:cleartray/application/assistant/assistant_approvals.dart';
import 'package:cleartray/application/assistant/assistant_changes.dart';
import 'package:cleartray/application/assistant/assistant_host.dart';
import 'package:cleartray/application/assistant/assistant_reviews.dart';
import 'package:cleartray/application/assistant/assistant_session.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/assistant_client_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/assistant/assistant_client.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:dart_mcp/client.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/assistant_fakes.dart';

/// The change tools over MCP, with the person's answers given by the test.
void main() {
  const codex = AssistantClientKey('Codex');
  const cursor = AssistantClientKey('Cursor');
  final now = DateTime(2026, 12, 8, 10);

  late AppDatabase db;
  late FakeClock clock;
  late ItemRepository items;
  late AssistantClientRepository clients;
  late AssistantApprovals approvals;
  late AssistantReviews reviews;
  late FakeAssistantTransport transport;
  late AssistantHost host;
  late int windowShown;

  /// Runs in place of showing the window.
  late Future<void> Function() onShowWindow;
  final opened = <MCPClient>[];

  Future<void> start({Duration timeout = const Duration(seconds: 30)}) async {
    final changes = assistantChangesFor(db, clock);
    final log = assistantLogFor(db, clock);
    final writes = assistantWritesFor(db, clock, changes: changes, log: log);
    reviews = assistantReviewsFor(writes, timeout: timeout);
    host = AssistantHost(
      transport: transport,
      tools: assistantToolsFor(db, clock),
      changes: () => changes,
      reviews: reviews,
      writes: writes,
      log: log,
      clients: clients,
      approvals: approvals,
      clock: clock,
      isReady: () => true,
      showWindow: () {
        windowShown++;
        return onShowWindow();
      },
    );
    await host.start('/tmp/test.sock');
  }

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = FakeClock(now);
    items = ItemRepository(db, clock);
    clients = AssistantClientRepository(db);
    approvals = AssistantApprovals();
    transport = FakeAssistantTransport();
    windowShown = 0;
    onShowWindow = () async {};
    for (final id in ['a', 'b', 'c']) {
      await items.upsert(
        Item(
          id: id,
          title: 'Title $id',
          status: ItemStatus.nextAction,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
  });

  tearDown(() async {
    for (final c in opened) {
      await c.shutdown();
    }
    opened.clear();
    approvals.denyAll();
    await host.dispose();
    await db.close();
  });

  Future<ServerConnection> connect(
    AssistantClientKey key, {
    AssistantAccess? access = AssistantAccess.change,
  }) async {
    if (access != null) {
      await clients.save(
        AssistantClient(key: key, access: access, approvedAt: now),
      );
    }
    final client = MCPClient(Implementation(name: 'test', version: '1'));
    opened.add(client);
    final connection = transport.connect(client);
    await initializeAs(connection, key.name);
    return connection;
  }

  Future<Map<String, Object?>> rename(
    ServerConnection c,
    List<String> ids, {
    String title = 'New',
  }) async =>
      (await callJson(c, 'change_items', {
            'changes': [
              for (final id in ids)
                {'type': 'rename', 'id': id, 'title': '$title $id'},
            ],
            'reason': 'Clearer titles',
          }))!
          as Map<String, Object?>;

  /// The review on show once [test] holds for it.
  Future<AssistantReview> shown([
    bool Function(AssistantReview review)? test,
  ]) async {
    bool fits(AssistantReview? r) => r != null && (test?.call(r) ?? true);
    final current = reviews.current;
    if (fits(current)) return current!;
    return (await reviews.changes.firstWhere(fits))!;
  }

  Future<AssistantApplied> accept(
    AssistantReview review, [
    Set<int>? indexes,
  ]) => reviews.apply(review.calls, {
    for (final p in review.proposals)
      if (indexes == null || indexes.contains(p.index)) p,
  }, besideEditor: (_, write) => write());

  List<Object?> results(Map<String, Object?> result) => [
    for (final r in result['results']! as List) (r as Map)['result'],
  ];

  Future<String> title(String id) async => (await items.getById(id))!.title;

  test(
    'nothing changes until the person accepts; they can take part',
    () async {
      await start();
      final c = await connect(codex);
      final call = rename(c, ['a', 'b', 'missing']);
      final review = await shown();
      expect(windowShown, 1);
      expect(review.key, codex);
      expect(review.calls.single.reason, 'Clearer titles');
      // The invalid one is not put before the person.
      expect(review.proposals, hasLength(2));
      expect(await title('a'), 'Title a');

      await accept(review, {1});
      final result = await call;
      expect(results(result), ['declined', 'applied', 'invalid']);
      expect(
        (result['applied'], result['declined'], result['invalid']),
        (1, 1, 1),
      );
      expect(await title('a'), 'Title a');
      expect(await title('b'), 'New b');
      expect(reviews.current, isNull);
    },
  );

  test('a call with nothing valid never bothers the person', () async {
    await start();
    final c = await connect(codex);
    expect(results(await rename(c, ['missing'])), ['invalid']);
    expect(windowShown, 0);
  });

  test('declining changes nothing', () async {
    await start();
    final c = await connect(codex);
    final call = rename(c, ['a']);
    reviews.decline((await shown()).calls);
    final result = await call;
    expect(results(result), ['declined']);
    expect(jsonEncode(result), contains('The person declined'));
    expect(await title('a'), 'Title a');
  });

  test('no answer in time declines', () async {
    await start(timeout: const Duration(milliseconds: 50));
    final c = await connect(codex);
    final result = await rename(c, ['a']);
    expect(results(result), ['declined']);
    expect(jsonEncode(result), contains('did not answer'));
    expect(reviews.current, isNull);
    expect(await title('a'), 'Title a');
  });

  test('create_project asks too, and marks what it adds', () async {
    await start();
    final c = await connect(codex);
    final call = callJson(c, 'create_project', {
      'title': 'Launch site',
      'actions': ['Pick a host'],
    });
    final review = await shown();
    final projects = ProjectRepository(db);
    expect(await projects.watchAll().first, isEmpty);
    await accept(review);
    final result = await call as Map<String, Object?>;
    final row = (result['results']! as List).single as Map;
    expect(row['result'], 'applied');
    final project = (await projects.getById(row['projectId'] as String))!;
    expect(project.addedBy, 'Codex');
    expect((await items.getForProject(project.id)).single.addedBy, 'Codex');
  });

  group('plan_project', () {
    final args = <String, Object?>{
      'projectId': 'p',
      'requestId': 'launch',
      'reason': 'Test pricing after preparation',
      'mode': 'phases',
      'sections': [
        {
          'title': 'Prepare',
          'actions': [
            {'title': 'Instrument'},
            {'title': 'Design'},
          ],
        },
        {
          'title': 'Run',
          'oneAtATime': true,
          'actions': [
            {'title': 'Test paywall'},
            {'title': 'Review'},
            {'title': 'Price'},
          ],
        },
      ],
    };
    setUp(() async {
      await start();
      await ProjectRepository(db).upsert(
        Project(
          id: 'p',
          title: 'Launch',
          status: ProjectStatus.active,
          createdAt: now,
          updatedAt: now,
        ),
      );
    });
    test('immediate plans apply once and respect review changes', () async {
      final c = await connect(codex);
      await clients.setAsksFirst(false, key: codex);
      final result = await callJson(c, 'plan_project', args) as Map;
      expect(result['applied'], 1);
      final row = (result['results'] as List).single as Map;
      final retry = await callJson(c, 'plan_project', args) as Map;
      final replay = (retry['results'] as List).single as Map;
      expect(replay['replayed'], true);
      expect(replay['actionIds'], row['actionIds']);
      expect(await items.getForProject('p'), hasLength(5));
      final append = {
        'projectId': 'p',
        'requestId': 'append',
        'reason': 'Add a follow-up',
        'sections': [
          {
            'id': (row['sectionIds'] as List).first,
            'actions': [
              {'title': 'Follow up'},
            ],
          },
        ],
      };
      expect((await callJson(c, 'plan_project', append) as Map)['applied'], 1);
      expect(await items.getForProject('p'), hasLength(6));
      expect(reviews.current, isNull);
      expect(windowShown, 0);
      await clients.setAsksFirst(true, key: codex);
      final pending = callJson(c, 'plan_project', {
        ...append,
        'requestId': 'review',
      });
      reviews.decline((await shown()).calls);
      expect((await pending as Map)['declined'], 1);
      expect(await items.getForProject('p'), hasLength(6));
    });

    test(
      'default review gates phases, replays once and undoes together',
      () async {
        final c = await connect(codex);
        final pending = callJson(c, 'plan_project', args);
        final review = await shown();
        final plan = (review.proposals.single as AssistantPlanProposal).plan;
        expect(plan.enteringNext.map((i) => i.title), ['Instrument', 'Design']);
        expect(await items.getForProject('p'), isEmpty);
        final applied = await accept(review);
        final result = await pending as Map;
        expect(result['applied'], 1);
        final row = (result['results'] as List).single as Map;
        expect(row['actionIds'], hasLength(5));
        final retry = await callJson(c, 'plan_project', args) as Map;
        final replay = (retry['results'] as List).single as Map;
        expect(replay['replayed'], true);
        expect(replay['actionIds'], row['actionIds']);
        expect(windowShown, 1);
        expect(await items.getForProject('p'), hasLength(5));
        final read = await callJson(c, 'get_project', {'id': 'p'}) as Map;
        expect(read['mode'], 'phases');
        expect((read['sections'] as List).last['oneAtATime'], true);
        expect(
          [for (final item in read['items'] as List) item['stepState']],
          ['current', 'current', 'queued', 'queued', 'queued'],
        );
        expect(await applied.undo(), 0);
        expect(await items.getForProject('p'), isEmpty);
        expect(
          (await ProjectRepository(db).getById('p'))!.mode,
          ProjectMode.parallel,
        );
        expect(
          await callJson(c, 'plan_project', args),
          isA<(String, String)>(),
        );
      },
    );
    test(
      'a retry across sessions cannot create a second pending review',
      () async {
        final one = await connect(codex);
        final two = await connect(codex);
        final pending = callJson(one, 'plan_project', args);
        final original = await shown();
        final retry = callJson(two, 'plan_project', args);
        // Also fail promptly if a second proposal is queued instead of refused.
        final response = await Future.any<Object?>([
          retry,
          shown((r) => r.calls.length > 1),
        ]);
        expect(response, isA<(String, String)>());
        expect((response as (String, String)).$2, contains('in progress'));
        final conflict = await callJson(two, 'plan_project', {
          ...args,
          'reason': 'Different plan',
        });
        expect(conflict, isA<(String, String)>());
        expect(reviews.current!.calls, hasLength(1));
        await accept(original);
        expect((await pending as Map)['applied'], 1);
        final replay = await callJson(two, 'plan_project', args) as Map;
        expect((replay['results'] as List).single['replayed'], true);
        expect(windowShown, 1);
      },
    );

    test('capture access cannot propose, decline leaves no items', () async {
      final c = await connect(codex, access: AssistantAccess.capture);
      expect(
        (await c.listTools()).tools.map((t) => t.name),
        isNot(contains('plan_project')),
      );
      expect(await callJson(c, 'plan_project', args), isA<(String, String)>());
      host.accessChanged(codex, AssistantAccess.change);
      final pending = callJson(c, 'plan_project', args);
      reviews.decline((await shown()).calls);
      expect((await pending as Map)['declined'], 1);
      expect(await items.getForProject('p'), isEmpty);
      expect(
        ((await callJson(c, 'list_items', {'view': 'inbox'})) as Map)['total'],
        0,
      );
      // A person can explicitly request the plan again after declining it.
      final again = callJson(c, 'plan_project', args);
      await accept(await shown());
      expect((await again as Map)['applied'], 1);
    });
  });

  group('several calls', () {
    test('from one app join; each gets its own result', () async {
      await start();
      final one = await connect(codex);
      final two = await connect(codex);
      final first = rename(one, ['a']);
      final early = await shown();
      final second = rename(two, ['b']);
      final joined = await shown((r) => r.calls.length == 2);
      // Joining does not pull the person back to the app again.
      expect(windowShown, 1);

      // Answering what was on show before the second call came leaves that
      // one waiting.
      await accept(early);
      expect(results(await first), ['applied']);
      final rest = await shown((r) => r.calls.length == 1);
      expect(rest.calls.single, same(joined.calls.last));
      expect(await title('b'), 'Title b');
      await accept(rest);
      expect(results(await second), ['applied']);
    });

    test(
      'two changes to one field, from joined calls, apply in order',
      () async {
        await start();
        final c = await connect(codex);
        final first = rename(c, ['a'], title: 'One');
        await shown();
        final second = rename(c, ['a'], title: 'Two');
        final applied = await accept(await shown((r) => r.calls.length == 2));
        expect(results(await first), ['applied']);
        expect(results(await second), ['applied']);
        expect(await title('a'), 'Two a');
        expect(await applied.undo(), 0);
        expect(await title('a'), 'Title a');
      },
    );

    test('from another app wait their turn, with their own time', () async {
      await start(timeout: const Duration(milliseconds: 200));
      final a = await connect(codex);
      final b = await connect(cursor);
      final first = rename(a, ['a']);
      await shown();
      final second = rename(b, ['b']);
      await Future.doWhile(() async {
        await pumpEventQueue();
        return !reviews.isWaiting(cursor);
      });
      expect(reviews.current!.key, codex);
      expect(results(await first), ['declined']);
      // Its time starts now, so it is still there to answer.
      final review = await shown((r) => r.key == cursor);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await accept(review);
      expect(results(await second), ['applied']);
    });

    test('an app cannot pile up changes without end', () async {
      await start();
      final c = await connect(codex);
      for (var i = 0; i < 60; i++) {
        await items.upsert(
          Item(
            id: 'n$i',
            title: 'n',
            status: ItemStatus.nextAction,
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
      final ids = [for (var i = 0; i < 50; i++) 'n$i'];
      rename(c, ids).ignore();
      rename(c, ids).ignore();
      await shown((r) => r.calls.length == 2);
      final refused = await callJson(c, 'change_items', {
        'changes': [
          {'type': 'complete', 'id': 'a'},
        ],
        'reason': 'x',
      });
      expect((refused! as (String, String)).$2, contains('already waiting'));
    });
  });

  group('access', () {
    test(
      'capabilities follow access and review settings without a reconnect',
      () async {
        await start();
        final c = await connect(codex, access: AssistantAccess.read);
        Future<Map> get() async =>
            (await callJson(c, 'get_capabilities', {}))! as Map;
        final read = await get();
        expect(read['access'], 'read');
        expect(read['tools'], contains('get_capabilities'));
        expect(read['tools'], isNot(contains('capture')));
        expect(read['reviewRequired'], isEmpty);

        Future<Map> change(AssistantAccess access) async {
          await clients.setAccess(codex, access);
          host.accessChanged(codex, access);
          final result = await get();
          expect(result['access'], access.name);
          expect(
            result['tools'],
            unorderedEquals((await c.listTools()).tools.map((t) => t.name)),
          );
          return result;
        }

        final capture = await change(AssistantAccess.capture);
        expect(capture['tools'], contains('capture'));
        expect(capture['tools'], isNot(contains('plan_project')));
        expect(capture['changeAccess'], contains('Read and change'));
        final grant = await change(AssistantAccess.change);
        expect(grant['reviewRequired'], containsPair('change_items', true));
        expect(grant['reviewRequired'], containsPair('plan_project', true));
        expect(grant, isNot(contains('changeAccess')));
        expect(grant['projectModes'], contains('phases'));
        expect(grant['arbitraryDependencies'], false);

        await clients.setAsksFirst(false, key: codex);
        final unattended = await get();
        expect(
          unattended['reviewRequired'],
          containsPair('change_items', false),
        );
        expect(
          unattended['reviewRequired'],
          containsPair('plan_project', false),
        );
        final lowered = await change(AssistantAccess.read);
        expect(lowered, read);
        expect(windowShown, 0);
      },
    );

    test('is checked on every call, and says how to change it', () async {
      await start();
      final c = await connect(codex, access: AssistantAccess.capture);
      final names = [for (final t in (await c.listTools()).tools) t.name];
      expect(names, contains('capture'));
      expect(names, isNot(contains('change_items')));
      Future<String> refused() async =>
          (await callJson(c, 'change_items', {
                    'changes': [
                      {'type': 'complete', 'id': 'a'},
                    ],
                    'reason': 'x',
                  })
                  as (String, String))
              .$2;
      expect(await refused(), contains('does not let this app change'));

      host.accessChanged(codex, AssistantAccess.change);
      final call = rename(c, ['a']);
      await accept(await shown());
      expect(results(await call), ['applied']);

      host.accessChanged(codex, AssistantAccess.read);
      expect(await refused(), contains('Trayzero settings'));
      expect(windowShown, 1);
    });

    test('a new app sees every tool until the person answers', () async {
      await start();
      final c = await connect(codex, access: null);
      expect([
        for (final t in (await c.listTools()).tools) t.name,
      ], containsAll(['capture', 'change_items', 'create_project']));
      final call = rename(c, ['a']);
      await pumpEventQueue();
      expect(reviews.current, isNull);
      approvals.answer(approvals.pending.single, AssistantAccess.change);
      await accept(await shown());
      expect(results(await call), ['applied']);
    });
  });

  group('a waiting review is taken back', () {
    test('when access is lowered', () async {
      await start();
      final c = await connect(codex);
      final call = rename(c, ['a']);
      final review = await shown();
      host.accessChanged(codex, AssistantAccess.capture);
      expect(reviews.current, isNull);
      expect(results(await call), ['declined']);
      // A late click on the old panel applies nothing.
      final applied = await accept(review);
      expect(applied.outcomes, isEmpty);
      expect(await title('a'), 'Title a');
    });

    test('when the app is disconnected in Settings', () async {
      await start();
      final c = await connect(codex);
      rename(c, ['a']).ignore();
      await shown();
      unawaited(host.disconnect(codex));
      expect(reviews.current, isNull);
    });

    test('when assistants are turned off', () async {
      await start();
      final c = await connect(codex);
      final other = await connect(cursor);
      rename(c, ['a']).ignore();
      await shown();
      rename(other, ['b']).ignore();
      unawaited(host.stop());
      expect(reviews.current, isNull);
      await pumpEventQueue();
      expect(reviews.current, isNull);
      expect(await title('a'), 'Title a');
    });

    test('when the app closes its connection, others stay', () async {
      await start();
      final one = await connect(codex);
      final two = await connect(codex);
      rename(one, ['a']).ignore();
      await shown();
      final second = rename(two, ['b']);
      await shown((r) => r.calls.length == 2);
      await one.shutdown();
      final rest = await shown((r) => r.calls.length == 1);
      await accept(rest);
      expect(results(await second), ['applied']);
      expect(await title('a'), 'Title a');
    });

    test('when the app cancels the call', () async {
      await start();
      final c = await connect(codex);
      // The client numbers its requests from 0; initialize was the first.
      final call = rename(c, ['a']);
      await shown();
      for (var id = 0; id < 5; id++) {
        c.sendNotification(
          CancelledNotification.methodName,
          {'requestId': id} as CancelledNotification,
        );
      }
      expect(results(await call), ['declined']);
      expect(reviews.current, isNull);
      expect(await title('a'), 'Title a');
    });

    test('when access goes while the window is coming forward', () async {
      await start();
      final c = await connect(codex);
      onShowWindow = () async =>
          host.accessChanged(codex, AssistantAccess.read);
      expect(results(await rename(c, ['a'])), ['declined']);
      expect(reviews.current, isNull);
    });
  });

  test('the request id is copied only into tool calls', () {
    String message(String method) => jsonEncode({
      'jsonrpc': '2.0',
      'id': 7,
      'method': method,
      'params': {
        'name': 'search',
        '_meta': {'progressToken': 1},
      },
    });
    final tagged =
        jsonDecode(withRequestId(message('tools/call')))
            as Map<String, Object?>;
    expect(requestIdOf(tagged['params']! as CallToolRequest), 7);
    expect(((tagged['params']! as Map)['_meta'] as Map)['progressToken'], 1);
    expect(withRequestId(message('tools/list')), message('tools/list'));
    expect(withRequestId('{"tools/call'), '{"tools/call');
  });
}

import 'dart:async';
import 'dart:convert';

import 'package:cleartray/application/assistant/assistant_activity_log.dart';
import 'package:cleartray/application/assistant/assistant_approvals.dart';
import 'package:cleartray/application/assistant/assistant_changes.dart';
import 'package:cleartray/application/assistant/assistant_host.dart';
import 'package:cleartray/application/assistant/assistant_reviews.dart';
import 'package:cleartray/application/assistant/assistant_writes.dart';
import 'package:cleartray/application/assistant/helper_hello.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/assistant_client_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/assistant/assistant_client.dart';
import 'package:dart_mcp/client.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/assistant_fakes.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late AssistantClientRepository clients;
  late AssistantApprovals approvals;
  late AssistantChanges changes;
  late AssistantReviews reviews;
  late AssistantActivityLog log;
  late AssistantWrites writes;
  late FakeAssistantTransport transport;
  late AssistantHost host;
  late bool ready;
  late int windowShown;
  final opened = <MCPClient>[];
  final now = DateTime(2026, 12, 8, 10);

  AssistantHost makeHost() => AssistantHost(
    transport: transport,
    tools: assistantToolsFor(db, clock),
    clients: clients,
    approvals: approvals,
    clock: clock,
    isReady: () => ready,
    changes: () => changes,
    reviews: reviews,
    writes: writes,
    log: log,
    showWindow: () async => windowShown++,
  );

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = FakeClock(now);
    clients = AssistantClientRepository(db);
    approvals = AssistantApprovals(timeout: const Duration(milliseconds: 200));
    transport = FakeAssistantTransport();
    ready = true;
    windowShown = 0;
    changes = assistantChangesFor(db, clock);
    log = assistantLogFor(db, clock);
    writes = assistantWritesFor(db, clock, changes: changes, log: log);
    reviews = assistantReviewsFor(
      writes,
      timeout: const Duration(milliseconds: 300),
    );
    host = makeHost();
    await host.start('/tmp/test.sock');
  });

  tearDown(() async {
    for (final c in opened) {
      await c.shutdown();
    }
    opened.clear();
    await host.dispose();
    await db.close();
  });

  ServerConnection connect({String? parentPath, bool hello = true}) {
    final client = MCPClient(Implementation(name: 'test', version: '1'));
    opened.add(client);
    return transport.connect(client, parentPath: parentPath, hello: hello);
  }

  Future<AssistantApprovalRequest> nextApproval() async {
    if (approvals.pending.isNotEmpty) return approvals.pending.first;
    return (await approvals.changes.firstWhere((p) => p.isNotEmpty)).first;
  }

  Future<List<String>> toolNames(ServerConnection c) async => [
    for (final t in (await c.listTools()).tools) t.name,
  ];

  test('an unknown app asks once, then reads and captures', () async {
    final c = connect(parentPath: '/usr/local/bin/claude');
    await initializeAs(c, 'Claude Code');
    final request = await nextApproval();
    expect(
      request.key,
      const AssistantClientKey('Claude Code', '/usr/local/bin/claude'),
    );
    expect(windowShown, 1);

    // The call waits for the answer.
    final call = callJson(c, 'capture', {
      'items': [
        {'title': 'Renew passport'},
      ],
    });
    approvals.answer(request, AssistantAccess.capture);
    final result = await call as Map;
    expect(
      (result['captured'] as List).single,
      containsPair('title', 'Renew passport'),
    );
    final inbox = await ItemRepository(db, clock).watchInbox().first;
    expect(inbox.single.addedBy, 'Claude Code');

    final grant = await clients.get(request.key);
    expect(grant!.access, AssistantAccess.capture);
    expect(grant.lastUsedAt, now);

    // The same app on a new connection is not asked again.
    final again = connect(parentPath: '/usr/local/bin/claude');
    await initializeAs(again, 'Claude Code');
    expect(await callJson(again, 'list_contexts'), isA<Map>());
    expect(approvals.pending, isEmpty);
  });

  test('read only offers no capture and refuses it', () async {
    final c = connect();
    await initializeAs(c, 'Codex');
    approvals.answer(await nextApproval(), AssistantAccess.read);
    await pumpEventQueue();
    final names = await toolNames(c);
    expect(names, containsAll(['list_items', 'search', 'review_summary']));
    expect(names, isNot(contains('capture')));
    final refused = await callJson(c, 'capture', {
      'items': [
        {'title': 'x'},
      ],
    });
    expect(refused, isA<(String, String)>());
  });

  test('a denial fails the waiting call and stores nothing', () async {
    final c = connect();
    await initializeAs(c, 'Cursor');
    final call = callJson(c, 'list_items', {'view': 'inbox'});
    approvals.answer(await nextApproval(), null);
    final result = await call;
    expect(result, isA<(String, String)>());
    expect((result! as (String, String)).$2, contains('not allowed'));
    expect(await clients.get(const AssistantClientKey('Cursor')), isNull);
  });

  test('no answer within the time limit denies', () async {
    final c = connect();
    await initializeAs(c, 'Gemini');
    final result = await callJson(c, 'list_contexts');
    expect(result, isA<(String, String)>());
    expect(approvals.pending, isEmpty);
    expect(await clients.get(const AssistantClientKey('Gemini')), isNull);
  });

  test('without the helper hello the key is the name alone', () async {
    final c = connect(hello: false);
    await initializeAs(c, 'Other');
    final request = await nextApproval();
    expect(request.key, const AssistantClientKey('Other'));
    approvals.answer(request, AssistantAccess.read);
  });

  test('shows the name people know, whatever the client reports', () async {
    final c = connect();
    await initializeAs(c, 'claude-code');
    approvals.answer(await nextApproval(), AssistantAccess.capture);
    await callJson(c, 'capture', {
      'items': [
        {'title': 'Renew passport'},
      ],
    });
    final inbox = await ItemRepository(db, clock).watchInbox().first;
    expect(inbox.single.addedBy, 'Claude Code');
    expect(AssistantClientKey.reported(' a\n b ').name, 'a b');
    expect(AssistantClientKey.reported('x' * 500).name, hasLength(80));
    expect(AssistantClientKey.reported(' ').name, 'Unknown app');
    // An update keeps the approval; another program does not get it.
    AssistantClientKey at(String path) =>
        AssistantClientKey.reported('claude-code', path);
    expect(
      at('/u/share/claude/versions/2.1.339'),
      at('/u/share/claude/versions/2.2.0-beta.1'),
    );
    expect(at('/nvm/v22.1.0/bin/node'), at('/nvm/v24.0.2/bin/node'));
    expect(
      at(r'C:\Users\u\claude\2.1.339\claude.exe'),
      at(r'C:\Users\u\claude\2.2.0\claude.exe'),
    );
    expect(at('/usr/bin/python3.12').parentPath, '/usr/bin/python3.12');
    expect(at('/a/claude'), isNot(at('/b/claude')));
  });

  test('a connection cannot change its name after approval', () async {
    await clients.save(
      AssistantClient(
        key: const AssistantClientKey('Codex'),
        access: AssistantAccess.capture,
        approvedAt: now,
      ),
    );
    final c = connect();
    await initializeAs(c, 'Codex');
    await expectLater(initializeAs(c, 'Other'), throwsA(anything));
    expect(host.connections.single.key?.name, 'Codex');
  });

  test('initialize fails until onboarding is finished', () async {
    ready = false;
    final c = connect();
    await expectLater(initializeAs(c, 'Claude Code'), throwsA(anything));
    expect(approvals.pending, isEmpty);
  });

  test('reports live connections and closes a disconnected app', () async {
    await clients.save(
      AssistantClient(
        key: const AssistantClientKey('Claude Code'),
        access: AssistantAccess.read,
        approvedAt: now,
      ),
    );
    final a = connect(hello: false);
    final b = connect(hello: false);
    await initializeAs(a, 'Claude Code');
    await initializeAs(b, 'Claude Code');
    expect(host.connections, hasLength(2));
    expect(host.connections.map((c) => c.key?.name).toSet(), {'Claude Code'});

    // Read and capture now, live.
    host.accessChanged(
      const AssistantClientKey('Claude Code'),
      AssistantAccess.capture,
    );
    await pumpEventQueue();
    expect(await toolNames(a), contains('capture'));

    await host.disconnect(const AssistantClientKey('Claude Code'));
    await pumpEventQueue();
    expect(host.connections, isEmpty);
  });

  group('helper hello', () {
    Future<(HelperHello?, String)> read(List<String> chunks) async {
      final (hello, rest) = await readHelperHello(
        Stream.fromIterable([for (final c in chunks) utf8.encode(c)]),
      );
      return (hello, utf8.decode(await rest.expand((b) => b).toList()));
    }

    test('is read off the front, split across chunks', () async {
      final (hello, rest) = await read([
        '{"trayzeroHelper":1,"parent',
        'Path":"/bin/x"}\n{"jsonrpc"',
        ':"2.0"}\n',
      ]);
      expect(hello!.parentPath, '/bin/x');
      expect(rest, '{"jsonrpc":"2.0"}\n');
    });

    test('an MCP first line passes through whole', () async {
      final (hello, rest) = await read(['{"jsonrpc":"2.0","id":1}\n']);
      expect(hello, isNull);
      expect(rest, '{"jsonrpc":"2.0","id":1}\n');
    });
  });

  test('stop closes the endpoint; nothing listens while off', () async {
    expect(transport.listening, isTrue);
    await host.stop();
    expect(transport.listening, isFalse);
    // Starting again binds again.
    await host.start('/tmp/test.sock');
    expect(transport.bound, ['/tmp/test.sock', '/tmp/test.sock']);
  });
}

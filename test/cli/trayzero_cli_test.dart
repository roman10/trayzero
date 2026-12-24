import 'dart:convert';

import 'package:cleartray/application/assistant/assistant_activity_log.dart';
import 'package:cleartray/application/assistant/assistant_approvals.dart';
import 'package:cleartray/application/assistant/assistant_host.dart';
import 'package:cleartray/cli/app_connection.dart';
import 'package:cleartray/cli/trayzero_cli.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/assistant_client_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/assistant/assistant_client.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/assistant_fakes.dart';

/// The `trayzero` command against the app's real server and an in-memory
/// database (ADR 0028). `tool/assistant_e2e.py` runs the built one.
void main() {
  const path = '/opt/trayzero/trayzero-cli';
  const key = AssistantClientKey('trayzero-cli', path);
  final now = DateTime(2026, 12, 19, 10);

  late AppDatabase db;
  late FakeClock clock;
  late AssistantClientRepository clients;
  late AssistantApprovals approvals;
  late FakeAssistantTransport transport;
  late AssistantHost host;
  late AssistantActivityLog log;
  late bool ready;
  late int connections;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = FakeClock(now);
    clients = AssistantClientRepository(db);
    approvals = AssistantApprovals(timeout: const Duration(seconds: 5));
    transport = FakeAssistantTransport();
    ready = true;
    connections = 0;
    final changes = assistantChangesFor(db, clock);
    log = assistantLogFor(db, clock);
    final writes = assistantWritesFor(db, clock, changes: changes, log: log);
    host = AssistantHost(
      transport: transport,
      tools: assistantToolsFor(db, clock),
      clients: clients,
      approvals: approvals,
      clock: clock,
      isReady: () => ready,
      changes: () => changes,
      reviews: assistantReviewsFor(writes),
      writes: writes,
      log: log,
    );
    await host.start('/tmp/test.sock');
  });

  tearDown(() async {
    await host.dispose();
    await log.flush();
    await db.close();
  });

  Future<void> allow([AssistantAccess access = AssistantAccess.capture]) =>
      clients.save(AssistantClient(key: key, access: access, approvedAt: now));

  Future<(int, String, String)> run(
    List<String> args, {
    bool color = false,
    Duration patience = const Duration(seconds: 3),
    Future<TrayzeroApp> Function()? connect,
  }) async {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = await TrayzeroCli(
      connect:
          connect ??
          () {
            connections++;
            return McpTrayzeroApp.connect(
              transport.open(parentPath: path),
              version: '1.2.3',
            );
          },
      out: out,
      err: err,
      version: '1.2.3',
      color: color,
      patience: patience,
    ).run(args);
    return (code, '$out', '$err');
  }

  Future<void> insertContext(String id, String name) =>
      db.into(db.contexts).insert(ContextsCompanion.insert(id: id, name: name));

  Future<void> insertNext(
    String id,
    String title, {
    String? context,
    DateTime? due,
  }) => db
      .into(db.items)
      .insert(
        ItemsCompanion.insert(
          id: id,
          title: title,
          status: const Value(ItemStatus.nextAction),
          contextId: Value(context),
          dueAt: Value(due),
          createdAt: now,
          updatedAt: now,
        ),
      );

  group('without the app', () {
    test('help and version go to stdout', () async {
      for (final args in [
        <String>[],
        ['--help'],
        ['-h'],
        ['help'],
      ]) {
        final (code, out, err) = await run(args);
        expect((code, err), (0, ''), reason: '$args');
        expect(out, contains('trayzero add <task>'));
      }
      for (final args in [
        ['add', '--help'],
        ['add', 'x', '-h'],
        ['help', 'add'],
      ]) {
        expect((await run(args)).$2, contains('--note'), reason: '$args');
      }
      expect(await run(['--version']), (0, 'trayzero 1.2.3\n', ''));
      expect(connections, 0);
    });

    test('mistakes exit with 2 and say what to do', () async {
      for (final (args, says) in [
        (['nxt'], 'Unknown command "nxt"'),
        (['--json'], 'Unknown option "--json"'),
        (['add'], 'What do you want to add?'),
        (['add', ' '], 'What do you want to add?'),
        (['add', '-5 degrees'], 'put -- before'),
        (['next', '--all'], '--all'),
      ]) {
        final (code, out, err) = await run(args);
        expect((code, out), (2, ''), reason: '$args');
        expect(err, allOf(contains(says), contains('--help')));
      }
      expect(connections, 0);
    });
  });

  group('add', () {
    test('captures to the Inbox, with or without quotes', () async {
      await allow();
      expect(await run(['add', 'Renew', 'passport', '-n', 'At the office']), (
        0,
        'Added to Inbox: Renew passport\n',
        '',
      ));
      final item = (await ItemRepository(db, clock).watchInbox().first).single;
      expect(item.title, 'Renew passport');
      expect(item.notes, 'At the office');
      expect(item.addedBy, 'Trayzero CLI');
    });

    test('takes text that looks like an option, on one line', () async {
      await allow();
      final (_, out, _) = await run(['add', '--', '-5 °C:\n plants']);
      expect(out, 'Added to Inbox: -5 °C: plants\n');
    });

    test('prints JSON', () async {
      await allow();
      final (code, out, _) = await run(['add', 'Réserver', '--json']);
      expect(code, 0);
      expect(jsonDecode(out), {'id': isA<String>(), 'title': 'Réserver'});
    });

    test('says when it may only read', () async {
      await allow(AssistantAccess.read);
      final (code, out, err) = await run(['add', 'x']);
      expect((code, out), (1, ''));
      expect(err, contains('Settings › Data › AI assistants'));
    });
  });

  group('next', () {
    setUp(() async {
      await insertContext('c1', 'work');
      await insertContext('c2', '@home');
      await insertNext('1', 'Call Ana', context: 'c1', due: now);
      await insertNext('2', 'Fix tap', context: 'c2');
    });

    test('lists one action per line with its context and date', () async {
      await allow();
      final (code, out, err) = await run(['next']);
      expect((code, err), (0, ''));
      expect(
        const LineSplitter().convert(out),
        unorderedEquals(['Call Ana  @work  due 2026-12-19', 'Fix tap  @home']),
      );
    });

    test('filters by context, with or without @', () async {
      await allow();
      for (final name in ['@work', 'work', 'WORK']) {
        expect(await run(['next', name]), (
          0,
          'Call Ana  due 2026-12-19\n',
          '',
        ));
      }
    });

    test('names the contexts there are when one is unknown', () async {
      await allow();
      final (code, out, err) = await run(['next', '@wrok']);
      expect((code, out), (1, ''));
      expect(err, contains('No context "@wrok".\nContexts: '));
      expect(err, allOf(contains('@work'), contains('@home')));
      expect(err, isNot(contains('@@')));
    });

    test('an empty list is not a failure, and pipes nothing', () async {
      await allow();
      await insertContext('c3', 'errands');
      expect(await run(['next', '@errands']), (
        0,
        '',
        'No next actions in @errands.\n',
      ));
      expect(await run(['next', '@errands', '--json']), (0, '[]\n', ''));
    });

    test('reads every page', () async {
      await allow();
      for (var i = 0; i < 230; i++) {
        await insertNext('n$i', 'Action $i');
      }
      final (_, out, _) = await run(['next', '--json']);
      final ids = [for (final i in jsonDecode(out) as List) (i as Map)['id']];
      expect(ids, hasLength(232));
      expect(ids.toSet(), hasLength(232));
    });

    test('a title cannot control the terminal', () async {
      await allow();
      await insertContext('c3', 'x');
      await insertNext('3', 'a\x1b[2Jb\nc\u202ed', context: 'c3');
      expect((await run(['next', '@x'])).$2, 'a [2Jb cd\n');
      // Dimmed details are the only codes, and only when asked for.
      final (_, out, _) = await run(['next', '@work'], color: true);
      expect(out, 'Call Ana  \x1b[2mdue 2026-12-19\x1b[0m\n');
    });
  });

  group('access', () {
    test('waits for approval, says so, then is not asked again', () async {
      final running = run([
        'add',
        'x',
      ], patience: const Duration(milliseconds: 50));
      final request = approvals.pending.isNotEmpty
          ? approvals.pending.first
          : (await approvals.changes.firstWhere((p) => p.isNotEmpty)).first;
      expect(request.key, key);
      expect(request.key.displayName, 'Trayzero CLI');
      await Future<void>.delayed(const Duration(milliseconds: 200));
      approvals.answer(request, AssistantAccess.capture);
      final (code, out, err) = await running;
      expect((code, out), (0, 'Added to Inbox: x\n'));
      expect(err, contains('Waiting for Trayzero'));

      expect(await run(['next']), (0, '', 'No next actions.\n'));
      expect(approvals.pending, isEmpty);
    });

    test('a denial tells the person how to allow it', () async {
      final running = run(['next']);
      final pending = await approvals.changes.firstWhere((p) => p.isNotEmpty);
      approvals.answer(pending.first, null);
      final (code, out, err) = await running;
      expect((code, out), (1, ''));
      expect(err, contains('choose Allow in the app'));
    });

    test('passes on why the app cannot answer', () async {
      ready = false;
      final (code, _, err) = await run(['next']);
      expect(code, 1);
      expect(err, contains('finish setting it up'));
    });

    test('says when the app closes or the helper is missing', () async {
      // Closed without an answer, as when the app is killed.
      final lost = await run(['add', 'x'], connect: () async => _LostApp());
      expect((lost.$1, lost.$2), (1, ''));
      expect(lost.$3, contains('Check your Inbox'));

      final missing = await run(
        ['next'],
        connect: () =>
            McpTrayzeroApp.start('/nonexistent/trayzero-mcp', version: '1'),
      );
      expect(missing.$1, 1);
      expect(missing.$3, contains('Reinstall Trayzero'));
    });
  });
}

/// Goes away once it has been asked something.
final class _LostApp implements TrayzeroApp {
  @override
  Future<Map<String, Object?>> call(
    String tool,
    Map<String, Object?> args,
  ) async => throw const CliFailure('Trayzero closed.', unanswered: true);

  @override
  Future<void> close() async {}
}

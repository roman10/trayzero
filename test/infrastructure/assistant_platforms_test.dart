import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cleartray/application/assistant/assistant_approvals.dart';
import 'package:cleartray/application/assistant/assistant_host.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/assistant_client_repository.dart';
import 'package:cleartray/domain/assistant/assistant_client.dart';
import 'package:cleartray/infrastructure/assistant_platforms.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/assistant_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Names and types as AssistantHost.swift reads and returns them.
  test('speaks the native channel contract', () async {
    const channel = MethodChannel('app.trayzero/assistant');
    final calls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'getState' || 'setEnabled' => {
          'enabled': call.arguments == true,
          'backgroundLaunch': true,
          'socketPath': null,
          'helperPath': '/x/trayzero-mcp',
          'available': false,
          'unavailableReason': 'notTeamSigned',
        },
        _ => null,
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    const platform = MethodChannelAssistantPlatform();
    final state = await platform.getState();
    expect(state.enabled, isFalse);
    expect(state.backgroundLaunch, isTrue);
    expect(state.socketPath, isNull);
    expect(state.helperPath, '/x/trayzero-mcp');
    expect(state.unavailableReason, 'notTeamSigned');
    expect(state.shouldListen, isFalse);
    expect((await platform.setEnabled(true)).enabled, isTrue);
    await platform.setConnections(1, ['Codex']);
    await platform.showWindow();
    await platform.setStatusLabels(inUse: 'a {clients}', open: 'b', quit: 'c');
    expect(
      [for (final c in calls) (c.method, jsonEncode(c.arguments))],
      [
        ('getState', 'null'),
        ('setEnabled', 'true'),
        ('setConnections', '{"count":1,"clients":["Codex"]}'),
        ('showWindow', 'null'),
        ('setStatusLabels', '{"inUse":"a {clients}","open":"b","quit":"c"}'),
      ],
    );
  });

  group(
    'over a real Unix socket',
    () {
      late Directory folder;
      late AppDatabase db;
      late AssistantHost host;
      late String path;
      final now = DateTime(2026, 12, 8, 10);

      setUp(() async {
        // Short: socket paths hold about 100 bytes.
        folder = Directory('/tmp').createTempSync('tz');
        path = '${folder.path}/mcp.sock';
        db = AppDatabase.forTesting(NativeDatabase.memory());
        final clients = AssistantClientRepository(db);
        for (final app in ['claude-code', 'codex-mcp-client']) {
          await clients.save(
            AssistantClient(
              key: AssistantClientKey(app, '/bin/$app'),
              access: AssistantAccess.capture,
              approvedAt: now,
            ),
          );
        }
        final changes = assistantChangesFor(db, FakeClock(now));
        final writes = assistantWritesFor(db, FakeClock(now), changes: changes);
        host = AssistantHost(
          transport: const UnixSocketAssistantTransport(),
          tools: assistantToolsFor(db, FakeClock(now)),
          changes: () => changes,
          reviews: assistantReviewsFor(writes),
          writes: writes,
          log: assistantLogFor(db, FakeClock(now)),
          clients: clients,
          approvals: AssistantApprovals(),
          clock: FakeClock(now),
          isReady: () => true,
        );
        // Left behind by a run that crashed.
        File(path).writeAsStringSync('');
        await host.start(path);
      });

      tearDown(() async {
        await host.dispose();
        await db.close();
        folder.deleteSync(recursive: true);
      });

      /// Connects byte for byte like trayzero-mcp.
      Future<(Socket, StreamIterator<String>)> helper(String app) async {
        final socket = await Socket.connect(
          InternetAddress(path, type: InternetAddressType.unix),
          0,
        );
        addTearDown(socket.destroy);
        socket.write('{"trayzeroHelper":1,"parentPath":"/bin/$app"}\n');
        final lines = StreamIterator(
          utf8.decoder.bind(socket).transform(const LineSplitter()),
        );
        socket.write(
          '${jsonEncode({
            'jsonrpc': '2.0',
            'id': 1,
            'method': 'initialize',
            'params': {
              'protocolVersion': '2025-06-18',
              'capabilities': <String, Object?>{},
              'clientInfo': {'name': app, 'version': '1'},
            },
          })}\n',
        );
        expect(await lines.moveNext(), isTrue);
        expect(jsonDecode(lines.current), containsPair('id', 1));
        socket.write(
          '{"jsonrpc":"2.0","method":"notifications/initialized"}\n',
        );
        return (socket, lines);
      }

      Future<Map<String, Object?>> call(
        (Socket, StreamIterator<String>) client,
        String tool,
      ) async {
        client.$1.write(
          '${jsonEncode({
            'jsonrpc': '2.0',
            'id': 2,
            'method': 'tools/call',
            'params': {'name': tool, 'arguments': <String, Object?>{}},
          })}\n',
        );
        while (await client.$2.moveNext()) {
          final message = jsonDecode(client.$2.current) as Map<String, Object?>;
          if (message['id'] == 2) return message;
        }
        fail('connection closed');
      }

      test('serves two apps; Disconnect cuts only its own', () async {
        final claude = await helper('claude-code');
        final codex = await helper('codex-mcp-client');
        expect(host.connections, hasLength(2));
        expect(await call(claude, 'list_contexts'), contains('result'));

        await host.disconnect(
          const AssistantClientKey('claude-code', '/bin/claude-code'),
        );
        // The helper sees end of file and exits.
        while (await claude.$2.moveNext()) {}
        expect(host.connections.single.key!.displayName, 'Codex');
        expect(await call(codex, 'list_contexts'), contains('result'));

        await host.stop();
        while (await codex.$2.moveNext()) {}
        expect(File(path).existsSync(), isFalse);
      });

      test('a client that leaves is no longer connected', () async {
        final client = await helper('claude-code');
        final gone = host.connectionChanges.firstWhere((c) => c.isEmpty);
        client.$1.destroy();
        await gone.timeout(const Duration(seconds: 5));
        expect(host.connections, isEmpty);
      });
    },
    skip: Platform.isWindows ? 'Unix sockets only' : false,
  );
}

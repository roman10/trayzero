import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cleartray/application/assistant/helper_hello.dart';
import 'package:cleartray/core/assistant_platform.dart';
import 'package:cleartray/infrastructure/assistant_platforms.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs the real Linux or Windows `trayzero-mcp` against the app's own
/// transport and a stub app (ADR 0023 §2). `TRAYZERO_HELPER` names the built
/// helper; desktop CI sets it. Without it, and on macOS, where the helper
/// would start the installed app, there is nothing to run.
final _helper = Platform.isMacOS
    ? null
    : Platform.environment['TRAYZERO_HELPER'];

const _initialize = '{"jsonrpc":"2.0","id":"a\\"1","method":"initialize"}';

void main() {
  if (_helper == null) {
    test('trayzero-mcp', () {}, skip: 'TRAYZERO_HELPER is not set');
    return;
  }

  final suffix = Platform.isWindows ? '.exe' : '';
  late Directory folder;
  late String stub;
  late String socketPath;
  late Map<String, String> environment;

  setUpAll(() async {
    folder = Directory.systemTemp.createTempSync('tz');
    stub = '${folder.path}/stub$suffix';
    final compiled = await Process.run('dart', [
      'compile',
      'exe',
      'test/support/helper_stub_app.dart',
      '-o',
      stub,
    ], runInShell: true);
    expect(compiled.exitCode, 0, reason: '${compiled.stderr}');
  });
  tearDownAll(() => folder.deleteSync(recursive: true));

  late Directory install;
  final started = <Process>[];

  setUp(() async {
    // With a space: the helper has to quote it.
    install = folder.createTempSync('my app ');
    File(_helper!).copySync('${install.path}/trayzero-mcp$suffix');
    File(stub).copySync(
      '${install.path}/${Platform.isWindows ? 'Trayzero.exe' : 'trayzero'}',
    );
    if (Platform.isWindows) {
      // The helper asks Windows for this folder, whatever the environment.
      socketPath =
          '${Platform.environment['LOCALAPPDATA']}\\Trayzero\\mcp\\mcp.sock';
      environment = {};
    } else {
      final runtime = folder.createTempSync('r');
      await Process.run('chmod', ['700', runtime.path]);
      socketPath = '${runtime.path}/trayzero/mcp.sock';
      environment = {'XDG_RUNTIME_DIR': runtime.path};
    }
    final socketFolder = Directory(File(socketPath).parent.path);
    if (!socketFolder.existsSync()) {
      socketFolder.createSync(recursive: true);
      if (!Platform.isWindows) {
        await Process.run('chmod', ['700', socketFolder.path]);
      }
    }
  });

  tearDown(() async {
    for (final process in started) {
      process.kill(ProcessSignal.sigkill);
    }
    started.clear();
    // Only this test's stub has this path or, on Windows, runs at all.
    if (Platform.isWindows) {
      await Process.run('taskkill', ['/F', '/IM', 'Trayzero.exe']);
    } else {
      await Process.run('pkill', ['-9', '-f', '${install.path}/trayzero']);
    }
    if (FileSystemEntity.typeSync(socketPath) !=
        FileSystemEntityType.notFound) {
      File(socketPath).deleteSync();
    }
  });

  void plan(List<Map<String, Object?>> steps) =>
      File('${install.path}/plan.json').writeAsStringSync(jsonEncode(steps));

  List<String> starts() {
    final log = File('${install.path}/starts.log');
    return log.existsSync() ? log.readAsLinesSync() : const [];
  }

  Future<Process> start() async {
    final process = await Process.start(
      '${install.path}${Platform.pathSeparator}trayzero-mcp$suffix',
      const [],
      environment: environment,
    );
    started.add(process);
    process.stderr.drain<void>().ignore();
    return process;
  }

  Stream<String> lines(Process process) =>
      utf8.decoder.bind(process.stdout).transform(const LineSplitter());

  Future<AssistantEndpoint> listen() async {
    final endpoint = await const UnixSocketAssistantTransport().bind(
      socketPath,
    );
    addTearDown(endpoint.close);
    return endpoint;
  }

  Future<Map<String, Object?>> failure(Process helper) async {
    helper.stdin
      ..write('{"jsonrpc":"2.0","method":"notifications/x"}\r\n')
      ..write('$_initialize\n');
    final reply = jsonDecode(await lines(helper).first) as Map<String, Object?>;
    expect(reply['id'], 'a"1');
    expect(await helper.exitCode, 1);
    return reply['error']! as Map<String, Object?>;
  }

  test('says who started it, then copies every byte both ways', () async {
    final endpoint = await listen();
    final helper = await start();
    final connection = await endpoint.connections.first;
    final (hello, input) = await readHelperHello(connection.input);
    expect(
      hello!.parentPath!.toLowerCase(),
      File(
        Platform.resolvedExecutable,
      ).resolveSymbolicLinksSync().toLowerCase(),
    );

    // Every byte value, line ends and Ctrl+Z among them, in odd sizes.
    final random = Random(1);
    final sent = List.generate(3 * 1024 * 1024 + 7, (_) => random.nextInt(256));
    final echoed = helper.stdout.expand((b) => b).toList();
    helper.stdin.add(sent);
    unawaited(helper.stdin.close());
    final received = await input.expand((b) => b).toList();
    expect(received, sent);
    connection.output.add(received);
    unawaited(connection.output.close());
    expect(await echoed, sent);
    expect(await helper.exitCode, 0);
  });

  test('passes on replies that come after the client finished', () async {
    final endpoint = await listen();
    final helper = await start();
    final connection = await endpoint.connections.first;
    final finished = connection.input.drain<void>();
    await helper.stdin.close();
    await finished;
    final big = 'x' * 1000000;
    connection.output.add(utf8.encode('$big\r\nlast\n'));
    unawaited(connection.output.close());
    expect(await lines(helper).toList(), [big, 'last']);
    expect(await helper.exitCode, 0);
  });

  test('ends when the app closes the connection', () async {
    final endpoint = await listen();
    final helper = await start();
    final connection = await endpoint.connections.first;
    connection.input.drain<void>().ignore();
    connection.output.add(utf8.encode('hi\n'));
    unawaited(connection.output.close());
    expect(await helper.exitCode, 0);
    expect(starts(), isEmpty);
  });

  test('starts the app once for several clients', () async {
    plan([
      {'serve': socketPath},
    ]);
    final helpers = [for (var i = 0; i < 5; i++) await start()];
    for (final helper in helpers) {
      helper.stdin.write('$_initialize\n');
    }
    for (final helper in helpers) {
      expect(await lines(helper).first, _initialize);
    }
    expect(starts(), ['["--assistant-background"]']);
  });

  test('says that assistants are turned off', () async {
    plan([
      {'exit': 40},
    ]);
    final error = await failure(await start());
    expect(error['code'], -32000);
    expect(error['message'], startsWith('AI assistants are turned off in'));
    expect(starts(), hasLength(1));
  });

  test('waits for a copy that is quitting, then starts one', () async {
    plan([
      {'exit': 41},
      {'exit': 41},
      {'serve': socketPath},
    ]);
    final helper = await start();
    helper.stdin.write('$_initialize\n');
    expect(await lines(helper).first, _initialize);
    expect(starts(), hasLength(3));
  });

  test('gives up on an app that crashes', () async {
    plan([
      {'exit': 1},
    ]);
    final error = await failure(await start());
    expect(error['message'], "Trayzero couldn't start: it ended with code 1.");
    expect(starts(), hasLength(3));
  });

  test(
    'waits past 15 seconds for a copy that is still starting',
    () async {
      // A first start after an install can be that slow on Windows. The
      // second client waits for the copy the first one started.
      plan([
        {'serve': socketPath, 'delay': 18000},
      ]);
      final helpers = [await start(), await start()];
      for (final helper in helpers) {
        helper.stdin.write('$_initialize\n');
      }
      for (final helper in helpers) {
        expect(await lines(helper).first, _initialize);
      }
      expect(starts(), hasLength(1));
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );

  test(
    'gives up after 30 seconds on a copy that never listens',
    () async {
      plan([
        {'hang': true},
      ]);
      final watch = Stopwatch()..start();
      final error = await failure(await start());
      expect(
        error['message'],
        "Trayzero couldn't start: it didn't answer in time.",
      );
      expect(watch.elapsed.inSeconds, inInclusiveRange(29, 33));
      expect(starts(), hasLength(1));
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );

  test('says that an open app does not answer', () async {
    plan([
      {'exit': 41},
    ]);
    final error = await failure(await start());
    expect(error['message'], contains("is open but isn't answering"));
  });

  test('repeats itself to the next copy if the app quits first', () async {
    plan([
      {'serve': socketPath},
    ]);
    final endpoint = await const UnixSocketAssistantTransport().bind(
      socketPath,
    );
    final helper = await start();
    helper.stdin.write('$_initialize\n');
    final connection = await endpoint.connections.first;
    await connection.input.first;
    await endpoint.close();
    await connection.output.close();
    expect(await lines(helper).first, _initialize);
    expect(starts(), hasLength(1));
  });
}

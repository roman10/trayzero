import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dart_mcp/client.dart';
import 'package:dart_mcp/stdio.dart';
import 'package:json_rpc_2/json_rpc_2.dart' show RpcException;
import 'package:stream_channel/stream_channel.dart';

import '../core/assistant_protocol.dart';

/// Why a command could not be carried out, for the person at the terminal.
final class CliFailure implements Exception {
  const CliFailure(this.message, {this.code, this.unanswered = false});

  final String message;

  /// Set when the app said what kind of failure it was.
  final AssistantErrorCode? code;

  /// The connection ended first, so the app may have done what was asked.
  final bool unanswered;

  @override
  String toString() => message;
}

/// The running Trayzero app, as a command sees it.
abstract interface class TrayzeroApp {
  /// Calls the app's [tool]; throws a [CliFailure] when it fails.
  Future<Map<String, Object?>> call(String tool, Map<String, Object?> args);

  Future<void> close();
}

/// Reaches the app as any assistant does (ADR 0028): through the
/// `trayzero-mcp` helper, which finds the app's private socket and starts the
/// app in the background when it is not running.
final class McpTrayzeroApp implements TrayzeroApp {
  McpTrayzeroApp._(this._server, this._close);

  final ServerConnection _server;
  final Future<void> Function() _close;

  /// Starts the [helper] executable and connects through it.
  static Future<TrayzeroApp> start(
    String helper, {
    required String version,
  }) async {
    final Process process;
    try {
      process = await Process.start(helper, const []);
    } on ProcessException {
      throw const CliFailure(
        'Part of Trayzero is missing. Reinstall Trayzero, then try again.',
      );
    }
    // The helper's log is for MCP clients; what matters comes as an error.
    unawaited(process.stderr.drain<void>().catchError((Object _) {}));
    // Writing to a helper that has ended fails here; the reply that never
    // comes is what reports it.
    unawaited(process.stdin.done.catchError((Object _) {}));
    return connect(
      stdioChannel(input: process.stdout, output: process.stdin),
      version: version,
      onClose: () async => process.stdin.close(),
    );
  }

  /// Connects over an open [channel].
  static Future<TrayzeroApp> connect(
    StreamChannel<String> channel, {
    required String version,
    Future<void> Function()? onClose,
  }) async {
    final client = MCPClient(
      Implementation(name: trayzeroCliName, version: version),
    );
    final server = client.connectServer(channel);
    final app = McpTrayzeroApp._(server, onClose ?? client.shutdown);
    try {
      await app._guard(
        () => server.initialize(
          InitializeRequest(
            protocolVersion: ProtocolVersion.latestSupported,
            capabilities: client.capabilities,
            clientInfo: client.implementation,
          ),
        ),
      );
    } on CliFailure {
      await app.close();
      rethrow;
    }
    server.notifyInitialized();
    return app;
  }

  @override
  Future<Map<String, Object?>> call(
    String tool,
    Map<String, Object?> args,
  ) async {
    final result = await _guard(
      () => _server.callTool(CallToolRequest(name: tool, arguments: args)),
    );
    final text = (result.content.first as TextContent).text;
    if (result.isError ?? false) {
      final meta = (result as Map<String, Object?>)['_meta'];
      throw CliFailure(
        text,
        code: AssistantErrorCode.values
            .where((c) => meta is Map && c.name == meta[assistantErrorKey])
            .firstOrNull,
      );
    }
    return jsonDecode(text) as Map<String, Object?>;
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on RpcException catch (e) {
      throw CliFailure(e.message);
    } on StateError {
      // The connection ended before the reply.
      throw const CliFailure(
        'Trayzero closed before it answered.',
        unanswered: true,
      );
    }
  }

  @override
  Future<void> close() => _close();
}

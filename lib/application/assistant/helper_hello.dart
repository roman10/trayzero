import 'dart:async';
import 'dart:convert';

/// The line the `trayzero-mcp` helper sends before any MCP bytes (ADR 0023
/// §3): `{"trayzeroHelper":1,"parentPath":"/path/of/the/client"}` and a
/// newline. [parentPath] is the executable that started the helper; the app
/// keys approvals on it with the client's name.
final class HelperHello {
  const HelperHello({this.parentPath});

  final String? parentPath;

  /// Parses [line], or null when it is not a hello (an MCP message).
  static HelperHello? tryParse(String line) {
    final Object? json;
    try {
      json = jsonDecode(line);
    } on FormatException {
      return null;
    }
    if (json is! Map || json['trayzeroHelper'] is! int) return null;
    final path = json['parentPath'];
    return HelperHello(
      parentPath: path is String && path.isNotEmpty ? path : null,
    );
  }
}

/// Reads an optional [HelperHello] line off the front of [input]. Returns
/// the hello (null without one) and the bytes after it. Without a hello
/// nothing is consumed: a client connected without the helper keys on its
/// name only.
Future<(HelperHello?, Stream<List<int>>)> readHelperHello(
  Stream<List<int>> input, {
  int maxLineBytes = 16 * 1024,
}) {
  final result = Completer<(HelperHello?, Stream<List<int>>)>();
  final buffer = <int>[];
  late final StreamSubscription<List<int>> subscription;
  final rest = StreamController<List<int>>(
    onPause: () => subscription.pause(),
    onResume: () => subscription.resume(),
    onCancel: () => subscription.cancel(),
  );

  void decide(HelperHello? hello, List<int> remaining) {
    if (remaining.isNotEmpty) rest.add(remaining);
    result.complete((hello, rest.stream));
  }

  subscription = input.listen(
    (chunk) {
      if (result.isCompleted) {
        rest.add(chunk);
        return;
      }
      buffer.addAll(chunk);
      final newline = buffer.indexOf(10);
      if (newline < 0) {
        if (buffer.length > maxLineBytes) decide(null, buffer);
        return;
      }
      final hello = HelperHello.tryParse(
        utf8.decode(buffer.sublist(0, newline), allowMalformed: true),
      );
      decide(hello, hello == null ? buffer : buffer.sublist(newline + 1));
    },
    onError: (Object e, StackTrace s) {
      if (!result.isCompleted) decide(null, buffer);
      rest.addError(e, s);
    },
    onDone: () {
      if (!result.isCompleted) decide(null, buffer);
      rest.close();
    },
  );
  return result.future;
}

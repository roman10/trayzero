import 'dart:convert';
import 'dart:io';

/// Stands in for the Trayzero app beside a real `trayzero-mcp`, in
/// `assistant_helper_test.dart`. Plain Dart, compiled to an executable.
///
/// `plan.json` beside it says what each start does, in order (the last one
/// repeats): `{"exit": 41}`, `{"hang": true}`, or `{"serve": "/socket"}` to
/// echo every line after the hello, listening after `"delay"` ms (500 if
/// not given). Each start adds its arguments to `starts.log`.
Future<void> main(List<String> arguments) async {
  final folder = File(Platform.resolvedExecutable).parent.path;
  final log = File('$folder/starts.log')
    ..writeAsStringSync('${jsonEncode(arguments)}\n', mode: FileMode.append);
  final start = log.readAsLinesSync().length;
  final plan =
      jsonDecode(File('$folder/plan.json').readAsStringSync()) as List<Object?>;
  final step =
      plan[start <= plan.length ? start - 1 : plan.length - 1]!
          as Map<String, Object?>;
  if (step['exit'] case final int code) exit(code);
  if (step['serve'] case final String path) {
    final delay = step['delay'] as int? ?? 500;
    await Future<void>.delayed(Duration(milliseconds: delay));
    final server = await ServerSocket.bind(
      InternetAddress(path, type: InternetAddressType.unix),
      0,
    );
    server.listen((socket) {
      var hello = true;
      utf8.decoder.bind(socket).transform(const LineSplitter()).listen((line) {
        if (!hello) socket.write('$line\n');
        hello = false;
      }, onDone: socket.close);
    });
  }
  // The test ends this process; this is for one that does not.
  await Future<void>.delayed(const Duration(minutes: 1));
  exit(0);
}

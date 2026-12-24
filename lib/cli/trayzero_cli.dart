import 'dart:async';
import 'dart:convert';

import 'package:args/args.dart';

import '../core/assistant_protocol.dart';
import 'app_connection.dart';

/// Exit codes of the `trayzero` command. Scripts rely on them.
abstract final class CliExit {
  static const ok = 0;

  /// Trayzero could not be reached, or refused.
  static const failed = 1;

  /// The command line was wrong; nothing was sent to Trayzero.
  static const usage = 2;
}

const _help = '''
Add tasks and check next actions in Trayzero.

Usage:
  trayzero                  Open the app
  trayzero add <task>       Add a task to the Inbox
  trayzero next [@context]  List available next actions

Options:
  -h, --help     Show help; also after a command
      --version  Show the version

Examples:
  trayzero add "Renew passport"
  trayzero next @work

The first time, turn on "Use AI assistants" in Trayzero's settings, then allow
Trayzero CLI when the app asks. Commands stay on this computer.''';

const _addHelp = '''
Add a task to the Inbox.

Usage: trayzero add [options] <task>

Options:
  -n, --note <text>  Add a note to the task
      --json         Print the new task as JSON
  -h, --help         Show this help

Examples:
  trayzero add "Renew passport"
  trayzero add "Call the bank" --note "Ask about the fee"
  trayzero add -- "-5 °C: bring plants in"''';

const _nextHelp = '''
List the next actions you can do now, one per line.

Usage: trayzero next [options] [@context]

Options:
      --json  Print a JSON array, with ids, dates and notes
  -h, --help  Show this help

Examples:
  trayzero next
  trayzero next @work
  trayzero next @work --json | jq -r '.[].title'

Deferred actions and later steps of sequential projects are left out, as in
the app. So is anything you hide from AI assistants in settings.''';

/// The `trayzero` command, apart from the process around it (ADR 0028).
/// Results go to [out]; errors and hints go to [err], so output can be piped.
final class TrayzeroCli {
  TrayzeroCli({
    required Future<TrayzeroApp> Function() connect,
    required StringSink out,
    required StringSink err,
    required String version,
    bool color = false,
    Duration patience = const Duration(seconds: 3),
  }) : _connect = connect,
       _out = out,
       _err = err,
       _version = version,
       _color = color,
       _patience = patience;

  final Future<TrayzeroApp> Function() _connect;
  final StringSink _out;
  final StringSink _err;
  final String _version;
  final bool _color;

  /// How long a command waits silently before it says why.
  final Duration _patience;

  static ArgParser _parser() => ArgParser()
    ..addFlag('help', abbr: 'h', negatable: false)
    ..addFlag('json', negatable: false);

  static final _add = _parser()..addOption('note', abbr: 'n');
  static final _next = _parser();

  /// Runs [args] and returns the exit code.
  Future<int> run(List<String> args) async {
    switch (args) {
      case [] || ['-h' || '--help', ...] || ['help']:
        return _print(_help);
      case ['--version', ...]:
        return _print('trayzero $_version');
      case ['help', final command, ...]:
        return run([command, '--help']);
      case ['add', ...final rest]:
        return _command('add', _add, _addHelp, rest, _runAdd);
      case ['next', ...final rest]:
        return _command('next', _next, _nextHelp, rest, _runNext);
      default:
        final other = args.first;
        final kind = other.startsWith('-') ? 'option' : 'command';
        return _usage('Unknown $kind "${_line(other)}".');
    }
  }

  Future<int> _command(
    String name,
    ArgParser parser,
    String help,
    List<String> args,
    Future<int> Function(ArgResults args) action,
  ) async {
    final ArgResults parsed;
    try {
      parsed = parser.parse(args);
    } on FormatException catch (e) {
      return _usage(
        '${_line(e.message)}\n'
        'If that is part of your text, put -- before the text.',
        name,
      );
    }
    if (parsed.flag('help')) return _print(help);
    try {
      return await action(parsed);
    } on CliFailure catch (e) {
      return _fail(switch (e.code) {
        AssistantErrorCode.notAllowed =>
          'Trayzero CLI isn\'t allowed to use Trayzero. Run the command again '
              'and choose Allow in the app.',
        AssistantErrorCode.accessTooLow =>
          'Trayzero CLI can read your lists but not add to them. Change its '
              'access in Settings › Data › AI assistants.',
        _ => e.message,
      });
    }
  }

  Future<int> _runAdd(ArgResults args) async {
    // A title is one line, however it was pasted.
    final title = args.rest.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (title.isEmpty) return _usage('What do you want to add?', 'add');
    final result = await _withApp((app) async {
      try {
        return await app.call('capture', {
          'items': [
            {'title': title, 'notes': ?args.option('note')},
          ],
        });
      } on CliFailure catch (e) {
        if (!e.unanswered) rethrow;
        // Running it again at once could add the task twice.
        throw CliFailure(
          '${e.message} Check your Inbox before you add the task again.',
        );
      }
    });
    final added = (result['captured']! as List).first as Map<String, Object?>;
    return _print(
      args.flag('json')
          ? _json(added)
          : 'Added to Inbox: ${_line(added['title']! as String)}',
    );
  }

  Future<int> _runNext(ArgResults args) async {
    final context = args.rest.join(' ').trim();
    final filtered = context.isNotEmpty;
    final items = await _withApp((app) async {
      try {
        return await _all(app, 'list_items', 'items', {
          'view': 'next',
          if (filtered) 'context': context,
        });
      } on CliFailure catch (e) {
        if (e.code != AssistantErrorCode.unknownContext) rethrow;
        final known = await _all(app, 'list_contexts', 'contexts', const {});
        throw CliFailure(
          [
            'No context "${_line(context)}".',
            if (known.isNotEmpty) 'Contexts: ${known.map(_at).join(', ')}',
          ].join('\n'),
        );
      }
    });
    if (args.flag('json')) return _print(_json(items));
    if (items.isEmpty) {
      // Not a result: a pipe gets no lines.
      _err.writeln(
        filtered ? 'No next actions in ${_line(context)}.' : 'No next actions.',
      );
      return CliExit.ok;
    }
    for (final item in items) {
      _out.writeln(_describe(item, showContext: !filtered));
    }
    return CliExit.ok;
  }

  /// Every page of [tool]'s [field].
  static Future<List<Map<String, Object?>>> _all(
    TrayzeroApp app,
    String tool,
    String field,
    Map<String, Object?> args,
  ) async {
    // By id: an item can move to the next page between two calls.
    final found = <Object?, Map<String, Object?>>{};
    Object? cursor;
    do {
      final page = await app.call(tool, {
        ...args,
        'limit': 100,
        'cursor': ?cursor,
      });
      for (final row in (page[field]! as List).cast<Map<String, Object?>>()) {
        found[row['id']] = row;
      }
      cursor = page['nextCursor'];
    } while (cursor != null);
    return found.values.toList();
  }

  Future<T> _withApp<T>(Future<T> Function(TrayzeroApp app) action) async {
    // Usually the app asking for access the first time; it answers in a
    // moment otherwise, even when it has to start.
    final hint = Timer(
      _patience,
      () => _err.writeln(
        'Waiting for Trayzero. If it asks about Trayzero CLI, answer there.',
      ),
    );
    try {
      final app = await _connect();
      try {
        return await action(app);
      } finally {
        await app.close();
      }
    } finally {
      hint.cancel();
    }
  }

  /// The title, then what helps to choose: `Call Ana  @phone  (Move)  due …`.
  String _describe(Map<String, Object?> item, {required bool showContext}) {
    final details = [
      if (item['context'] case final Map<String, Object?> context
          when showContext)
        _at(context),
      if (item['project'] case {'title': final String title})
        '(${_line(title)})',
      if (item['dueAt'] case final String due) 'due ${due.split('T').first}',
    ].join('  ');
    final title = _line(item['title']! as String);
    if (details.isEmpty) return title;
    return _color ? '$title  \x1b[2m$details\x1b[0m' : '$title  $details';
  }

  static String _at(Map<String, Object?> context) {
    final name = _line(context['name']! as String);
    return name.startsWith('@') ? name : '@$name';
  }

  /// [text] on one line and without characters that control a terminal or
  /// reorder text: titles can come from imports, shares and assistants.
  static String _line(String text) => text
      .replaceAll(RegExp(r'[\x00-\x1f\x7f-\x9f\u2028\u2029]+'), ' ')
      .replaceAll(RegExp(r'[\u200e\u200f\u202a-\u202e\u2066-\u2069]'), '');

  static String _json(Object value) =>
      const JsonEncoder.withIndent('  ').convert(value);

  int _print(String text) {
    _out.writeln(text);
    return CliExit.ok;
  }

  int _fail(String message) {
    _err.writeln('trayzero: $message');
    return CliExit.failed;
  }

  int _usage(String message, [String? command]) {
    final help = ['trayzero', ?command, '--help'].join(' ');
    _err.writeln('trayzero: $message\nRun "$help" for usage.');
    return CliExit.usage;
  }
}

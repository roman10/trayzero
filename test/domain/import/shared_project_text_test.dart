import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/export/taskpaper_writer.dart';
import 'package:cleartray/domain/import/import_plan.dart';
import 'package:cleartray/domain/import/shared_project_text.dart';
import 'package:cleartray/domain/import/taskpaper_parser.dart';
import 'package:cleartray/domain/share/share_link.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 4, 9);

String? _detect(String text) => sharedProjectText(text, now: _now);

ImportPlan _plan(String text) =>
    parseTaskPaper(text, source: ImportSourceApp.plainText, now: _now);

const _sample =
    'Move apartment:\n'
    '\tBefore moving day:\n'
    '\t\t- Book van @due(2027-01-10)\n'
    '\t\t- Pack kitchen\n'
    '\tAdmin:\n'
    '\t\t- Cancel internet @phone\n';

/// (title, section) of every action the recognized text imports.
List<(String, String?)> _actions(String text) => [
  for (final i in _plan(_detect(text)!).items) (i.title, i.section),
];

const _expected = [
  ('Book van', 'Before moving day'),
  ('Pack kitchen', 'Before moving day'),
  ('Cancel internet', 'Admin'),
];

void main() {
  group('recognized', () {
    test('text written by the writer', () {
      final ts = DateTime(2026, 12, 1);
      final text = writeTaskPaperProject(
        ProjectShare.of(
          project: Project(
            id: 'p',
            title: 'Garden',
            status: ProjectStatus.active,
            createdAt: ts,
            updatedAt: ts,
          ),
          sections: const [],
          items: [
            Item(
              id: 'i',
              title: 'Buy soil',
              status: ItemStatus.nextAction,
              projectId: 'p',
              createdAt: ts,
              updatedAt: ts,
            ),
          ],
        ),
      );
      expect(_detect(text), text);
    });

    test('the documented sample', () {
      expect(_actions(_sample), _expected);
    });

    test('tabs turned into spaces, CRLF and no-break spaces', () {
      final spaces = _sample.replaceAll('\t', '    ').replaceAll('\n', '\r\n');
      expect(_actions(spaces), _expected);
      final nbsp = _sample.replaceAll('\t', '  ');
      expect(_actions(nbsp), _expected);
      final twoSpaces = _sample.replaceAll('\t', '  ');
      expect(_actions(twoSpaces), _expected);
    });

    test('other bullets', () {
      final bullets = _sample
          .replaceFirst('- Book', '• Book')
          .replaceFirst('- Pack', '– Pack')
          .replaceFirst('- Cancel', '* Cancel');
      expect(_actions(bullets), _expected);
    });

    test('a leading forwarded or typed line is dropped', () {
      expect(_actions('Forwarded\n$_sample'), _expected);
      expect(_actions('Forwarded message:\n\n$_sample'), _expected);
      final text = _detect('Here is the plan for Saturday!\n\n$_sample')!;
      expect(text.startsWith('Move apartment:'), isTrue);
      expect(_plan(text).projects.map((p) => p.title), ['Move apartment']);
    });

    test('text that arrives twice imports once', () {
      expect(_actions('$_sample\n$_sample'), _expected);
      expect(_actions('${_sample.trim()}\n\n${_sample.trim()}'), _expected);
    });

    test('a zero-width space or BOM before the text', () {
      expect(_actions('﻿$_sample'), _expected);
      expect(_actions('​$_sample'), _expected);
    });

    test('a heading with tasks directly beneath, no sections', () {
      expect(_actions('Groceries:\n  - Milk\n  - Eggs\n'), [
        ('Milk', null),
        ('Eggs', null),
      ]);
    });
  });

  group('not recognized (stays one Inbox item)', () {
    for (final (name, text) in [
      ('a plain "Shopping: milk" line', 'Shopping: milk'),
      ('a colon heading with an inline list', 'Shopping:\nmilk\neggs'),
      ('a heading with flush bullets', 'Shopping:\n- milk\n- eggs'),
      ('a list without a heading', '- milk\n- eggs\n- bread'),
      ('an indented list without a heading', 'Notes\n  - milk\n  - eggs'),
      (
        'a normal multi-line note',
        'Remember to call the bank tomorrow.\n'
            'They close at 4pm: bring the papers.\n'
            'Also: ask about the card.',
      ),
      (
        'a heading followed by indented prose',
        'Meeting notes:\n  We agreed to ship on Friday.\n  Bob will email.',
      ),
      ('a URL', 'https://example.com/path:'),
      ('an empty project', 'Move:\n\tBefore:\n\tAfter:\n'),
      ('only completed tasks', 'Move:\n\t- Pack @done(2026-12-01)\n'),
      ('blank text', '  \n '),
    ]) {
      test(name, () => expect(_detect(text), isNull));
    }
  });

  group('share link in the message', () {
    final now = DateTime(2026, 12, 4);
    const list = 'Move apartment:\n\tBefore moving day:\n\t\t- Book van\n';

    test('the link wins when a chat app stripped the indentation', () {
      final link = buildShareLink(list)!;
      final mangled =
          'Move apartment:\nBefore moving day:\n- Book van\n\n'
          'Open in Trayzero: $link\n';
      expect(sharedProjectText(mangled, now: now), list);
    });

    test('a broken link falls back to the text without the link line', () {
      const message =
          '$list\nOpen in Trayzero: https://trayzero.app/s#v1.AAAA\n';
      final text = sharedProjectText(message, now: now)!;
      expect(text, isNot(contains('trayzero.app')));
      expect(text, sharedProjectText(list, now: now));
    });

    test('a link alone is enough', () {
      expect(sharedProjectText('${buildShareLink(list)}', now: now), list);
    });

    test('a link to something that is not a project stays an Inbox item', () {
      expect(
        sharedProjectText('${buildShareLink('Shopping: milk')}', now: now),
        isNull,
      );
    });
  });
}

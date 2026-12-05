import 'package:cleartray/domain/capture_lines.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/quick_capture_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('captureLines', () {
    test('one non-blank line per Item, with its offset', () {
      expect(captureLines('Call mom\nBuy milk'), [
        (text: 'Call mom', start: 0),
        (text: 'Buy milk', start: 9),
      ]);
    });

    test('drops blank and whitespace-only lines', () {
      final lines = captureLines('\n  \nCall mom\n\n\t\n Buy milk \n');
      expect([for (final l in lines) l.text], ['Call mom', ' Buy milk ']);
      expect(lines.last.start, '\n  \nCall mom\n\n\t\n'.length);
    });

    test('accepts Windows and old Mac line breaks', () {
      expect(
        [for (final l in captureLines('a\r\nb\rc')) l.text],
        ['a', 'b', 'c'],
      );
    });

    test('blank input has no lines', () {
      expect(captureLines(''), isEmpty);
      expect(captureLines(' \n \n'), isEmpty);
    });

    test('commas never split a line', () {
      expect(captureLines('Buy milk, eggs, bread'), hasLength(1));
    });
  });

  group('comma suggestion', () {
    test('counts non-empty parts of a single line', () {
      expect(commaSplitCount('Buy milk, eggs, bread'), 3);
      expect(commaSplitCount('Call mom, dentist'), 2);
    });

    test('is not offered without two real parts', () {
      expect(commaSplitCount('Call mom'), 0);
      expect(commaSplitCount('Call mom,'), 0);
      expect(commaSplitCount(', ,Call mom, '), 0);
      expect(commaSplitCount(''), 0);
    });

    test('is not offered once the draft has several lines', () {
      expect(commaSplitCount('a, b\nc'), 0);
    });

    test('ignores surrounding blank lines', () {
      expect(commaSplitCount('\na, b\n\n'), 2);
    });

    test('splitAtCommas puts each trimmed part on its own line', () {
      expect(
        splitAtCommas(' Buy milk ,eggs,, bread '),
        'Buy milk\neggs\nbread',
      );
    });
  });

  group('joinCaptureLines', () {
    test('joins with commas, the inverse of a comma split', () {
      expect(
        joinCaptureLines('Buy milk\neggs\n\n bread '),
        'Buy milk, eggs, bread',
      );
      expect(joinCaptureLines(splitAtCommas('a, b, c')), 'a, b, c');
    });

    test('a line ending in punctuation joins with a space', () {
      expect(
        joinCaptureLines('Call the bank.\nAsk about fees!\nthen pay'),
        'Call the bank. Ask about fees! then pay',
      );
    });

    test('a single line is only trimmed', () {
      expect(joinCaptureLines('  Call mom  '), 'Call mom');
    });
  });

  group('parseCaptureDraft', () {
    // Wednesday.
    final now = DateTime(2026, 10, 28, 9, 30);
    final created = DateTime(2026, 1, 1);
    const contexts = [
      GtdContext(id: 'c-phone', name: '@phone', icon: 'label', color: 0),
      GtdContext(id: 'c-home', name: '@home', icon: 'label', color: 0),
    ];
    Project project(String id, String title, [String? areaId]) => Project(
      id: id,
      title: title,
      status: ProjectStatus.active,
      areaId: areaId,
      createdAt: created,
      updatedAt: created,
    );
    final projects = [
      project('p-garage', 'Clean the garage'),
      project('p-plan-home', 'Planning', 'home'),
      project('p-plan-work', 'Planning', 'work'),
    ];

    CaptureDraftParse parse(
      String input, {
      Set<String> ignored = const {},
      Map<String, String> selectedProjects = const {},
    }) => parseCaptureDraft(
      input,
      now: now,
      contexts: contexts,
      projects: projects,
      ignored: ignored,
      selectedProjects: selectedProjects,
    );

    test('each line keeps its own sigils and dates', () {
      final draft = parse(
        'Call mom @phone tomorrow\n\nSweep #garage +chores\nBuy milk',
      );
      expect(draft.lines, hasLength(3));
      final [call, sweep, milk] = draft.lines;
      expect(call.title, 'Call mom');
      expect(call.contextId, 'c-phone');
      expect(call.deferUntil, DateTime(2026, 10, 29));
      expect(call.projectId, isNull);
      expect(sweep.title, 'Sweep');
      expect(sweep.projectId, 'p-garage');
      expect(sweep.tagNames, ['chores']);
      expect(sweep.contextId, isNull);
      expect(sweep.deferUntil, isNull);
      expect(milk.title, 'Buy milk');
      expect(milk.tokens, isEmpty);
    });

    test('token spans point into the whole draft', () {
      const input = 'Call mom\nSweep #garage';
      final draft = parse(input);
      final token = draft.tokens.single;
      expect(input.substring(token.start, token.end), '#garage');
    });

    test('a multi-word project name never spans lines', () {
      const input = 'Tidy #Clean the\ngarage door';
      final draft = parse(input);
      // The mention ends on its own line; "garage" stays on the next Item.
      expect(draft.tokens.single.end, lessThanOrEqualTo(input.indexOf('\n')));
      expect(draft.lines.first.projectId, 'p-garage');
      expect(draft.lines.last.title, 'garage door');
      expect(draft.lines.last.projectId, isNull);
    });

    test('Keep as text applies to every line with the same words', () {
      final draft = parse(
        'Call @home\nFix sink @home',
        ignored: {'context:@home'},
      );
      expect(draft.tokens, isEmpty);
      expect(
        [for (final l in draft.lines) l.title],
        ['Call @home', 'Fix sink @home'],
      );
    });

    test('distinct tokens show a repeated recognition once', () {
      final draft = parse('Call @home\nFix sink @home');
      expect(draft.tokens, hasLength(2));
      expect(draft.distinctTokens, hasLength(1));
    });

    test('ambiguous projects prompt once and a choice covers every line', () {
      final prompting = parse('Review #Planning\nBudget #Planning');
      expect(prompting.projectPrompt?.source, '#Planning');
      expect([for (final l in prompting.lines) l.projectId], [null, null]);

      final chosen = parse(
        'Review #Planning\nBudget #Planning\nCall mom',
        selectedProjects: {'#Planning': 'p-plan-work'},
      );
      expect(chosen.projectPrompt, isNull);
      expect(
        [for (final l in chosen.lines) l.projectId],
        ['p-plan-work', 'p-plan-work', null],
      );
      expect(chosen.lines.first.title, 'Review');
    });

    test('a single line parses exactly like quick capture', () {
      const input = 'Call mom @phone due fri';
      final single = parse(input).lines.single;
      final direct = parseQuickCapture(input, now: now, contexts: contexts);
      expect(single.title, direct.title);
      expect(single.dueAt, direct.dueAt);
      expect(single.contextId, direct.contextId);
    });
  });
}

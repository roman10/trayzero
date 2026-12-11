import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/next_action_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 5, 14, 9);
  const contexts = [
    GtdContext(id: 'phone', name: '@phone', icon: 'phone', color: 0),
    GtdContext(id: 'computer', name: '@computer', icon: 'laptop', color: 0),
  ];
  NextActionDraft parse(String text) =>
      parseNextActionDraft(text, now: now, contexts: contexts);

  test('a trailing or inline @context is lifted out of the title', () {
    expect(parse('Call the school @phone'), (
      title: 'Call the school',
      contextId: 'phone',
    ));
    expect(parse('Call @phone the school'), (
      title: 'Call the school',
      contextId: 'phone',
    ));
    expect(parse('  Write it up @comp '), (
      title: 'Write it up',
      contextId: 'computer',
    ));
  });

  test('an unknown context stays in the title', () {
    expect(parse('Email @nobody'), (title: 'Email @nobody', contextId: null));
  });

  test('dates, #project and +tag are left as text', () {
    const text = 'Plan trip tomorrow by friday #Alpha +errand @phone';
    expect(parse(text), (
      title: 'Plan trip tomorrow by friday #Alpha +errand',
      contextId: 'phone',
    ));
  });

  test('a context alone is not turned into an empty title', () {
    expect(parse('@phone').title, '@phone');
    expect(parse('   ').title, '');
  });
}

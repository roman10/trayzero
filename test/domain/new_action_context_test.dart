import 'package:cleartray/domain/new_action_context.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const unspecified = NewActionContext.byDefault();

  test('nothing chosen takes the project default', () {
    expect(unspecified.resolve('errands'), 'errands');
    expect(unspecified.resolve(null), isNull);
  });

  test('the project default comes before the fallback', () {
    const afterStep = NewActionContext.byDefault(fallback: 'calls');
    expect(afterStep.resolve('errands'), 'errands');
    expect(afterStep.resolve(null), 'calls');
  });

  test('an explicit choice wins, also when it is no context', () {
    expect(const NewActionContext.chosen('home').resolve('errands'), 'home');
    expect(const NewActionContext.chosen(null).resolve('errands'), isNull);
  });

  test('a typed context beats everything; nothing typed changes nothing', () {
    for (final choice in const [
      unspecified,
      NewActionContext.byDefault(fallback: 'calls'),
      NewActionContext.chosen('home'),
      NewActionContext.chosen(null),
    ]) {
      expect(choice.orTyped('phone').resolve('errands'), 'phone');
      expect(choice.orTyped(null), same(choice));
    }
  });
}

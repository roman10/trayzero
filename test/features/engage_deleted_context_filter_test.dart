import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/engage/engage_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;
  setUp(() async {
    env = await TestEnv.create();
  });
  tearDown(() async => env.dispose());

  test('a context that disappears stops filtering Do', () async {
    final c = env.container();
    c.listen(effectiveEngageFilterProvider, (_, _) {});
    final contexts = c.read(contextRepositoryProvider);
    await contexts.upsertAll(const [
      GtdContext(id: 'home', name: '@home', icon: 'home', color: 0),
      GtdContext(id: 'phone', name: '@phone', icon: 'phone', color: 0),
    ]);
    await pumpEventQueue();
    c.read(engageFilterProvider.notifier).setContext('home');
    expect(c.read(effectiveEngageFilterProvider).contextId, 'home');

    // E.g. a restore merged it into a same-named context.
    await contexts.delete('home');
    await pumpEventQueue();
    expect(c.read(effectiveEngageFilterProvider).contextId, isNull);
  });
}

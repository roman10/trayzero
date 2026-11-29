import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/engage/engage_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;
  setUp(() async {
    env = await TestEnv.create();
  });
  tearDown(() async => env.dispose());

  /// A fresh container over the same preferences and database: an app restart.
  ProviderContainer restart() {
    final c = env.container();
    c.listen(areasProvider, (_, _) {});
    c.listen(engageFilterProvider, (_, _) {});
    return c;
  }

  Future<void> addArea(String id) => env
      .container()
      .read(areaRepositoryProvider)
      .upsert(Area(id: id, name: id));

  test('the selected Area survives a restart', () async {
    await addArea('work');
    var c = restart();
    await pumpEventQueue();
    c.read(engageFilterProvider.notifier).setArea((id: 'work'));
    c.dispose();

    c = restart();
    await pumpEventQueue();
    expect(c.read(engageFilterProvider).area, (id: 'work'));
  });

  test('the No area selection survives a restart', () async {
    await addArea('work');
    var c = restart();
    await pumpEventQueue();
    c.read(engageFilterProvider.notifier).setArea((id: null));
    c.dispose();

    c = restart();
    await pumpEventQueue();
    expect(c.read(engageFilterProvider).area, (id: null));
  });

  test('other filters are not remembered', () async {
    await addArea('work');
    var c = restart();
    await pumpEventQueue();
    c.read(engageFilterProvider.notifier)
      ..setContext('home')
      ..setEnergy(Energy.low)
      ..setMaxTime(15)
      ..setTag('t');
    c.dispose();

    c = restart();
    await pumpEventQueue();
    expect(c.read(engageFilterProvider).isEmpty, isTrue);
  });

  test('a deleted Area clears its saved filter', () async {
    await addArea('work');
    var c = restart();
    await pumpEventQueue();
    c.read(engageFilterProvider.notifier).setArea((id: 'work'));
    await c.read(areaRepositoryProvider).delete('work');
    await pumpEventQueue();
    expect(c.read(engageFilterProvider).area, isNull);
    c.dispose();

    c = restart();
    await pumpEventQueue();
    expect(c.read(engageFilterProvider).area, isNull);
  });

  test('a saved Area deleted while the app was closed is dropped', () async {
    await addArea('work');
    await addArea('home');
    var c = restart();
    await pumpEventQueue();
    c.read(engageFilterProvider.notifier).setArea((id: 'work'));
    c.dispose();
    await env.container().read(areaRepositoryProvider).delete('work');

    c = restart();
    await pumpEventQueue();
    expect(c.read(engageFilterProvider).area, isNull);
    expect(c.read(effectiveEngageFilterProvider).area, isNull);
  });

  test('clearing filters also clears the saved Area', () async {
    await addArea('work');
    var c = restart();
    await pumpEventQueue();
    c.read(engageFilterProvider.notifier)
      ..setArea((id: 'work'))
      ..clear();
    expect(c.read(engageFilterProvider).isEmpty, isTrue);
    c.dispose();

    c = restart();
    await pumpEventQueue();
    expect(c.read(engageFilterProvider).area, isNull);
  });
}

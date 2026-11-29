import 'package:cleartray/application/today_opt_in_migration.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/review_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// Today became opt-in after shipping always on in 1.0.8 (ADR 0007).
void main() {
  late TestEnv env;
  tearDown(() => env.dispose());

  Future<bool?> migrate() async {
    await migrateTodayOptIn(env.prefs, env.db);
    return env.prefs.getBool(todayEnabledPrefKey);
  }

  test('a fresh install starts with Today off', () async {
    env = await TestEnv.create();
    expect(await migrate(), isFalse);
  });

  test(
    'anyone who starred an Item keeps Today, even once it is done',
    () async {
      env = await TestEnv.create();
      await ItemRepository(env.db, env.clock).upsert(
        anItem(id: 'a', title: 'Email Sara', status: ItemStatus.done).copyWith(
          focusedAt: DateTime(2026, 11, 3, 9),
          completedAt: DateTime(2026, 11, 3, 10),
        ),
      );
      expect(await migrate(), isTrue);
    },
  );

  test('a finished daily plan keeps Today', () async {
    env = await TestEnv.create();
    final reviews = ReviewRepository(env.db);
    await reviews.insert(
      ReviewLog(
        id: 'r1',
        type: ReviewType.daily,
        startedAt: DateTime(2026, 11, 3, 8),
        completedAt: DateTime(2026, 11, 3, 8, 2),
      ),
    );
    expect(await migrate(), isTrue);
  });

  test('an unfinished daily plan or a weekly review does not', () async {
    env = await TestEnv.create();
    final reviews = ReviewRepository(env.db);
    await reviews.insert(
      ReviewLog(
        id: 'r1',
        type: ReviewType.daily,
        startedAt: DateTime(2026, 11, 3),
      ),
    );
    await reviews.insert(
      ReviewLog(
        id: 'r2',
        type: ReviewType.weekly,
        startedAt: DateTime(2026, 11, 1),
        completedAt: DateTime(2026, 11, 1, 1),
      ),
    );
    expect(await migrate(), isFalse);
  });

  test('Today as the last Do view keeps Today', () async {
    env = await TestEnv.create(prefsValues: {'do_view': 'today'});
    expect(await migrate(), isTrue);
  });

  test('a choice already made is never overridden', () async {
    env = await TestEnv.create(
      prefsValues: {todayEnabledPrefKey: false, 'do_view': 'today'},
    );
    expect(await migrate(), isFalse);
  });
}

import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/settings/reminders_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:timezone/timezone.dart' as tz;

import '../support/harness.dart';

/// A new reminder setting moves the reminders of existing items at once.
void main() {
  late TestEnv env;

  setUp(() async {
    tz.setLocalLocation(tz.UTC);
    PackageInfo.setMockInitialValues(
      appName: 'Trayzero',
      packageName: 'app.cleartray',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 9));
    await ItemRepository(env.db, env.clock).upsert(
      Item(
        id: 'report',
        title: 'Report',
        status: ItemStatus.nextAction,
        dueAt: DateTime(2026, 5, 20),
        dueDateOnly: true,
        createdAt: env.clock.now(),
        updatedAt: env.clock.now(),
      ),
    );
  });
  tearDown(() => env.dispose());

  List<DateTime> times() => [for (final s in env.scheduler.scheduled) s.at];

  Future<void> open(WidgetTester tester) async {
    await pumpApp(tester, const RemindersScreen(), env: env);
    await tester.pumpAndSettle();
    env.scheduler.scheduled.clear();
  }

  testWidgets('the hour for items without a time', (tester) async {
    await open(tester);
    final row = find.text('Items without a time remind me at');
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.text('PM'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle(const Duration(seconds: 6));
    expect(times(), [DateTime(2026, 5, 20, 21)]);
  });

  testWidgets('the early reminder', (tester) async {
    await open(tester);
    final row = find.text('Remind me before due time');
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    expect(find.text('1 hour before'), findsOneWidget);
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 day before'));
    await tester.pumpAndSettle(const Duration(seconds: 6));
    expect(times(), contains(DateTime(2026, 5, 19, 9)));
    expect(times(), contains(DateTime(2026, 5, 20, 9)));
  });
}

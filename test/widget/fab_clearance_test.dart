import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/fab_clearance.dart';
import 'package:cleartray/features/projects/project_detail_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;
  setUp(() async => env = await TestEnv.create(now: DateTime(2026, 5, 14, 9)));
  tearDown(() => env.dispose());

  testWidgets('fabClearance grows with text scale and the safe area', (
    tester,
  ) async {
    late double plain, large, inset;
    Widget probe(TextScaler scaler, double bottom, void Function(double) out) =>
        MediaQuery(
          data: MediaQueryData(
            textScaler: scaler,
            padding: EdgeInsets.only(bottom: bottom),
          ),
          child: Builder(
            builder: (context) {
              out(fabClearance(context));
              return const SizedBox();
            },
          ),
        );
    await tester.pumpWidget(probe(TextScaler.noScaling, 0, (v) => plain = v));
    await tester.pumpWidget(
      probe(const TextScaler.linear(4), 0, (v) => large = v),
    );
    await tester.pumpWidget(probe(TextScaler.noScaling, 34, (v) => inset = v));
    expect(plain, 96);
    expect(large, greaterThan(plain));
    expect(inset, plain + 34);
  });

  for (final scale in [1.0, 2.0, 3.0]) {
    testWidgets('project detail scrolls its last row and section + clear of '
        'the floating button at ${scale}x text', (tester) async {
      await tester.binding.setSurfaceSize(const Size(375, 667));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final ts = DateTime(2026, 5, 14, 9);
      await ProjectRepository(env.db).upsert(
        Project(
          id: 'p1',
          title: 'Launch website',
          status: ProjectStatus.active,
          createdAt: ts,
          updatedAt: ts,
        ),
      );
      final sections = ProjectSectionRepository(env.db);
      await sections.create('p1', 'Paint', id: 's1');
      // The last section is empty, so its header + button ends the list.
      await sections.create('p1', 'Shelves', id: 's2');
      final items = ItemRepository(env.db, env.clock);
      for (var i = 0; i < 6; i++) {
        await items.upsert(
          anItem(
            id: 'i$i',
            title: 'Item $i',
            status: ItemStatus.nextAction,
            projectId: 'p1',
            createdAt: DateTime(2026, 5, 14, 9 + i),
          ).copyWith(sectionId: 's1'),
        );
      }
      await pumpApp(
        tester,
        const ProjectDetailScreen(projectId: 'p1'),
        env: env,
        textScaler: TextScaler.linear(scale),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      // Jump rather than drag: at large text a drag can start on the
      // outcome field, which scrolls itself instead of the list. The lazy
      // list grows its extent as it builds, so jump until it stops.
      final list = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      double? end;
      while (end != list.position.maxScrollExtent) {
        end = list.position.maxScrollExtent;
        list.position.jumpTo(end);
        await tester.pumpAndSettle();
      }

      final fabTop = tester.getRect(find.byType(FloatingActionButton)).top;
      final add = find.tooltip('Add action to “Shelves”');
      expect(tester.getRect(add).bottom, lessThanOrEqualTo(fabTop));
    });
  }

  for (final scale in [1.0, 2.0, 3.0]) {
    testWidgets('project title stays inside its app bar at ${scale}x text', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(375, 667));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final ts = DateTime(2026, 5, 14, 9);
      await ProjectRepository(env.db).upsert(
        Project(
          id: 'p1',
          title: 'Launch the new website redesign for the autumn campaign',
          status: ProjectStatus.active,
          createdAt: ts,
          updatedAt: ts,
        ),
      );
      await pumpApp(
        tester,
        const ProjectDetailScreen(projectId: 'p1'),
        env: env,
        textScaler: TextScaler.linear(scale),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final bar = tester.getRect(find.byType(AppBar));
      final title = tester.getRect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.textContaining('Launch the new'),
        ),
      );
      expect(title.top, greaterThanOrEqualTo(bar.top));
      expect(title.bottom, lessThanOrEqualTo(bar.bottom));
    });
  }
}

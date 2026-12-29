import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/data/repositories/tag_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/capture/capture_sheet.dart';
import 'package:cleartray/features/common/area_picker.dart';
import 'package:cleartray/features/common/reference_section_picker.dart';
import 'package:cleartray/features/common/tag_picker.dart';
import 'package:cleartray/features/contexts/new_context_sheet.dart';
import 'package:cleartray/features/projects/add_existing_actions_sheet.dart';
import 'package:cleartray/features/projects/next_step_prompt_sheet.dart';
import 'package:cleartray/features/projects/project_detail_screen.dart';
import 'package:cleartray/features/projects/project_picker.dart';
import 'package:cleartray/features/search/project_filter_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// Opens the sheets and dialogs reachable from the main flows at 3x text on
/// narrow phones, and fails on any layout overflow.
void main() {
  late TestEnv env;
  final ts = DateTime(2026, 5, 14, 9);
  setUp(() async => env = await TestEnv.create(now: ts));
  tearDown(() => env.dispose());

  const sizes = [Size(320, 568), Size(375, 667)];

  Future<void> seed() async {
    final projects = ProjectRepository(env.db);
    for (final id in ['p1', 'p2']) {
      await projects.upsert(
        Project(
          id: id,
          title: 'Launch the new website redesign $id',
          status: ProjectStatus.active,
          defaultContextId: id == 'p1' ? 'c1' : null,
          createdAt: ts,
          updatedAt: ts,
        ),
      );
    }
    await ProjectSectionRepository(env.db).create('p1', 'Paint', id: 's1');
    await AreaRepository(env.db).upsert(const Area(id: 'a1', name: 'Home'));
    await ContextRepository(env.db).upsert(
      const GtdContext(
        id: 'c1',
        name: '@hardware store',
        icon: 'label',
        color: 1,
      ),
    );
    await TagRepository(env.db).upsert(
      const Tag(id: 't1', name: 'errands'),
      createdAt: ts,
    );
    final items = ItemRepository(env.db, env.clock);
    await items.upsert(
      anItem(
        id: 'i1',
        title: 'Buy paint',
        status: ItemStatus.nextAction,
        projectId: 'p1',
      ).copyWith(sectionId: 's1'),
    );
    await items.upsert(
      anItem(id: 'loose', title: 'Loose step', status: ItemStatus.nextAction),
    );
  }

  /// Hosts a button that runs [open], taps it and settles.
  Future<void> openSheet(
    WidgetTester tester,
    Size size,
    Future<void> Function(BuildContext context, WidgetRef ref) open,
  ) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await seed();
    await pumpApp(
      tester,
      Scaffold(
        body: Consumer(
          builder: (context, ref, _) => Center(
            child: TextButton(
              onPressed: () => open(context, ref),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      env: env,
      textScaler: const TextScaler.linear(3),
    );
    await tester.tap(find.text('open'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
  }

  final sheets =
      <String, Future<void> Function(BuildContext context, WidgetRef ref)>{
        'capture': (c, _) => showCaptureSheet(c),
        'new project': (c, ref) => showNewProjectSheet(c, ref),
        'new context': (c, ref) => showNewContextSheet(c, ref),
        'project picker': (c, _) => showProjectPicker(c, currentId: 'p1'),
        'area picker': (c, _) => pickArea(
          c,
          areas: const [Area(id: 'a1', name: 'Home')],
          currentId: 'a1',
          defaultLabel: 'No area',
          allowCreate: true,
        ),
        'tag picker': (c, _) => showTagPicker(c, itemId: 'i1'),
        'next step prompt': (c, _) => showNextStepPrompt(
          c,
          project: Project(
            id: 'p1',
            title: 'Launch the new website redesign p1',
            status: ProjectStatus.active,
            createdAt: ts,
            updatedAt: ts,
          ),
        ),
        'project filter': (c, _) => showProjectFilterPicker(
          c,
          projects: const [],
          labels: const {'p1': 'Launch the new website redesign p1'},
          selectedId: 'p1',
        ),
        'reference section picker': (c, _) => showReferenceSectionPicker(
          c,
          sections: const {'r1': 'Manuals and warranties'},
          subtitle: 'Move to',
          includeUnfiled: true,
        ),
        'add existing actions': (c, _) => showModalBottomSheet<void>(
          context: c,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => const AddExistingActionsSheet(),
        ),
      };

  for (final size in sizes) {
    for (final entry in sheets.entries) {
      testWidgets('${entry.key} sheet has no overflow at 3x on $size', (
        tester,
      ) async {
        await openSheet(tester, size, entry.value);
      });
    }

    testWidgets('project section + dialog has no overflow at 3x on $size', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await seed();
      await pumpApp(
        tester,
        const ProjectDetailScreen(projectId: 'p1'),
        env: env,
        textScaler: const TextScaler.linear(3),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final add = find.tooltip('Add action to “Paint”');
      await tester.scrollUntilVisible(
        add,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'screen itself');
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(tester.takeException(), isNull);

      // With the keyboard up, every button can still be reached.
      tester.view.viewInsets = FakeViewPadding(
        bottom: 250 * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.resetViewInsets);
      await tester.enterText(find.byType(TextField).last, 'Buy tape');
      await tester.pumpAndSettle();
      final more = find.text('Add & continue');
      await tester.ensureVisible(more);
      await tester.pumpAndSettle();
      await tester.tap(more);
      await tester.pumpAndSettle();
      expect(find.text('Added: Buy tape'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('edit project sheet has no overflow at 3x on $size', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await seed();
      await pumpApp(
        tester,
        const ProjectDetailScreen(projectId: 'p1'),
        env: env,
        textScaler: const TextScaler.linear(3),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.more_vert).first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Edit project'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit project'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('project-default-context')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

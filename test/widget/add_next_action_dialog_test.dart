import 'dart:async';

import 'package:cleartray/application/providers.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/projects/add_next_action_dialog.dart';
import 'package:cleartray/features/projects/project_detail_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/harness.dart';

/// Counts writes, holds them until [gate] completes, and fails on request.
class _ControlledItems extends ItemRepository {
  _ControlledItems(super.db, super.clock);
  Completer<void>? gate;
  bool fail = false;
  int writes = 0;

  @override
  Future<void> upsert(Item item) async {
    writes++;
    await gate?.future;
    if (fail) throw StateError('disk full');
    await super.upsert(item);
  }
}

final _dialog = find.byType(AlertDialog);
final _field = find.descendant(of: _dialog, matching: find.byType(TextField));
final _chip = find.byKey(const Key('add-next-action-context'));
final _continue = find.text('Add & continue');
final _add = find.widgetWithText(FilledButton, 'Add');

void main() {
  late TestEnv env;
  late _ControlledItems items;
  late ProjectRepository projects;
  final now = DateTime(2026, 5, 14, 9);

  setUp(() async {
    env = await TestEnv.create(now: now);
    items = _ControlledItems(env.db, env.clock);
    projects = ProjectRepository(env.db);
  });
  tearDown(() => env.dispose());

  Future<void> seed({String? defaultContextId, bool contexts = true}) async {
    if (contexts) {
      for (final id in ['errands', 'phone']) {
        await ContextRepository(env.db).upsert(
          GtdContext(id: id, name: '@$id', icon: 'label', color: 1),
        );
      }
    }
    await projects.upsert(
      Project(
        id: 'p1',
        title: 'Paint the hallway',
        status: ProjectStatus.active,
        defaultContextId: defaultContextId,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<void> pumpScreen(WidgetTester tester) async {
    await pumpApp(
      tester,
      const ProjectDetailScreen(projectId: 'p1'),
      env: env,
      extraOverrides: [itemRepositoryProvider.overrideWithValue(items)],
    );
    await tester.pumpAndSettle();
  }

  Future<void> openDialog(WidgetTester tester) async {
    await pumpScreen(tester);
    await tester.tap(find.text('Add action'));
    await tester.pumpAndSettle();
    expect(_dialog, findsOneWidget);
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(_field, text);
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<Map<String, String?>> saved() async => {
    for (final i in await items.getForProject('p1')) i.title: i.contextId,
  };

  Text chipLabel(WidgetTester tester) => tester.widget<Text>(
    find.descendant(of: _chip, matching: find.byType(Text)),
  );

  testWidgets('Add & continue saves, clears, keeps focus and starts over with '
      'the default context', (tester) async {
    await seed(defaultContextId: 'errands');
    await openDialog(tester);
    expect(chipLabel(tester).data, '@errands');
    expect(tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Add & continue'),
    ).onPressed, isNull);

    await type(tester, 'Buy masking tape');
    await tap(tester, _continue);
    expect(_dialog, findsOneWidget);
    expect(find.text('Added: Buy masking tape'), findsOneWidget);
    expect(tester.widget<TextField>(_field).controller!.text, isEmpty);
    expect(tester.widget<TextField>(_field).focusNode!.hasFocus, isTrue);

    // × files this one under no context; the next starts from the default.
    await tap(tester, find.tooltip('No context'));
    expect(chipLabel(tester).data, 'Set context…');
    await type(tester, 'Sand the walls');
    await tap(tester, _continue);
    expect(chipLabel(tester).data, '@errands');
    expect(find.text('Added: Sand the walls'), findsOneWidget);

    await type(tester, 'Return the spare roller');
    await tap(tester, _add);
    expect(_dialog, findsNothing);
    expect(await saved(), {
      'Buy masking tape': 'errands',
      'Sand the walls': null,
      'Return the spare roller': 'errands',
    });
  });

  testWidgets('the chip picks another context for this action', (tester) async {
    await seed();
    await openDialog(tester);
    expect(chipLabel(tester).data, 'Set context…');
    await type(tester, 'Call the decorator');
    await tap(tester, _chip);
    await tap(tester, find.widgetWithText(ChoiceChip, '@phone'));
    expect(chipLabel(tester).data, '@phone');
    expect(tester.widget<TextField>(_field).controller!.text,
        'Call the decorator');
    await tap(tester, _add);
    expect(await saved(), {'Call the decorator': 'phone'});
  });

  testWidgets('a typed context shows on the chip and beats the choice', (
    tester,
  ) async {
    await seed(defaultContextId: 'errands');
    await openDialog(tester);
    await type(tester, 'Call the decorator @phone');
    await tester.pumpAndSettle();
    expect(chipLabel(tester).data, '@phone');
    expect(find.tooltip('No context'), findsNothing);
    await type(tester, 'Call the decorator');
    expect(chipLabel(tester).data, '@errands');

    // A context on its own stays the title, as in the Projects table.
    await type(tester, '@phone');
    await tap(tester, _continue);
    expect((await saved()).keys, ['@phone']);
    await items.delete('test-1');

    await type(tester, 'Call the decorator @phone');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(_dialog, findsNothing);
    expect(await saved(), {'Call the decorator': 'phone'});
  });

  testWidgets('shows nothing about contexts when there are none', (
    tester,
  ) async {
    await seed(contexts: false);
    await openDialog(tester);
    expect(_chip, findsNothing);
  });

  testWidgets('a failed save keeps the text and says why', (tester) async {
    await seed(defaultContextId: 'errands');
    await openDialog(tester);
    await type(tester, 'Buy masking tape');
    items.fail = true;
    for (final button in [_continue, _add]) {
      await tap(tester, button);
      expect(_dialog, findsOneWidget);
      expect(tester.widget<TextField>(_field).controller!.text,
          'Buy masking tape');
      expect(find.text('Could not save this change. Please try again.'),
          findsOneWidget);
      expect(find.textContaining('Added:'), findsNothing);
    }
    items.fail = false;
    await tap(tester, _add);
    expect(await saved(), {'Buy masking tape': 'errands'});
  });

  testWidgets('a save in flight cannot be repeated or dismissed', (
    tester,
  ) async {
    await seed();
    await openDialog(tester);
    await type(tester, 'Buy masking tape');
    items.gate = Completer<void>();
    await tester.tap(_continue);
    await tester.pump();
    await tester.tap(_continue, warnIfMissed: false);
    await tester.tap(_add, warnIfMissed: false);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    // Typing meanwhile does not change what is being saved.
    await tester.enterText(_field, 'Buy masking tape and more');
    await tester.tapAt(const Offset(5, 5));
    await tester.pump(const Duration(seconds: 1));
    expect(_dialog, findsOneWidget);
    expect(items.writes, 1);

    items.gate!.complete();
    items.gate = null;
    await tester.pumpAndSettle();
    expect(find.text('Added: Buy masking tape'), findsOneWidget);
    expect(await saved(), {'Buy masking tape': null});
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(_dialog, findsNothing);
  });

  testWidgets('the buttons share a row where they fit, and Cancel goes below '
      'the others where they do not', (tester) async {
    await seed();
    late BuildContext page;
    await pumpApp(
      tester,
      Builder(
        builder: (context) {
          page = context;
          return const SizedBox.shrink();
        },
      ),
      env: env,
      extraOverrides: [itemRepositoryProvider.overrideWithValue(items)],
    );
    final cancel = find.text('Cancel');

    unawaited(showAddNextActionDialog(page, projectId: 'p1'));
    await tester.pumpAndSettle();
    expect(tester.getCenter(cancel).dy, tester.getCenter(_add).dy);
    expect(tester.getCenter(cancel).dx, lessThan(tester.getCenter(_add).dx));
    await tap(tester, cancel);

    unawaited(
      showAddNextActionDialog(page, projectId: 'p1', canContinue: true),
    );
    await tester.pumpAndSettle();
    expect(tester.getCenter(_continue).dy, tester.getCenter(_add).dy);
    expect(tester.getCenter(cancel).dy, greaterThan(tester.getCenter(_add).dy));
  });

  testWidgets('a section\'s add button files in the section', (tester) async {
    await seed(defaultContextId: 'errands');
    await ProjectSectionRepository(env.db).create('p1', 'Shopping', id: 's1');
    await pumpScreen(tester);
    final add = find.tooltip('Add action to “Shopping”');
    await tester.ensureVisible(add);
    await tap(tester, add);
    await type(tester, 'Buy masking tape');
    await tap(tester, _continue);
    await type(tester, 'Buy rollers');
    await tap(tester, _add);
    expect(
      {
        for (final i in await items.getForProject('p1'))
          i.title: (i.sectionId, i.contextId),
      },
      {
        'Buy masking tape': ('s1', 'errands'),
        'Buy rollers': ('s1', 'errands'),
      },
    );
  });

  testWidgets('setting up a project from the Inbox opens what Add saved, not '
      'what Add & continue saved', (tester) async {
    await seed();
    final router = GoRouter(
      initialLocation: '/setup',
      routes: [
        GoRoute(
          path: '/setup',
          builder: (_, _) =>
              const ProjectDetailScreen(projectId: 'p1', inboxSetup: true),
        ),
        GoRoute(
          path: '/item/:id',
          builder: (_, state) =>
              Scaffold(body: Text('opened ${state.pathParameters['id']}')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpApp(
      tester,
      Router.withConfig(config: router),
      env: env,
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Add action'));
    await type(tester, 'Buy masking tape');
    await tap(tester, _continue);
    expect(_dialog, findsOneWidget);
    expect(find.textContaining('opened'), findsNothing);
    await type(tester, 'Buy rollers');
    await tap(tester, _add);
    expect(find.text('opened test-2'), findsOneWidget);
  });

  group('Edit project', () {
    final dropdown = find.byKey(const Key('project-default-context'));

    Future<void> openSheet(WidgetTester tester) async {
      await tap(tester, find.byIcon(Icons.more_vert).first);
      await tap(tester, find.text('Edit project'));
    }

    Future<String?> stored() async =>
        (await projects.getById('p1'))!.defaultContextId;

    testWidgets('sets and clears the default context', (tester) async {
      await seed();
      await pumpScreen(tester);
      await openSheet(tester);
      expect(find.text('Default context for new actions'), findsOneWidget);
      await tap(tester, dropdown);
      await tap(tester, find.text('@errands').last);
      await tap(tester, find.text('Save'));
      expect(await stored(), 'errands');

      await openSheet(tester);
      await tap(tester, dropdown);
      await tap(tester, find.text('None').last);
      await tap(tester, find.text('Save'));
      expect(await stored(), isNull);
    });

    testWidgets('copes with a context deleted while the page was open', (
      tester,
    ) async {
      await seed(defaultContextId: 'errands');
      await pumpScreen(tester);
      await ContextRepository(env.db).delete('errands');
      await tester.pumpAndSettle();
      await openSheet(tester);
      expect(tester.takeException(), isNull);
      await tap(tester, find.text('Save'));
      expect(await stored(), isNull);
    });

    testWidgets('offers no default when there are no contexts', (tester) async {
      await seed(contexts: false);
      await pumpScreen(tester);
      await openSheet(tester);
      expect(dropdown, findsNothing);
    });
  });
}

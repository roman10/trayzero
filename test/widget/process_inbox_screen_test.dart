import 'dart:async';

import 'package:cleartray/application/providers.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/process/edit_captured_sheet.dart';
import 'package:cleartray/features/process/process_inbox_screen.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// Fails every write, to exercise the screen's error path.
class _FailingItems extends ItemRepository {
  _FailingItems(super.db, super.clock);

  @override
  Future<void> upsert(Item item) => throw StateError('disk full');
}

/// Holds every write until [gate] completes, to observe a decision mid-save.
class _GatedItems extends ItemRepository {
  _GatedItems(super.db, super.clock);

  final gate = Completer<void>();

  @override
  Future<void> upsert(Item item) async {
    await gate.future;
    await super.upsert(item);
  }
}

void main() {
  late TestEnv env;
  late ItemRepository items;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 9));
    items = ItemRepository(env.db, env.clock);
  });
  tearDown(() => env.dispose());

  testWidgets('waits for the inbox before announcing Inbox zero', (
    tester,
  ) async {
    final inbox = StreamController<List<Item>>();
    addTearDown(inbox.close);
    await pumpApp(
      tester,
      const ProcessInboxScreen(),
      env: env,
      extraOverrides: [inboxItemsProvider.overrideWith((_) => inbox.stream)],
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Inbox zero!'), findsNothing);

    inbox.add([anItem(id: 'queued', title: 'Add a dentist reminder')]);
    await tester.pump();
    expect(find.text('Add a dentist reminder'), findsOneWidget);
    expect(find.text('Inbox zero!'), findsNothing);
  });

  testWidgets('shows inbox-zero empty state when nothing to clarify', (
    tester,
  ) async {
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Inbox zero!'), findsOneWidget);
    expect(find.text('There is nothing to clarify.'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);
  });

  testWidgets('renders the first captured item with the actionable step', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Call the dentist'));
    await items.upsert(anItem(id: 'b', title: 'Buy milk'));

    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Call the dentist'), findsOneWidget);
    expect(find.text('File in…'), findsOneWidget);
    expect(find.text('CAPTURED'), findsOneWidget);
    expect(find.text('Is this actionable?'), findsOneWidget);
    expect(find.text('Step 1 of 6'), findsOneWidget);
    expect(find.text('2 left'), findsOneWidget);
  });

  testWidgets('Clarify identifies same-title captures before filing each one', (
    tester,
  ) async {
    final areas = AreaRepository(env.db);
    for (final name in ['School', 'Home']) {
      await areas.upsert(Area(id: name, name: name));
    }
    await ProjectRepository(env.db).upsert(
      Project(
        id: 'fair',
        title: 'School fair',
        areaId: 'School',
        status: ProjectStatus.active,
        createdAt: env.clock.now(),
        updatedAt: env.clock.now(),
      ),
    );
    for (final id in ['inherited', 'override']) {
      await items.upsert(
        anItem(
          id: id,
          title: 'Check receipt',
          projectId: 'fair',
        ).copyWith(areaId: id == 'override' ? 'Home' : null),
      );
    }
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    expect(find.text('School fair · School'), findsOneWidget);
    await tester.tap(find.text('No — keep as reference'));
    await tester.pumpAndSettle();
    expect(find.text('School fair · Home'), findsOneWidget);
    expect((await items.getById('inherited'))!.status, ItemStatus.reference);
    expect((await items.getById('override'))!.status, ItemStatus.inbox);
  });

  testWidgets('Trash decision removes the item from the inbox', (tester) async {
    await items.upsert(anItem(id: 'a', title: 'Junk thought'));

    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('Trash'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Trash soft-deletes (so Undo works); the row is purged after the snackbar.
    expect((await items.getById('a'))!.status, ItemStatus.trashed);
    expect(find.text('Inbox zero!'), findsOneWidget);
    expect(find.textContaining('trashed 1'), findsOneWidget);
  });

  testWidgets('File in can cancel, file to a section and undo', (tester) async {
    await items.upsert(anItem(id: 'a', title: 'Teardrop'));
    await env.db
        .into(env.db.referenceSections)
        .insert(const ReferenceSectionRow(id: 'songs', name: 'Songs'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await tester.tap(find.text('File in…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.status, ItemStatus.inbox);
    await tester.tap(find.text('File in…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Songs'));
    await tester.pumpAndSettle();
    expect(
      (await env.db.select(env.db.referenceFilings).getSingle()).sectionId,
      'songs',
    );
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await env.db.select(env.db.referenceFilings).get(), isEmpty);
    expect((await items.getById('a'))!.status, ItemStatus.inbox);
  });

  testWidgets('File in creates the first section when none exist', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Teardrop'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await tester.tap(find.text('File in…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New section'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Songs');
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.status, ItemStatus.reference);
    expect(
      (await env.db.select(env.db.referenceFilings).getSingle()).sectionId,
      'songs',
    );
  });

  testWidgets('Undo keeps an empty section the typed name already matched', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Teardrop'));
    await env.db
        .into(env.db.referenceSections)
        .insert(const ReferenceSectionRow(id: 'songs', name: 'Songs'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await tester.tap(find.text('File in…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New section'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), ' songs ');
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(
      (await env.db.select(env.db.referenceFilings).getSingle()).sectionId,
      'songs',
    );
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.status, ItemStatus.inbox);
    expect(
      [
        for (final s in await env.db.select(env.db.referenceSections).get())
          s.id,
      ],
      ['songs'],
    );
  });

  testWidgets('reference decision files the item out of the inbox', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Article to keep'));

    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('No — keep as reference'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect((await items.getById('a'))!.status, ItemStatus.reference);
    expect(find.text('Inbox zero!'), findsOneWidget);
  });

  testWidgets('advancing through steps walks the clarify decision tree', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Plan trip'));

    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    // actionable -> twoMin
    await tester.tap(find.text('Yes — there is something to do'));
    await tester.pump();
    expect(find.text('Will it take less than 2 minutes?'), findsOneWidget);

    // twoMin -> delegate
    await tester.tap(find.text('No — keep clarifying'));
    await tester.pump();
    expect(find.text('Can someone else do it?'), findsOneWidget);

    // delegate -> singleStep
    await tester.tap(find.text("No — it's on me"));
    await tester.pump();
    expect(find.text('Is this a single physical action?'), findsOneWidget);
  });

  testWidgets('Clarify previews inheritance and files a direct Area', (
    tester,
  ) async {
    final areas = AreaRepository(env.db);
    await areas.upsert(const Area(id: 'school', name: 'School'));
    await areas.upsert(const Area(id: 'home', name: 'Home'));
    await ProjectRepository(env.db).upsert(
      Project(
        id: 'p',
        title: 'Semester',
        status: ProjectStatus.active,
        areaId: 'school',
        createdAt: env.clock.now(),
        updatedAt: env.clock.now(),
      ),
    );
    await items.upsert(
      anItem(id: 'a', title: 'Plan trip').copyWith(projectId: 'p'),
    );
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      final widget = find.text(label).last;
      await tester.ensureVisible(widget);
      await tester.tap(widget);
      await tester.pumpAndSettle();
    }

    for (final label in [
      'Yes — there is something to do',
      'No — keep clarifying',
      "No — it's on me",
      'Yes — single next action',
      'No — do it as soon as I can',
    ]) {
      await tap(label);
    }
    expect(find.widgetWithText(ChoiceChip, 'Semester'), findsOneWidget);
    final projects = ProjectRepository(env.db);
    final other = Project(
      id: 'home-semester',
      title: 'Semester',
      status: ProjectStatus.active,
      areaId: 'home',
      createdAt: env.clock.now(),
      updatedAt: env.clock.now(),
    );
    await projects.upsert(other);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Semester · School'), findsOneWidget);
    await tap('Semester · School');
    await tap('Semester · Home');
    expect(find.text('Home (from project)'), findsOneWidget);
    await tap('Semester · Home');
    await tap('Semester · School');
    await projects.changeStatus(other.id, ProjectStatus.done, env.clock.now());
    await projects.changeStatus('p', ProjectStatus.onHold, env.clock.now());
    await tester.pumpAndSettle();
    const heldLabel = 'Semester · On hold';
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, heldLabel))
          .selected,
      isTrue,
    );
    final original = (await projects.getById('p'))!;
    for (var i = 0; i < 18; i++) {
      await projects.upsert(
        Project(
          id: 'extra-$i',
          title: 'Long project title for the coming semester $i',
          status: ProjectStatus.active,
          createdAt: original.createdAt,
          updatedAt: original.updatedAt,
        ),
      );
    }
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ChoiceChip, 'Semester'), findsNothing);
    expect(find.widgetWithText(ListTile, heldLabel), findsOneWidget);
    await tap(heldLabel);
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, heldLabel).last,
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
    await tap('No project');
    expect(find.textContaining('School'), findsNothing);
    await tap('No project');
    expect(find.textContaining('Semester'), findsNothing);
    await tap('No project');
    await tester.pumpAndSettle();
    await projects.changeStatus('p', ProjectStatus.active, env.clock.now());
    await tester.pumpAndSettle();
    await tap('No project');
    await tap('Semester');
    expect(find.textContaining('School'), findsOneWidget);
    await tap('Area of focus');
    await tap('Home');
    await tap('File as next action');
    final filed = (await items.getById('a'))!;
    expect(filed.status, ItemStatus.nextAction);
    expect(filed.projectId, 'p');
    expect(filed.areaId, 'home');
  });

  testWidgets(
    '"This is a project" titles the first action in the app language',
    (tester) async {
      await items.upsert(anItem(id: 'a', title: 'Umzug planen'));
      await pumpApp(
        tester,
        const ProcessInboxScreen(),
        env: env,
        locale: const Locale('de'),
      );
      await tester.pumpAndSettle();
      final l10n = lookupAppLocalizations(const Locale('de'));
      for (final label in [
        l10n.actionableYes,
        l10n.processTwoMinNo,
        l10n.delegateNo,
        l10n.singleStepProject,
      ]) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }
      final action = (await items.getById('a'))!;
      expect(action.status, ItemStatus.nextAction);
      expect(action.title, 'Nächsten Schritt festlegen für „Umzug planen“');
      expect(
        (await ProjectRepository(env.db).getById(action.projectId!))!.title,
        'Umzug planen',
      );
      await tester.pumpAndSettle(const Duration(seconds: 6));
    },
  );

  testWidgets('waiting-on dialog keeps OK disabled until a name is typed', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Plan trip'));

    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Yes — there is something to do'));
    await tester.pump();
    await tester.tap(find.text('No — keep clarifying'));
    await tester.pump();
    await tester.tap(find.text('Yes — delegate & wait for them'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    FilledButton ok() =>
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'OK'));
    expect(ok().onPressed, isNull);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(ok().onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'Sam');
    await tester.pump();
    expect(ok().onPressed, isNotNull);

    await tester.tap(find.widgetWithText(FilledButton, 'OK'));
    await tester.pump(const Duration(milliseconds: 100));
    expect((await items.getById('a'))!.waitingOn, 'Sam');
  });

  testWidgets('long captured notes scroll without hiding the step buttons', (
    tester,
  ) async {
    // Use a realistic phone surface (default test surface is 800x600, too
    // short for the step UI once the card takes its 40% cap).
    await tester.binding.setSurfaceSize(const Size(400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final longNote = List.generate(120, (i) => 'Note line $i').join('\n');
    await items.upsert(
      anItem(id: 'a', title: 'Item with a very long note', notes: longNote),
    );

    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    // Regression: a note far taller than the screen used to overflow the
    // body Column (RenderFlex overflow — caught by testWidgets) and shove
    // the step UI off screen. The CapturedCard is now height-capped and
    // scrolls internally, so the question and buttons stay reachable.
    expect(find.text('CAPTURED'), findsOneWidget);
    expect(find.text('Is this actionable?'), findsOneWidget);
    expect(find.text('Trash'), findsOneWidget);

    // The card owns a scroll view so its overflowing content is reachable.
    final cardScroll = find.descendant(
      of: find.byType(Scrollbar),
      matching: find.byType(SingleChildScrollView),
    );
    expect(cardScroll, findsOneWidget);

    // Buttons remain wired up even with an oversized note.
    await tester.tap(find.text('Trash'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect((await items.getById('a'))!.status, ItemStatus.trashed);
  });

  group('rewording the capture', () {
    Finder sheetField(int index) => find
        .descendant(
          of: find.byType(EditCapturedSheet),
          matching: find.byType(TextField),
        )
        .at(index);

    testWidgets('tapping the card edits it in place and keeps the step', (
      tester,
    ) async {
      await items.upsert(
        anItem(
          id: 'a',
          title: 'Plan trp',
          notes: 'Ask Sam',
          createdAt: DateTime(2026, 5, 14, 10),
        ),
      );
      await items.upsert(anItem(id: 'b', title: 'Buy milk'));
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yes — there is something to do'));
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 6'), findsOneWidget);

      await tester.tap(find.text('Plan trp'));
      await tester.pumpAndSettle();
      expect(find.byType(EditCapturedSheet), findsOneWidget);
      // The title is focused for typing straight away.
      expect(
        tester
            .widget<EditableText>(
              find.descendant(
                of: sheetField(0),
                matching: find.byType(EditableText),
              ),
            )
            .focusNode
            .hasFocus,
        isTrue,
      );
      await tester.enterText(sheetField(1), '');
      await tester.enterText(sheetField(0), 'Plan trip');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.byType(EditCapturedSheet), findsNothing);
      final edited = (await items.getById('a'))!;
      expect(edited.title, 'Plan trip');
      expect(edited.notes, isNull);
      expect(edited.status, ItemStatus.inbox);
      // Same item, same step.
      expect(find.text('Plan trip'), findsOneWidget);
      expect(find.text('Step 2 of 6'), findsOneWidget);
      expect(find.text('Will it take less than 2 minutes?'), findsOneWidget);

      // The decision files the new wording.
      await tester.tap(find.text("Yes — I'll do it now"));
      await tester.pumpAndSettle();
      final done = (await items.getById('a'))!;
      expect(done.status, ItemStatus.done);
      expect(done.title, 'Plan trip');
      await tester.pumpAndSettle(const Duration(seconds: 6));
    });

    testWidgets('an empty title is not saved', (tester) async {
      await items.upsert(anItem(id: 'a', title: 'Call Sam'));
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit title and notes'));
      await tester.pumpAndSettle();
      await tester.enterText(sheetField(0), '  ');
      await tester.pump();
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
            .onPressed,
        isNull,
      );
      expect(find.text('Enter a title'), findsNothing);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('Enter a title'), findsOneWidget);
      expect(find.byType(EditCapturedSheet), findsOneWidget);

      await tester.enterText(sheetField(0), 'C');
      await tester.pump();
      expect(find.text('Enter a title'), findsNothing);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(EditCapturedSheet), findsNothing);
      expect((await items.getById('a'))!.title, 'Call Sam');
      expect(find.text('Is this actionable?'), findsOneWidget);
    });

    testWidgets('editing waits while a decision is saving', (tester) async {
      await items.upsert(anItem(id: 'a', title: 'Article to keep'));
      final gated = _GatedItems(env.db, env.clock);
      await pumpApp(
        tester,
        const ProcessInboxScreen(),
        env: env,
        extraOverrides: [itemRepositoryProvider.overrideWithValue(gated)],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('No — keep as reference'));
      await tester.pump();
      expect(
        tester
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.edit_outlined),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('Article to keep'));
      await tester.pump();
      expect(find.byType(EditCapturedSheet), findsNothing);

      gated.gate.complete();
      await tester.pumpAndSettle();
      expect((await items.getById('a'))!.status, ItemStatus.reference);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    });

    testWidgets('a failed save keeps the sheet open with the error', (
      tester,
    ) async {
      await items.upsert(anItem(id: 'a', title: 'Call Sam'));
      await pumpApp(
        tester,
        const ProcessInboxScreen(),
        env: env,
        extraOverrides: [
          itemRepositoryProvider.overrideWithValue(
            _FailingItems(env.db, env.clock),
          ),
        ],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Call Sam'));
      await tester.pumpAndSettle();
      await tester.enterText(sheetField(0), 'Call Sam back');
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.byType(EditCapturedSheet), findsOneWidget);
      expect(
        find.text("Couldn't save your changes. Please try again."),
        findsOneWidget,
      );
      expect((await items.getById('a'))!.title, 'Call Sam');
    });

    testWidgets('Save stays visible above the keyboard at 2x text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await items.upsert(
        anItem(
          id: 'a',
          title: 'Renew the passport before the summer trip',
          notes: List.generate(12, (i) => 'Note line $i').join('\n'),
        ),
      );
      await pumpApp(
        tester,
        const ProcessInboxScreen(),
        env: env,
        textScaler: const TextScaler.linear(2),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit title and notes'));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      await tester.enterText(sheetField(0), 'Renew the passport');
      await tester.pump();
      expect(tester.takeException(), isNull);

      // Without any scrolling, Save is fully above the keyboard.
      final save = find.widgetWithText(FilledButton, 'Save');
      final rect = tester.getRect(save);
      expect(rect.bottom, lessThanOrEqualTo(640 - 300));
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(save.hitTestable(), findsOneWidget);

      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.byType(EditCapturedSheet), findsNothing);
      expect((await items.getById('a'))!.title, 'Renew the passport');
    });

    for (final (inset, expected) in [(34.0, 34.0), (0.0, 20.0)]) {
      testWidgets(
        'space under Save is the larger of the inset and 20 ($inset)',
        (tester) async {
          tester.view.physicalSize = const Size(360, 640);
          tester.view.devicePixelRatio = 1;
          tester.view.padding = FakeViewPadding(bottom: inset);
          tester.view.viewPadding = FakeViewPadding(bottom: inset);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetPadding);
          addTearDown(tester.view.resetViewPadding);
          await items.upsert(anItem(id: 'a', title: 'Call Sam'));
          await pumpApp(tester, const ProcessInboxScreen(), env: env);
          await tester.pumpAndSettle();

          await tester.tap(find.byTooltip('Edit title and notes'));
          await tester.pumpAndSettle();

          final rect = tester.getRect(
            find.widgetWithText(FilledButton, 'Save'),
          );
          expect(640 - rect.bottom, closeTo(expected, 0.01));
        },
      );
    }

    testWidgets('the sheet scrolls at 3x text above the keyboard', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await items.upsert(
        anItem(
          id: 'a',
          title: 'Renew the passport before the summer trip',
          notes: List.generate(8, (i) => 'Note line $i').join('\n'),
        ),
      );
      await pumpApp(
        tester,
        const ProcessInboxScreen(),
        env: env,
        textScaler: const TextScaler.linear(3),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit title and notes'));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.enterText(sheetField(0), 'Renew the passport');
      await tester.pump();
      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(EditCapturedSheet), findsNothing);
      expect((await items.getById('a'))!.title, 'Renew the passport');
    });
  });

  group('undo and failures', () {
    Future<void> drain(WidgetTester tester) =>
        tester.pumpAndSettle(const Duration(seconds: 6));

    testWidgets('Undo after Reference puts the item back in the flow', (
      tester,
    ) async {
      await items.upsert(anItem(id: 'a', title: 'Article to keep'));
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();

      await tester.tap(find.text('No — keep as reference'));
      await tester.pumpAndSettle();
      expect(find.text('Inbox zero!'), findsOneWidget);
      expect(find.text('Filed.'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect((await items.getById('a'))!.status, ItemStatus.inbox);
      expect(find.text('Article to keep'), findsOneWidget);
      expect(find.text('Is this actionable?'), findsOneWidget);
      expect(find.text('Inbox zero!'), findsNothing);
      await drain(tester);
    });

    testWidgets('Undo after Trash restores it; the tally drops the trash', (
      tester,
    ) async {
      await items.upsert(anItem(id: 'a', title: 'Junk thought'));
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Trash'));
      await tester.pumpAndSettle();
      expect(find.text('Deleted 1 item.'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect((await items.getById('a'))!.status, ItemStatus.inbox);
      expect(find.text('Junk thought'), findsOneWidget);
      await drain(tester);
      // Closing after Undo never purges the restored item.
      expect(await items.getById('a'), isNotNull);
    });

    testWidgets('a trashed item is purged once the snackbar closes', (
      tester,
    ) async {
      await items.upsert(anItem(id: 'a', title: 'Junk thought'));
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Trash'));
      await tester.pumpAndSettle();
      await drain(tester);

      expect(await items.getById('a'), isNull);
    });

    testWidgets('Undo after Do-it-now reopens the item', (tester) async {
      await items.upsert(anItem(id: 'a', title: 'Quick one'));
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Yes — there is something to do'));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Yes — I'll do it now"));
      await tester.pumpAndSettle();
      expect((await items.getById('a'))!.status, ItemStatus.done);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      final back = (await items.getById('a'))!;
      expect(back.status, ItemStatus.inbox);
      expect(back.completedAt, isNull);
      await drain(tester);
    });

    testWidgets('a failed save shows the error and leaves the item to retry', (
      tester,
    ) async {
      await items.upsert(anItem(id: 'a', title: 'Article to keep'));
      await pumpApp(
        tester,
        const ProcessInboxScreen(),
        env: env,
        extraOverrides: [
          itemRepositoryProvider.overrideWithValue(
            _FailingItems(env.db, env.clock),
          ),
        ],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('No — keep as reference'));
      await tester.pumpAndSettle();

      expect(
        find.text("Couldn't save your changes. Please try again."),
        findsOneWidget,
      );
      expect((await items.getById('a'))!.status, ItemStatus.inbox);
      // Still on the same item, buttons live again.
      expect(find.text('Is this actionable?'), findsOneWidget);
      await tester.tap(find.text('No — keep as reference'));
      await tester.pumpAndSettle();
      expect(find.text('Is this actionable?'), findsOneWidget);
      await drain(tester);
    });
  });
}

import 'dart:async';

import 'package:cleartray/application/providers.dart';
import 'package:cleartray/core/dictation.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/tag_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/capture/capture_sheet.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

class ControlledItemRepository extends ItemRepository {
  ControlledItemRepository(super.db, super.clock);
  final attempts = <Item>[];
  Completer<void>? gate;
  bool fail = false;

  /// Fails the write with this 1-based attempt number.
  int? failAt;

  @override
  Future<void> upsert(Item item) async {
    attempts.add(item);
    await gate?.future;
    if (fail || attempts.length == failAt) throw StateError('write failed');
    await super.upsert(item);
  }
}

class FakeDictation implements Dictation {
  int starts = 0;
  int stops = 0;
  int cancels = 0;
  bool available = true;
  bool failStart = false;
  bool failCancel = false;
  Completer<bool>? startGate;
  Completer<void>? cancelGate;
  String? languageCode;
  void Function(String)? onText;
  void Function()? onStopped;
  void Function()? onError;

  @override
  Future<bool> start({
    required String languageCode,
    required void Function(String text) onText,
    required void Function() onStopped,
    required void Function() onError,
  }) async {
    starts++;
    this.languageCode = languageCode;
    this.onText = onText;
    this.onStopped = onStopped;
    this.onError = onError;
    if (failStart) throw StateError('speech failed');
    return startGate == null ? available : await startGate!.future;
  }

  @override
  Future<void> stop() async {
    stops++;
    onStopped?.call();
  }

  @override
  Future<void> cancel() async {
    cancels++;
    await cancelGate?.future;
    if (failCancel) throw StateError('cancel failed');
  }
}

void main() {
  late TestEnv env;
  late ControlledItemRepository items;
  late FakeDictation dictation;
  int sessionsCreated = 0;
  Item? captured;

  setUp(() async {
    env = await TestEnv.create();
    items = ControlledItemRepository(env.db, env.clock);
    dictation = FakeDictation();
    sessionsCreated = 0;
    captured = null;
  });
  tearDown(() => env.dispose());

  Future<void> openCapture(
    WidgetTester tester, {
    String? initialText,
    Locale? locale,
    TextScaler? textScaler,
  }) async {
    await pumpApp(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              captured = await showCaptureSheet(
                context,
                initialText: initialText,
              );
            },
            child: const Text('Open capture'),
          ),
        ),
      ),
      env: env,
      locale: locale,
      textScaler: textScaler,
      extraOverrides: [
        itemRepositoryProvider.overrideWithValue(items),
        dictationFactoryProvider.overrideWithValue(() {
          sessionsCreated++;
          return dictation;
        }),
      ],
    );
    await tester.tap(find.text('Open capture'));
    await tester.pumpAndSettle();
  }

  Finder getTitle() => find.byType(TextField).first;
  Finder getNotes() => find.byType(TextField).last;
  Finder iconButton(String tooltip) => find.byWidgetPredicate(
    (widget) => widget is IconButton && widget.tooltip == tooltip,
  );

  testWidgets('opening and typing never initializes speech', (tester) async {
    await openCapture(tester, initialText: 'Shared idea');
    await tester.enterText(getNotes(), 'Extra detail');
    expect(sessionsCreated, 0);
    expect(dictation.starts, 0);
    expect(find.byTooltip('Dictate'), findsOneWidget);
    await tester.tap(find.text('Add to inbox'));
    await tester.pumpAndSettle();
    expect(captured!.title, 'Shared idea');
    expect(captured!.notes, 'Extra detail');
    expect(captured!.status, ItemStatus.inbox);
    expect(sessionsCreated, 0);
  });

  testWidgets('duplicate project mentions require a choice for each draft', (
    tester,
  ) async {
    for (final area in ['School', 'Home']) {
      await AreaRepository(env.db).upsert(Area(id: area, name: area));
      await ProjectRepository(env.db).upsert(
        Project(
          id: area,
          title: 'Planning',
          status: ProjectStatus.active,
          areaId: area,
          createdAt: env.clock.now(),
          updatedAt: env.clock.now(),
        ),
      );
    }
    const draft = 'Review #Planning';
    await openCapture(tester, initialText: draft);
    expect(find.text('Planning · School'), findsOneWidget);
    await tester.tap(find.text('Planning · Home'));
    await tester.pumpAndSettle();
    expect(find.text('Project: Planning · Home'), findsOneWidget);
    await tester.tap(find.text('Add & continue'));
    await tester.pumpAndSettle();
    expect(items.attempts.single.title, 'Review');
    expect(items.attempts.single.projectId, 'Home');
    await tester.enterText(getTitle(), draft);
    await tester.pump();
    await tester.tap(find.text('Add to inbox'));
    await tester.pumpAndSettle();
    expect(captured!.title, draft);
    expect(captured!.projectId, isNull);
  });

  testWidgets('more project matches open in a separate picker', (tester) async {
    for (var i = 0; i < 6; i++) {
      await ProjectRepository(env.db).upsert(
        Project(
          id: 'p$i',
          title: 'Plan $i',
          status: ProjectStatus.active,
          createdAt: env.clock.now(),
          updatedAt: env.clock.now(),
        ),
      );
    }
    await openCapture(tester, initialText: 'Review #plan');
    expect(find.byType(ActionChip), findsNWidgets(2));
    await tester.tap(find.text('Show all 6 projects'));
    await tester.pumpAndSettle();
    final choice = find.widgetWithText(ListTile, 'Plan 5');
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(choice);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to inbox'));
    await tester.pumpAndSettle();
    expect(captured!.title, 'Review');
    expect(captured!.projectId, 'p5');
  });

  testWidgets('rapid taps and keyboard submission persist only one item', (
    tester,
  ) async {
    items.gate = Completer<void>();
    await openCapture(tester);
    await tester.enterText(getTitle(), '  Buy groceries  ');
    await tester.enterText(getNotes(), '  Milk and bread  ');
    final save = tester
        .widget<FilledButton>(find.byType(FilledButton))
        .onPressed!;
    save();
    save();
    // ⌘↩ saves from either field; Enter alone adds a line.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pump();
    expect(items.attempts, hasLength(1));
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      null,
    );
    expect(tester.widget<TextField>(getTitle()).enabled, false);
    expect(tester.widget<TextField>(getNotes()).enabled, false);

    // Back, barrier taps, and drag must not dismiss an unresolved write.
    await tester.binding.handlePopRoute();
    await tester.tapAt(const Offset(10, 10));
    await tester.drag(find.text('Brain dump'), const Offset(0, 400));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CaptureSheet), findsOneWidget);

    items.gate!.complete();
    await tester.pumpAndSettle();
    final inbox = await items.allActive();
    expect(inbox, hasLength(1));
    expect(inbox.single.title, 'Buy groceries');
    expect(inbox.single.notes, 'Milk and bread');
    expect(captured!.id, inbox.single.id);
    expect(find.text('Open capture'), findsOneWidget);
    expect(tester.takeException(), null);
  });

  testWidgets('failed save preserves the draft and can be retried', (
    tester,
  ) async {
    items.fail = true;
    await openCapture(tester, initialText: 'Keep this idea');
    await tester.enterText(getNotes(), 'Important details');
    await tester.tap(find.text('Add to inbox'));
    await tester.pumpAndSettle();
    expect(
      find.text("Couldn't save your changes. Please try again."),
      findsOneWidget,
    );
    expect(
      tester.widget<TextField>(getTitle()).controller!.text,
      'Keep this idea',
    );
    expect(
      tester.widget<TextField>(getNotes()).controller!.text,
      'Important details',
    );
    expect(await items.allActive(), isEmpty);
    expect(tester.takeException(), null);

    items.fail = false;
    await tester.tap(find.text('Add to inbox'));
    await tester.pumpAndSettle();
    expect((await items.allActive()).single.notes, 'Important details');
    expect(captured!.title, 'Keep this idea');
  });

  testWidgets(
    'empty capture stays open without writing or initializing speech',
    (tester) async {
      await openCapture(tester, initialText: '   ');
      // Both save buttons wait for a title.
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      expect(
        tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
        isNull,
      );
      await tester.tap(find.text('Add to inbox'));
      await tester.pump();
      expect(find.text('Enter something to capture'), findsNothing);

      // Enter on a blank title explains why, inside the sheet rather than
      // in a snackbar hidden beneath it, keeps the keyboard up, and adds no
      // empty line.
      await tester.enterText(getTitle(), '   \n');
      await tester.pump();
      expect(tester.widget<TextField>(getTitle()).controller!.text, '   ');
      expect(
        find.descendant(
          of: find.byType(CaptureSheet),
          matching: find.text('Enter something to capture'),
        ),
        findsOneWidget,
      );
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.widget<TextField>(getTitle()).focusNode!.hasFocus, true);
      expect(items.attempts, isEmpty);
      expect(sessionsCreated, 0);

      // Typing a title clears the error and enables saving.
      await tester.enterText(getTitle(), 'Call Mom');
      await tester.pump();
      expect(find.text('Enter something to capture'), findsNothing);
      await tester.tap(find.text('Add to inbox'));
      await tester.pumpAndSettle();
      expect(captured!.title, 'Call Mom');
    },
  );

  testWidgets('microphone starts lazily and receives results and stop status', (
    tester,
  ) async {
    await openCapture(tester);
    await tester.tap(find.byTooltip('Dictate'));
    await tester.pumpAndSettle();
    expect(dictation.starts, 1);
    expect(sessionsCreated, 1);
    dictation.onText!('Call the dentist');
    await tester.pump();
    expect(
      tester.widget<TextField>(getTitle()).controller!.text,
      'Call the dentist',
    );
    expect(find.byTooltip('Stop dictation'), findsOneWidget);
    dictation.onStopped!();
    await tester.pump();
    expect(find.byTooltip('Dictate'), findsOneWidget);
    await tester.tap(find.byTooltip('Dictate'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Stop dictation'));
    await tester.pumpAndSettle();
    expect(dictation.stops, 1);
    expect(dictation.starts, 2);
    expect(sessionsCreated, 1);
  });

  for (final throws in [false, true]) {
    testWidgets('unavailable speech (throws: $throws) still permits typing', (
      tester,
    ) async {
      dictation.available = false;
      dictation.failStart = throws;
      await openCapture(tester, initialText: 'Typed draft');
      await tester.tap(find.byTooltip('Dictate'));
      await tester.pumpAndSettle();
      expect(
        find.text('Dictation is unavailable. You can still type your capture.'),
        findsOneWidget,
      );
      expect(
        tester.widget<TextField>(getTitle()).controller!.text,
        'Typed draft',
      );
      await tester.tap(find.text('Add to inbox'));
      await tester.pumpAndSettle();
      expect(captured!.title, 'Typed draft');
      expect(tester.takeException(), null);
    });
  }

  testWidgets('repeated microphone taps cannot overlap a pending start', (
    tester,
  ) async {
    dictation.startGate = Completer<bool>();
    await openCapture(tester);
    final start = tester.widget<IconButton>(iconButton('Dictate')).onPressed!;
    start();
    start();
    await tester.pump();
    expect(dictation.starts, 1);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      null,
    );
    dictation.startGate!.complete(true);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Stop dictation'), findsOneWidget);
  });

  testWidgets(
    'closing during speech startup ignores late results and failures',
    (tester) async {
      dictation.startGate = Completer<bool>();
      await openCapture(tester);
      await tester.tap(find.byTooltip('Dictate'));
      await tester.pump();
      await tester.tap(find.byTooltip('Cancel'));
      await tester.pumpAndSettle();
      dictation.onText!('Late result');
      dictation.onStopped!();
      dictation.onError!();
      dictation.startGate!.completeError(
        StateError('late initialization error'),
      );
      await tester.pumpAndSettle();
      expect(dictation.cancels, 1);
      expect(tester.takeException(), null);
      expect(find.byType(CaptureSheet), findsNothing);
      expect(items.attempts, isEmpty);
    },
  );

  testWidgets(
    'saving stops speech and late recognition cannot change the draft',
    (tester) async {
      items.gate = Completer<void>();
      dictation.failCancel = true;
      await openCapture(tester);
      await tester.tap(find.byTooltip('Dictate'));
      await tester.pumpAndSettle();
      dictation.onText!('Original speech');
      await tester.pump();
      await tester.tap(find.text('Add to inbox'));
      await tester.pump();
      dictation.onText!('Late speech');
      dictation.onError!();
      await tester.pump();
      expect(items.attempts.single.title, 'Original speech');
      expect(
        tester.widget<TextField>(getTitle()).controller!.text,
        'Original speech',
      );
      expect(dictation.cancels, 1);
      items.gate!.complete();
      await tester.pumpAndSettle();
      expect(captured!.title, 'Original speech');
      expect(tester.takeException(), null);
    },
  );

  testWidgets('forced disposal during a write never accesses a disposed ref', (
    tester,
  ) async {
    items.gate = Completer<void>();
    await openCapture(tester, initialText: 'Persist this');
    await tester.tap(find.text('Add to inbox'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    items.gate!.complete();
    await tester.pumpAndSettle();
    expect((await items.allActive()).single.title, 'Persist this');
    expect(tester.takeException(), null);
  });

  testWidgets('idle capture can still be dismissed by tapping outside', (
    tester,
  ) async {
    await openCapture(tester);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byType(CaptureSheet), findsNothing);
    expect(captured, null);
    expect(items.attempts, isEmpty);
  });

  testWidgets(
    'Add & continue saves distinct items, clears fields and refocuses',
    (tester) async {
      await openCapture(tester, initialText: '  First thought  ');
      await tester.enterText(getNotes(), '  First note  ');
      await tester.tap(find.text('Add & continue'));
      await tester.pumpAndSettle();
      expect(find.byType(CaptureSheet), findsOneWidget);
      expect(tester.widget<TextField>(getTitle()).controller!.text, isEmpty);
      expect(tester.widget<TextField>(getNotes()).controller!.text, isEmpty);
      expect(tester.widget<TextField>(getTitle()).focusNode!.hasFocus, true);
      expect(find.text('1 item added to inbox'), findsOneWidget);
      expect(captured, null);
      expect(sessionsCreated, 0);

      await tester.enterText(getTitle(), 'Second thought');
      await tester.pump();
      await tester.tap(find.text('Add & continue'));
      await tester.pumpAndSettle();
      expect(find.text('2 items added to inbox'), findsOneWidget);
      await tester.enterText(getTitle(), 'Final thought');
      await tester.pump();
      await tester.tap(find.text('Add to inbox'));
      await tester.pumpAndSettle();
      expect(find.byType(CaptureSheet), findsNothing);
      expect(items.attempts.map((item) => item.title), [
        'First thought',
        'Second thought',
        'Final thought',
      ]);
      expect(items.attempts.map((item) => item.id).toSet(), hasLength(3));
      expect(items.attempts.first.notes, 'First note');
      expect(items.attempts[1].notes, null);
      expect(items.attempts.last.notes, null);
      expect(await items.allActive(), hasLength(3));
      expect(captured!.id, items.attempts.last.id);
    },
  );

  testWidgets(
    'continuation and terminal saves cannot overlap or dismiss a pending write',
    (tester) async {
      items.gate = Completer<void>();
      await openCapture(tester, initialText: 'Save once');
      final addMore = tester
          .widget<OutlinedButton>(find.byType(OutlinedButton))
          .onPressed!;
      final finish = tester
          .widget<FilledButton>(find.byType(FilledButton))
          .onPressed!;
      addMore();
      addMore();
      finish();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pump();
      expect(items.attempts, hasLength(1));
      expect(
        tester.widget<TextField>(getTitle()).controller!.text,
        'Save once',
      );
      expect(
        tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
        null,
      );
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        null,
      );
      expect(tester.widget<IconButton>(iconButton('Cancel')).onPressed, null);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.tapAt(const Offset(10, 10));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CaptureSheet), findsOneWidget);
      items.gate!.complete();
      await tester.pumpAndSettle();
      expect(await items.allActive(), hasLength(1));
      expect(tester.widget<TextField>(getTitle()).controller!.text, isEmpty);
      expect(find.text('1 item added to inbox'), findsOneWidget);
      expect(find.byType(CaptureSheet), findsOneWidget);
      await tester.tap(find.byTooltip('Done'));
      await tester.pumpAndSettle();
      expect(captured!.id, items.attempts.single.id);
    },
  );

  testWidgets(
    'failed continuation preserves the draft and count, then retry succeeds',
    (tester) async {
      await openCapture(tester, initialText: 'Already saved');
      await tester.tap(find.text('Add & continue'));
      await tester.pumpAndSettle();
      items.fail = true;
      await tester.enterText(getTitle(), 'Keep this draft');
      await tester.enterText(getNotes(), 'Keep these notes');
      await tester.tap(find.text('Add & continue'));
      await tester.pumpAndSettle();
      expect(
        find.text("Couldn't save your changes. Please try again."),
        findsOneWidget,
      );
      expect(
        tester.widget<TextField>(getTitle()).controller!.text,
        'Keep this draft',
      );
      expect(
        tester.widget<TextField>(getNotes()).controller!.text,
        'Keep these notes',
      );
      expect(find.text('1 item added to inbox'), findsOneWidget);
      expect(await items.allActive(), hasLength(1));
      items.fail = false;
      await tester.tap(find.text('Add & continue'));
      await tester.pumpAndSettle();
      expect(find.text('2 items added to inbox'), findsOneWidget);
      expect(
        find.text("Couldn't save your changes. Please try again."),
        findsNothing,
      );
      expect(tester.widget<TextField>(getTitle()).controller!.text, isEmpty);
      expect(await items.allActive(), hasLength(2));
      await tester.tap(find.byTooltip('Done'));
      await tester.pumpAndSettle();
    },
  );

  for (final dismissal in ['close', 'back', 'barrier']) {
    testWidgets(
      'continued captures survive $dismissal and return the last saved item',
      (tester) async {
        await openCapture(tester, initialText: 'Persist this');
        await tester.tap(find.text('Add & continue'));
        await tester.pumpAndSettle();
        await tester.enterText(getTitle(), 'Unsaved draft');
        switch (dismissal) {
          case 'close':
            await tester.tap(find.byTooltip('Done'));
          case 'back':
            await tester.binding.handlePopRoute();
          case 'barrier':
            await tester.tapAt(const Offset(10, 10));
        }
        await tester.pumpAndSettle();
        expect(find.byType(CaptureSheet), findsNothing);
        expect((await items.allActive()).single.title, 'Persist this');
        expect(captured!.id, items.attempts.single.id);
      },
    );
  }

  testWidgets('empty continuation preserves notes and does not save', (
    tester,
  ) async {
    await openCapture(tester, initialText: '   ');
    await tester.enterText(getNotes(), 'Note without a title');
    await tester.pump();
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );
    await tester.tap(find.text('Add & continue'));
    await tester.pump();
    await tester.enterText(getTitle(), '   \n');
    await tester.pump();
    expect(items.attempts, isEmpty);
    expect(
      tester.widget<TextField>(getNotes()).controller!.text,
      'Note without a title',
    );
    expect(find.text('Enter something to capture'), findsOneWidget);
    await tester.tap(find.byTooltip('Cancel'));
    await tester.pumpAndSettle();
    // The typed notes are not thrown away without confirmation.
    expect(find.text('Discard this capture?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(captured, null);
  });

  testWidgets(
    'late speech cannot overwrite the next draft, and cleanup precedes restart',
    (tester) async {
      dictation.cancelGate = Completer<void>();
      await openCapture(tester);
      await tester.tap(find.byTooltip('Dictate'));
      await tester.pumpAndSettle();
      final oldText = dictation.onText!;
      final oldStopped = dictation.onStopped!;
      final oldError = dictation.onError!;
      oldText('First voice capture');
      await tester.pump();
      await tester.tap(find.text('Add & continue'));
      await tester.pumpAndSettle();
      await tester.enterText(getTitle(), 'Next typed draft');
      oldText('Late old recognition');
      oldError();
      await tester.pump();
      expect(
        tester.widget<TextField>(getTitle()).controller!.text,
        'Next typed draft',
      );
      expect(
        find.text('Dictation is unavailable. You can still type your capture.'),
        findsNothing,
      );
      await tester.tap(find.byTooltip('Dictate'));
      await tester.pump();
      expect(dictation.starts, 1);
      expect(sessionsCreated, 1);
      dictation.cancelGate!.complete();
      await tester.pumpAndSettle();
      expect(dictation.starts, 2);
      expect(sessionsCreated, 2);
      oldStopped();
      oldError();
      oldText('Still stale');
      await tester.pump();
      expect(find.byTooltip('Stop dictation'), findsOneWidget);
      expect(
        tester.widget<TextField>(getTitle()).controller!.text,
        'Next typed draft',
      );
      dictation.onText!('New voice capture');
      await tester.tap(find.text('Add to inbox'));
      await tester.pumpAndSettle();
      expect(items.attempts.map((item) => item.title), [
        'First voice capture',
        'Next typed draft New voice capture',
      ]);
      expect(tester.takeException(), null);
    },
  );

  testWidgets(
    'Android capture actions clear navigation and follow the keyboard',
    (tester) async {
      final view = tester.view;
      view.devicePixelRatio = 1;
      view.physicalSize = const Size(390, 844);
      view.viewPadding = const FakeViewPadding(top: 48, bottom: 48);
      view.padding = view.viewPadding;
      addTearDown(view.resetDevicePixelRatio);
      addTearDown(view.resetPhysicalSize);
      addTearDown(view.resetViewPadding);
      addTearDown(view.resetPadding);
      addTearDown(view.resetViewInsets);
      await openCapture(tester, initialText: 'Idea');
      final submit = find.byType(FilledButton);
      final restingBottom = tester.getBottomLeft(submit).dy;
      expect(restingBottom, lessThanOrEqualTo(844 - 48));

      view.padding = const FakeViewPadding(top: 48);
      view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(submit).dy, restingBottom + 48 - 300);
      view.resetViewInsets();
      view.padding = view.viewPadding;
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(submit).dy, restingBottom);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(items.attempts.single.title, 'Idea');
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('capture actions share widths and heights when labels fit', (
    tester,
  ) async {
    await openCapture(tester);
    final more = tester.getRect(find.byType(OutlinedButton));
    final finish = tester.getRect(find.byType(FilledButton));
    expect(more.top, finish.top);
    expect(more.size, finish.size);
    expect(finish.left - more.right, 12);
    expect(more.height, greaterThanOrEqualTo(48));
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets(
      'Add & continue remains usable in $locale at 3x with the keyboard open',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetViewInsets);
        await openCapture(
          tester,
          initialText: 'First idea',
          locale: locale,
          textScaler: const TextScaler.linear(3),
        );
        final l10n = AppLocalizations.of(
          tester.element(find.byType(CaptureSheet)),
        );
        final more = find.widgetWithText(
          OutlinedButton,
          l10n.captureAddContinue,
        );
        final finish = find.widgetWithText(FilledButton, l10n.captureSubmit);
        await tester.ensureVisible(more);
        await tester.pumpAndSettle();
        final moreRect = tester.getRect(more);
        final finishRect = tester.getRect(finish);
        expect(moreRect.width, finishRect.width);
        expect(moreRect.bottom, lessThan(finishRect.top));
        await tester.tap(more);
        await tester.pumpAndSettle();
        expect(find.text(l10n.captureAddedCount(1)), findsOneWidget);
        expect(tester.widget<TextField>(getTitle()).focusNode!.hasFocus, true);
        await tester.enterText(getTitle(), 'Second idea');
        await tester.pumpAndSettle();
        await tester.ensureVisible(finish);
        await tester.pumpAndSettle();
        await tester.tap(finish);
        await tester.pumpAndSettle();
        expect(items.attempts.map((item) => item.title), [
          'First idea',
          'Second idea',
        ]);
        expect(tester.takeException(), null);
      },
    );
  }

  testWidgets('save and speech errors stay usable with the keyboard open', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 640);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    items.fail = true;
    dictation.available = false;
    await openCapture(tester, initialText: 'Keep the draft');
    await tester.tap(find.byTooltip('Dictate'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add to inbox'));
    await tester.tap(find.text('Add to inbox'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), null);
    expect(
      find.text("Couldn't save your changes. Please try again."),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Add to inbox'));
    items.fail = false;
    await tester.tap(find.text('Add to inbox'));
    await tester.pumpAndSettle();
    expect(captured!.title, 'Keep the draft');
    expect(tester.takeException(), null);
  });

  group('quick-capture parsing (ADR 0007)', () {
    setUp(() async {
      final c = env.container();
      await c
          .read(contextRepositoryProvider)
          .upsert(
            const GtdContext(
              id: 'c-phone',
              name: '@phone',
              icon: 'phone',
              color: 0,
            ),
          );
      await c
          .read(projectRepositoryProvider)
          .upsert(
            Project(
              id: 'p-garage',
              title: 'Clean the garage',
              status: ProjectStatus.active,
              createdAt: env.clock.now(),
              updatedAt: env.clock.now(),
            ),
          );
    });

    testWidgets('shows what was recognized and saves it on the Inbox Item', (
      tester,
    ) async {
      await openCapture(tester);
      expect(
        find.textContaining('Tip: add @context, #project'),
        findsOneWidget,
      );
      await tester.enterText(getTitle(), 'Call Bob @phone #garage due friday');
      await tester.pumpAndSettle();
      expect(find.text('@phone'), findsOneWidget);
      expect(find.text('Project: Clean the garage'), findsOneWidget);
      expect(find.text('Due Fri, May 15'), findsOneWidget);
      expect(find.textContaining('Tip:'), findsNothing);

      await tester.tap(find.text('Add to inbox'));
      await tester.pumpAndSettle();
      expect(captured!.title, 'Call Bob');
      expect(captured!.status, ItemStatus.inbox);
      expect(captured!.contextId, 'c-phone');
      expect(captured!.projectId, 'p-garage');
      expect(captured!.dueAt, DateTime(2026, 5, 15));
      expect(captured!.dueIsDate, isTrue);
      expect(captured!.deferUntil, isNull);
    });

    testWidgets('"Keep as text" undoes a recognition', (tester) async {
      await openCapture(tester);
      await tester.enterText(getTitle(), 'Plan friday standup');
      await tester.pumpAndSettle();
      expect(find.text('Starts Fri, May 15'), findsOneWidget);

      await tester.tap(find.byTooltip('Keep as text'));
      await tester.pumpAndSettle();
      expect(find.text('Starts Fri, May 15'), findsNothing);

      // Still kept as text while the user keeps typing.
      await tester.enterText(getTitle(), 'Plan friday standup notes');
      await tester.pumpAndSettle();
      expect(find.byType(InputChip), findsNothing);

      await tester.tap(find.text('Add to inbox'));
      await tester.pumpAndSettle();
      expect(captured!.title, 'Plan friday standup notes');
      expect(captured!.deferUntil, isNull);
    });

    testWidgets('+tag shows a chip and saves the tag', (tester) async {
      final tags = TagRepository(env.db);
      await tags.upsert(
        const Tag(id: 't-alice', name: 'Alice', isPerson: true),
        createdAt: DateTime(2026, 5, 1),
      );
      await openCapture(tester);
      await tester.enterText(getTitle(), 'Ask about budget +alice +garden');
      await tester.pumpAndSettle();
      expect(find.widgetWithText(InputChip, 'Alice'), findsOneWidget);
      expect(find.widgetWithText(InputChip, 'New tag: garden'), findsOneWidget);

      await tester.tap(find.text('Add to inbox'));
      await tester.pumpAndSettle();
      expect(captured!.title, 'Ask about budget');
      final all = await tags.all();
      expect(all.map((t) => t.name), ['Alice', 'garden']);
      expect((await tags.tagIdsFor(captured!.id)).toSet(), {
        for (final t in all) t.id,
      });
    });

    testWidgets('dates are not parsed in other languages', (tester) async {
      await openCapture(tester, locale: const Locale('de'));
      await tester.enterText(getTitle(), 'Bob anrufen tomorrow @phone');
      await tester.pumpAndSettle();
      expect(find.byType(InputChip), findsOneWidget);
      await tester.ensureVisible(find.text('In den Posteingang'));
      await tester.tap(find.text('In den Posteingang'));
      await tester.pumpAndSettle();
      expect(captured!.title, 'Bob anrufen tomorrow');
      expect(captured!.contextId, 'c-phone');
      expect(captured!.deferUntil, isNull);
    });
  });

  group('a time beside the date', () {
    Future<Item> save(WidgetTester tester, String button) async {
      await tester.ensureVisible(find.text(button));
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      return (await items.getById(captured!.id))!;
    }

    testWidgets('shows on the chip and is saved as a start in the Inbox', (
      tester,
    ) async {
      await openCapture(tester);
      await tester.enterText(getTitle(), 'Call Bob Monday at 9am');
      await tester.pumpAndSettle();
      expect(
        find.textContaining(RegExp(r'^Starts Mon, May 18,? 9:00\sAM$')),
        findsOneWidget,
      );
      final item = await save(tester, 'Add to inbox');
      expect(item.title, 'Call Bob');
      expect(item.status, ItemStatus.inbox);
      expect(item.deferUntil, DateTime(2026, 5, 18, 9));
      expect(item.dueAt, isNull);
      expect(env.scheduler.scheduled.map((r) => r.at), [
        DateTime(2026, 5, 18, 9),
      ]);
    });

    testWidgets('a due time reminds then', (tester) async {
      await openCapture(tester);
      await tester.enterText(getTitle(), 'Pay rent due tomorrow at 6pm');
      await tester.pumpAndSettle();
      expect(
        find.textContaining(RegExp(r'^Due Fri, May 15,? 6:00\sPM$')),
        findsOneWidget,
      );
      final item = await save(tester, 'Add to inbox');
      expect(item.status, ItemStatus.inbox);
      expect(item.dueAt, DateTime(2026, 5, 15, 18));
      expect(
        env.scheduler.scheduled.map((r) => r.at),
        contains(DateTime(2026, 5, 15, 18)),
      );
    });

    testWidgets('a time already past today saves without a reminder', (
      tester,
    ) async {
      await openCapture(tester);
      await tester.enterText(getTitle(), 'Call Bob today at 8am');
      await tester.pumpAndSettle();
      final item = await save(tester, 'Add to inbox');
      expect(item.deferUntil, DateTime(2026, 5, 14, 8));
      expect(item.status, ItemStatus.inbox);
      expect(env.scheduler.scheduled, isEmpty);
    });

    testWidgets('follows the 24-hour setting, midnight included', (
      tester,
    ) async {
      tester.platformDispatcher.alwaysUse24HourFormatTestValue = true;
      // MediaQuery does not listen to this value, so make it look again.
      tester.binding.handleMetricsChanged();
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await openCapture(tester);
      await tester.enterText(getTitle(), 'Call Bob Monday at 6pm');
      await tester.pumpAndSettle();
      expect(
        find.textContaining(RegExp(r'^Starts Mon, May 18,? 18:00$')),
        findsOneWidget,
      );
      await tester.enterText(getTitle(), 'Call Bob Monday at 12am');
      await tester.pumpAndSettle();
      expect(
        find.textContaining(RegExp(r'^Starts Mon, May 18,? 00:00$')),
        findsOneWidget,
      );
    });

    testWidgets('Keep as text puts back every word', (tester) async {
      await openCapture(tester);
      await tester.enterText(getTitle(), 'Call Bob Monday at 9am');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Keep as text'));
      await tester.pumpAndSettle();
      expect(find.byType(InputChip), findsNothing);
      final item = await save(tester, 'Add to inbox');
      expect(item.title, 'Call Bob Monday at 9am');
      expect(item.deferUntil, isNull);
      expect(item.dueAt, isNull);
    });

    testWidgets('reads Spanish, and fits at large text', (tester) async {
      tester.view.physicalSize = const Size(320, 640) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.alwaysUse24HourFormatTestValue = true;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await openCapture(
        tester,
        locale: const Locale('es'),
        textScaler: const TextScaler.linear(2),
      );
      await tester.enterText(
        getTitle(),
        'Llamar a Ana el lunes a las 9 de la noche',
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining(RegExp(r'lun, 18 may,? 21:00$')), findsOneWidget);
    });

    testWidgets('each line of a brain dump has its own', (tester) async {
      await openCapture(tester);
      await tester.enterText(
        getTitle(),
        'Call Bob Monday at 9am\nPay rent due tomorrow\nMeet Ana at 3pm Friday',
      );
      await tester.pump();
      await tester.tap(find.text('Add 3 to inbox'));
      await tester.pumpAndSettle();
      expect(
        items.attempts.map((i) => (i.title, i.deferUntil, i.dueAt, i.dueIsDate)),
        [
          ('Call Bob', DateTime(2026, 5, 18, 9), null, false),
          ('Pay rent', null, DateTime(2026, 5, 15), true),
          ('Meet Ana', DateTime(2026, 5, 15, 15), null, false),
        ],
      );
    });
  });

  group('date chips follow the app clock', () {
    setUp(() async {
      await env.dispose();
      env = await TestEnv.create(now: DateTime(2031, 3, 3, 9));
      items = ControlledItemRepository(env.db, env.clock);
    });

    testWidgets('omit the year for dates in the app clock year', (
      tester,
    ) async {
      await openCapture(tester);
      await tester.enterText(getTitle(), 'Plan standup tomorrow');
      await tester.pumpAndSettle();
      expect(find.text('Starts Tue, Mar 4'), findsOneWidget);
    });
  });

  group('discard guard', () {
    Finder sheetTitle() => find.text('Brain dump');

    testWidgets(
      'an empty sheet closes at once from the close button and barrier',
      (tester) async {
        await openCapture(tester);
        await tester.tap(find.byTooltip('Cancel'));
        await tester.pumpAndSettle();
        expect(sheetTitle(), findsNothing);
        expect(find.text('Discard this capture?'), findsNothing);

        await tester.tap(find.text('Open capture'));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(10, 10)); // scrim above the sheet
        await tester.pumpAndSettle();
        expect(sheetTitle(), findsNothing);
        expect(find.text('Discard this capture?'), findsNothing);
      },
    );

    testWidgets(
      'typed text asks first; Keep editing keeps the sheet and text',
      (tester) async {
        await openCapture(tester);
        await tester.enterText(getTitle(), 'Precious idea');
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Cancel'));
        await tester.pumpAndSettle();
        expect(find.text('Discard this capture?'), findsOneWidget);

        await tester.tap(find.text('Keep editing'));
        await tester.pumpAndSettle();
        expect(find.text('Discard this capture?'), findsNothing);
        expect(sheetTitle(), findsOneWidget);
        expect(
          tester.widget<TextField>(getTitle()).controller!.text,
          'Precious idea',
        );
      },
    );

    testWidgets('barrier tap and system back go through the same prompt', (
      tester,
    ) async {
      await openCapture(tester);
      await tester.enterText(getNotes(), 'Only notes typed');
      await tester.pumpAndSettle();

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('Discard this capture?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(sheetTitle(), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Discard this capture?'), findsOneWidget);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(sheetTitle(), findsNothing);
      expect(items.attempts, isEmpty);
      expect(captured, isNull);
    });

    testWidgets('a saved sheet closes without asking', (tester) async {
      await openCapture(tester);
      await tester.enterText(getTitle(), 'Saved idea');
      await tester.pump();
      await tester.tap(find.text('Add to inbox'));
      await tester.pumpAndSettle();
      expect(find.text('Discard this capture?'), findsNothing);
      expect(captured!.title, 'Saved idea');
    });
  });

  group('brain dump', () {
    testWidgets('one line keeps the single-item sheet unchanged', (
      tester,
    ) async {
      await openCapture(tester, initialText: 'Call mom');
      expect(find.text('Add to inbox'), findsOneWidget);
      expect(find.textContaining('one per line'), findsNothing);
      expect(find.text('Notes are added to each item'), findsNothing);
      final field = tester.widget<TextField>(getTitle());
      expect(field.textInputAction, TextInputAction.newline);
      expect(field.maxLines, greaterThan(1));
      await tester.tap(find.text('Add to inbox'));
      await tester.pumpAndSettle();
      expect(items.attempts.single.title, 'Call mom');
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets(
      'each line becomes an Item with its own details; Undo removes them',
      (tester) async {
        await openCapture(tester);
        await tester.enterText(
          getTitle(),
          'Call mom\n\n  Pay rent due tomorrow \nWater plants +home\n',
        );
        await tester.enterText(getNotes(), 'From the morning dump');
        await tester.pump();
        expect(find.text('3 items, one per line'), findsOneWidget);
        expect(find.text('Add 3 to inbox'), findsOneWidget);
        expect(find.text('Notes are added to each item'), findsOneWidget);

        await tester.tap(find.text('Add 3 to inbox'));
        await tester.pumpAndSettle();
        expect(find.byType(CaptureSheet), findsNothing);
        expect(items.attempts.map((i) => i.title), [
          'Call mom',
          'Pay rent',
          'Water plants',
        ]);
        expect(items.attempts.map((i) => i.dueAt != null), [
          false,
          true,
          false,
        ]);
        expect(items.attempts.map((i) => i.notes).toSet(), {
          'From the morning dump',
        });
        final tags = TagRepository(env.db);
        expect(await tags.tagIdsFor(items.attempts.first.id), isEmpty);
        expect(await tags.tagIdsFor(items.attempts.last.id), hasLength(1));
        expect(await items.allActive(), hasLength(3));
        expect(captured!.id, items.attempts.last.id);

        expect(find.text('3 items added to inbox'), findsOneWidget);
        await tester.tap(find.text('Undo'));
        await tester.pumpAndSettle();
        expect(await items.allActive(), isEmpty);
        expect(tester.takeException(), null);
      },
    );

    testWidgets('Keep as one joins the lines into a single Item', (
      tester,
    ) async {
      await openCapture(tester);
      await tester.enterText(getTitle(), 'Buy milk\neggs\nbread');
      await tester.pump();
      await tester.tap(find.text('Keep as one'));
      await tester.pump();
      expect(
        tester.widget<TextField>(getTitle()).controller!.text,
        'Buy milk, eggs, bread',
      );
      expect(find.textContaining('one per line'), findsNothing);
      // Just chosen: no offer to split it straight back.
      expect(find.textContaining('Split at commas'), findsNothing);
      expect(find.text('Add to inbox'), findsOneWidget);
      await tester.tap(find.text('Add to inbox'));
      await tester.pumpAndSettle();
      expect(items.attempts.single.title, 'Buy milk, eggs, bread');
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('commas only suggest a split; Split puts parts on lines', (
      tester,
    ) async {
      await openCapture(tester);
      await tester.enterText(getTitle(), 'Call mom, dentist, renew passport');
      await tester.pump();
      expect(find.text('Split at commas into 3?'), findsOneWidget);
      expect(find.text('Add to inbox'), findsOneWidget);

      await tester.tap(find.text('Split'));
      await tester.pump();
      expect(
        tester.widget<TextField>(getTitle()).controller!.text,
        'Call mom\ndentist\nrenew passport',
      );
      expect(find.text('3 items, one per line'), findsOneWidget);
      expect(find.text('Add 3 to inbox'), findsOneWidget);
      expect(tester.widget<TextField>(getTitle()).focusNode!.hasFocus, true);
    });

    testWidgets('a task with commas is saved as one Item unless split', (
      tester,
    ) async {
      await openCapture(tester, initialText: 'Buy milk, eggs, bread');
      await tester.tap(find.text('Add to inbox'));
      await tester.pumpAndSettle();
      expect(items.attempts.single.title, 'Buy milk, eggs, bread');
    });

    testWidgets(
      'Add & continue saves every line and offers Undo in the sheet',
      (tester) async {
        await openCapture(tester);
        await tester.enterText(getTitle(), 'First\nSecond');
        await tester.pump();
        await tester.tap(find.text('Add & continue'));
        await tester.pumpAndSettle();
        expect(find.byType(CaptureSheet), findsOneWidget);
        expect(tester.widget<TextField>(getTitle()).controller!.text, isEmpty);
        expect(find.text('2 items added to inbox'), findsOneWidget);
        expect(await items.allActive(), hasLength(2));

        await tester.tap(find.text('Undo'));
        await tester.pumpAndSettle();
        expect(await items.allActive(), isEmpty);
        expect(find.text('2 items added to inbox'), findsNothing);
        expect(find.byTooltip('Cancel'), findsOneWidget);

        await tester.enterText(getTitle(), 'Third');
        await tester.pump();
        await tester.tap(find.text('Add & continue'));
        await tester.pumpAndSettle();
        // A single Item is not offered an inline Undo.
        expect(find.text('1 item added to inbox'), findsOneWidget);
        expect(find.text('Undo'), findsNothing);
        await tester.tap(find.byTooltip('Done'));
        await tester.pumpAndSettle();
        expect((await items.allActive()).single.title, 'Third');
        expect(captured!.title, 'Third');
      },
    );

    testWidgets('a failed save keeps only the lines not yet saved', (
      tester,
    ) async {
      items.failAt = 2;
      await openCapture(tester, initialText: 'One\nTwo\nThree');
      await tester.tap(find.text('Add 3 to inbox'));
      await tester.pumpAndSettle();
      expect(
        find.text("Couldn't save your changes. Please try again."),
        findsOneWidget,
      );
      expect(
        tester.widget<TextField>(getTitle()).controller!.text,
        'Two\nThree',
      );
      expect(find.text('1 item added to inbox'), findsOneWidget);

      items.failAt = null;
      await tester.tap(find.text('Add 2 to inbox'));
      await tester.pumpAndSettle();
      final saved = await items.allActive();
      expect(saved, hasLength(3));
      expect(saved.map((i) => i.title).toSet(), {'One', 'Two', 'Three'});
    });

    testWidgets('⌘↩ saves; a repeated recognition shows one chip', (
      tester,
    ) async {
      await openCapture(tester);
      await tester.enterText(getTitle(), 'Water plants +home\nSweep +home');
      await tester.pump();
      expect(find.byType(InputChip), findsOneWidget);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      expect(items.attempts.map((i) => i.title), ['Water plants', 'Sweep']);
    });

    for (final locale in const [Locale('de'), Locale('ru'), Locale('ja')]) {
      testWidgets('notice and actions stay usable in $locale at 3x', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await openCapture(
          tester,
          initialText: 'Eins\nZwei\nDrei\nVier\nFünf\nSechs\nSieben\nAcht',
          locale: locale,
          textScaler: const TextScaler.linear(3),
        );
        expect(tester.takeException(), null);
        final l10n = AppLocalizations.of(
          tester.element(find.byType(CaptureSheet)),
        );
        expect(find.text(l10n.captureSplitNotice(8)), findsOneWidget);
        expect(find.text(l10n.captureSubmitCount(8)), findsOneWidget);
        final keep = find.text(l10n.captureKeepAsOne);
        await tester.ensureVisible(keep);
        await tester.pumpAndSettle();
        await tester.tap(keep);
        await tester.pumpAndSettle();
        expect(find.text(l10n.captureSplitNotice(8)), findsNothing);
        expect(tester.takeException(), null);
      });
    }
  });

  group('external capture page', () {
    Future<void> openPage(WidgetTester tester, String text) async {
      await pumpApp(
        tester,
        _CapturePageHost(initialText: text),
        env: env,
        extraOverrides: [itemRepositoryProvider.overrideWithValue(items)],
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a brain dump shows only its Undo snackbar on close', (
      tester,
    ) async {
      await openPage(tester, 'One\nTwo');
      await tester.tap(find.text('Add 2 to inbox'));
      await tester.pumpAndSettle();
      expect(find.byType(CaptureSheet), findsNothing);
      expect(find.text('2 items added to inbox'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      // No session summary queued behind the Undo snackbar.
      expect(find.byType(SnackBar), findsNothing);
      expect(await items.allActive(), isEmpty);
    });

    testWidgets('a single capture still gets the session summary', (
      tester,
    ) async {
      await openPage(tester, 'One');
      await tester.tap(find.text('Add to inbox'));
      await tester.pumpAndSettle();
      expect(find.text('1 item added to inbox'), findsOneWidget);
      expect(find.text('Undo'), findsNothing);
    });
  });

  testWidgets('dictation appends to text typed before it started', (
    tester,
  ) async {
    await openCapture(tester);
    await tester.enterText(getTitle(), 'Call');
    await tester.tap(find.byTooltip('Dictate'));
    await tester.pumpAndSettle();

    dictation.onText!('the dentist');
    await tester.pump();
    expect(
      tester.widget<TextField>(getTitle()).controller!.text,
      'Call the dentist',
    );
    // Transcripts are cumulative within a session: it replaces only the
    // dictated part, never the prefix.
    dictation.onText!('the dentist tomorrow');
    await tester.pump();
    expect(
      tester.widget<TextField>(getTitle()).controller!.text,
      'Call the dentist tomorrow',
    );
  });

  test('appendDictation spaces only when needed', () {
    expect(appendDictation('', 'hello'), 'hello');
    expect(appendDictation('Call', 'hello'), 'Call hello');
    expect(appendDictation('Call ', 'hello'), 'Call hello');
    expect(appendDictation('Call\n', 'hello'), 'Call\nhello');
  });
}

/// Hosts [CapturePage] the way the router does: a page over the Inbox.
class _CapturePageHost extends StatefulWidget {
  const _CapturePageHost({required this.initialText});

  final String initialText;

  @override
  State<_CapturePageHost> createState() => _CapturePageHostState();
}

class _CapturePageHostState extends State<_CapturePageHost> {
  late List<Page<Object?>> _pages = [
    const MaterialPage(child: Scaffold(body: Text('Inbox'))),
    CapturePage(initialText: widget.initialText),
  ];

  @override
  Widget build(BuildContext context) => Navigator(
    pages: _pages,
    onDidRemovePage: (page) =>
        setState(() => _pages = [..._pages]..remove(page)),
  );
}

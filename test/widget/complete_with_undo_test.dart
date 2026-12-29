import 'dart:async';

import 'package:cleartray/core/haptic_feedback.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/recurrence/successor_id.dart';
import 'package:cleartray/features/common/complete_circle.dart';
import 'package:cleartray/features/common/complete_with_undo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// A minimal host: a button that runs [completeWithUndo] for [itemId].
class _Host extends ConsumerWidget {
  const _Host(this.itemIds);
  final List<String> itemIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => itemIds.length == 1
              ? completeWithUndo(context, ref, itemIds.single)
              : completeManyWithUndo(context, ref, itemIds),
          child: const Text('Done'),
        ),
      ),
    );
  }
}

class _BrokenScheduler extends FakeNotificationScheduler {
  @override
  Future<List<PendingNotification>> getPendingNotifications() =>
      throw StateError('plugin boom');

  @override
  Future<void> cancel(int id) => throw StateError('plugin boom');
}

void main() {
  late TestEnv env;
  late ItemRepository items;
  late ProjectRepository projects;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 9));
    items = ItemRepository(env.db, env.clock);
    projects = ProjectRepository(env.db);
  });
  tearDown(() => env.dispose());

  /// Drains the SnackBar's auto-dismiss timer so none is left pending at
  /// teardown (which `testWidgets` flags as a failure).
  Future<void> drainSnackBar(WidgetTester tester) =>
      tester.pumpAndSettle(const Duration(seconds: 5));

  testWidgets('completes the item and shows an Undo snackbar', (tester) async {
    await items.upsert(anItem(id: 'a', status: ItemStatus.nextAction));
    await pumpApp(tester, const _Host(['a']), env: env);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle(); // async completion + snackbar fully in

    expect((await items.getById('a'))!.status, ItemStatus.done);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    await drainSnackBar(tester);
  });

  testWidgets(
    'names the step a sequential project moves on to, without the what-next sheet',
    (tester) async {
      final now = env.clock.now();
      await ProjectRepository(env.db).upsert(
        Project(
          id: 'p',
          title: 'Garage',
          status: ProjectStatus.active,
          sequential: true,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await items.upsert(
        anItem(id: 'a', status: ItemStatus.nextAction, projectId: 'p'),
      );
      await items.upsert(
        anItem(
          id: 'b',
          title: 'Sweep the floor',
          status: ItemStatus.nextAction,
          projectId: 'p',
          createdAt: now.add(const Duration(minutes: 1)),
        ),
      );
      await pumpApp(tester, const _Host(['a']), env: env);

      await tester.tap(find.text('Done'));
      // Let the what-next check's database round-trips land too.
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(find.text('Completed. Next up: Sweep the floor'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
      // The queued step is still open, so the project is not stalled.
      expect(find.text('What’s next for Garage?'), findsNothing);
      expect(
        (await ProjectRepository(env.db).getById('p'))!.status,
        ProjectStatus.active,
      );

      await drainSnackBar(tester);
    },
  );

  testWidgets('Undo reopens the completed item', (tester) async {
    await items.upsert(anItem(id: 'a', status: ItemStatus.nextAction));
    await env.prefs.setBool('haptics_enabled', false);
    final cues = <HapticCue>[];
    await pumpApp(
      tester,
      const _Host(['a']),
      env: env,
      extraOverrides: [
        playHapticCueProvider.overrideWithValue((cue) async => cues.add(cue)),
      ],
    );

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.status, ItemStatus.done);
    expect(cues, isEmpty);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    final restored = await items.getById('a');
    expect(restored!.status, ItemStatus.nextAction);
    expect(restored.completedAt, isNull);

    await drainSnackBar(tester);
  });

  testWidgets('Undo also removes the recurrence instance completion spawned', (
    tester,
  ) async {
    // A recurring next action anchors on `deferUntil` (Option A).
    await items.upsert(
      anItem(
        id: 'r',
        status: ItemStatus.nextAction,
        deferUntil: DateTime(2026, 5, 14),
        recurrence: Recurrence.daily,
      ),
    );
    final cues = <HapticCue>[];
    await pumpApp(
      tester,
      const _Host(['r']),
      env: env,
      extraOverrides: [
        playHapticCueProvider.overrideWithValue((cue) async => cues.add(cue)),
      ],
    );

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // Original is done; completion spawned a fresh recurring instance.
    expect((await items.getById('r'))!.status, ItemStatus.done);
    final spawned = await items.getById(recurrenceSuccessorId('r'));
    expect(
      spawned,
      isNotNull,
      reason: 'recurrence rollover should create a new open instance',
    );
    expect(spawned!.status, ItemStatus.nextAction);

    // A repeated action completes nothing, so it keeps the original Undo.
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    // Original restored to its list, spawned instance removed entirely.
    expect((await items.getById('r'))!.status, ItemStatus.nextAction);
    expect(await items.getById(recurrenceSuccessorId('r')), isNull);

    await drainSnackBar(tester);
  });

  testWidgets('a batch gives one cue and Undo only restores changed items', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', status: ItemStatus.nextAction));
    await items.upsert(anItem(id: 'b', status: ItemStatus.nextAction));
    await items.upsert(anItem(id: 'c', status: ItemStatus.done));
    final cues = <HapticCue>[];
    await pumpApp(
      tester,
      const _Host(['a', 'b', 'c']),
      env: env,
      extraOverrides: [
        playHapticCueProvider.overrideWithValue((cue) async => cues.add(cue)),
      ],
    );
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(cues, [HapticCue.taskCompleted]);
    expect((await items.getById('a'))!.status, ItemStatus.done);
    expect((await items.getById('b'))!.status, ItemStatus.done);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.status, ItemStatus.nextAction);
    expect((await items.getById('b'))!.status, ItemStatus.nextAction);
    expect((await items.getById('c'))!.status, ItemStatus.done);
    await drainSnackBar(tester);
  });

  testWidgets('the haptic plays with the tap, and once for a double tap', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', status: ItemStatus.nextAction));
    final cues = <HapticCue>[];
    await pumpApp(
      tester,
      const _Host(['a']),
      env: env,
      extraOverrides: [
        playHapticCueProvider.overrideWithValue((cue) async => cues.add(cue)),
      ],
    );

    await tester.tap(find.text('Done'));
    // Nothing has been pumped: the save cannot have been shown yet.
    expect(find.text('Completed'), findsNothing);
    expect(cues, [HapticCue.taskCompleted]);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(cues, [HapticCue.taskCompleted]);
    expect(find.text('Completed'), findsOneWidget);
    await drainSnackBar(tester);
  });

  testWidgets('the circle and the completion share one haptic', (tester) async {
    await items.upsert(anItem(id: 'a', status: ItemStatus.nextAction));
    final cues = <HapticCue>[];
    await pumpApp(
      tester,
      Scaffold(
        body: Consumer(
          builder: (context, ref, _) => CompleteCircle(
            title: 'Pay rent',
            onComplete: () => completeWithUndo(context, ref, 'a'),
          ),
        ),
      ),
      env: env,
      extraOverrides: [
        playHapticCueProvider.overrideWithValue((cue) async => cues.add(cue)),
      ],
    );

    await tester.tap(find.byType(CompleteCircle));
    expect(cues, [HapticCue.taskCompleted]);
    await tester.pump(CompleteCircle.feedbackDuration);
    await tester.pumpAndSettle();

    expect((await items.getById('a'))!.status, ItemStatus.done);
    expect(cues, [HapticCue.taskCompleted]);
    await drainSnackBar(tester);
  });

  for (final ids in [
    ['a'],
    ['a', 'b'],
  ]) {
    testWidgets('completing ${ids.length}: feedback does not wait for reminders, '
        'Undo does', (tester) async {
      for (final id in ids) {
        await items.upsert(
          anItem(
            id: id,
            status: ItemStatus.nextAction,
            dueAt: DateTime(2026, 5, 20, 9),
          ),
        );
        env.scheduler.pending[notificationIdFor(id, 1)] = null;
      }
      final gate = Completer<void>();
      env.scheduler.gate = gate.future;
      await pumpApp(tester, _Host(ids), env: env);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsOneWidget);
      expect(env.scheduler.cancelled, isEmpty);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      // Reopened at once; its reminders wait for the completion's cleanup.
      for (final id in ids) {
        expect((await items.getById(id))!.status, ItemStatus.nextAction);
      }
      expect(env.scheduler.scheduled, isEmpty);

      env.scheduler.gate = null;
      gate.complete();
      await tester.pumpAndSettle();
      expect(
        env.scheduler.pending.keys,
        containsAll([for (final id in ids) notificationIdFor(id, 1)]),
      );
      await drainSnackBar(tester);
    });

    testWidgets('completing ${ids.length}: a reminder failure keeps Undo', (
      tester,
    ) async {
      for (final id in ids) {
        await items.upsert(anItem(id: id, status: ItemStatus.nextAction));
        env.scheduler.pending[notificationIdFor(id, 1)] = null;
      }
      await pumpApp(
        tester,
        _Host(ids),
        env: env,
        extraOverrides: [
          notificationSchedulerProvider.overrideWithValue(_BrokenScheduler()),
        ],
      );

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      for (final id in ids) {
        expect((await items.getById(id))!.status, ItemStatus.nextAction);
      }
      await drainSnackBar(tester);
    });
  }

  group('what-next prompt', () {
    const promptTitle = 'What’s next for Launch website?';

    /// The prompt follows several database round-trips, each needing a
    /// pump of its own before the sheet (or its result) lands.
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    Future<void> seedProject({
      ProjectStatus status = ProjectStatus.active,
      String? defaultContextId,
    }) =>
        projects.upsert(
          Project(
            id: 'p',
            title: 'Launch website',
            status: status,
            defaultContextId: defaultContextId,
            createdAt: DateTime(2026, 5, 1),
            updatedAt: DateTime(2026, 5, 1),
          ),
        );

    Future<void> completeLastStep(
      WidgetTester tester, {
      Recurrence? recurrence,
    }) async {
      await items.upsert(
        anItem(
          id: 'a',
          status: ItemStatus.nextAction,
          projectId: 'p',
          contextId: 'calls',
          deferUntil: recurrence == null ? null : DateTime(2026, 5, 14),
          recurrence: recurrence,
        ),
      );
      await pumpApp(tester, const _Host(['a']), env: env);
      await tester.tap(find.text('Done'));
      await settle(tester);
    }

    testWidgets('asks what is next after the last open step', (tester) async {
      await seedProject();
      await items.upsert(
        anItem(id: 'later', status: ItemStatus.someday, projectId: 'p'),
      );
      await completeLastStep(tester);

      expect(find.text(promptTitle), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);

      await tester.tap(find.text('Not now'));
      await settle(tester);
      expect(find.text(promptTitle), findsNothing);
      expect((await projects.getById('p'))!.status, ProjectStatus.active);
      await drainSnackBar(tester);
    });

    testWidgets('stays quiet while the project has other open steps', (
      tester,
    ) async {
      await seedProject();
      await items.upsert(
        anItem(id: 'w', status: ItemStatus.waiting, projectId: 'p'),
      );
      await completeLastStep(tester);

      expect((await items.getById('a'))!.status, ItemStatus.done);
      expect(find.text(promptTitle), findsNothing);
      await drainSnackBar(tester);
    });

    testWidgets('stays quiet when the finished item was not a step', (
      tester,
    ) async {
      await seedProject();
      await items.upsert(
        anItem(id: 'idea', status: ItemStatus.someday, projectId: 'p'),
      );
      await pumpApp(tester, const _Host(['idea']), env: env);
      await tester.tap(find.text('Done'));
      await settle(tester);

      expect((await items.getById('idea'))!.status, ItemStatus.done);
      expect(find.text(promptTitle), findsNothing);
      await drainSnackBar(tester);
    });

    testWidgets('stays quiet for a project that is not active', (tester) async {
      await seedProject(status: ProjectStatus.onHold);
      await completeLastStep(tester);

      expect((await items.getById('a'))!.status, ItemStatus.done);
      expect(find.text(promptTitle), findsNothing);
      await drainSnackBar(tester);
    });

    testWidgets('stays quiet when a recurring step spawns its successor', (
      tester,
    ) async {
      await seedProject();
      await completeLastStep(tester, recurrence: Recurrence.daily);

      expect((await items.getById(recurrenceSuccessorId('a')))!.projectId, 'p');
      expect(find.text(promptTitle), findsNothing);
      await drainSnackBar(tester);
    });

    testWidgets('adds the next action to the project in the same context', (
      tester,
    ) async {
      await seedProject();
      await completeLastStep(tester);

      await tester.enterText(find.byType(TextField), '  Book the venue ');
      await tester.pump();
      await tester.tap(find.text('Add next action'));
      await settle(tester);

      expect(find.text(promptTitle), findsNothing);
      final added = (await items.getForProject('p')).single;
      expect(added.title, 'Book the venue');
      expect(added.status, ItemStatus.nextAction);
      expect(added.contextId, 'calls');
      expect((await projects.getById('p'))!.status, ProjectStatus.active);

      // Undo still restores the completed step alongside the new one.
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(
        (await items.getForProject('p')).map((i) => i.id),
        unorderedEquals(['a', added.id]),
      );
      await drainSnackBar(tester);
    });

    testWidgets('prefers the project\'s default context, and a typed one to '
        'both', (tester) async {
      await ContextRepository(env.db).upsert(
        const GtdContext(id: 'phone', name: '@phone', icon: 'x', color: 1),
      );
      for (final (text, title, contextId) in [
        ('Book the venue', 'Book the venue', 'errands'),
        ('Ring Ana @phone', 'Ring Ana', 'phone'),
      ]) {
        await seedProject(defaultContextId: 'errands');
        await completeLastStep(tester);

        await tester.enterText(find.byType(TextField), text);
        await tester.pump();
        expect(
          find.byKey(const Key('typed-context')),
          contextId == 'phone' ? findsOneWidget : findsNothing,
        );
        await tester.tap(find.text('Add next action'));
        await settle(tester);

        final added = (await items.getForProject('p')).single;
        expect((added.title, added.contextId), (title, contextId));
        await items.delete(added.id);
        await drainSnackBar(tester);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('marks the project complete; Undo reopens both', (
      tester,
    ) async {
      await seedProject();
      await completeLastStep(tester);

      await tester.tap(find.text('Mark project complete'));
      await settle(tester);
      expect(find.text(promptTitle), findsNothing);
      expect((await projects.getById('p'))!.status, ProjectStatus.done);

      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect((await items.getById('a'))!.status, ItemStatus.nextAction);
      expect((await projects.getById('p'))!.status, ProjectStatus.active);
      await drainSnackBar(tester);
    });
  });
}

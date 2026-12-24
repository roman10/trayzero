import 'package:cleartray/application/assistant/assistant_changes.dart';
import 'package:cleartray/application/assistant/assistant_tools.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/domain/assistant/assistant_change.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/recurrence/successor_id.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/assistant_fakes.dart';
import '../support/fakes.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late ItemRepository items;
  late ProjectRepository projects;
  late FakeNotificationScheduler scheduler;
  late AssistantChanges changes;
  late bool todayEnabled;
  final now = DateTime(2026, 12, 8, 10);

  Item item(
    String id, {
    ItemStatus status = ItemStatus.nextAction,
    String? projectId,
    String? sectionId,
    String? contextId,
    DateTime? dueAt,
    DateTime? deferUntil,
    String? notes,
    int order = 0,
    Recurrence? recurrence,
    DateTime? focusedAt,
    bool isAllDay = false,
  }) => Item(
    id: id,
    title: 'Title $id',
    notes: notes,
    status: status,
    projectId: projectId,
    sectionId: sectionId,
    contextId: contextId,
    dueAt: dueAt,
    deferUntil: deferUntil,
    projectSortOrder: order,
    recurrence: recurrence,
    focusedAt: focusedAt,
    isAllDay: isAllDay,
    createdAt: now,
    updatedAt: now,
  );

  Project project(
    String id, {
    String? title,
    ProjectStatus status = ProjectStatus.active,
  }) => Project(
    id: id,
    title: title ?? 'Project $id',
    status: status,
    createdAt: now,
    updatedAt: now,
  );

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = FakeClock(now);
    items = ItemRepository(db, clock);
    projects = ProjectRepository(db);
    scheduler = FakeNotificationScheduler();
    todayEnabled = true;
    changes = assistantChangesFor(
      db,
      clock,
      scheduler: scheduler,
      todayEnabled: () => todayEnabled,
    );
    final contexts = ContextRepository(db);
    for (final name in ['home', 'errands']) {
      await contexts.upsert(
        GtdContext(id: 'c-$name', name: '@$name', icon: 'home', color: 0),
      );
    }
    await projects.upsert(project('kitchen', title: 'Kitchen'));
  });

  tearDown(() => db.close());

  Future<AssistantChangeCall> read(List<Object?> list) =>
      changes.readItemChanges({'changes': list, 'reason': 'Because'});

  /// Reads one call and applies every valid change in it.
  Future<AssistantApplied> apply(List<Object?> list) async {
    final call = await read(list);
    expect(call.proposals, hasLength(list.length));
    return changes.apply(call.proposals);
  }

  /// The message for a call with one invalid change.
  Future<String> problem(Map<String, Object?> change) async {
    final call = await read([change]);
    expect(call.proposals, isEmpty, reason: '$change');
    final result = (call.result(const {})['results']! as List).single as Map;
    expect(result['result'], 'invalid');
    return result['reason'] as String;
  }

  Future<Item> get(String id) async => (await items.getById(id))!;

  void expectApplied(AssistantApplied applied) => expect(
    applied.outcomes.values.map((o) => (o.result, o.reason)),
    everyElement((AssistantChangeResult.applied, null)),
  );

  group('each kind applies, and Undo puts it back', () {
    for (final (name, start, change, check) in [
      (
        'complete',
        item('a'),
        {'type': 'complete'},
        (Item i) =>
            i.status == ItemStatus.done &&
            i.previousStatus == ItemStatus.nextAction,
      ),
      (
        'move_to_someday',
        item('a', focusedAt: now),
        {'type': 'move_to_someday'},
        (Item i) => i.status == ItemStatus.someday && i.focusedAt == null,
      ),
      (
        'move_to_next',
        item('a', status: ItemStatus.inbox),
        {'type': 'move_to_next'},
        (Item i) => i.status == ItemStatus.nextAction,
      ),
      (
        'set_context by name',
        item('a', contextId: 'c-home'),
        {'type': 'set_context', 'context': 'Errands'},
        (Item i) => i.contextId == 'c-errands',
      ),
      (
        'set_context to none',
        item('a', contextId: 'c-home'),
        {'type': 'set_context', 'context': null},
        (Item i) => i.contextId == null,
      ),
      (
        'set_project by title',
        item('a'),
        {'type': 'set_project', 'project': 'kitchen'},
        (Item i) => i.projectId == 'kitchen',
      ),
      (
        'set_project to none',
        item('a', projectId: 'kitchen'),
        {'type': 'set_project', 'project': null},
        (Item i) => i.projectId == null,
      ),
      (
        'set_dates, due only',
        item('a', deferUntil: DateTime(2026, 12, 9)),
        {'type': 'set_dates', 'due': '2026-12-12T15:30'},
        (Item i) =>
            i.dueAt == DateTime(2026, 12, 12, 15, 30) &&
            i.deferUntil == DateTime(2026, 12, 9),
      ),
      (
        'set_dates, a due day without a time',
        item('a'),
        {'type': 'set_dates', 'due': '2026-12-12'},
        (Item i) =>
            i.dueAt == DateTime(2026, 12, 12) && i.dueIsDate && !i.isAllDay,
      ),
      (
        'set_dates, clearing one and setting the other',
        item('a', dueAt: DateTime(2026, 12, 9, 9)),
        {'type': 'set_dates', 'due': null, 'defer': '2026-12-20'},
        (Item i) => i.dueAt == null && i.deferUntil == DateTime(2026, 12, 20),
      ),
      (
        'set_dates, a scheduled item to a whole day',
        item(
          'a',
          status: ItemStatus.calendar,
          dueAt: DateTime(2026, 12, 9, 14),
        ),
        {'type': 'set_dates', 'due': '2026-12-10'},
        (Item i) => i.dueAt == DateTime(2026, 12, 10) && i.isAllDay,
      ),
      (
        'rename',
        item('a'),
        {'type': 'rename', 'title': ' Call \n Ana '},
        (Item i) => i.title == 'Call Ana',
      ),
      (
        'set_notes',
        item('a', notes: 'old'),
        {'type': 'set_notes', 'notes': 'one\r\ntwo'},
        (Item i) => i.notes == 'one\ntwo',
      ),
      (
        'set_notes to none',
        item('a', notes: 'old'),
        {'type': 'set_notes', 'notes': null},
        (Item i) => i.notes == null,
      ),
      (
        'add_to_today',
        item('a'),
        {'type': 'add_to_today'},
        (Item i) => i.focusedAt == now,
      ),
      (
        'remove_from_today',
        item('a', focusedAt: now),
        {'type': 'remove_from_today'},
        (Item i) => i.focusedAt == null,
      ),
    ]) {
      test(name, () async {
        await items.upsert(start);
        final before = await get('a');
        final applied = await apply([
          {...change, 'id': 'a'},
        ]);
        expectApplied(applied);
        expect(check(await get('a')), isTrue);

        expect(await applied.undo(), 0);
        final after = await get('a');
        for (final field in AssistantItemField.values) {
          expect(field.same(before, after), isTrue, reason: field.name);
        }
        expect(after.previousStatus, isNull);
      });
    }
  });

  group('validation', () {
    test('explains each bad change and lets the good ones through', () async {
      await items.upsert(item('a'));
      await items.upsert(item('done', status: ItemStatus.done));
      await items.upsert(item('gone', status: ItemStatus.trashed));
      final call = await read([
        {'type': 'complete', 'id': 'missing'},
        {'type': 'rename', 'id': 'a', 'title': 'New'},
        {'type': 'complete', 'id': 'done'},
        {'type': 'complete', 'id': 'gone'},
        {'type': 'delete', 'id': 'a'},
        'nonsense',
        {'type': 'complete'},
      ]);
      expect(call.proposals.single.index, 1);
      final result = call.result(await _applyAll(changes, call));
      expect(result['applied'], 1);
      expect(result['invalid'], 6);
      final results = (result['results']! as List).cast<Map>();
      expect(results[0]['reason'], 'No item with id missing.');
      expect(results[1], {
        'index': 1,
        'type': 'rename',
        'id': 'a',
        'result': 'applied',
      });
      expect(results[2]['reason'], contains('already completed'));
      // Trash is out of an assistant's sight, as in the read tools.
      expect(results[3]['reason'], 'No item with id gone.');
      expect(results[4]['reason'], contains('move_to_someday'));
      expect(results[6]['reason'], contains('id'));
    });

    test('contexts, projects and missing values', () async {
      await projects.upsert(project('p1', title: 'Twin'));
      await projects.upsert(project('p2', title: 'twin'));
      await projects.upsert(
        project('held', title: 'Held', status: ProjectStatus.onHold),
      );
      await items.upsert(item('a', contextId: 'c-home'));
      for (final (change, message) in [
        ({'type': 'set_context', 'context': 'moon'}, 'No context "moon"'),
        ({'type': 'set_context'}, 'Use null to clear it'),
        ({'type': 'set_context', 'context': ''}, 'not empty'),
        ({'type': 'set_context', 'context': '@home'}, 'already has'),
        ({'type': 'set_project', 'project': 'twin'}, 'Use its id'),
        ({'type': 'set_project', 'project': 'Held'}, 'No active project'),
        ({'type': 'set_project', 'project': 'held'}, 'not active'),
        ({'type': 'set_project', 'project': null}, 'not in a project'),
        ({'type': 'rename', 'title': '  '}, 'not empty'),
        ({'type': 'rename', 'title': 'x' * 501}, 'longer than 500'),
        ({'type': 'set_notes'}, 'Use null to clear it'),
        ({'type': 'set_notes', 'notes': null}, 'no notes'),
      ]) {
        expect(await problem({...change, 'id': 'a'}), contains(message));
      }
    });

    test('dates', () async {
      await items.upsert(item('a'));
      await items.upsert(
        item('cal', status: ItemStatus.calendar, dueAt: DateTime(2026, 12, 9)),
      );
      await items.upsert(
        item('weekly', dueAt: now, recurrence: Recurrence.weekly),
      );
      for (final (id, change, message) in [
        ('a', {'due': 'tomorrow'}, 'due is not a valid date'),
        ('a', {'due': '2027-02-30'}, 'due is not a valid date'),
        ('a', {'defer': '2026-12-09T25:00'}, 'defer is not a valid date'),
        ('a', {'due': 20261209}, 'must be text'),
        ('a', {'due': '2026-12-07'}, 'due is in the past'),
        ('a', {'defer': '2046-12-07'}, 'defer is more than 5 years'),
        ('a', <String, Object?>{}, 'Give due, defer or both'),
        ('a', {'due': null}, 'already has those dates'),
        ('cal', {'due': null}, 'need a due date'),
        ('weekly', {'due': null}, 'repeats'),
      ]) {
        expect(
          await problem({'type': 'set_dates', 'id': id, ...change}),
          contains(message),
        );
      }
      final utc = AssistantDate.tryParse('2026-12-09T15:00:00Z')!;
      expect(utc.at, DateTime.utc(2026, 12, 9, 15).toLocal());
      expect(utc.dateOnly, isFalse);
    });

    test('Today needs to be on, and an item that can be in it', () async {
      await items.upsert(item('a'));
      await items.upsert(item('in', status: ItemStatus.inbox));
      expect(
        await problem({'type': 'add_to_today', 'id': 'in'}),
        contains('Only next actions'),
      );
      expect(
        await problem({'type': 'remove_from_today', 'id': 'a'}),
        contains('not in Today'),
      );
      todayEnabled = false;
      for (final type in ['add_to_today', 'remove_from_today']) {
        expect(
          await problem({'type': type, 'id': 'a'}),
          contains('Today is turned off'),
        );
      }
    });

    test('Reference items and project records keep their place', () async {
      await items.upsert(item('ref', status: ItemStatus.reference));
      await items.upsert(
        item('umbrella', status: ItemStatus.project, projectId: 'kitchen'),
      );
      for (final type in ['complete', 'move_to_next', 'move_to_someday']) {
        expect(
          await problem({'type': type, 'id': 'ref'}),
          contains('Reference'),
        );
      }
      expect(
        await problem({'type': 'rename', 'id': 'umbrella', 'title': 'x'}),
        contains('project'),
      );
    });

    test('the call itself', () async {
      Future<void> refused(Map<String, Object?> args) => expectLater(
        changes.readItemChanges(args),
        throwsA(isA<AssistantToolException>()),
      );
      final one = {'type': 'complete', 'id': 'a'};
      await refused({'changes': <Object?>[], 'reason': 'x'});
      await refused({'changes': one, 'reason': 'x'});
      await refused({
        'changes': [one],
      });
      await refused({
        'changes': [for (var i = 0; i < 51; i++) one],
        'reason': 'x',
      });
      final call = await changes.readItemChanges({
        'changes': [one],
        'reason': 'Line one\nline\u202E two ${'x' * 400}',
      });
      expect(call.reason, startsWith('Line one line two xxx'));
      expect(call.reason!.length, AssistantChanges.maxReason + 1);
      expect(call.reason, endsWith('…'));
    });

    test('changes to one item build on each other', () async {
      await items.upsert(item('in', status: ItemStatus.inbox));
      final call = await read([
        {'type': 'move_to_next', 'id': 'in'},
        {'type': 'add_to_today', 'id': 'in'},
        {'type': 'move_to_someday', 'id': 'in'},
        {'type': 'rename', 'id': 'in', 'title': 'New'},
      ]);
      expect([for (final p in call.proposals) p.index], [0, 1, 3]);
      final results = call.result(const {})['results']! as List;
      expect(
        (results[2] as Map)['reason'],
        'changes[0] already changes the list of this item.',
      );
      final applied = await changes.apply(call.proposals);
      expectApplied(applied);
      final after = await get('in');
      expect(after.status, ItemStatus.nextAction);
      expect(after.focusedAt, now);
      expect(await applied.undo(), 0);
      expect((await get('in')).status, ItemStatus.inbox);
      expect((await get('in')).title, 'Title in');

      // Without the move, an Inbox item cannot be in Today.
      final again = await changes.apply([call.proposals[1]]);
      expect(
        again.outcomes.values.single.result,
        AssistantChangeResult.skipped,
      );
    });

    test('applies only what the review showed', () async {
      await items.upsert(
        item(
          'cal',
          status: ItemStatus.calendar,
          dueAt: DateTime(2026, 12, 9, 14),
        ),
      );
      final call = await read([
        {'type': 'move_to_next', 'id': 'cal'},
        {'type': 'set_dates', 'id': 'cal', 'due': '2026-12-12'},
      ]);
      // Shown as due at 9:00; still scheduled, it would become all day.
      final applied = await changes.apply([call.proposals.last]);
      expect(
        applied.outcomes.values.single.result,
        AssistantChangeResult.skipped,
      );
      expect((await get('cal')).dueAt, DateTime(2026, 12, 9, 14));
    });
  });

  group('the item moved on while the review waited', () {
    late AssistantChangeCall call;
    setUp(() async {
      await items.upsert(item('a'));
      call = await read([
        {'type': 'rename', 'id': 'a', 'title': 'Theirs'},
        {'type': 'set_context', 'id': 'a', 'context': 'home'},
      ]);
      clock.advance(const Duration(minutes: 1));
    });

    Future<List<String?>> reasons() async => [
      for (final o in (await changes.apply(call.proposals)).outcomes.values)
        o.result == AssistantChangeResult.skipped ? o.reason : o.result.name,
    ];

    test('an edited field is skipped; another edit is kept', () async {
      await items.upsert((await get('a')).copyWith(title: 'Mine', notes: 'n'));
      expect(await reasons(), [
        'The title of this item was changed in Trayzero meanwhile.',
        'applied',
      ]);
      final after = await get('a');
      expect((after.title, after.notes), ('Mine', 'n'));
      expect(after.contextId, 'c-home');
    });

    test('a completed, trashed or deleted item is skipped', () async {
      await items.markCompleted('a', clock.now());
      expect(await reasons(), everyElement('This item is already completed.'));
      await items.upsert(item('a', status: ItemStatus.trashed));
      expect(await reasons(), everyElement('This item is in Trash.'));
      await items.delete('a');
      expect(await reasons(), everyElement('This item was deleted meanwhile.'));
    });

    test('a context or project that went is skipped', () async {
      await ContextRepository(db).delete('c-home');
      expect((await reasons()).last, 'This context no longer exists.');
      final move = await read([
        {'type': 'set_project', 'id': 'a', 'project': 'kitchen'},
      ]);
      await projects.changeStatus('kitchen', ProjectStatus.done, clock.now());
      final applied = await changes.apply(move.proposals);
      expect(
        applied.outcomes.values.single.reason,
        'This project is not active.',
      );
    });

    test('moving to another list makes completing wrong', () async {
      final complete = await read([
        {'type': 'complete', 'id': 'a'},
      ]);
      await items.upsert((await get('a')).copyWith(status: ItemStatus.someday));
      final applied = await changes.apply(complete.proposals);
      expect(
        applied.outcomes.values.single.reason,
        contains('list of this item was changed'),
      );
      expect((await get('a')).status, ItemStatus.someday);
    });

    test('Today turned off meanwhile', () async {
      final star = await read([
        {'type': 'add_to_today', 'id': 'a'},
      ]);
      todayEnabled = false;
      final applied = await changes.apply(star.proposals);
      expect(applied.outcomes.values.single.reason, contains('turned off'));
      expect((await get('a')).focusedAt, isNull);
    });
  });

  group('repeating items', () {
    late String nextId;
    final due = DateTime(2026, 12, 10, 9);
    setUp(() async {
      nextId = recurrenceSuccessorId('r');
      await items.upsert(item('r', dueAt: due, recurrence: Recurrence.weekly));
    });

    test('completing adds the next one; Undo removes it and re-arms', () async {
      final applied = await apply([
        {'type': 'complete', 'id': 'r'},
      ]);
      expect(applied.outcomes.values.single.details, {
        'nextOccurrenceId': nextId,
      });
      expect((await get(nextId)).dueAt, DateTime(2026, 12, 17, 9));
      expect(scheduler.pending, contains(notificationIdFor(nextId, 1)));

      scheduler.scheduled.clear();
      expect(await applied.undo(), 0);
      expect(await items.getById(nextId), isNull);
      expect((await get('r')).status, ItemStatus.nextAction);
      expect(scheduler.scheduled.single.id, notificationIdFor('r', 1));
      expect(scheduler.scheduled.single.at, due);
      expect(scheduler.pending, isNot(contains(notificationIdFor(nextId, 1))));
    });

    test('Undo leaves both when the next one was worked on', () async {
      final applied = await apply([
        {'type': 'complete', 'id': 'r'},
      ]);
      clock.advance(const Duration(minutes: 1));
      await items.upsert((await get(nextId)).copyWith(notes: 'Mine'));
      expect(await applied.undo(), 1);
      expect((await get(nextId)).notes, 'Mine');
      expect((await get('r')).status, ItemStatus.done);
    });
  });

  group('undo', () {
    test('keeps a later edit of the same field, restores the rest', () async {
      await items.upsert(item('a', contextId: 'c-home'));
      final applied = await apply([
        {'type': 'rename', 'id': 'a', 'title': 'Theirs'},
        {'type': 'set_context', 'id': 'a', 'context': 'errands'},
      ]);
      clock.advance(const Duration(minutes: 1));
      await items.upsert(
        (await get('a')).copyWith(title: 'Mine', notes: 'Also mine'),
      );
      expect(await applied.undo(), 1);
      final after = await get('a');
      expect((after.title, after.notes), ('Mine', 'Also mine'));
      expect(after.contextId, 'c-home');
    });

    test('a completion the person redid themselves stays', () async {
      await items.upsert(item('a'));
      final applied = await apply([
        {'type': 'complete', 'id': 'a'},
      ]);
      clock.advance(const Duration(minutes: 1));
      await items.reopen('a', clock.now());
      await items.markCompleted('a', clock.now());
      expect(await applied.undo(), 1);
      expect((await get('a')).status, ItemStatus.done);
    });

    test('a trashed item stays in Trash', () async {
      await items.upsert(item('a'));
      final applied = await apply([
        {'type': 'rename', 'id': 'a', 'title': 'Theirs'},
      ]);
      await items.upsert((await get('a')).copyWith(status: ItemStatus.trashed));
      expect(await applied.undo(), 1);
      expect((await get('a')).status, ItemStatus.trashed);
    });

    test('restores the reminder a new date replaced', () async {
      final due = DateTime(2026, 12, 10, 9);
      await items.upsert(item('a', dueAt: due));
      final applied = await apply([
        {'type': 'set_dates', 'id': 'a', 'due': '2026-12-20T12:00'},
      ]);
      expect(scheduler.scheduled.last.at, DateTime(2026, 12, 20, 12));
      await applied.undo();
      expect(scheduler.scheduled.last.at, due);
    });

    test('returns a step to its section and place in the project', () async {
      await ProjectSectionRepository(db).upsertAll([
        const Section(id: 's', projectId: 'kitchen', title: 'Plan'),
      ]);
      for (var i = 0; i < 3; i++) {
        await items.upsert(
          item('k$i', projectId: 'kitchen', sectionId: 's', order: i),
        );
      }
      await projects.upsert(project('other', title: 'Other'));
      await items.upsert(item('o', projectId: 'other', order: 4));
      final applied = await apply([
        {'type': 'set_project', 'id': 'k0', 'project': 'other'},
      ]);
      final moved = await get('k0');
      expect((moved.projectId, moved.sectionId), ('other', null));
      // The end of the new project's order, as in the app.
      expect(moved.projectSortOrder, 5);

      expect(await applied.undo(), 0);
      final back = await items.getForProject('kitchen');
      expect([for (final i in back) i.id], ['k0', 'k1', 'k2']);
      expect(back.first.sectionId, 's');
    });

    test('does not return an item to the calendar without a date', () async {
      await items.upsert(
        item('a', status: ItemStatus.calendar, dueAt: DateTime(2026, 12, 9)),
      );
      final applied = await apply([
        {'type': 'move_to_next', 'id': 'a'},
      ]);
      await items.upsert((await get('a')).copyWith(clearDueAt: true));
      expect(await applied.undo(), 1);
      expect((await get('a')).status, ItemStatus.nextAction);
    });
  });

  group('create_project', () {
    Future<AssistantApplied> create(Map<String, Object?> args) async =>
        changes.apply(
          (await changes.readProject(args, clientName: 'Codex')).proposals,
        );

    test('creates the project and its actions in order, marked', () async {
      await AreaRepository(db).upsert(const Area(id: 'w', name: 'Work'));
      final applied = await create({
        'title': 'Launch site',
        'outcome': 'The site is live',
        'area': 'work',
        'actions': ['Pick a host', 'Write the copy'],
      });
      expectApplied(applied);
      final details = applied.outcomes.values.single.details;
      final created = (await projects.getById(
        details['projectId']! as String,
      ))!;
      expect(created.title, 'Launch site');
      expect(created.outcome, 'The site is live');
      expect((created.areaId, created.addedBy), ('w', 'Codex'));
      expect(created.status, ProjectStatus.active);
      final steps = await items.getForProject(created.id);
      expect(
        [for (final s in steps) s.title],
        ['Pick a host', 'Write the copy'],
      );
      expect([for (final s in steps) s.projectSortOrder], [0, 1]);
      expect({for (final s in steps) s.addedBy}, {'Codex'});
      expect({for (final s in steps) s.status}, {ItemStatus.nextAction});
      expect(details['actionIds'], [for (final s in steps) s.id]);

      expect(await applied.undo(), 0);
      expect(await projects.getById(created.id), isNull);
      for (final s in steps) {
        expect(await items.getById(s.id), isNull);
      }
    });

    test('Undo keeps a project with an action worked on since', () async {
      final applied = await create({
        'title': 'Launch site',
        'actions': ['Pick a host', 'Write the copy'],
      });
      final details = applied.outcomes.values.single.details;
      final ids = details['actionIds']! as List<String>;
      clock.advance(const Duration(minutes: 1));
      await items.upsert((await get(ids.first)).copyWith(notes: 'Mine'));
      expect(await applied.undo(), 1);
      expect(
        await projects.getById(details['projectId']! as String),
        isNotNull,
      );
      expect((await get(ids.first)).notes, 'Mine');
      expect(await items.getById(ids.last), isNull);
    });

    test('refuses a bad title, area or list of actions', () async {
      for (final args in <Map<String, Object?>>[
        {},
        {'title': ' '},
        {'title': 'x', 'area': 'Moon'},
        {'title': 'x', 'actions': 'one'},
        {
          'title': 'x',
          'actions': ['ok', ''],
        },
        {
          'title': 'x',
          'actions': [for (var i = 0; i < 21; i++) 'a$i'],
        },
      ]) {
        await expectLater(
          changes.readProject(args, clientName: 'Codex'),
          throwsA(isA<AssistantToolException>()),
          reason: '$args',
        );
      }
    });
  });

  test('one failed write is skipped and the others go through', () async {
    await items.upsert(item('a'));
    await items.upsert(item('b'));
    final call = await read([
      {'type': 'rename', 'id': 'a', 'title': 'A'},
      {'type': 'rename', 'id': 'b', 'title': 'B'},
    ]);
    final applied = await changes.apply(
      call.proposals,
      besideEditor: (id, write) =>
          id == 'a' ? throw StateError('draft not saved') : write(),
    );
    expect(
      [for (final o in applied.outcomes.values) o.result],
      [AssistantChangeResult.skipped, AssistantChangeResult.applied],
    );
    expect((await get('a')).title, 'Title a');
    expect((await get('b')).title, 'B');
  });
}

Future<AssistantOutcomes> _applyAll(
  AssistantChanges changes,
  AssistantChangeCall call,
) async => (await changes.apply(call.proposals)).outcomes;

import 'package:cleartray/application/assistant/assistant_tools.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/assistant_fakes.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late ItemRepository items;
  late AssistantTools tools;
  final now = DateTime(2026, 12, 8, 10);

  Item item(
    String id, {
    ItemStatus status = ItemStatus.nextAction,
    String? projectId,
    String? contextId,
    String? areaId,
    DateTime? deferUntil,
    DateTime? dueAt,
    String? notes,
    int projectSortOrder = 0,
    DateTime? updatedAt,
  }) => Item(
    id: id,
    title: 'Title $id',
    notes: notes,
    status: status,
    projectId: projectId,
    contextId: contextId,
    areaId: areaId,
    deferUntil: deferUntil,
    dueAt: dueAt,
    projectSortOrder: projectSortOrder,
    createdAt: now.subtract(const Duration(days: 30)),
    updatedAt: updatedAt ?? now,
  );

  Project project(
    String id, {
    ProjectStatus status = ProjectStatus.active,
    bool sequential = false,
    String? areaId,
  }) => Project(
    id: id,
    title: 'Project $id',
    status: status,
    sequential: sequential,
    areaId: areaId,
    createdAt: now,
    updatedAt: now,
  );

  List<String> ids(Map<String, Object?> page) => [
    for (final i in page['items']! as List) (i as Map)['id'] as String,
  ];

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = FakeClock(now);
    items = ItemRepository(db, clock);
    tools = assistantToolsFor(db, clock);
  });

  tearDown(() => db.close());

  test(
    'MCP shows the active phase and evaluates all steps before paging',
    () async {
      await ProjectRepository(
        db,
      ).upsert(project('p', sequential: true).copyWith(phased: true));
      final sections = ProjectSectionRepository(db);
      await sections.create('p', 'Prepare', id: 's1');
      await sections.create('p', 'Run', id: 's2');
      await sections.setOneAtATime('s2', true);
      for (final id in ['a', 'b', 'c']) {
        await items.upsert(
          item(id, projectId: 'p').copyWith(sectionId: id == 'a' ? 's2' : 's1'),
        );
      }
      expect(ids(await tools.listItems(view: AssistantView.next))..sort(), [
        'b',
        'c',
      ]);
      final page = await tools.getProject('p', limit: 1);
      expect(page['mode'], 'phases');
      expect(page['activeSectionId'], 's1');
      final first = (page['items'] as List).single as Map;
      expect(first['sectionId'], 's2');
      expect(first['stepState'], 'queued');
      expect(first['availableNow'], false);
      expect(first['blockedReason'], 'earlierPhase');
      expect(first['blockedBySectionId'], 's1');
      expect(first, isNot(contains('blockedByItemId')));
      expect(page['availableNowCount'], 2);
      expect((page['sections'] as List).last, containsPair('position', 2));
      final rest = await tools.getProject(
        'p',
        cursor: page['nextCursor'] as String,
      );
      final second = (rest['items'] as List).first as Map;
      expect(second['position'], 2);
      expect(second['availableNow'], true);
      expect(second, isNot(contains('blockedReason')));
    },
  );

  test(
    'phase diagnostics distinguish waiting, defer and Today overrides',
    () async {
      await ProjectRepository(
        db,
      ).upsert(project('p', sequential: true).copyWith(phased: true));
      final sections = ProjectSectionRepository(db);
      await sections.create('p', 'Run', id: 's1');
      await sections.create('p', 'Release', id: 's2');
      await sections.setOneAtATime('s1', true);
      await items.upsert(
        item(
          'a',
          projectId: 'p',
          status: ItemStatus.waiting,
        ).copyWith(sectionId: 's1'),
      );
      await items.upsert(
        item('b', projectId: 'p').copyWith(sectionId: 's1', focusedAt: now),
      );
      await items.upsert(
        item('c', projectId: 'p', deferUntil: now.add(const Duration(days: 1))),
      );
      final off = await tools.getProject('p');
      final rows = off['items'] as List;
      expect(rows.first, containsPair('blockedReason', 'waiting'));
      expect(rows[1], containsPair('blockedReason', 'earlierStep'));
      expect(rows[1], containsPair('blockedByItemId', 'a'));
      expect(rows.last, containsPair('blockedReason', 'deferred'));
      expect(off['availableNowCount'], 0);
      expect(off['planningHint'], contains('waiting'));
      expect(off['planningHint'], isNot(contains('deferred')));

      final today = assistantToolsFor(db, clock, todayEnabled: true);
      final on = await today.getProject('p');
      final focused = (on['items'] as List)[1] as Map;
      expect(focused['stepState'], 'queued');
      expect(focused['availableNow'], true);
      expect(focused, isNot(contains('blockedReason')));
      expect(ids(await today.listItems(view: AssistantView.next)), ['b']);
    },
  );

  test('next lists only available actions, like the Do tab', () async {
    final projects = ProjectRepository(db);
    await projects.upsert(project('held', status: ProjectStatus.onHold));
    await projects.upsert(project('seq', sequential: true));
    await items.upsert(item('free'));
    await items.upsert(item('held-step', projectId: 'held'));
    await items.upsert(item('first', projectId: 'seq'));
    await items.upsert(item('second', projectId: 'seq', projectSortOrder: 1));
    await items.upsert(
      item('later', deferUntil: now.add(const Duration(days: 2))),
    );
    await items.upsert(item('captured', status: ItemStatus.inbox));

    final page = await tools.listItems(view: AssistantView.next);
    expect(ids(page)..sort(), ['first', 'free']);
    expect(page['total'], 2);
    final held = await tools.getProject('held');
    expect(held, isNot(contains('planningHint')));
    expect(
      (held['items'] as List).single,
      containsPair('blockedReason', 'inactiveProject'),
    );
  });

  test('filters by context name and by effective Area', () async {
    await ContextRepository(db).upsert(
      const GtdContext(id: 'c-home', name: '@home', icon: 'home', color: 0),
    );
    await AreaRepository(db).upsert(const Area(id: 'a-work', name: 'Work'));
    await ProjectRepository(db).upsert(project('p', areaId: 'a-work'));
    await items.upsert(item('home', contextId: 'c-home'));
    await items.upsert(item('work', projectId: 'p'));

    expect(
      ids(await tools.listItems(view: AssistantView.next, context: 'home')),
      ['home'],
    );
    expect(ids(await tools.listItems(view: AssistantView.next, area: 'work')), [
      'work',
    ]);
    await expectLater(
      tools.listItems(view: AssistantView.next, context: 'garden'),
      throwsA(isA<AssistantToolException>()),
    );
  });

  test('pages with a cursor until every item is read once', () async {
    for (var i = 0; i < 7; i++) {
      await items.upsert(item('i$i', status: ItemStatus.inbox));
    }
    final seen = <String>[];
    String? cursor;
    var pages = 0;
    do {
      final page = await tools.listItems(
        view: AssistantView.inbox,
        limit: 3,
        cursor: cursor,
      );
      seen.addAll(ids(page));
      expect(page['total'], 7);
      cursor = page['nextCursor'] as String?;
      pages++;
    } while (cursor != null);
    expect(pages, 3);
    expect(seen.toSet(), hasLength(7));
    await expectLater(
      tools.listItems(view: AssistantView.inbox, cursor: 'nonsense'),
      throwsA(isA<AssistantToolException>()),
    );
  });

  test('a project pages its open items; contexts page too', () async {
    await ProjectRepository(db).upsert(project('p'));
    for (var i = 0; i < 3; i++) {
      await items.upsert(item('p$i', projectId: 'p', projectSortOrder: i));
      await ContextRepository(
        db,
      ).upsert(GtdContext(id: 'c$i', name: '@c$i', icon: 'home', color: 0));
    }
    final first = await tools.getProject('p', limit: 2);
    expect(ids(first), ['p0', 'p1']);
    expect(first['openItems'], 3);
    final rest = await tools.getProject(
      'p',
      limit: 2,
      cursor: first['nextCursor']! as String,
    );
    expect(ids(rest), ['p2']);
    expect(rest, isNot(contains('nextCursor')));
    final contexts = await tools.listContexts(limit: 2);
    expect(contexts['contexts'], hasLength(2));
    expect(contexts['nextCursor'], isNotNull);
  });

  test('items carry stable ids, their list and dates with an offset', () async {
    await items.upsert(
      item('a', status: ItemStatus.calendar, dueAt: DateTime(2026, 12, 9, 15)),
    );
    final got = await tools.getItem('a');
    expect(got['id'], 'a');
    expect(got['list'], 'scheduled');
    expect(
      got['dueAt'] as String,
      matches(RegExp(r'^2026-12-09T15:00:00[+-]\d\d:\d\d$')),
    );
    expect(got['attachments'], isEmpty);
    await expectLater(
      tools.getItem('missing'),
      throwsA(isA<AssistantToolException>()),
    );
  });

  test('capture adds to the Inbox only, marked with the app name', () async {
    final result = await tools.capture([
      (title: '  Book flights to Lisbon ', notes: 'Window seat'),
      (title: 'Email Ana', notes: '  '),
    ], clientName: 'Claude Code');
    final captured = result['captured']! as List;
    expect(captured, hasLength(2));
    final inbox = await items.watchInbox().first;
    expect(inbox.map((i) => i.title).toSet(), {
      'Book flights to Lisbon',
      'Email Ana',
    });
    expect(inbox.map((i) => i.addedBy).toSet(), {'Claude Code'});
    expect(inbox.every((i) => i.status == ItemStatus.inbox), isTrue);
    expect(inbox.firstWhere((i) => i.title == 'Email Ana').notes, isNull);
  });

  test('capture strips hidden characters and refuses over-long text', () async {
    await tools.capture([
      (title: 'Plan\u202E\n trip\u0007', notes: 'a\u202Eb\nc'),
    ], clientName: 'Codex');
    final saved = (await items.watchInbox().first).single;
    expect(saved.title, 'Plan trip');
    expect(saved.notes, 'ab\nc');
    await expectLater(
      tools.capture([(title: 'x' * 501, notes: null)], clientName: 'Codex'),
      throwsA(isA<AssistantToolException>()),
    );
    await expectLater(
      tools.capture([(title: 'x', notes: 'n' * 20001)], clientName: 'Codex'),
      throwsA(isA<AssistantToolException>()),
    );
    expect(await items.watchInbox().first, hasLength(1));
  });

  test('capture refuses more than 20 items, or an empty title', () async {
    await expectLater(
      tools.capture([
        for (var i = 0; i < 21; i++) (title: 'x$i', notes: null),
      ], clientName: 'Codex'),
      throwsA(isA<AssistantToolException>()),
    );
    await expectLater(
      tools.capture([(title: ' ', notes: null)], clientName: 'Codex'),
      throwsA(isA<AssistantToolException>()),
    );
    expect(await items.watchInbox().first, isEmpty);
  });

  test(
    'review summary counts the Inbox and finds what needs attention',
    () async {
      await ProjectRepository(db).upsert(project('stuck'));
      await ProjectRepository(db).upsert(project('moving'));
      await items.upsert(item('m', projectId: 'moving'));
      await items.upsert(item('in', status: ItemStatus.inbox));
      await items.upsert(
        item(
          'w',
          status: ItemStatus.waiting,
          updatedAt: now.subtract(const Duration(days: 10)),
        ),
      );
      await items.upsert(
        item(
          'late',
          status: ItemStatus.calendar,
          dueAt: now.subtract(const Duration(days: 2)),
        ),
      );
      final summary = await tools.reviewSummary();
      expect(summary['inboxCount'], 1);
      final stalled = await tools.getProject('stuck');
      expect(stalled['planningHint'], contains('next action'));
      expect(summary['stalledProjectHint'], stalled['planningHint']);
      expect(
        [
          for (final p in summary['projectsWithoutNextAction']! as List)
            (p as Map)['id'],
        ],
        ['stuck'],
      );
      expect(
        (summary['staleWaitingFor']! as List).single,
        containsPair('id', 'w'),
      );
      expect((summary['overdue']! as List).single, containsPair('id', 'late'));
    },
  );

  test('search matches titles and notes, not Trash', () async {
    await items.upsert(item('a', notes: 'passport renewal'));
    await items.upsert(
      item('b', status: ItemStatus.trashed, notes: 'passport'),
    );
    expect(ids(await tools.search(query: 'Passport')), ['a']);
  });

  test('isoLocal writes the device offset', () {
    final at = DateTime(2026, 1, 2, 3, 4, 5);
    final offset = at.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final h = offset.inHours.abs().toString().padLeft(2, '0');
    final m = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
    expect(isoLocal(at), '2026-01-02T03:04:05$sign$h:$m');
  });
}

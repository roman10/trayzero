import 'dart:async';
import 'dart:convert';

import 'package:cleartray/application/assistant/assistant_approvals.dart';
import 'package:cleartray/application/assistant/assistant_host.dart';
import 'package:cleartray/application/assistant/assistant_reviews.dart';
import 'package:cleartray/application/assistant/assistant_tools.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/assistant_client_repository.dart';
import 'package:cleartray/data/repositories/assistant_limits_repository.dart';
import 'package:cleartray/data/repositories/attachment_repository.dart';
import 'package:cleartray/data/repositories/checklist_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/data/repositories/list_section_repository.dart';
import 'package:cleartray/data/repositories/tag_repository.dart';
import 'package:cleartray/domain/assistant/assistant_change.dart';
import 'package:cleartray/domain/assistant/assistant_client.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/recurrence/successor_id.dart';
import 'package:dart_mcp/client.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/assistant_fakes.dart';

/// In every text and id an assistant must not see.
const marker = 'zqx';

final now = DateTime(2026, 12, 8, 10);

/// The whole connector over one database, with an assistant connected that
/// may use every tool. The person accepts whatever it asks.
final class World {
  World(this.name);

  final String name;
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final clock = FakeClock(now);
  late final items = ItemRepository(db, clock);
  late final projects = ProjectRepository(db);
  late final areas = AreaRepository(db);
  late final contexts = ContextRepository(db);
  late final tags = TagRepository(db);
  late final sections = ProjectSectionRepository(db);
  late final attachments = AttachmentRepository(db, clock, FixedIdGenerator());
  late final limits = AssistantLimitsRepository(db);
  late final AssistantHost host;
  late final AssistantReviews reviews;
  late final ServerConnection connection;
  final _client = MCPClient(Implementation(name: 'test', version: '1'));

  Future<void> connect() async {
    final changes = assistantChangesFor(
      db,
      clock,
      idGenerator: FixedIdGenerator([for (var i = 0; i < 200; i++) 'made-$i']),
    );
    final log = assistantLogFor(db, clock);
    final writes = assistantWritesFor(db, clock, changes: changes, log: log);
    reviews = assistantReviewsFor(writes);
    reviews.changes.listen((review) {
      if (review == null) return;
      unawaited(
        reviews.apply(
          review.calls,
          review.proposals.toSet(),
          besideEditor: (_, write) => write(),
        ),
      );
    });
    final clients = AssistantClientRepository(db);
    await clients.save(
      AssistantClient(
        key: const AssistantClientKey('Codex'),
        access: AssistantAccess.change,
        approvedAt: now,
      ),
    );
    final transport = FakeAssistantTransport();
    host = AssistantHost(
      transport: transport,
      tools: assistantToolsFor(db, clock, todayEnabled: true),
      changes: () => changes,
      reviews: reviews,
      writes: writes,
      log: log,
      clients: clients,
      approvals: AssistantApprovals(),
      clock: clock,
      isReady: () => true,
    );
    await host.start('/tmp/$name.sock');
    connection = transport.connect(_client);
    await initializeAs(connection, 'Codex');
  }

  /// The answer exactly as the assistant gets it.
  Future<String> call(String tool, Map<String, Object?> args) async {
    final result = await connection.callTool(
      CallToolRequest(name: tool, arguments: args),
    );
    return jsonEncode([result.isError ?? false, result.content]);
  }

  Future<void> close() async {
    await _client.shutdown();
    await host.dispose();
    await pumpEventQueue();
    await db.close();
  }

  Future<void> item(
    String id, {
    String? title,
    ItemStatus status = ItemStatus.nextAction,
    String? notes,
    String? projectId,
    String? sectionId,
    String? areaId,
    String? contextId,
    DateTime? dueAt,
    DateTime? focusedAt,
    DateTime? updatedAt,
    String? waitingOn,
    int order = 0,
    Recurrence? recurrence,
    List<String> tagIds = const [],
  }) async {
    final done = status == ItemStatus.done;
    await items.upsertAll([
      Item(
        id: id,
        title: title ?? 'Title $id',
        notes: notes,
        status: status,
        projectId: projectId,
        sectionId: sectionId,
        areaId: areaId,
        contextId: contextId,
        dueAt: dueAt,
        focusedAt: focusedAt,
        waitingOn: waitingOn,
        projectSortOrder: order,
        recurrence: recurrence,
        completedAt: done ? now : null,
        previousStatus: done ? ItemStatus.nextAction : null,
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: updatedAt ?? now,
      ),
    ]);
    await tags.replaceItemTags({id: tagIds});
  }

  Future<void> project(
    String id, {
    String? title,
    String? areaId,
    String? outcome,
    ProjectStatus status = ProjectStatus.active,
    bool sequential = false,
  }) => projects.upsertAll([
    Project(
      id: id,
      title: title ?? 'Title $id',
      outcome: outcome,
      areaId: areaId,
      status: status,
      sequential: sequential,
      createdAt: now,
      updatedAt: now,
    ),
  ]);

  Future<void> checklist(String itemId, List<String> titles) =>
      ChecklistRepository(
        db,
        FixedIdGenerator(),
      ).add(itemId, [for (final title in titles) (title: title, done: false)]);

  Future<void> file(String itemId) => attachments.upsertAll([
    Attachment(
      id: '$marker-file',
      itemId: itemId,
      kind: AttachmentKind.file,
      path: 'zqx.pdf',
      name: 'zqx.pdf',
      createdAt: now,
    ),
  ]);

  Future<void> context(String id, String name) =>
      contexts.upsert(GtdContext(id: id, name: name, icon: 'label', color: 0));

  Future<void> tag(String id, String name) => tags.upsert(
    Tag(id: id, name: name, isPerson: true),
    createdAt: now,
  );
}

final yesterday = now.subtract(const Duration(days: 1));
final longAgo = now.subtract(const Duration(days: 20));

/// Data of every kind the tools read. With [secret], also the same kinds in
/// and around an Area to hide, mixed in so order and positions would show.
Future<void> seed(World w, {required bool secret}) async {
  await w.areas.upsert(const Area(id: 'work', name: 'Work'));
  await w.context('home', '@home');
  await w.context('office', '@office');
  await w.tag('anna', 'Anna');
  if (secret) {
    await w.areas.upsert(const Area(id: 'zqx-area', name: 'Zqx health'));
    await w.context('zqx-context', '@zqx clinic');
    // A name that would make the visible one ambiguous.
    await w.context('zqx-context-2', 'home');
    await w.tag('zqx-tag', 'Zqx doctor');
    for (final status in ProjectStatus.values) {
      await w.project(
        'zqx-project-${status.name}',
        title: status == ProjectStatus.active
            ? 'Kitchen'
            : 'Zqx ${status.name}',
        areaId: 'zqx-area',
        outcome: 'Zqx paint',
        status: status,
        sequential: true,
      );
    }
    await w.sections.create(
      'zqx-project-active',
      'Zqx section',
      id: 'zqx-section',
    );
  }
  await w.project(
    'kitchen',
    title: 'Kitchen',
    areaId: 'work',
    outcome: 'A kitchen to cook in',
    sequential: true,
  );
  await w.project('loose', title: 'Garden');
  await w.project('held', title: 'Shed', status: ProjectStatus.onHold);
  await w.sections.create('kitchen', 'Walls', id: 'walls');
  if (secret) {
    await w.sections.create('kitchen', 'Zqx therapy', id: 'zqx-therapy');
    // First in line of a visible sequential Project.
    await w.item(
      'zqx-first',
      projectId: 'kitchen',
      areaId: 'zqx-area',
      order: -5,
      tagIds: ['anna'],
    );
    await w.item(
      'zqx-in-walls',
      projectId: 'kitchen',
      sectionId: 'walls',
      areaId: 'zqx-area',
      order: -4,
    );
    await w.item(
      'zqx-in-therapy',
      projectId: 'kitchen',
      sectionId: 'zqx-therapy',
      areaId: 'zqx-area',
    );
    // The only open thing in a visible Project.
    await w.item('zqx-in-loose', projectId: 'loose', areaId: 'zqx-area');
    for (final status in ItemStatus.values) {
      for (final (place, area, project) in [
        ('own', 'zqx-area', null),
        ('project', null, 'zqx-project-active'),
        // Its own visible Area does not bring it out of a hidden Project.
        ('both', 'work', 'zqx-project-active'),
      ]) {
        final id = 'zqx-$place-${status.name}';
        await w.item(
          id,
          title: 'Zqx paint $id',
          notes: 'Zqx paint notes',
          status: status,
          areaId: area,
          projectId: project,
          contextId: place == 'own' ? 'home' : 'zqx-context',
          dueAt: yesterday,
          focusedAt: switch (status) {
            ItemStatus.nextAction ||
            ItemStatus.waiting ||
            ItemStatus.calendar => now,
            _ => null,
          },
          updatedAt: longAgo,
          waitingOn: 'Zqx person',
          tagIds: ['anna', 'zqx-tag'],
        );
      }
    }
    await w.checklist('zqx-first', ['Zqx paint line']);
    await w.item('zqx-tagged', areaId: 'zqx-area', contextId: 'zqx-context-2');
    // What deleting a Project leaves of the capture it was made from.
    await w.item('zqx-orphan', status: ItemStatus.project);
    final reference = ReferenceSectionRepository(w.db);
    await reference.file(
      'zqx-project-reference',
      await reference.create('Zqx results'),
    );
    await w.file('zqx-own-inbox');
  }
  for (final status in ItemStatus.values) {
    if (status == ItemStatus.project) continue;
    await w.item(
      'open-${status.name}',
      title: 'Paint ${status.name}',
      notes: 'Paint notes',
      status: status,
      contextId: 'home',
      dueAt: status == ItemStatus.inbox ? null : yesterday,
      focusedAt: status == ItemStatus.nextAction ? now : null,
      updatedAt: longAgo,
      tagIds: ['anna'],
    );
  }
  await w.item('step-1', projectId: 'kitchen', areaId: 'work', order: 1);
  await w.item('step-2', projectId: 'kitchen', sectionId: 'walls', order: 2);
  await w.item('step-3', projectId: 'kitchen', sectionId: 'walls', order: 3);
  await w.item('at-office', areaId: 'work', contextId: 'office');
  await w.item('paused', projectId: 'held');
  await w.item(
    'weekly',
    recurrence: Recurrence.weekly,
    dueAt: now.add(const Duration(days: 1)),
  );
  if (secret) {
    // An occurrence the person already moved away, under the id the next one
    // would get.
    await w.item('daily', recurrence: Recurrence.daily, dueAt: now);
    await w.item(recurrenceSuccessorId('daily'), areaId: 'zqx-area');
  } else {
    await w.item('daily', recurrence: Recurrence.daily, dueAt: now);
  }
}

const _ids = [
  'nope',
  'zqx-area',
  'zqx-first',
  'zqx-own-inbox',
  'zqx-own-nextAction',
  'zqx-own-done',
  'zqx-own-trashed',
  'zqx-project-reference',
  'zqx-both-nextAction',
  'zqx-project-active',
  'zqx-project-onHold',
  'zqx-orphan',
];
const _itemIds = ['open-nextAction', 'open-done', 'step-1', ..._ids];
const _projectRefs = [
  'kitchen',
  'Kitchen',
  'Garden',
  'Shed',
  'Zqx onHold',
  ..._ids,
];
const _areaRefs = ['work', 'Work', 'Zqx health', ..._ids];
const _contextRefs = [
  'home',
  '@office',
  'zqx-context',
  'zqx-context-2',
  '@zqx clinic',
  ..._ids,
];

/// Arguments for every read tool, by name.
final Map<String, List<Map<String, Object?>>> reads = {
  'list_items': [
    for (final view in AssistantView.values) ...[
      {'view': view.name},
      {'view': view.name, 'limit': 1},
      for (final c in _contextRefs) {'view': view.name, 'context': c},
      for (final a in _areaRefs) {'view': view.name, 'area': a},
      for (final p in _projectRefs) {'view': view.name, 'project': p},
    ],
  ],
  'search': [
    for (final query in [
      'paint',
      'title',
      'notes',
      'anna',
      'doctor',
      'person',
      'kitchen',
      'results',
      'pdf',
      marker,
      'e',
      '%',
      '_',
    ]) ...[
      {'query': query},
      {'query': query, 'limit': 1},
    ],
  ],
  'get_item': [
    for (final id in _itemIds) {'id': id},
  ],
  'list_projects': [
    {},
    {'limit': 1},
    for (final s in ProjectStatus.values) {'status': s.name},
    for (final a in _areaRefs) {'area': a},
  ],
  'get_project': [
    for (final id in ['kitchen', 'loose', 'held', ..._ids]) ...[
      {'id': id},
      {'id': id, 'limit': 1},
    ],
  ],
  for (final list in ['list_contexts', 'list_areas', 'list_tags'])
    list: [
      {},
      {'limit': 1},
    ],
  'review_summary': [{}],
  'get_capabilities': [{}],
};

/// Arguments for every tool that writes.
final Map<String, List<Map<String, Object?>>> writes = {
  'capture': [
    {
      'items': [
        {'title': 'Buy paint', 'notes': 'Blue'},
      ],
    },
  ],
  'change_items': [
    // Every kind of change, on every id.
    for (final kind in AssistantChangeKind.values)
      {
        'reason': 'Because',
        'changes': [
          for (final id in _itemIds)
            {
              'type': kind.wireName,
              'id': id,
              'context': '@office',
              'project': 'Kitchen',
              'due': '2026-12-20',
              'title': 'New $id',
              'notes': 'New',
            },
        ],
      },
    // Every place to move to.
    {
      'reason': 'Because',
      'changes': [
        for (final p in _projectRefs)
          {'type': 'set_project', 'id': 'at-office', 'project': p},
      ],
    },
    {
      'reason': 'Because',
      'changes': [
        for (final c in _contextRefs)
          {'type': 'set_context', 'id': 'at-office', 'context': c},
      ],
    },
    {
      'reason': 'Because',
      'changes': [
        {'type': 'complete', 'id': 'weekly'},
      ],
    },
  ],
  'plan_project': [
    for (final id in ['kitchen', 'zqx-project-active', 'missing'])
      {
        'projectId': id,
        'requestId': 'append-$id',
        'reason': 'Prepare',
        'actions': [
          {'title': 'Bring brushes'},
        ],
      },
    for (final id in ['walls', 'zqx-section', 'missing'])
      {
        'projectId': 'kitchen',
        'requestId': 'section-$id',
        'reason': 'Prepare',
        'actions': [
          {'title': 'Measure', 'sectionId': id},
        ],
      },
  ],
  'create_project': [
    for (final area in [null, ..._areaRefs])
      {
        'title': 'Attic',
        'area': ?area,
        'actions': ['Measure it'],
      },
  ],
};

/// Calls each tool in [calls] with each of its arguments in both worlds, to
/// the last page, and expects the same answers.
Future<void> expectSame(
  World a,
  World b,
  Map<String, List<Map<String, Object?>>> calls,
) async {
  for (final MapEntry(key: tool, value: all) in calls.entries) {
    for (var args in all) {
      for (String? cursor = ''; cursor != null;) {
        if (cursor.isNotEmpty) args = {...args, 'cursor': cursor};
        final answer = await a.call(tool, args);
        expect(answer, await b.call(tool, args), reason: '$tool $args');
        // An answer may repeat what was asked, and nothing else.
        if (!jsonEncode(args).toLowerCase().contains(marker)) {
          expect(
            answer.toLowerCase(),
            isNot(contains(marker)),
            reason: '$tool $args',
          );
        }
        cursor = RegExp(r'nextCursor\\":\\"([^\\]+)').firstMatch(answer)?[1];
      }
    }
  }
}

/// Every answer to the reads that name nothing hidden.
Future<String> readAll(World w) async {
  final out = StringBuffer();
  for (final MapEntry(key: tool, value: all) in reads.entries) {
    for (final args in all) {
      if (jsonEncode(args).toLowerCase().contains(marker)) continue;
      out.writeln(await w.call(tool, args));
    }
  }
  return out.toString().toLowerCase();
}

void main() {
  late World full;
  late World bare;

  setUp(() {
    full = World('full');
    bare = World('bare');
  });

  tearDown(() async {
    await full.close();
    await bare.close();
  });

  Future<void> hide(World w) async =>
      w.limits.hide((await w.areas.getById('zqx-area'))!);

  test('every tool the server offers is covered here', () async {
    await full.connect();
    await bare.connect();
    final offered = await full.connection.listTools(ListToolsRequest());
    expect(
      {for (final t in offered.tools) t.name},
      {...reads.keys, ...writes.keys},
      reason: 'Add a new tool, with many arguments, to the leak tests',
    );
  });

  test('with nothing hidden the markers do show', () async {
    await seed(full, secret: true);
    await full.connect();
    await bare.connect();
    final all = await readAll(full);
    for (final text in [
      'zqx health',
      'zqx clinic',
      'zqx doctor',
      'zqx therapy',
      'zqx paint',
      'zqx-orphan',
    ]) {
      expect(all, contains(text));
    }
  });

  test('a hidden Area answers as if what is in it did not exist', () async {
    await seed(full, secret: true);
    await seed(bare, secret: false);
    await hide(full);
    await full.connect();
    await bare.connect();
    await expectSame(full, bare, reads);
    // While anything is hidden, a context leaves the list with its last
    // visible Item. So that the changes below do the same to both, hide
    // something that holds nothing.
    const empty = Area(id: 'zqx-empty', name: 'Zqx empty');
    await bare.areas.upsert(empty);
    await bare.limits.hide(empty);
    await expectSame(full, bare, reads);
    await expectSame(full, bare, writes);
    // And after all those changes.
    await expectSame(full, bare, reads);
    // Nothing hidden was touched.
    expect(
      (await full.items.getById('zqx-own-nextAction'))!.title,
      startsWith('Zqx paint'),
    );
    expect(await full.items.getForProject('zqx-project-active'), isNotEmpty);
  });

  test(
    'completing says nothing of a next occurrence moved out of sight',
    () async {
      await seed(full, secret: true);
      await hide(full);
      await full.connect();
      await bare.connect();
      final answer = await full.call('change_items', {
        'reason': 'Done',
        'changes': [
          {'type': 'complete', 'id': 'daily'},
        ],
      });
      expect(answer, contains('applied'));
      expect(answer, isNot(contains(recurrenceSuccessorId('daily'))));
    },
  );

  group('what was hidden stays hidden', () {
    setUp(() async {
      await seed(full, secret: true);
      await hide(full);
      await full.connect();
      await bare.connect();
      expect(await readAll(full), isNot(contains(marker)));
    });

    test('when its Area is deleted, until the person decides', () async {
      await full.areas.delete('zqx-area');
      final answers = await readAll(full);
      expect(answers, isNot(contains(marker)));
      // What has a visible Area still shows; the rest cannot be told apart.
      expect(answers, contains('at-office'));
      expect(answers, isNot(contains('open-inbox')));

      final lost = (await full.limits.get()).hiddenAreas.single;
      await full.limits.forget(lost);
      expect(await readAll(full), contains('zqx-own-inbox'));
    });

    test('when its Area comes back under another id', () async {
      await full.areas.delete('zqx-area');
      await full.areas.upsert(const Area(id: 'zqx-new', name: ' zqx Health'));
      for (final id in ['zqx-project-active', 'zqx-project-done']) {
        await full.project(id, areaId: 'zqx-new');
      }
      await full.item('zqx-again', areaId: 'zqx-new');
      final answers = await full.call('search', {'query': 'again'});
      expect(answers, contains(r'total\":0'));
      expect(
        (await full.call('list_areas', {})).toLowerCase(),
        isNot(contains(marker)),
      );
    });

    test('when an Area of the same name is made after it', () async {
      await full.areas.delete('zqx-area');
      await full.areas.upsert(const Area(id: 'zqx-new', name: 'Zqx health'));
      await full.item('zqx-again', areaId: 'zqx-new');
      // What was in the old one still has no Area.
      expect(await readAll(full), isNot(contains(marker)));

      // Showing what has no Area does not show the new one.
      await full.limits.forget((await full.limits.get()).hiddenAreas.single);
      final answers = await readAll(full);
      expect(answers, contains('zqx-own-inbox'));
      expect(answers, isNot(contains('zqx-again')));
      expect(answers, isNot(contains('zqx health')));
    });

    test('when its Area was renamed before it was replaced', () async {
      await full.areas.upsert(const Area(id: 'zqx-area', name: 'Zqx body'));
      expect((await full.limits.get()).hiddenAreas.single.name, 'Zqx body');
      await full.areas.delete('zqx-area');
      await full.areas.upsert(const Area(id: 'zqx-new', name: 'Zqx body'));
      expect(
        (await full.call('list_areas', {})).toLowerCase(),
        isNot(contains(marker)),
      );
    });

    test('when its Project is deleted', () async {
      await full.projects.delete('zqx-project-active');
      expect(
        (await full.items.getById('zqx-project-nextAction'))!.areaId,
        'zqx-area',
      );
      final answers = await readAll(full);
      expect(answers, isNot(contains('zqx-project-')));
    });

    test('when the last Item with a tag or context is gone', () async {
      for (final id in await full.items.existingIds([
        for (final place in await full.items.places())
          if (place.id.startsWith(marker)) place.id,
      ])) {
        await full.items.delete(id);
      }
      expect(await readAll(full), isNot(contains(marker)));
    });

    test('when the limits cannot be read: the call fails', () async {
      await full.db.customStatement('DROP TABLE assistant_hidden_areas');
      for (final tool in reads.keys) {
        final answer = await full.call(tool, reads[tool]!.first);
        expect(answer, contains('Trayzero could not do that.'));
      }
      await full.db.customStatement(
        'DROP TRIGGER assistant_hidden_area_renamed',
      );
    });
  });

  test('hiding and showing an Area takes effect on a live session', () async {
    await seed(full, secret: true);
    await full.connect();
    await bare.connect();
    expect(await readAll(full), contains(marker));
    await hide(full);
    expect(await readAll(full), isNot(contains('zqx health')));
    await full.limits.show((await full.areas.getById('zqx-area'))!);
    expect(await readAll(full), contains('zqx health'));
  });

  group('notes off', () {
    /// The same data, with or without anything that counts as notes.
    Future<void> seedNotes(World w, {required bool notes}) async {
      String? text(String s) => notes ? '$marker $s' : null;
      await w.project('p', title: 'Kitchen', outcome: text('outcome'));
      for (final status in ItemStatus.values) {
        await w.item(
          'i-${status.name}',
          title: 'Paint ${status.name}',
          notes: text('paint the wall'),
          status: status,
          projectId: status == ItemStatus.project ? 'p' : null,
        );
      }
      await w.item('step', projectId: 'p', notes: text('same'));
      if (notes) {
        await w.file('i-inbox');
        await w.checklist('step', ['$marker same', 'wall']);
      }
      await w.limits.setIncludeNotes(false);
    }

    final noteReads = {
      ...reads,
      'search': [
        for (final q in [
          'paint',
          'wall',
          'outcome',
          'same',
          marker,
          'pdf',
          '%',
        ])
          {'query': q},
      ],
      'get_item': [
        for (final s in ItemStatus.values) {'id': 'i-${s.name}'},
        {'id': 'step'},
      ],
      'get_project': [
        {'id': 'p'},
      ],
    };

    test('no tool shows, finds or replaces notes', () async {
      await seedNotes(full, notes: true);
      await seedNotes(bare, notes: false);
      await full.connect();
      await bare.connect();
      await expectSame(full, bare, noteReads);
      await expectSame(full, bare, {
        'change_items': [
          for (final id in ['step', 'i-inbox', 'i-done', 'nope'])
            for (final notes in ['$marker same', 'New', null])
              {
                'reason': 'Because',
                'changes': [
                  {'type': 'set_notes', 'id': id, 'notes': notes},
                  {'type': 'rename', 'id': id, 'title': 'T $notes'},
                ],
              },
        ],
      });
      // Other changes keep the notes the assistant did not see.
      final step = (await full.items.getById('step'))!;
      expect(step.title, 'T null');
      expect(step.notes, '$marker same');
      expect(
        await full.call('get_item', {'id': 'step'}),
        contains('notesShared'),
      );
    });

    test('takes effect on a live session, both ways', () async {
      await seedNotes(full, notes: true);
      await full.connect();
      await bare.connect();
      Future<String> step() => full.call('get_item', {'id': 'step'});
      expect(await step(), isNot(contains(marker)));
      await full.limits.setIncludeNotes(true);
      expect(await step(), contains('$marker same'));
      expect(await step(), contains('checklist'));
      // A value that cannot be read means off.
      await full.db.customStatement(
        "UPDATE assistant_settings SET value = 'maybe'",
      );
      expect(await step(), isNot(contains(marker)));
    });
  });
}

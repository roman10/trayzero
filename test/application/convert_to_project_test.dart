import 'package:cleartray/application/convert_to_project.dart';
import 'package:cleartray/application/save_item.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

class _FailingItems extends ItemRepository {
  _FailingItems(super.db, super.clock);

  @override
  Future<void> upsert(Item item) async => throw StateError('disk full');
}

void main() {
  late AppDatabase db;
  late ItemRepository items;
  late ProjectRepository projects;
  late FakeNotificationScheduler scheduler;
  late FakeClock clock;
  late FixedIdGenerator ids;
  late SaveItem saveItem;
  late ConvertToProject convertToProject;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = FakeClock(DateTime(2026, 5, 14, 12));
    ids = FixedIdGenerator(['proj-1']);
    items = ItemRepository(db, clock);
    projects = ProjectRepository(db);
    scheduler = FakeNotificationScheduler();
    saveItem = SaveItem(items: items, scheduler: scheduler, clock: clock);
    convertToProject = ConvertToProject(
      database: db,
      projects: projects,
      saveItem: saveItem,
      clock: clock,
      ids: ids,
    );
  });

  tearDown(() async => db.close());

  Item captured() => Item(
        id: 'i1',
        title: 'Plan offsite',
        notes: 'Everyone aligned and booked',
        status: ItemStatus.inbox,
        createdAt: DateTime(2026, 5, 14, 10),
        updatedAt: DateTime(2026, 5, 14, 10),
      );

  String firstActionTitle(Item item, [Locale locale = const Locale('en')]) =>
      lookupAppLocalizations(locale).projectFirstActionTitle(item.title);

  Future<({Project project, Item firstAction})> convert(Item item) =>
      convertToProject(item, firstActionTitle: firstActionTitle(item));

  test('creates an active project carrying the captured title and outcome',
      () async {
    final result = await convert(captured());

    expect(result.project.id, 'proj-1');
    expect(result.project.title, 'Plan offsite');
    expect(result.project.outcome, 'Everyone aligned and booked');
    expect(result.project.status, ProjectStatus.active);
    expect(result.project.createdAt, DateTime(2026, 5, 14, 12));

    final stored = await projects.getById('proj-1');
    expect(stored?.title, 'Plan offsite');
  });

  for (final directArea in [null, 'Home']) {
    test(
      'preserves the effective Area on conversion (override: $directArea)',
      () async {
        final areas = AreaRepository(db);
        for (final name in ['Home', 'School']) {
          await areas.upsert(Area(id: name, name: name));
        }
        await projects.upsert(
          Project(
            id: 'source',
            title: 'School fair',
            areaId: 'School',
            status: ProjectStatus.active,
            createdAt: clock.now(),
            updatedAt: clock.now(),
          ),
        );
        final result = await convert(
          captured().copyWith(projectId: 'source', areaId: directArea),
        );
        expect(
          (await projects.getById(result.project.id))!.areaId,
          directArea ?? 'School',
        );
        expect(result.firstAction.areaId, directArea);
      },
    );
  }

  test('reshapes the original item into the project first next-action',
      () async {
    final result = await convert(captured());

    expect(result.firstAction.id, 'i1');
    expect(result.firstAction.status, ItemStatus.nextAction);
    expect(result.firstAction.projectId, 'proj-1');
    expect(result.firstAction.title,
        'Define next action for "Plan offsite"');
  });

  test('saves the first action title in the caller\'s app language',
      () async {
    final result = await convertToProject(
      captured(),
      firstActionTitle: firstActionTitle(captured(), const Locale('de')),
    );

    const german = 'Nächsten Schritt festlegen für „Plan offsite“';
    expect(result.firstAction.title, german);
    expect((await items.getById('i1'))?.title, german);
  });

  test('every app language translates the first action title', () {
    final english = firstActionTitle(captured());
    for (final locale in AppLocalizations.supportedLocales) {
      final title = firstActionTitle(captured(), locale);
      expect(title, contains('Plan offsite'), reason: '$locale');
      if (locale.languageCode != 'en') {
        expect(title, isNot(english), reason: '$locale');
      }
    }
  });

  test('persists the first action through SaveItem (clock-stamped)',
      () async {
    await convert(captured());

    final stored = await items.getById('i1');
    expect(stored?.status, ItemStatus.nextAction);
    expect(stored?.projectId, 'proj-1');
    expect(stored?.updatedAt, DateTime(2026, 5, 14, 12));
  });

  test('routes notification reconciliation through SaveItem', () async {
    // No dueAt / deferUntil → SaveItem cancels the due, defer, soon ids.
    await convert(captured());
    expect(scheduler.cancelled, hasLength(3));
  });

  test('drops a captured due date — the first action is a next action',
      () async {
    // Option A: the reshaped first action is a next action, which never
    // carries a hard `dueAt`, so no "Due:" reminder is scheduled and the
    // stored date is cleared rather than silently surfacing nowhere.
    final result = await convert(
        captured().copyWith(dueAt: DateTime(2026, 5, 20, 9)));
    expect(result.firstAction.dueAt, isNull);
    expect((await items.getById('i1'))?.dueAt, isNull);
    expect(scheduler.scheduled.any((s) => s.title.startsWith('Due')),
        isFalse);
  });

  test('a failed item write rolls back the project — no orphan, no '
      'duplicate on retry', () async {
    final failing = ConvertToProject(
      database: db,
      projects: projects,
      saveItem: SaveItem(
          items: _FailingItems(db, clock), scheduler: scheduler, clock: clock),
      clock: clock,
      ids: ids,
    );
    await expectLater(
      failing(captured(), firstActionTitle: firstActionTitle(captured())),
      throwsStateError,
    );

    expect(await projects.getById('proj-1'), isNull);
    expect(scheduler.cancelled, isEmpty);
  });
}

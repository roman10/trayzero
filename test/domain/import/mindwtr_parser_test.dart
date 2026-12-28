import 'dart:io';

import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/import/import_plan.dart';
import 'package:cleartray/domain/import/import_resolution.dart';
import 'package:cleartray/domain/import/mindwtr_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ResolvedImport readExport(String name) {
    final file = File('test/fixtures/import/$name.csv');
    var id = 0;
    return resolveImport(
      parseMindwtr(file.readAsStringSync()),
      existingContexts: [],
      existingProjects: [],
      newId: () => 'id${id++}',
      now: DateTime(2026, 11, 28),
    );
  }

  test(
    'Mindwtr mobile export keeps quoted text, tags and unanchored recurrence',
    () {
      final result = readExport('mindwtr_export');
      final first = result.items.first;
      expect(first.title, 'Grüße 😀 "quoted", comma');
      expect(first.notes, 'two\nlines');
      expect(first.status, ItemStatus.inbox);
      expect(first.contextId, result.newContexts.single.id);
      expect(result.newContexts.single.name, '@desk');
      expect(result.newTags.single.name, 'home');
      expect(result.itemTagIds[first.id], [result.newTags.single.id]);
      final weekly = result.items[1];
      expect(weekly.recurrence, isNull);
      expect(weekly.notes, contains('FREQ=WEEKLY'));
      expect(result.warnings, {ImportWarning.repeatInNotes: 1});
    },
  );

  test('exporter output preserves GTD meaning through Trayzero resolution', () {
    final result = readExport('mindwtr_gtd');
    final [waiting, plants, filter, done] = result.items;
    final project = result.newProjects.single;
    final area = result.newAreas.single;
    expect(area.name, 'Work');
    expect(project.title, 'Marketing');
    expect(project.areaId, area.id);
    expect(waiting.projectId, project.id);
    expect(waiting.areaId, isNull);
    expect(waiting.status, ItemStatus.waiting);
    expect(waiting.waitingOn, 'Alex');
    expect(waiting.energy, Energy.low);
    expect(waiting.priority, ActionPriority.high);
    expect(waiting.notes, isNot(contains('Priority:')));
    expect(waiting.deferUntil, DateTime(2026, 9, 1));
    expect(waiting.dueAt!.toUtc(), DateTime.utc(2026, 9, 5, 14, 30));
    expect(result.newContexts.single.name, '@phone');
    expect(waiting.contextId, result.newContexts.single.id);
    expect(
      result.newTags.map((t) => t.name),
      unorderedEquals(['home', 'urgent', 'review']),
    );
    expect(waiting.notes, isNot(contains('Draft copy')));
    expect(result.checklists[waiting.id]!.map((i) => (i.title, i.done)), [
      ('Draft copy', true),
      ('Get approval', false),
    ]);
    // The Section column becomes a real section of the project (ADR 0015).
    expect(waiting.notes, isNot(contains('Section:')));
    expect(result.newSections.single.title, 'Launch');
    expect(result.newSections.single.projectId, project.id);
    expect(waiting.sectionId, result.newSections.single.id);
    expect(plants.areaId, area.id);
    expect(plants.projectId, isNull);
    expect(plants.status, ItemStatus.calendar);
    expect(plants.dueAt, DateTime(2026, 11, 30));
    expect(plants.recurrence, Recurrence.weekly);
    expect(filter.dueAt, DateTime(2026, 12, 1));
    expect(filter.recurrence, isNull);
    expect(filter.notes, contains('X-MINDWTR-STRATEGY=FLUID'));
    expect(done.status, ItemStatus.done);
    expect(
      done.completedAt!.toUtc(),
      DateTime.utc(2026, 9, 5, 14, 30, 45, 321),
    );
    expect(result.warnings, {
      ImportWarning.repeatInNotes: 1,
      ImportWarning.datedToCalendar: 2,
      ImportWarning.detailsInNotes: 1,
      ImportWarning.completedSkipped: 1,
    });
  });

  test(
    'invalid deadlines stay visible and archived rows never become actions',
    () {
      final plan = parseMindwtr(
        'ID,Title,Status,Contexts,Energy,Due Date,Cancelled At\n'
        '1,Call supplier,next,@phone,high,2026-02-30,\n'
        '2,Cancelled purchase,next,,low,,2026-04-01T18:30:00Z',
      );
      expect(plan.mindwtrDetails!.sourceRows, 2);
      expect(plan.mindwtrDetails!.cancelled, ['Cancelled purchase']);
      expect(plan.mindwtrDetails!.archived, isEmpty);
      expect(plan.mindwtrDetails!.oneTime, isEmpty);
      expect(plan.items.single.status, ItemStatus.nextAction);
      expect(plan.items.single.energy, Energy.high);
      expect(plan.items.single.dueAt, isNull);
      expect(plan.items.single.notes, contains('2026-02-30'));
      expect(plan.warnings, {
        ImportWarning.unparsedDate: 1,
        ImportWarning.completedSkipped: 1,
      });
    },
  );

  test(
    'blank IDs stay separate and repeated IDs within a file are skipped',
    () {
      final plan = parseMindwtr(
        'Title,Status,Contexts,Energy,ID\n'
        'One,next,,,abc\nTwo,next,,,abc\nSame,next,,,\nSame,next,,,',
      );
      expect(plan.items.map((i) => i.title), ['One', 'Same', 'Same']);
      expect(plan.mindwtrDetails!.alreadyImported, 0);
      expect(plan.mindwtrDetails!.repeatedRows, 1);
    },
  );

  test(
    'known priorities map directly and unfamiliar values survive in notes',
    () {
      final plan = parseMindwtr(
        'Title,Status,Contexts,Energy,ID,Priority\n'
        'Medium,next,,,1,medium\nUnknown,next,,,2,custom\nBlank,next,,,3,',
      );
      final [medium, unknown, blank] = plan.items;
      expect(medium.priority, ActionPriority.medium);
      expect(medium.notes, isNull);
      expect(unknown.priority, isNull);
      expect(unknown.notes, 'Priority: custom');
      expect(blank.priority, isNull);
      expect(blank.notes, isNull);
      expect(plan.warnings, {ImportWarning.detailsInNotes: 1});
    },
  );

  test('invalid end dates and instant cutoffs keep the one-time warning', () {
    for (final until in ['20260230', '20261211T080000Z']) {
      final plan = parseMindwtr(
        'Title,Status,Contexts,Energy,ID,Start Date,Recurrence\n'
        'Report,next,,,r,2026-11-27,FREQ=WEEKLY;UNTIL=$until',
      );
      expect(plan.items.single.repeat, isNull);
      expect(plan.mindwtrDetails!.oneTime, ['Report']);
      expect(plan.items.single.notes, contains('UNTIL=$until'));
    }
  });

  test('rejects another app’s CSV before writing anything', () {
    expect(
      () => parseMindwtr('Title,Status\nUnrelated,next'),
      throwsA(isA<ImportFormatException>()),
    );
  });
}

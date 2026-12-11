import 'dart:io';

import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/import/import_choice.dart';
import 'package:cleartray/domain/import/import_plan.dart';
import 'package:cleartray/domain/import/mindwtr_parser.dart';
import 'package:flutter_test/flutter_test.dart';

ImportPlan _plan() {
  final b = ImportPlanBuilder();
  final home = b.project('Kitchen', area: 'Home');
  b.project('Someday trip', area: 'Travel');
  b.area('Health');
  b.add(ImportedItem(title: 'Measure wall', project: home, area: 'Home'));
  b.add(ImportedItem(title: 'Get quotes', project: home, area: 'Home'));
  b.add(const ImportedItem(title: 'Call dentist', status: ItemStatus.inbox));
  b.add(const ImportedItem(title: 'Renew passport'));
  b.add(const ImportedItem(title: 'Back up laptop'));
  return b.build(ImportSourceApp.todoist);
}

List<String> _titles(ImportPlan plan) => [for (final i in plan.items) i.title];

void main() {
  test('groups list each Project, then loose tasks by status', () {
    final choice = ImportChoice(_plan());
    expect([for (final g in choice.groups) g.project], [0, 1, null, null]);
    expect(
      [for (final g in choice.groups) g.status],
      [null, null, ItemStatus.inbox, ItemStatus.nextAction],
    );
    expect(choice.groups[0].items, [0, 1]);
    expect(choice.groups[1].items, isEmpty);
    expect(choice.groups[3].items, [3, 4]);
  });

  test('everything starts ticked and the plan passes through', () {
    final plan = _plan();
    final choice = ImportChoice(plan);
    expect(choice.skipsAny, isFalse);
    expect(choice.chosenTasks, 5);
    expect(identical(choice.chosenPlan, plan), isTrue);
    for (final g in choice.groups) {
      expect(choice.stateOf(g), ImportChoiceState.all);
    }
  });

  test('a Project whose tasks are all unticked is left out with its Area', () {
    var choice = ImportChoice(_plan());
    final kitchen = choice.groups[0];
    choice = choice.toggleItem(0);
    expect(choice.stateOf(kitchen), ImportChoiceState.some);
    expect(_titles(choice.chosenPlan), [
      'Get quotes',
      'Call dentist',
      'Renew passport',
      'Back up laptop',
    ]);
    expect(choice.chosenPlan.projects.map((p) => p.title), [
      'Kitchen',
      'Someday trip',
    ]);
    choice = choice.toggleItem(1);
    expect(choice.stateOf(kitchen), ImportChoiceState.none);
    final plan = choice.chosenPlan;
    expect(plan.projects.map((p) => p.title), ['Someday trip']);
    // Home only came from the Kitchen Project; Health stands alone.
    expect(plan.areas, ['Health']);
    expect(choice.chosenTasks, 3);
  });

  test('a partly ticked group unticks wholly, then ticks wholly', () {
    var choice = ImportChoice(_plan());
    final next = choice.groups[3];
    choice = choice.toggleItem(3);
    expect(choice.stateOf(next), ImportChoiceState.some);
    choice = choice.toggleGroup(next);
    expect(choice.stateOf(next), ImportChoiceState.none);
    expect(_titles(choice.chosenPlan), [
      'Measure wall',
      'Get quotes',
      'Call dentist',
    ]);
    choice = choice.toggleGroup(next);
    expect(choice.stateOf(next), ImportChoiceState.all);
    expect(choice.skipsAny, isFalse);
  });

  test('a Project without tasks has its own tick', () {
    var choice = ImportChoice(_plan());
    final trip = choice.groups[1];
    choice = choice.toggleGroup(trip);
    expect(choice.stateOf(trip), ImportChoiceState.none);
    expect(choice.chosenTasks, 5);
    expect(choice.chosenPlan.projects.map((p) => p.title), ['Kitchen']);
    expect(choice.chosenPlan.areas, ['Health']);
  });

  test('clearing all leaves nothing to import but standalone Areas', () {
    var choice = ImportChoice(_plan()).chooseAll(false);
    expect(choice.chosenTasks, 0);
    expect(choice.chosenPlan.items, isEmpty);
    expect(choice.chosenPlan.projects, isEmpty);
    expect(choice.chosenPlan.areas, ['Health']);
    choice = choice.chooseAll(true);
    expect(choice.skipsAny, isFalse);
  });

  test('out-of-range taps change nothing', () {
    final choice = ImportChoice(_plan());
    expect(identical(choice.toggleItem(99), choice), isTrue);
  });

  test('Mindwtr Projects with one name in two Areas are separate', () {
    final plan = parseMindwtr(
      File('test/fixtures/import/mindwtr_renewals.csv').readAsStringSync(),
    );
    var choice = ImportChoice(plan);
    final projectGroups = choice.groups.where((g) => g.project != null);
    expect(projectGroups, hasLength(2));
    for (final g in projectGroups) {
      expect(g.items, hasLength(1));
    }
    choice = choice.toggleGroup(projectGroups.first);
    expect(choice.chosenPlan.projects, hasLength(1));
    expect(
      choice.chosenPlan.projects.single.area,
      isNot(plan.projects[0].area),
    );
    expect(_titles(choice.chosenPlan), [
      'Renew library card',
      'Approve print proof',
    ]);
  });

  test('a re-read plan keeps only what was chosen', () {
    final csv = File('test/fixtures/import/mindwtr_gtd.csv').readAsStringSync();
    final full = parseMindwtr(csv);
    final choice = ImportChoice(full).toggleItem(1);
    final chosen = choice.chosenPlan;
    expect(chosen.items, hasLength(full.items.length - 1));
    // Something imported meanwhile: the re-read skips it as well.
    final reparsed = parseMindwtr(csv, existingIds: {full.items[0].stableId!});
    final limited = limitToChosen(reparsed, chosen);
    expect(_titles(limited), [
      for (final (i, item) in full.items.indexed)
        if (i > 1) item.title,
    ]);
    expect(limited.mindwtrDetails!.alreadyImported, 1);
    // Nothing left out: the re-read passes through.
    expect(_titles(limitToChosen(reparsed, full)), _titles(reparsed));
  });

  test('unticked tasks take their warnings out of the counts', () {
    final b = ImportPlanBuilder()..warn(ImportWarning.unreadableRows, 2);
    b.add(
      const ImportedItem(
        title: 'Fix tap',
        warnings: {ImportWarning.unparsedDate: 1, ImportWarning.notImported: 1},
      ),
    );
    b.add(
      const ImportedItem(
        title: 'Oil hinge',
        warnings: {ImportWarning.unparsedDate: 1},
      ),
    );
    final plan = b.build(ImportSourceApp.todoist);
    expect(plan.warnings, {
      ImportWarning.unreadableRows: 2,
      ImportWarning.unparsedDate: 2,
      ImportWarning.notImported: 1,
    });
    var choice = ImportChoice(plan).toggleItem(0);
    expect(choice.chosenPlan.warnings, {
      ImportWarning.unreadableRows: 2,
      ImportWarning.unparsedDate: 1,
    });
    // File-level warnings stay with nothing ticked.
    choice = choice.chooseAll(false);
    expect(choice.chosenPlan.warnings, {ImportWarning.unreadableRows: 2});
  });

  test('Mindwtr notes and one-time tasks follow the checklist', () {
    final csv = File('test/fixtures/import/mindwtr_gtd.csv').readAsStringSync();
    final full = parseMindwtr(csv);
    expect(_titles(full), [
      'Draft launch email',
      'Water plants',
      'Replace filter',
      'Sent receipt',
    ]);
    // Water plants' weekly repeat maps; Replace filter's fluid one cannot.
    expect(full.mindwtrDetails!.oneTime, ['Replace filter']);
    expect(full.warnings, {
      ImportWarning.detailsInNotes: 1,
      ImportWarning.repeatInNotes: 1,
      ImportWarning.completedSkipped: 1,
    });
    var choice = ImportChoice(full).toggleItem(2);
    expect(choice.chosenPlan.mindwtrDetails!.oneTime, isEmpty);
    expect(choice.chosenPlan.warnings, {
      ImportWarning.detailsInNotes: 1,
      ImportWarning.completedSkipped: 1,
    });
    // Rows that never become tasks are reported as before.
    expect(choice.chosenPlan.mindwtrDetails!.archived, ['Retired plan']);
    expect(choice.chosenPlan.mindwtrDetails!.sourceRows, 5);
    choice = choice.toggleItem(0);
    expect(choice.chosenPlan.warnings, {ImportWarning.completedSkipped: 1});
    // The write-time re-read is narrowed the same way.
    final limited = limitToChosen(parseMindwtr(csv), choice.chosenPlan);
    expect(limited.mindwtrDetails!.oneTime, isEmpty);
    expect(limited.warnings, {ImportWarning.completedSkipped: 1});
  });

  test('one-time tasks sharing a title are told apart', () {
    final plan = parseMindwtr(
      'Title,Status,Contexts,Energy,ID,Due Date,Recurrence\n'
      'Water plants,next,,,a,2026-12-01,FREQ=WEEKLY;COUNT=3\n'
      'Water plants,next,,,b,2026-12-02,FREQ=WEEKLY;COUNT=3\n'
      'Feed cat,next,,,c,2026-12-03,FREQ=DAILY;COUNT=5',
    );
    expect(plan.mindwtrDetails!.oneTime, [
      'Water plants',
      'Water plants',
      'Feed cat',
    ]);
    final choice = ImportChoice(plan).toggleItem(1);
    expect(choice.chosenPlan.mindwtrDetails!.oneTime, [
      'Water plants',
      'Feed cat',
    ]);
    expect(choice.chosenPlan.warnings[ImportWarning.repeatInNotes], 2);
    final limited = limitToChosen(
      parseMindwtr(plan.mindwtrDetails!.text!),
      choice.chosenPlan,
    );
    expect(limited.mindwtrDetails!.oneTime, ['Water plants', 'Feed cat']);
  });
}

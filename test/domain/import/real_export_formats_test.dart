import 'dart:convert';
import 'dart:io';

import 'package:cleartray/application/import_from_app.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/import/import_plan.dart';
import 'package:cleartray/domain/import/mindwtr_parser.dart';
import 'package:cleartray/domain/import/ticktick_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

/// Fixtures here are byte copies of files from the source apps' own
/// repositories (see test/fixtures/import/README.md for provenance).
String fixture(String name) =>
    utf8.decode(File('test/fixtures/import/$name').readAsBytesSync());

ImportedItem byTitle(ImportPlan plan, String title) =>
    plan.items.singleWhere((i) => i.title == title);

void main() {
  setUpAll(tzdata.initializeTimeZones);

  group('Mindwtr real exports', () {
    test('the upstream backup is a bare data file and matches its CSV', () {
      final json = parseMindwtr(fixture('mindwtr_rn_backup.json'));
      expect(json.mindwtrDetails!.format, MindwtrFormat.json);
      expect(json.items.map((i) => i.title), [
        'Grüße 😀 "quoted", comma',
        'Weekly review',
        'Plain',
      ]);
      // The same three tasks in the CSV are recognized by ID, not duplicated.
      final csv = parseMindwtr(
        fixture('mindwtr_export.csv'),
        existingIds: {for (final i in json.items) i.stableId!},
      );
      expect(csv.items, isEmpty);
      expect(csv.mindwtrDetails!.alreadyImported, 3);
    });

    ImportedItem weekly(String rule) {
      final plan = parseMindwtr(
        'Title,Status,Contexts,Energy,ID,Due Date,Recurrence\n'
        'Run,next,,,r1,2026-11-30,"$rule"\n',
      );
      return plan.items.single;
    }

    test('WKST=MO, which Mindwtr writes on weekly repeats, still repeats', () {
      final item = weekly('FREQ=WEEKLY;BYDAY=MO,WE;WKST=MO');
      expect(item.repeat!.byWeekdays, [1, 3]);
      expect(weekly('FREQ=WEEKLY;WKST=SU').repeat, isNotNull);
    });

    test('a week start that can move occurrences stays a note', () {
      expect(
        weekly('FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,SU;WKST=SU').repeat,
        isNull,
      );
    });

    test('an encrypted sync file is named, not called unreadable', () {
      ImportFailure failure(void Function() run) {
        try {
          run();
        } on ImportFormatException catch (e) {
          return e.failure;
        }
        fail('expected a failure');
      }

      final bytes = [...ascii.encode('MWENC1'), 1, 0, 0, 0, 0xFF, 0x80];
      expect(failure(() => decodeImportText(bytes)), ImportFailure.encrypted);
      expect(
        failure(() => parseMindwtr('MWENC1\u0001')),
        ImportFailure.encrypted,
      );
    });
  });

  group('TickTick exports from the Vikunja test data', () {
    test('the header block, empty cells and checklist kind are read', () {
      final plan = parseTickTick(fixture('ticktick_vikunja_export.csv'));
      expect(plan.items, hasLength(9));
      expect(plan.projects.map((p) => p.title), ['Project Alpha', 'Shopping']);
      expect(plan.warnings[ImportWarning.completedSkipped], 2);
      expect(
        byTitle(plan, 'Checklist example').notes,
        'This is a checklist task with multiple items',
      );
      expect(byTitle(plan, 'Subtask example').notes, contains('Subtask of'));
      expect(byTitle(plan, 'Welcome task').status, ItemStatus.inbox);
    });

    test('all-day dates are the local day of the task time zone', () {
      final plan = parseTickTick(fixture('ticktick_vikunja_export.csv'));
      // Local midnight in Berlin is 23:00 or 22:00 UTC the day before.
      expect(
        byTitle(plan, 'Task with reminder and dates').dueAt,
        DateTime(2018, 12, 12),
      );
      expect(byTitle(plan, 'Task with due date').dueAt, DateTime(2023, 3, 29));
      // No zone: 22:00 UTC can only be midnight to the east.
      expect(byTitle(plan, 'Welcome task').dueAt, DateTime(2023, 6, 14));
    });

    test('space-separated dates without an offset are wall time', () {
      final plan = parseTickTick(fixture('ticktick_vikunja_space_dates.csv'));
      final task = byTitle(plan, 'Task with space dates');
      expect(task.deferUntil, DateTime(2026, 2, 20, 10));
      expect(task.dueAt, DateTime(2026, 2, 27, 14, 59, 52));
      expect(plan.warnings[ImportWarning.completedSkipped], 1);
    });
  });
}

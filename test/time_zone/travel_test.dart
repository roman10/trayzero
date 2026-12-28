import 'dart:convert';
import 'dart:io';

import 'package:cleartray/application/backup_service.dart';
import 'package:cleartray/application/complete_item.dart';
import 'package:cleartray/application/complete_past_appointments.dart';
import 'package:cleartray/application/launch_item_rearm.dart';
import 'package:cleartray/application/rearm_item_reminders.dart';
import 'package:cleartray/application/save_item.dart';
import 'package:cleartray/application/today_widget_snapshot.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/due_status.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/attachment_repository.dart';
import 'package:cleartray/data/repositories/checklist_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/review_repository.dart';
import 'package:cleartray/data/repositories/tag_repository.dart';
import 'package:cleartray/domain/day_horizon.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import '../support/backup_files_fake.dart';
import '../support/fakes.dart';
import '../support/sync_sim.dart';
import '../support/zones.dart';

// A real change of time zone (ADR 0032). Dart reads the process's zone once,
// so tool/test_time_zone_travel.sh runs this file three times under different
// TZ values, sharing a folder: `home` writes, `away` reads and changes, and
// `back` reads home again. Skipped in an ordinary `flutter test` run.

final _phase = Platform.environment['TRAYZERO_TRAVEL_PHASE'];
final _dir = Platform.environment['TRAYZERO_TRAVEL_DIR'] ?? '';
final _homeZone = Platform.environment['TRAYZERO_TRAVEL_HOME'] ?? '';
final _awayZone = Platform.environment['TRAYZERO_TRAVEL_AWAY'] ?? '';

final _may10 = DateTime(2026, 5, 10);
// Midnight UTC, and a moment that is midnight where the person travels to.
final _utcMidnight = DateTime.utc(2026, 5, 12);
DateTime get _awayMidnight => instantIn(_awayZone, 2026, 5, 13);

final _created = DateTime.utc(2026, 5, 1, 12);

Item _item(
  String id,
  ItemStatus status, {
  DateTime? dueAt,
  DateTime? deferUntil,
  bool isAllDay = false,
  bool isAppointment = false,
  Recurrence? recurrence,
  DateTime? until,
}) => Item(
  id: id,
  title: id,
  status: status,
  dueAt: dueAt,
  deferUntil: deferUntil,
  isAllDay: isAllDay,
  isAppointment: isAppointment,
  recurrence: recurrence,
  recurrenceUntil: until,
  createdAt: _created,
  updatedAt: _created,
);

Future<void> _seed(AppDatabase db, Clock clock) async {
  final items = ItemRepository(db, clock);
  for (final i in [
    _item('all-day', ItemStatus.calendar, dueAt: _may10, isAllDay: true),
    _item(
      'holiday',
      ItemStatus.calendar,
      dueAt: _may10,
      isAllDay: true,
      isAppointment: true,
    ),
    _item(
      'water',
      ItemStatus.calendar,
      dueAt: _may10,
      isAllDay: true,
      recurrence: Recurrence.daily,
      until: DateTime(2026, 5, 11),
    ),
    _item('due', ItemStatus.nextAction, dueAt: _may10),
    _item('start', ItemStatus.nextAction, deferUntil: _may10),
    _item('waiting', ItemStatus.waiting, dueAt: _may10),
    _item('utc-midnight', ItemStatus.calendar, dueAt: _utcMidnight.toLocal()),
    _item(
      'away-midnight',
      ItemStatus.nextAction,
      dueAt: _awayMidnight,
      deferUntil: _awayMidnight,
    ),
  ]) {
    await items.upsert(i);
  }
  await ProjectRepository(db).upsert(
    Project(
      id: 'p',
      title: 'Move',
      status: ProjectStatus.active,
      dueAt: _may10,
      createdAt: _created,
      updatedAt: _created,
    ),
  );
}

/// Every seeded value is what was saved at home: dates on their day, as this
/// zone's midnight, and moments at their instants.
Future<void> _expectSeed(AppDatabase db, {Set<String> except = const {}}) async {
  final items = ItemRepository(db, FakeClock(DateTime(2026, 5, 2)));
  for (final id in ['all-day', 'holiday', 'water', 'due', 'waiting']) {
    if (except.contains(id)) continue;
    final i = (await items.getById(id))!;
    expect((id, i.dueAt, i.dueIsDate), (id, _may10, true));
  }
  if (!except.contains('water')) {
    expect(
      (await items.getById('water'))!.recurrenceUntil,
      DateTime(2026, 5, 11),
    );
  }
  final start = (await items.getById('start'))!;
  expect((start.deferUntil, start.deferIsDate), (_may10, true));
  final utc = (await items.getById('utc-midnight'))!;
  expect(
    (utc.dueAt!.isAtSameMomentAs(_utcMidnight), utc.dueIsDate),
    (true, false),
  );
  final moment = (await items.getById('away-midnight'))!;
  expect(
    (
      moment.dueAt!.isAtSameMomentAs(_awayMidnight),
      moment.deferUntil!.isAtSameMomentAs(_awayMidnight),
      moment.dueIsDate || moment.deferIsDate,
    ),
    (true, true, false),
  );
  final project = (await ProjectRepository(db).getById('p'))!;
  expect((project.dueAt, project.dueIsDate), (_may10, true));
}

AppDatabase _file(String name) =>
    AppDatabase.forTesting(NativeDatabase(File('$_dir/$name')));

/// Makes [name] a database as schema v36 left it.
void _downgradeToV36(String name) {
  final raw = sqlite3.open('$_dir/$name');
  for (final t in raw.select(
    "SELECT name FROM sqlite_master WHERE type = 'trigger'",
  )) {
    raw.execute('DROP TRIGGER "${t['name']}"');
  }
  raw
    ..execute('ALTER TABLE items DROP COLUMN due_date')
    ..execute('ALTER TABLE items DROP COLUMN defer_date')
    ..execute('ALTER TABLE items DROP COLUMN recurrence_until_date')
    ..execute('ALTER TABLE projects DROP COLUMN due_date')
    ..execute('PRAGMA user_version = 36')
    ..dispose();
}

BackupService _backup(AppDatabase db) {
  final clock = FakeClock(_created);
  return BackupService(
    database: db,
    attachments: AttachmentRepository(db, clock, FixedIdGenerator([])),
    reviews: ReviewRepository(db),
    files: MemoryBackupFiles(),
    items: ItemRepository(db, clock),
    projects: ProjectRepository(db),
    contexts: ContextRepository(db),
    tags: TagRepository(db),
    checklists: ChecklistRepository(db, FixedIdGenerator()),
    areas: AreaRepository(db),
    clock: clock,
  );
}

void _saveSpace(MemorySyncStorage storage, SyncKey key) =>
    File('$_dir/space.json').writeAsStringSync(
      jsonEncode({
        'key': key.text,
        'files': {
          for (final e in storage.files.entries) e.key: base64Encode(e.value),
        },
      }),
    );

(MemorySyncStorage, SyncKey) _loadSpace() {
  final json =
      jsonDecode(File('$_dir/space.json').readAsStringSync())
          as Map<String, Object?>;
  final storage = MemorySyncStorage();
  for (final e in (json['files']! as Map<String, Object?>).entries) {
    storage.files[e.key] = base64Decode(e.value! as String);
  }
  return (storage, SyncKey.parse(json['key']! as String));
}

void _test(String phase, String name, Future<void> Function() body) =>
    test('$phase: $name', body, skip: phase != _phase);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('travel', () {
    test('the process is in the zone this phase needs', () {
      final zone = _phase == 'away' ? _awayZone : _homeZone;
      expect(_may10.isAtSameMomentAs(instantIn(zone, 2026, 5, 10)), isTrue);
    });

    // ---- home -----------------------------------------------------------

    _test('home', 'writes databases, a backup and a sync space', () async {
      final clock = FakeClock(_created);
      for (final name in ['app.db', 'upgraded.db', 'v36.db']) {
        final db = _file(name);
        await _seed(db, clock);
        if (name == 'app.db') {
          File('$_dir/backup.json').writeAsStringSync(
            jsonEncode(await _backup(db).export()),
          );
        }
        await _expectSeed(db);
        await db.close();
      }
      _downgradeToV36('v36.db');
      _downgradeToV36('upgraded.db');
      // This one updates the app before the trip.
      final upgraded = _file('upgraded.db');
      await _expectSeed(upgraded);
      await upgraded.close();

      final space = SimSpace();
      final device = await space.device('home');
      await _seed(device.db, device.clock);
      await space.settle();
      _saveSpace(space.storage, space.key!);
      await space.close();
    });

    // ---- away -----------------------------------------------------------

    _test('away', 'a database from home keeps its days', () async {
      for (final name in ['app.db', 'upgraded.db']) {
        final db = _file(name);
        await _expectSeed(db);
        await db.close();
      }
    });

    _test('away', 'updating the app after the trip keeps what the old version '
        'showed here', () async {
      final db = _file('v36.db');
      final items = ItemRepository(db, FakeClock(_created));
      // The old version read home's midnight as this local day.
      final shown = instantIn(_homeZone, 2026, 5, 10);
      final allDay = (await items.getById('all-day'))!;
      expect(
        (allDay.dueAt, allDay.dueIsDate),
        (DateTime(shown.year, shown.month, shown.day), true),
      );
      // Off Calendar it had become a moment, and stays that moment.
      final due = (await items.getById('due'))!;
      expect((due.dueAt, due.dueIsDate), (shown, false));
      final utc = (await items.getById('utc-midnight'))!;
      expect(utc.dueAt!.isAtSameMomentAs(_utcMidnight), isTrue);
      expect(utc.dueIsDate, isFalse);
      await db.close();
    });

    _test('away', 'a backup from home restores its days', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await _backup(db).import(
        jsonDecode(File('$_dir/backup.json').readAsStringSync())
            as Map<String, Object?>,
      );
      await _expectSeed(db);
      await db.close();
    });

    _test('away', 'reminders, lateness, the widget, saves, repeats and '
        'appointments follow the day here', () async {
      final db = _file('app.db');
      final clock = FakeClock(DateTime(2026, 5, 9, 18));
      final items = ItemRepository(db, clock);
      final scheduler = FakeNotificationScheduler();

      // The launch re-arm that a new time zone brings.
      await RearmItemReminders(
        items: items,
        scheduler: scheduler,
        clock: clock,
        leadTimeMinutes: 0,
        deferSurfaceMinutes: 9 * 60,
      )();
      List<DateTime> at(String title) => [
        for (final s in scheduler.scheduled)
          if (s.title.contains(title)) s.at,
      ];
      expect(at('all-day'), [DateTime(2026, 5, 10, 9)]);
      expect(at('start'), [DateTime(2026, 5, 10, 9)]);
      expect(
        at('utc-midnight').single.isAtSameMomentAs(_utcMidnight),
        isTrue,
      );
      expect(
        at('away-midnight').every((t) => t.isAtSameMomentAs(_awayMidnight)),
        isTrue,
      );
      expect(at('away-midnight'), isNotEmpty);

      // Late only once the day is over here.
      final allDay = (await items.getById('all-day'))!;
      final due = (await items.getById('due'))!;
      final lastMinute = DateTime(2026, 5, 10, 23, 59);
      final nextDay = DateTime(2026, 5, 11, 0, 1);
      expect(isLateCalendarItem(allDay, lastMinute), isFalse);
      expect(isLateCalendarItem(allDay, nextDay), isTrue);
      expect(dueStatusOf(due.dueAt!, lastMinute).phase, DuePhase.today);
      expect(dueStatusOf(due.dueAt!, nextDay).phase, DuePhase.overdue);

      bool emptyPlan(DateTime now) => buildTodayWidgetSnapshot(
        const [],
        now,
        nextActions: const [],
        waiting: const [],
        calendar: [allDay],
      ).emptyPlan;
      expect(emptyPlan(DateTime(2026, 5, 9, 23, 59)), isTrue);
      expect(emptyPlan(DateTime(2026, 5, 10, 0, 1)), isFalse);

      // Saving an unrelated edit here moves nothing.
      final save = SaveItem(items: items, scheduler: scheduler, clock: clock);
      for (final id in ['all-day', 'due', 'start', 'utc-midnight']) {
        await save((await items.getById(id))!.copyWith(notes: 'edited'));
      }
      await _expectSeed(db);

      // The repeat's next day, then its end.
      final complete = CompleteItem(
        items: items,
        scheduler: scheduler,
        clock: clock,
        saveItem: save,
      );
      clock.setTo(DateTime(2026, 5, 10, 20));
      final second = (await items.getById((await complete('water'))!))!;
      expect(
        (second.dueAt, second.dueIsDate),
        (DateTime(2026, 5, 11), true),
      );
      clock.setTo(DateTime(2026, 5, 11, 20));
      expect(await complete(second.id), isNull);

      // The appointment completes itself after its day here, not before.
      final past = CompletePastAppointments(
        items: items,
        clock: clock,
        completeItem: complete,
      );
      clock.setTo(lastMinute);
      expect(await past(), 0);
      clock.setTo(nextDay);
      expect(await past(), 1);
      final holiday = (await items.getById('holiday'))!;
      expect(
        (holiday.dueAt, holiday.completedAt),
        (_may10, DateTime(2026, 5, 11)),
      );
      await db.close();
    });

    _test('away', 'the launch gate re-arms when the zone changed', () async {
      SharedPreferences.setMockInitialValues({});
      final gate = LaunchItemRearmGate(
        await SharedPreferences.getInstance(),
        FakeClock(_created),
      );
      String conditions(String zone) => launchItemRearmConditions(
        build: '1',
        leadTimeMinutes: 0,
        deferSurfaceMinutes: 540,
        timeZone: zone,
        locale: 'en',
        notificationPermission: 'granted',
        exactAlarms: true,
      );
      await gate.record(conditions(_homeZone));
      expect(gate.isDue(conditions(_homeZone)), isFalse);
      expect(gate.isDue(conditions(_awayZone)), isTrue);
    });

    _test('away', 'a device here gets the days of the one at home, and sends '
        'its own', () async {
      final (storage, key) = _loadSpace();
      final space = SimSpace(storage: storage)..key = key;
      final device = await space.device('away');
      await space.settle();
      await _expectSeed(device.db);
      final items = ItemRepository(device.db, device.clock);
      // An unrelated edit, which sends no date; a new date; and one made here.
      await items.upsert(
        (await items.getById('all-day'))!.copyWith(notes: 'from away'),
      );
      final stored = await device.db
          .customSelect("SELECT due_at FROM items WHERE id = 'all-day'")
          .getSingle();
      expect(
        stored.read<int>('due_at'),
        secondsIn(_homeZone, 2026, 5, 10),
      );
      await items.upsert(
        (await items.getById('due'))!.copyWith(dueAt: DateTime(2026, 5, 20)),
      );
      await items.upsert(
        _item(
          'made-away',
          ItemStatus.calendar,
          dueAt: DateTime(2026, 5, 21),
          isAllDay: true,
        ),
      );
      await space.settle();
      _saveSpace(storage, key);
      await space.close();
    });

    // ---- back -----------------------------------------------------------

    _test('back', 'days changed or made away are the same at home', () async {
      final (storage, key) = _loadSpace();
      final space = SimSpace(storage: storage)..key = key;
      final device = await space.device('back');
      await space.settle();
      await _expectSeed(device.db, except: {'due'});
      final items = ItemRepository(device.db, device.clock);
      expect((await items.getById('all-day'))!.notes, 'from away');
      final due = (await items.getById('due'))!;
      expect((due.dueAt, due.dueIsDate), (DateTime(2026, 5, 20), true));
      final made = (await items.getById('made-away'))!;
      expect((made.dueAt, made.dueIsDate), (DateTime(2026, 5, 21), true));
      await space.close();
    });

    _test('back', 'a database used away keeps its days at home', () async {
      final db = _file('app.db');
      await _expectSeed(db, except: {'water', 'holiday'});
      final holiday = await ItemRepository(
        db,
        FakeClock(_created),
      ).getById('holiday');
      expect(holiday!.dueAt, _may10);
      await db.close();
    });
  }, skip: _phase == null ? 'Run by tool/test_time_zone_travel.sh' : false);
}

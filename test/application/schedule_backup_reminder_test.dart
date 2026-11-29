import 'package:cleartray/app/notification_strings.dart';
import 'package:cleartray/application/schedule_backup_reminder.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/notification_intent.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  late FakeNotificationScheduler scheduler;

  setUp(() {
    scheduler = FakeNotificationScheduler();
  });

  group('ScheduleBackupReminder', () {
    test('books the next Sunday at 09:00 from a weekday', () async {
      final clock = FakeClock(DateTime(2026, 5, 14, 9)); // Thursday
      await ScheduleBackupReminder(scheduler: scheduler, clock: clock).call();
      expect(scheduler.scheduled.single.id, backupReminderId);
      expect(scheduler.scheduled.single.at, DateTime(2026, 5, 17, 9));
      expect(scheduler.scheduled.single.title, contains('Back up'));
      // The body names the screen that exists today, not a retired path.
      expect(
        scheduler.scheduled.single.body,
        contains('More → Backup & restore'),
      );
      expect(scheduler.scheduled.single.body, isNot(contains('Settings')));
      // Must repeat weekly — a one-shot fired once and went silent forever.
      expect(scheduler.scheduled.single.repeat, ScheduleRepeat.weekly);
    });

    test('writes the app language into the request and its payload',
        () async {
      await ScheduleBackupReminder(
        scheduler: scheduler,
        clock: FakeClock(DateTime(2026, 5, 14, 9)),
        strings: notificationStringsFor(
          lookupAppLocalizations(const Locale('fr')),
        ),
      ).call();
      final request = scheduler.scheduled.single;
      expect(request.title, 'Sauvegardez vos données Trayzero');
      expect(request.body, contains('Plus → Sauvegarde et restauration'));
      final payload = NotificationPayload.tryDecode(request.payload)!;
      expect(payload.kind, NotificationKind.backup);
      expect((payload.title, payload.body), (request.title, request.body));
    });

    test('jumps to the following Sunday when called Sunday after 09:00',
        () async {
      final clock = FakeClock(DateTime(2026, 5, 17, 10)); // Sunday
      await ScheduleBackupReminder(scheduler: scheduler, clock: clock).call();
      expect(scheduler.scheduled.single.at, DateTime(2026, 5, 24, 9));
    });

    test('keeps the same Sunday when called Sunday before 09:00', () async {
      final clock = FakeClock(DateTime(2026, 5, 17, 7)); // Sunday early
      await ScheduleBackupReminder(scheduler: scheduler, clock: clock).call();
      expect(scheduler.scheduled.single.at, DateTime(2026, 5, 17, 9));
    });
  });

  group('CancelBackupReminder', () {
    test('cancels the backup reminder and its Snooze', () async {
      await CancelBackupReminder(scheduler: scheduler).call();
      expect(scheduler.cancelled, [backupReminderId, backupSnoozeId]);
      expect(scheduler.scheduled, isEmpty);
    });
  });
}

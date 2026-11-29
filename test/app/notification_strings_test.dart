import 'package:cleartray/app/notification_strings.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/application/schedule_weekly_review_reminder.dart';
import 'package:cleartray/core/notification_intent.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/core/notification_strings.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  group('notificationStringsFor', () {
    for (final locale in AppLocalizations.supportedLocales) {
      test('$locale has every reminder string and button', () {
        final l10n = lookupAppLocalizations(locale);
        final s = notificationStringsFor(l10n);
        for (final title in [
          s.dueTitle('Call Ana'),
          s.soonTitle('Call Ana'),
          s.readyTitle('Call Ana'),
        ]) {
          expect(title, contains('Call Ana'));
        }
        for (final text in [
          s.readyBody,
          s.weeklyReviewTitle,
          s.weeklyReviewBody,
          s.backupTitle,
          s.labels.channelName,
          s.labels.channelDescription,
        ]) {
          expect(text.trim(), isNotEmpty);
        }
        // The backup path uses the labels the user actually sees.
        expect(s.backupBody, contains(l10n.navMore));
        expect(s.backupBody, contains(l10n.moreBackupRestore));
        for (final action in NotificationAction.values) {
          expect(s.labels.actions[action]?.trim(), isNotEmpty, reason: '$action');
        }
        if (locale.languageCode != 'en') {
          expect(s.labels, isNot(NotificationLabels.english));
        }
      });
    }

    test('English matches the defaults used before a language is known', () {
      final s = notificationStringsFor(lookupAppLocalizations(const Locale('en')));
      const fallback = NotificationStrings.english;
      expect(s.labels, NotificationLabels.english);
      expect(s.dueTitle('X'), fallback.dueTitle('X'));
      expect(s.soonTitle('X'), fallback.soonTitle('X'));
      expect(s.readyTitle('X'), fallback.readyTitle('X'));
      expect(s.readyBody, fallback.readyBody);
      expect(s.weeklyReviewTitle, fallback.weeklyReviewTitle);
      expect(s.weeklyReviewBody, fallback.weeklyReviewBody);
      expect(s.backupTitle, fallback.backupTitle);
      expect(s.backupBody, fallback.backupBody);
    });
  });

  group('NotificationLabels', () {
    test('round-trips through its persisted form by action id', () {
      final german = notificationStringsFor(
        lookupAppLocalizations(const Locale('de')),
      ).labels;
      expect(NotificationLabels.tryDecode(german.encode()), german);
      expect(german.encode(), contains('"start_review"'));
    });

    test('missing or malformed values fall back to English', () {
      expect(NotificationLabels.tryDecode(null), isNull);
      expect(NotificationLabels.tryDecode('not json'), isNull);
      final partial = NotificationLabels.tryDecode(
        '{"actions":{"snooze":"Später","gone":"x"}}',
      )!;
      expect(partial.actionLabel(NotificationAction.snooze), 'Später');
      expect(partial.actionLabel(NotificationAction.done), 'Mark done');
      expect(partial.channelName, 'Reminders');
    });
  });

  group('reminder language', () {
    late TestEnv env;

    setUp(() async {
      env = await TestEnv.create(prefsValues: {'app_locale': 'fr'});
    });
    tearDown(() => env.dispose());

    test('follows the app language and rewrites reminders when it changes',
        () async {
      final container = env.container([appNotificationStrings]);
      await ItemRepository(env.db, env.clock).upsert(
        anItem(
          id: 'call',
          title: 'Call Ana',
          status: ItemStatus.calendar,
          dueAt: DateTime(2026, 5, 20, 9),
        ),
      );
      await container.read(rearmItemRemindersProvider).call();
      await container.read(rearmStandingRemindersProvider).call();
      expect(
        env.scheduler.scheduled.map((s) => s.title),
        containsAll(['Échéance : Call Ana', 'C\'est l\'heure de la revue hebdomadaire']),
      );

      final changes = <Locale>[];
      container.listen<Locale>(
        notificationLocaleProvider,
        (_, next) => changes.add(next),
      );
      env.scheduler.scheduled.clear();
      await container
          .read(localeOverrideProvider.notifier)
          .set(const Locale('ja'));
      // Riverpod flushes dependent providers asynchronously.
      await Future<void>.delayed(Duration.zero);
      expect(changes, [const Locale('ja')]);

      await container.read(relocalizeRemindersProvider).call();
      expect(env.scheduler.labels.last.channelName, 'リマインダー');
      expect(
        env.scheduler.labels.last.actionLabel(NotificationAction.snooze),
        '1日スヌーズ',
      );
      final due = env.scheduler.scheduled.firstWhere(
        (s) => s.id == notificationIdFor('call', 1),
      );
      expect(due.title, '期限：Call Ana');
      expect(NotificationPayload.tryDecode(due.payload)!.title, due.title);
      final review = env.scheduler.scheduled.lastWhere(
        (s) => s.id == weeklyReviewReminderId,
      );
      expect(review.title, '週次レビューの時間です');
    });

    test('the language-change hook re-arms in the new language, not the '
        'previous one', () async {
      final container = env.container([appNotificationStrings]);
      await ItemRepository(env.db, env.clock).upsert(
        anItem(
          id: 'call',
          title: 'Call Ana',
          status: ItemStatus.calendar,
          dueAt: DateTime(2026, 5, 20, 9),
        ),
      );
      // Built once in French, as at launch.
      await container.read(relocalizeRemindersProvider).call();
      relocalizeRemindersOnLanguageChange(container);

      Future<void> switchTo(Locale locale) async {
        env.scheduler.scheduled.clear();
        await container.read(localeOverrideProvider.notifier).set(locale);
        // Let the hook's re-arm run to completion.
        for (var i = 0; i < 20; i++) {
          await Future<void>.delayed(Duration.zero);
        }
      }

      String dueTitle() => env.scheduler.scheduled
          .firstWhere((s) => s.id == notificationIdFor('call', 1))
          .title;

      await switchTo(const Locale('ja'));
      expect(env.scheduler.labels.last.channelName, 'リマインダー');
      expect(dueTitle(), '期限：Call Ana');

      await switchTo(const Locale('de'));
      expect(env.scheduler.labels.last.channelName, 'Erinnerungen');
      expect(dueTitle(), 'Fällig: Call Ana');
    });
  });
}

import 'dart:convert';
import 'dart:io';

import 'package:cleartray/application/backup_prompt.dart';
import 'package:cleartray/application/backup_service.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/features/inbox/inbox_screen.dart';
import 'package:cleartray/features/settings/backup_screen.dart';
import 'package:cleartray/infrastructure/desktop_backup_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

final _now = DateTime(2026, 11, 29, 9);
const _lastSavedKey = 'desktop_backup_last_saved_ms';
const _snoozedKey = 'desktop_backup_prompt_snoozed_ms';
const _prompt = ValueKey('backup_prompt');

void main() {
  group('shouldShowDesktopBackupPrompt', () {
    bool show({DateTime? saved, DateTime? snoozed, int items = 20}) =>
        shouldShowDesktopBackupPrompt(
          lastSaved: saved,
          snoozedAt: snoozed,
          keptItems: items,
          now: _now,
        );

    test('needs real data', () {
      expect(show(items: backupPromptMinItems), isTrue);
      expect(show(items: backupPromptMinItems - 1), isFalse);
    });

    test('quiet while the last save is recent', () {
      expect(show(saved: _now.subtract(const Duration(days: 6))), isFalse);
      expect(show(saved: _now.subtract(const Duration(days: 7))), isTrue);
    });

    test('dismissal snoozes for the same interval', () {
      expect(show(snoozed: _now.subtract(const Duration(days: 1))), isFalse);
      expect(show(snoozed: _now.subtract(const Duration(days: 8))), isTrue);
    });
  });

  group('desktop backup nudge', () {
    late TestEnv env;
    late _Picker picker;

    Future<void> boot(
      WidgetTester tester, {
      Map<String, Object> prefs = const {},
      int items = backupPromptMinItems,
      Widget screen = const InboxScreen(),
    }) async {
      env = await TestEnv.create(now: _now, prefsValues: prefs);
      addTearDown(env.dispose);
      picker = _Picker();
      await ItemRepository(env.db, env.clock).upsertAll([
        for (var i = 0; i < items; i++) anItem(id: 's$i', title: 'Seed $i'),
      ]);
      await pumpApp(
        tester,
        screen,
        env: env,
        extraOverrides: [
          desktopBackupPickerProvider.overrideWithValue(picker),
          backupServiceProvider.overrideWithValue(_Backup()),
        ],
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'offers Save backup when never saved and retires after saving',
      (tester) async {
        await boot(tester);
        expect(find.byKey(_prompt), findsOneWidget);
        expect(find.text('Never saved'), findsOneWidget);

        picker.result = _File();
        await tester.tap(find.byKey(const ValueKey('backup_prompt_enable')));
        await tester.pumpAndSettle();
        expect(picker.result!.contents, isNotEmpty);
        expect(find.byKey(_prompt), findsNothing);
        expect(env.prefs.getInt(_lastSavedKey), _now.millisecondsSinceEpoch);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'cancelling the save dialog keeps the nudge; Not now snoozes it',
      (tester) async {
        await boot(tester);
        await tester.tap(find.byKey(const ValueKey('backup_prompt_enable')));
        await tester.pumpAndSettle();
        expect(find.byKey(_prompt), findsOneWidget);
        expect(env.prefs.getInt(_lastSavedKey), isNull);

        await tester.tap(find.text('Not now'));
        await tester.pumpAndSettle();
        expect(find.byKey(_prompt), findsNothing);
        expect(env.prefs.getInt(_snoozedKey), _now.millisecondsSinceEpoch);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'returns once the last save is a week old',
      (tester) async {
        await boot(
          tester,
          prefs: {
            _lastSavedKey: _now
                .subtract(const Duration(days: 8))
                .millisecondsSinceEpoch,
          },
        );
        expect(find.byKey(_prompt), findsOneWidget);
        expect(find.text('Last saved 8 days ago'), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'Backup screen shows when the last backup was saved',
      (tester) async {
        await boot(
          tester,
          screen: const BackupScreen(),
          prefs: {
            _lastSavedKey: _now
                .subtract(const Duration(hours: 20))
                .millisecondsSinceEpoch,
          },
        );
        expect(find.text('Last saved yesterday'), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'mobile keeps the one-time folder prompt unchanged',
      (tester) async {
        await boot(tester);
        expect(find.byKey(_prompt), findsOneWidget);
        expect(find.text('Choose folder'), findsOneWidget);
        expect(find.text('Save backup…'), findsNothing);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
    );
  });
}

class _Picker extends DesktopBackupPicker {
  _File? result;

  @override
  Future<File?> open({required String title}) async => null;

  @override
  Future<File?> save({required String title, required String fileName}) async =>
      result;
}

class _File extends Fake implements File {
  String contents = '';

  @override
  Future<File> writeAsString(
    String contents, {
    FileMode mode = FileMode.write,
    Encoding encoding = utf8,
    bool flush = false,
  }) async {
    this.contents = contents;
    return this;
  }
}

class _Backup extends Fake implements BackupService {
  @override
  String get suggestedFileName => 'trayzero-backup.json';

  @override
  Future<String> exportJson({bool includeTrash = false}) async => '{"version":1,"items":[]}';
}

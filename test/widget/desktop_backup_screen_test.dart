import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/backup_service.dart';
import 'package:cleartray/application/import_backup.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/features/settings/backup_io.dart';
import 'package:cleartray/features/settings/backup_screen.dart';
import 'package:cleartray/infrastructure/desktop_backup_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/backup_files_fake.dart';
import '../support/harness.dart';

void main() {
  late TestEnv env;
  late _BackupPicker picker;
  late _BackupService backup;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 11, 29, 9));
    picker = _BackupPicker();
    backup = _BackupService();
  });
  tearDown(() => env.dispose());

  List<Override> backupOverrides() => [
    desktopBackupPickerProvider.overrideWithValue(picker),
    backupServiceProvider.overrideWithValue(backup),
    importBackupProvider.overrideWithValue(ImportBackup(backup: backup)),
  ];

  Future<void> pumpScreen(WidgetTester tester) async {
    await pumpApp(
      tester,
      const BackupScreen(),
      env: env,
      extraOverrides: backupOverrides(),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'desktop saves a portable backup and confirms before restoring it',
    (tester) async {
      final file = _BackupFile();
      picker.saveResult = file;
      await pumpScreen(tester);

      expect(find.text('Automatic backups are off.'), findsNothing);
      expect(find.text('Export a copy'), findsNothing);
      expect(find.text('How it works'), findsNothing);
      await tester.tap(find.text('Save backup…'));
      await tester.pumpAndSettle();
      expect(picker.fileName, 'trayzero-backup-2026-11-29T09-00-00.json');
      expect(jsonDecode(file.contents)['items'].single['title'], 'Take notes');
      expect(find.text('Backup saved.'), findsOneWidget);

      picker.openResult = file;
      await tester.tap(find.text('Open backup…'));
      await tester.pumpAndSettle();
      expect(find.text('Import this backup?'), findsOneWidget);
      expect(backup.restored, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(backup.restored, isEmpty);

      await tester.tap(find.text('Open backup…'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Import'));
      await tester.pumpAndSettle();
      expect(backup.restored.single, jsonDecode(file.contents));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  testWidgets(
    'cancelled dialogs are quiet and an invalid backup leaves data intact',
    (tester) async {
      await pumpScreen(tester);
      for (final label in ['Save backup…', 'Open backup…']) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsNothing);
        expect(find.byType(AlertDialog), findsNothing);
      }

      picker.openResult = _BackupFile()..contents = '{invalid';
      await tester.tap(find.text('Open backup…'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.textContaining("This isn't valid JSON."), findsOneWidget);
      expect(backup.restored, isEmpty);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'desktop rejects invalid UTF-8 inside a backup title',
    (tester) async {
      final bytes = utf8.encode(await backup.exportJson());
      bytes[bytes.indexOf('T'.codeUnitAt(0))] = 0xff;
      picker.openResult = _BackupFile()..bytes = bytes;
      await pumpScreen(tester);

      await tester.tap(find.text('Open backup…'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.textContaining("This isn't valid JSON."), findsOneWidget);
      expect(backup.restored, isEmpty);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets('finishing progress closes only its own dialog', (tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    late BuildContext sourceContext;
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        home: Builder(
          builder: (context) {
            sourceContext = context;
            return const Scaffold();
          },
        ),
      ),
    );
    final pending = Completer<void>();
    final progress = withProgress(
      sourceContext,
      'Saving',
      () => pending.future,
    );
    await tester.pump();
    expect(find.text('Saving'), findsOneWidget);

    final navigator = navigatorKey.currentState!;
    unawaited(
      navigator.push(
        DialogRoute<void>(
          context: sourceContext,
          builder: (_) => const AlertDialog(title: Text('Other dialog')),
        ),
      ),
    );
    await tester.pump();
    pending.complete();
    await progress;
    await tester.pumpAndSettle();
    expect(find.text('Other dialog'), findsOneWidget);
    expect(find.text('Saving'), findsNothing);
  });

  testWidgets(
    'desktop onboarding opens a portable backup and finishes after restore',
    (tester) async {
      picker.openResult = _BackupFile()..contents = await backup.exportJson();
      final container = env.container(backupOverrides());
      final router = container.read(routerProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const TrayzeroApp(),
        ),
      );
      await tester.pumpAndSettle();
      final restore = find.byKey(const ValueKey('onboarding_restore'));
      await tester.ensureVisible(restore);
      await tester.tap(restore);
      await tester.pumpAndSettle();
      expect(find.text('Import this backup?'), findsOneWidget);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/onboarding',
      );
      await tester.tap(find.text('Import'));
      await tester.pumpAndSettle();
      expect(backup.restored, hasLength(1));
      expect(env.prefs.getBool('onboarding_complete_v1'), isTrue);
      expect(router.routerDelegate.currentConfiguration.uri.path, '/inbox');
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );
}

class _BackupPicker extends DesktopBackupPicker {
  File? openResult;
  File? saveResult;
  String? fileName;

  @override
  Future<File?> open({required String title}) async => openResult;

  @override
  Future<File?> save({required String title, required String fileName}) async {
    this.fileName = fileName;
    return saveResult;
  }
}

class _BackupFile extends Fake implements File {
  String contents = '';
  Uint8List? bytes;

  @override
  Future<Uint8List> readAsBytes() async => bytes ?? utf8.encode(contents);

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

class _BackupService extends Fake implements BackupService {
  final restored = <Map<String, Object?>>[];

  @override
  String get suggestedFileName => 'trayzero-backup-2026-11-29T09-00-00.json';

  @override
  Future<String> exportJson({bool includeTrash = false}) async => jsonEncode({
    'version': BackupService.formatVersion,
    'items': [
      {'id': 'portable', 'title': 'Take notes'},
    ],
  });

  @override
  BackgroundRun get runInBackground => runNow;

  @override
  Future<int> import(Map<String, Object?> raw) async {
    restored.add(raw);
    return 1;
  }
}

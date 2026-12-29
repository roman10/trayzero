import 'dart:async';

import 'package:cleartray/app/theme.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/import/shared_project_text.dart';
import 'package:cleartray/domain/share/share_link.dart';
import 'package:cleartray/features/app_import/app_import_controller.dart';
import 'package:cleartray/features/app_import/shared_import_screen.dart';
import 'package:cleartray/features/capture/share_intent_listener.dart';
import 'package:cleartray/features/projects/project_detail_screen.dart';
import 'package:cleartray/features/projects/share_project_sheet.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

class _Sharing extends ReceiveSharingIntent {
  final initial = Completer<List<SharedMediaFile>>();
  final events = StreamController<List<SharedMediaFile>>.broadcast();
  @override
  Future<List<SharedMediaFile>> getInitialMedia() => initial.future;
  @override
  Stream<List<SharedMediaFile>> getMediaStream() => events.stream;
  @override
  Future<void> reset() async {}
}

SharedMediaFile _text(String text) =>
    SharedMediaFile(path: text, type: SharedMediaType.text);

const _shared =
    'Move apartment:\n'
    '\tBefore moving day:\n'
    '\t\t- Book van @due(2027-01-10)\n'
    '\t\t- Pack kitchen\n'
    '\tAdmin:\n'
    '\t\t- Cancel internet @phone\n';

final _ts = DateTime(2026, 12, 4, 9);

void main() {
  late TestEnv env;
  setUp(() async => env = await TestEnv.create(now: _ts));
  tearDown(() => env.dispose());

  _Sharing installSharing() {
    final previous = ReceiveSharingIntent.instance;
    final sharing = _Sharing();
    ReceiveSharingIntent.instance = sharing;
    addTearDown(() async {
      ReceiveSharingIntent.instance = previous;
      await sharing.events.close();
    });
    return sharing;
  }

  Future<void> seedProject() async {
    await ProjectRepository(env.db).upsert(
      Project(
        id: 'p1',
        title: 'Move apartment',
        outcome: 'Keys returned',
        status: ProjectStatus.active,
        createdAt: _ts,
        updatedAt: _ts,
      ),
    );
    final sections = ProjectSectionRepository(env.db);
    await sections.create('p1', 'Before moving day', id: 's1');
    await sections.create('p1', 'Admin', id: 's2');
    await ContextRepository(env.db).upsert(
      const GtdContext(
        id: 'c1',
        name: '@phone',
        icon: 'phone',
        color: 0xFF000000,
      ),
    );
    final items = ItemRepository(env.db, env.clock);
    await items.upsert(
      anItem(
        id: 'a',
        title: 'Book van',
        status: ItemStatus.nextAction,
        projectId: 'p1',
        notes: 'Ask for the big one',
      ).copyWith(sectionId: 's1'),
    );
    await items.upsert(
      anItem(
        id: 'b',
        title: 'Cancel internet',
        status: ItemStatus.nextAction,
        projectId: 'p1',
        contextId: 'c1',
      ).copyWith(sectionId: 's2'),
    );
    await items.upsert(
      anItem(
        id: 'c',
        title: 'Old step',
        status: ItemStatus.nextAction,
        projectId: 'p1',
        completedAt: _ts,
        previousStatus: ItemStatus.nextAction,
      ),
    );
    await items.upsert(
      anItem(
        id: 'd',
        title: 'Someday idea',
        status: ItemStatus.someday,
        projectId: 'p1',
      ),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openSheet(WidgetTester tester) async {
    await seedProject();
    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'), env: env);
    await settle(tester);
    await tester.tap(find.byKey(const Key('project-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share a copy…'));
    await settle(tester);
    await tester.pumpAndSettle();
  }

  group('share sheet', () {
    testWidgets('summarizes the project and shares TaskPaper text', (
      tester,
    ) async {
      await openSheet(tester);
      expect(find.text('Share a copy'), findsOneWidget);
      expect(
        find.text('Move apartment · 2 open actions · 2 sections'),
        findsOneWidget,
      );
      expect(
        find.text("Sends a copy. Later changes won't sync."),
        findsOneWidget,
      );
      final notes = tester.widget<SwitchListTile>(
        find.byKey(const Key('share-project-notes')),
      );
      final completed = tester.widget<SwitchListTile>(
        find.byKey(const Key('share-project-completed')),
      );
      expect((notes.value, completed.value), (true, false));

      await tester.tap(find.byKey(const Key('share-project-send')));
      await tester.pumpAndSettle();
      expect(env.textShare.shared.single.subject, 'Move apartment');
      const text =
          'Move apartment:\n'
          '\tKeys returned\n'
          '\tBefore moving day:\n'
          '\t\t- Book van\n'
          '\t\t\tAsk for the big one\n'
          '\tAdmin:\n'
          '\t\t- Cancel internet @phone\n';
      final sent = env.textShare.shared.single.text;
      // The text, then an "Open in Trayzero" link carrying the same list.
      expect(sent, '$text\nOpen in Trayzero: ${buildShareLink(text)}\n');
      expect(decodeShareLink(buildShareLink(text)!), text);
      // Shared back into Trayzero, the message reads as the same project.
      expect(
        sharedProjectText(sent, now: DateTime(2026, 12, 4)),
        sharedProjectText(text, now: DateTime(2026, 12, 4)),
      );
      expect(find.text('Share a copy'), findsNothing, reason: 'sheet closed');
    });

    testWidgets('switches leave out notes and add completed actions', (
      tester,
    ) async {
      await openSheet(tester);
      await tester.tap(find.text('Include notes'));
      await tester.tap(find.text('Include completed'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('share-project-send')));
      await tester.pumpAndSettle();
      expect(
        env.textShare.shared.single.text,
        startsWith(
          'Move apartment:\n'
          '\t- Old step @done(2026-12-04)\n'
          '\tBefore moving day:\n'
          '\t\t- Book van\n'
          '\tAdmin:\n'
          '\t\t- Cancel internet @phone\n'
          '\nOpen in Trayzero: https://trayzero.app/s#v1.',
        ),
      );
    });

    testWidgets('Copy text puts the text on the clipboard', (tester) async {
      String? clipboard;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await openSheet(tester);
      await tester.tap(find.byKey(const Key('share-project-copy')));
      await tester.pumpAndSettle();
      expect(clipboard, startsWith('Move apartment:\n'));
      expect(find.text('Copied. Paste it into any message.'), findsOneWidget);
      expect(env.textShare.shared, isEmpty);
    });

    testWidgets('a share sheet that fails to open says so and stays', (
      tester,
    ) async {
      env.textShare.error = PlatformException(code: 'busy');
      await openSheet(tester);
      await tester.tap(find.byKey(const Key('share-project-send')));
      await tester.pumpAndSettle();
      expect(
        find.text("Couldn't open sharing. Try Copy text instead."),
        findsOneWidget,
      );
      expect(find.text('Share a copy'), findsOneWidget);
    });

    testWidgets('meets tap-target and labelling guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await openSheet(tester);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    for (final size in const [Size(320, 568), Size(375, 667)]) {
      testWidgets('has no overflow at 3x text on $size', (tester) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await seedProject();
        final project = (await ProjectRepository(env.db).getById('p1'))!;
        await pumpApp(
          tester,
          Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () =>
                      showShareProjectSheet(context, project: project),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
          env: env,
          textScaler: const TextScaler.linear(3),
        );
        await tester.tap(find.text('open'));
        await settle(tester);
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
          find.byKey(const Key('share-project-copy')),
          100,
          scrollable: find.byType(Scrollable).last,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('share listener', () {
    Future<List<Item>> inbox() =>
        env.container().read(itemRepositoryProvider).allActive();

    testWidgets('a shared project opens the preview instead of the Inbox', (
      tester,
    ) async {
      final sharing = installSharing();
      final opened = <SharedProjectImport>[];
      await pumpApp(
        tester,
        Scaffold(
          body: ShareIntentListener(
            onSharedProject: opened.add,
            child: const SizedBox(),
          ),
        ),
        env: env,
      );
      final forwarded = 'Forwarded\n${_shared.replaceAll('\t', '    ')}';
      sharing.initial.complete([_text(forwarded)]);
      await tester.pump(const Duration(milliseconds: 100));
      expect(opened.single.original, forwarded);
      expect(opened.single.text, startsWith('Move apartment:'));
      expect(await tester.runAsync(inbox), isEmpty);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('anything else still becomes one Inbox item each', (
      tester,
    ) async {
      final sharing = installSharing();
      final opened = <SharedProjectImport>[];
      await pumpApp(
        tester,
        Scaffold(
          body: ShareIntentListener(
            onSharedProject: opened.add,
            child: const SizedBox(),
          ),
        ),
        env: env,
      );
      sharing.initial.complete([_text('Shopping: milk')]);
      await tester.pump(const Duration(milliseconds: 100));
      sharing.events.add([_text('Groceries:\n- milk\n- eggs')]);
      await tester.pump(const Duration(milliseconds: 100));
      // Two texts at once keep the old behaviour, even if one is a project.
      sharing.events.add([_text(_shared), _text('https://example.com')]);
      await tester.pump(const Duration(milliseconds: 100));
      expect(opened, isEmpty);
      final items = (await tester.runAsync(inbox))!;
      expect(
        items.map((i) => (i.title, i.status)),
        unorderedEquals([
          ('Shopping: milk', ItemStatus.inbox),
          ('Groceries:\n- milk\n- eggs', ItemStatus.inbox),
          (_shared.trim(), ItemStatus.inbox),
          ('https://example.com', ItemStatus.inbox),
        ]),
      );
      expect(find.text('Added 1 item to Inbox'), findsWidgets);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('shared project preview', () {
    late GoRouter router;

    Future<void> pumpShareIn(
      WidgetTester tester, {
      TextScaler? textScaler,
    }) async {
      final sharing = installSharing();
      final container = ProviderContainer(overrides: env.overrides());
      addTearDown(container.dispose);
      router = GoRouter(
        initialLocation: '/inbox',
        routes: [
          GoRoute(
            path: '/inbox',
            builder: (_, _) =>
                const Scaffold(body: Center(child: Text('stub:inbox'))),
          ),
          GoRoute(
            path: '/do',
            builder: (_, _) =>
                const Scaffold(body: Center(child: Text('stub:do'))),
          ),
          GoRoute(
            path: '/import/shared',
            redirect: (_, state) =>
                state.extra is SharedProjectImport ? null : '/inbox',
            builder: (_, state) =>
                SharedImportScreen(shared: state.extra! as SharedProjectImport),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: textScaler ?? TextScaler.noScaling),
              child: ShareIntentListener(
                onSharedProject: (shared) =>
                    router.push('/import/shared', extra: shared),
                child: child!,
              ),
            ),
          ),
        ),
      );
      // Another screen is open when the share arrives.
      router.go('/do');
      await tester.pumpAndSettle();
      sharing.initial.complete([_text(_shared)]);
      await waitIdle(tester);
    }

    testWidgets('previews the project; Import adds it and Done returns', (
      tester,
    ) async {
      await pumpShareIn(tester);
      expect(find.text('Review import'), findsOneWidget);
      expect(find.text('3 tasks'), findsOneWidget);
      expect(
        find.textContaining('This shared text is a Trayzero project'),
        findsOneWidget,
      );
      expect(find.text('Add as 1 Inbox item'), findsOneWidget);
      await tapAndWait(tester, find.text('Import 3 tasks'));
      expect(find.text('3 tasks added'), findsOneWidget);
      final rows = (await tester.runAsync(
        () => env.db.select(env.db.items).get(),
      ))!;
      expect(
        rows.map((r) => r.title),
        unorderedEquals(['Book van', 'Pack kitchen', 'Cancel internet']),
      );
      await tapAndWait(tester, find.text('Done'));
      expect(find.text('stub:do'), findsOneWidget);
    });

    testWidgets('Add as 1 Inbox item keeps the old behaviour', (tester) async {
      await pumpShareIn(tester);
      await tapAndWait(tester, find.text('Add as 1 Inbox item'));
      expect(find.text('stub:do'), findsOneWidget);
      expect(find.text('Added 1 item to Inbox'), findsOneWidget);
      final rows = (await tester.runAsync(
        () => env.db.select(env.db.items).get(),
      ))!;
      expect(rows.single.title, _shared.trim());
      expect(rows.single.status, ItemStatus.inbox);
      final projects = (await tester.runAsync(
        () => env.db.select(env.db.projects).get(),
      ))!;
      expect(projects, isEmpty);
    });

    testWidgets('Cancel leaves without adding anything', (tester) async {
      await pumpShareIn(tester);
      await tapAndWait(tester, find.text('Cancel'));
      expect(find.text('stub:do'), findsOneWidget);
      final rows = (await tester.runAsync(
        () => env.db.select(env.db.items).get(),
      ))!;
      expect(rows, isEmpty);
    });

    for (final size in const [Size(320, 568), Size(375, 667)]) {
      testWidgets('preview has no overflow at 3x text on $size', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await pumpShareIn(tester, textScaler: const TextScaler.linear(3));
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
          find.text('Add as 1 Inbox item'),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
        // The import button scrolls with the list at this size.
        final importButton = find.text('Import 3 tasks');
        await tester.scrollUntilVisible(
          importButton,
          100,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
        final button = find.ancestor(
          of: importButton,
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        );
        expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      });
    }
  });
}

/// Lets drift (real async) and the import flow finish, then settles frames.
Future<void> waitIdle(WidgetTester tester) async {
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    final element = find.byType(MaterialApp).evaluate().firstOrNull;
    if (element == null) break;
    final state = ProviderScope.containerOf(
      element,
    ).read(appImportControllerProvider);
    if (!state.busy && state.step != AppImportStep.sources) break;
  }
  await tester.pumpAndSettle();
}

Future<void> tapAndWait(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pump();
  for (var i = 0; i < 50; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

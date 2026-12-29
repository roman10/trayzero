import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:cleartray/app/theme.dart';
import 'package:cleartray/features/common/gtd_workflow_diagram.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../support/harness.dart';

void main() {
  testWidgets('Android widget setup offers fallback inside Inbox help',
      (tester) async {
    const channel = MethodChannel('app.cleartray/launch_link');
    final messenger = tester.binding.defaultBinaryMessenger;
    var pinCalls = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'pinInboxWidget');
      pinCalls++;
      return false;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(child: GtdWorkflowDiagram()),
        ),
      ),
    );

    const manual = 'Touch and hold your Home Screen, then choose Widgets';
    expect(find.textContaining(manual), findsNothing);
    await tester.tap(find.text('Add Inbox Widget'));
    await tester.pumpAndSettle();
    expect(pinCalls, 1);
    expect(find.textContaining(manual), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.android}));

  testWidgets('the Android pin prompt returns the user to Inbox',
      (tester) async {
    const channel = MethodChannel('app.cleartray/launch_link');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => true);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showGtdWorkflowSheet(context),
              child: const Text('Open Inbox help'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Inbox help'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add Inbox Widget'));
    await tester.tap(find.text('Add Inbox Widget'));
    await tester.pumpAndSettle();
    expect(find.text('Home Screen capture'), findsNothing);
  }, variant: const TargetPlatformVariant({TargetPlatform.android}));

  testWidgets('iOS help describes Home Screen widget and shortcut setup',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(child: GtdWorkflowDiagram()),
        ),
      ),
    );

    expect(find.text('Home Screen capture'), findsOneWidget);
    expect(find.textContaining('search for Trayzero, then choose Trayzero Inbox'),
        findsOneWidget);
    expect(find.textContaining('Ask Each Time'), findsOneWidget);
    expect(find.text('Open Shortcuts'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('renders all five GTD stages, decision tree and footnote',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(child: GtdWorkflowDiagram()),
        ),
      ),
    );

    expect(find.text('1. Capture'), findsOneWidget);
    expect(find.text('2. Clarify'), findsOneWidget);
    expect(find.text('3. Organize'), findsOneWidget);
    expect(find.text('4. Reflect'), findsOneWidget);
    expect(find.text('5. Engage'), findsOneWidget);

    // Decision-tree branch is rendered via RichText spans.
    expect(
      find.textContaining('Takes under 2 minutes?', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('live under Review'), findsOneWidget);
  });

  testWidgets('highlight marks only the matching stage', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(
            child: GtdWorkflowDiagram(highlight: GtdStage.capture),
          ),
        ),
      ),
    );

    expect(find.text("You're here"), findsOneWidget);
  });

  testWidgets('tapping a navigable pill dismisses the sheet and navigates',
      (tester) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showGtdWorkflowSheet(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/projects',
          builder: (_, _) =>
              const Scaffold(body: Center(child: Text('PROJECTS SCREEN'))),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('How GTD works'), findsOneWidget);

    // The pill is below the fold — scroll it into view, then tap.
    await tester.ensureVisible(find.text('Projects'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Projects'));
    await tester.pumpAndSettle();

    // Sheet is gone and we navigated.
    expect(find.text('How GTD works'), findsNothing);
    expect(find.text('PROJECTS SCREEN'), findsOneWidget);
  });

  testWidgets('non-navigable bucket pills are not tappable links',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(child: GtdWorkflowDiagram()),
        ),
      ),
    );

    // "Waiting for" is a label-only bucket: present, but no InkWell ancestor.
    final waiting = find.text('Waiting for');
    expect(waiting, findsOneWidget);
    expect(
      find.ancestor(of: waiting, matching: find.byType(InkWell)),
      findsNothing,
    );
  });

  for (final pinned in [true, false]) {
    testWidgets('Projects and Reference chips navigate sensibly '
        '(Reference tab: $pinned)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(500, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final env = await TestEnv.create(
        prefsValues: {if (pinned) 'reference_tab_enabled_v1': true},
      );
      addTearDown(env.dispose);
      Widget page(String name) => Scaffold(
        appBar: AppBar(title: Text(name)),
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showGtdWorkflowSheet(context),
            child: Text('open $name'),
          ),
        ),
      );
      final router = GoRouter(
        routes: [
          for (final path in [
            '/',
            '/projects',
            '/reference',
            '/review/reference',
          ])
            GoRoute(path: path, builder: (_, _) => page(path)),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: env.container(),
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );

      Future<void> chip(String label) async {
        await tester.tap(find.text('open /'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(label).last);
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }

      await chip('Projects');
      expect(router.state.uri.path, '/projects');
      expect(
        router.canPop(),
        pinned,
        reason: 'a pushed Projects page needs a way back',
      );

      router.go('/');
      await tester.pumpAndSettle();
      await chip('Reference');
      expect(
        router.state.uri.path,
        pinned ? '/reference' : '/review/reference',
      );
      expect(router.canPop(), !pinned);
    });
  }
}

import 'package:cleartray/app/router.dart';
import 'package:cleartray/app/theme.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/list_section_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// Someday / Maybe sections on phones (ADR 0025): the Review bucket, the
/// grouped list and moving items between sections.
void main() {
  late TestEnv env;
  late ItemRepository items;
  late SomedaySectionRepository sections;

  setUp(() async {
    env = await TestEnv.create(
      now: DateTime(2026, 12, 9, 9),
      prefsValues: {'onboarding_complete_v1': true, 'today_enabled': false},
    );
    items = ItemRepository(env.db, env.clock);
    sections = SomedaySectionRepository(env.db);
    for (final (id, title) in [
      ('cello', 'Learn the cello'),
      ('japan', 'Visit Japan'),
      ('kayak', 'Buy a kayak'),
    ]) {
      await items.upsert(
        anItem(id: id, title: title, status: ItemStatus.someday),
      );
    }
  });
  tearDown(() => env.dispose());

  Future<void> pump(WidgetTester tester, String location) async {
    final container = env.container();
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    router.go(location);
    await tester.pumpAndSettle();
  }

  Future<void> openBucket(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Someday / Maybe'));
    await tester.tap(find.text('Someday / Maybe'));
    await tester.pumpAndSettle();
  }

  testWidgets('without sections the Someday bucket is as it was', (
    tester,
  ) async {
    await pump(tester, '/review');
    expect(find.text('3 items'), findsOneWidget);
    await openBucket(tester);
    expect(find.text('Learn the cello'), findsOneWidget);
    expect(find.text('Open Someday / Maybe'), findsNothing);
    expect(find.textContaining('section'), findsNothing);
  });

  testWidgets('with sections the bucket lists them and opens the list', (
    tester,
  ) async {
    await sections.create('Travel');
    await sections.create('Music');
    await sections.file('japan', 'travel');
    await pump(tester, '/review');

    expect(find.text('3 items · 2 sections'), findsOneWidget);
    await openBucket(tester);
    // Rows, not the items themselves.
    expect(find.text('Visit Japan'), findsNothing);
    expect(find.byKey(const Key('someday-bucket-no-section')), findsOneWidget);
    expect(
      find.byKey(const Key('someday-bucket-section-music')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('someday-bucket-section-travel')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(
      find.byKey(const Key('someday-bucket-section-travel')),
    );
    await tester.tap(find.byKey(const Key('someday-bucket-section-travel')));
    await tester.pumpAndSettle();
    // The grouped list, inside the shell: the navigation stays.
    expect(
      find.byWidgetPredicate((w) => w is NavigationBar || w is NavigationRail),
      findsOneWidget,
    );
    expect(find.text('Visit Japan'), findsOneWidget);
    expect(find.text('Learn the cello'), findsOneWidget);
    expect(find.byKey(const Key('someday-section-travel')), findsOneWidget);
    expect(find.byKey(const Key('someday-section-music')), findsOneWidget);
  });

  testWidgets('a section collapses, and stays collapsed', (tester) async {
    await sections.create('Travel');
    await sections.file('japan', 'travel');
    await pump(tester, '/review/someday');

    expect(find.text('Visit Japan'), findsOneWidget);
    // The items in no section lead, without a heading.
    final cello = tester.getTopLeft(find.text('Learn the cello')).dy;
    final heading = tester
        .getTopLeft(find.byKey(const Key('someday-section-travel')))
        .dy;
    expect(cello, lessThan(heading));

    await tester.tap(find.byKey(const Key('someday-section-travel')));
    await tester.pumpAndSettle();
    expect(find.text('Visit Japan'), findsNothing);
    expect(env.prefs.getStringList('someday_collapsed_sections'), ['travel']);

    await tester.tap(find.byKey(const Key('someday-section-travel')));
    await tester.pumpAndSettle();
    expect(find.text('Visit Japan'), findsOneWidget);
    expect(env.prefs.getStringList('someday_collapsed_sections'), isEmpty);
  });

  testWidgets('an empty section still shows its heading', (tester) async {
    await sections.create('Books');
    await pump(tester, '/review/someday');
    final heading = find.byKey(const Key('someday-section-books'));
    expect(heading, findsOneWidget);
    expect(
      find.descendant(of: heading, matching: find.text('0')),
      findsOneWidget,
    );
  });

  testWidgets('picked items move to a section, with Undo', (tester) async {
    await sections.create('Travel');
    await pump(tester, '/review/someday');

    await tester.longPress(find.text('Visit Japan'));
    await tester.pumpAndSettle();
    expect(find.text('1 selected'), findsOneWidget);
    await tester.tap(find.text('Buy a kayak'));
    await tester.pumpAndSettle();
    expect(find.text('2 selected'), findsOneWidget);

    final move = find.text('Move to section…');
    await tester.ensureVisible(move);
    await tester.pumpAndSettle();
    await tester.tap(move);
    await tester.pumpAndSettle();
    expect(find.text('Move to section'), findsOneWidget);
    expect(find.text('No section'), findsOneWidget);
    await tester.tap(find.text('Travel').last);
    await tester.pumpAndSettle();

    expect((await tester.runAsync(() => sections.watchFilings().first)), {
      'japan': 'travel',
      'kayak': 'travel',
    });
    // Picking ends once moved.
    expect(find.text('2 selected'), findsNothing);
    expect(find.text('Moved 2 to Travel.'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(
      (await tester.runAsync(() => sections.watchFilings().first)),
      isEmpty,
    );
  });

  testWidgets('a section is made, renamed and removed from the list', (
    tester,
  ) async {
    await sections.create('Travel');
    await sections.file('japan', 'travel');
    await pump(tester, '/review/someday');

    await tester.tap(find.byKey(const Key('someday-new-section')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      'Music',
    );
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('someday-section-music')), findsOneWidget);

    await tester.tap(find.byKey(const Key('someday-section-menu-travel')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename section'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      'Trips',
    );
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((await tester.runAsync(() => sections.watchFilings().first)), {
      'japan': 'trips',
    });

    await tester.tap(find.byKey(const Key('someday-section-menu-trips')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove section'));
    await tester.pumpAndSettle();
    expect(find.text('Items that will move to No section: 1.'), findsOneWidget);
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect((await tester.runAsync(() => sections.watchSections().first)), {
      'music': 'Music',
    });
    expect(find.text('Visit Japan'), findsOneWidget);
  });

  testWidgets('the item editor shows and changes a Someday section', (
    tester,
  ) async {
    await sections.create('Travel');
    await pump(tester, '/item/japan');

    final field = find.byKey(const Key('someday-section-field'));
    await tester.ensureVisible(field);
    expect(
      find.descendant(of: field, matching: find.text('No section')),
      findsOneWidget,
    );
    await tester.tap(field);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Travel').last);
    await tester.pumpAndSettle();
    expect((await tester.runAsync(() => sections.watchFilings().first)), {
      'japan': 'travel',
    });
    expect(
      find.descendant(of: field, matching: find.text('Travel')),
      findsOneWidget,
    );
  });

  testWidgets('Clarify counts each Someday section, opened straight away', (
    tester,
  ) async {
    // Process is the first screen: nothing has listed Someday yet, so the
    // picker must wait for the items rather than count them all as 0.
    await sections.create('Travel');
    await sections.file('japan', 'travel');
    await items.upsert(anItem(id: 'inbox', title: 'Read a novel'));
    await pump(tester, '/process');

    await tester.tap(find.text('No — someday / maybe').last);
    await tester.pumpAndSettle();
    Finder count(String section) => find.descendant(
      of: find.ancestor(
        of: find.text(section).last,
        matching: find.byType(ListTile),
      ),
      matching: find.byType(Text),
    );
    expect(
      tester.widgetList<Text>(count('Travel')).map((t) => t.data),
      contains('1'),
    );
    expect(
      tester.widgetList<Text>(count('No section')).map((t) => t.data),
      contains('2'),
    );
  });
}

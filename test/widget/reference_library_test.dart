import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/reference_section_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/app/theme.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  testWidgets('search references and file them individually or in bulk', (
    tester,
  ) async {
    final env = await TestEnv.create(
      prefsValues: {'onboarding_complete_v1': true},
    );
    addTearDown(env.dispose);
    final items = ItemRepository(env.db, env.clock);
    await items.upsert(
      anItem(
        id: 'song',
        title: 'Teardrop',
        status: ItemStatus.reference,
      ).copyWith(notes: 'Café playlist https://example.org/track'),
    );
    await items.upsert(
      anItem(id: 'book', title: 'Ways of Seeing', status: ItemStatus.reference),
    );
    await items.upsert(
      anItem(id: 'task', title: 'Buy milk', status: ItemStatus.inbox),
    );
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
    router.go('/review');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Reference'));
    await tester.tap(find.text('Reference'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -360));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Browse all'));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsNothing);
    expect(find.text('Teardrop'), findsOneWidget);
    await tester.tap(find.text('New section'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Songs',
    );
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All references'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Teardrop'),
        matching: find.byTooltip('Choose section'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Songs').last);
    await tester.pumpAndSettle();
    expect(find.text('Moved 1 to Songs.'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Songs'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Unfiled'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'sOnG');
    await tester.pumpAndSettle();
    expect(find.text('Teardrop'), findsNothing);
    await tester.tap(find.text('Songs'));
    await tester.pumpAndSettle();
    expect(find.text('Ways of Seeing'), findsNothing);
    expect(find.text('Teardrop'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unfiled'));
    await tester.pumpAndSettle();
    expect(find.text('Ways of Seeing'), findsOneWidget);
    expect(find.text('Teardrop'), findsNothing);
    router.pop();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'missing title');
    await tester.pumpAndSettle();
    expect(find.text('Select'), findsNothing);
    await tester.enterText(find.byType(TextField), 'cafe');
    await tester.pumpAndSettle();
    expect(find.text('Teardrop'), findsOneWidget);
    expect(find.text('Ways of Seeing'), findsNothing);
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Café playlist https://example.org/track'));
    await tester.pump();
    expect(find.text('1 selected'), findsOneWidget);
    await tester.tap(find.text('None'));
    await tester.pump();
    expect(find.text('0 selected'), findsOneWidget);
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(find.text('1 selected'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Select'), findsOneWidget);
    expect(find.text('cafe'), findsOneWidget);
    expect(find.text('Teardrop'), findsOneWidget);
    await items.upsert(
      anItem(
        id: 'other',
        title: 'Field recordings',
        status: ItemStatus.reference,
      ),
    );
    await ReferenceSectionRepository(env.db).create('Favorites');
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.text('All references'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Teardrop'));
    await tester.tap(find.text('Ways of Seeing'));
    await tester.pumpAndSettle();
    expect(find.text('2 selected'), findsOneWidget);
    await tester.tap(find.byTooltip('Choose section'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.text('Favorites').last)).pop();
    await tester.pumpAndSettle();
    expect(find.text('2 selected'), findsOneWidget);
    await tester.tap(find.byTooltip('Choose section'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New section').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('2 selected'), findsOneWidget);
    await tester.tap(find.byTooltip('Choose section'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New section').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Typo');
    await tester.pump();
    await tester.tap(find.text('Save'));

    await tester.pumpAndSettle();
    expect(find.text('Moved 2 to Typo.'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Teardrop'),
        matching: find.text('Songs'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Ways of Seeing'),
        matching: find.text('Unfiled'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Teardrop'));
    await tester.tap(find.text('Ways of Seeing'));
    await tester.pump();
    await tester.tap(find.byTooltip('Choose section'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Typo').last);
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Typo'));
    await tester.pumpAndSettle();
    expect(find.text('Teardrop'), findsOneWidget);
    expect(find.text('Ways of Seeing'), findsOneWidget);
    expect(find.text('Field recordings'), findsNothing);
    await tester.tap(find.byTooltip('Show menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename section'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Favorites');
    await tester.pump();
    expect(
      find.text('A section with this name already exists.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField), 'Music');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Music'), findsWidgets);
    expect(find.text('Teardrop'), findsOneWidget);
    await tester.tap(find.byTooltip('Show menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove section'));
    await tester.pumpAndSettle();
    expect(
      find.text('References that will return to Unfiled: 2.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Music'), findsNothing);
    await tester.tap(find.text('Unfiled'));
    await tester.pumpAndSettle();
    expect(find.text('Teardrop'), findsOneWidget);
    expect(find.text('Ways of Seeing'), findsOneWidget);
  });
}

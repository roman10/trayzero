import 'package:cleartray/features/common/more_details_section.dart';
import 'package:cleartray/features/common/calendar_aware_date_picker.dart'
    show nextFullHour;
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(List<DetailField> fields, {Key? key}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: MoreDetailsSection(key: key, fields: fields),
  ),
);

DetailField _field(String id, {required bool set}) =>
    DetailField(id: id, label: id, hasValue: set, child: Text('$id field'));

void main() {
  testWidgets('a set field shows above More details, unset ones fold', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host([_field('Energy', set: true), _field('Tags', set: false)]),
    );
    expect(find.text('Energy field'), findsOneWidget);
    expect(find.text('Tags field'), findsNothing);
    // The collapsed row names only what it hides.
    expect(find.text('Tags'), findsOneWidget);

    await tester.tap(find.byKey(const Key('more-details-toggle')));
    await tester.pump();
    expect(find.text('Tags field'), findsOneWidget);
  });

  testWidgets('no row when every field holds a value', (tester) async {
    await tester.pumpWidget(_host([_field('Energy', set: true)]));
    expect(find.byKey(const Key('more-details-toggle')), findsNothing);
  });

  testWidgets('a late value moves up until the section is opened', (
    tester,
  ) async {
    const key = Key('more');
    await tester.pumpWidget(_host([_field('Tags', set: false)], key: key));
    // Tags arrive from a stream after the first frame.
    await tester.pumpWidget(_host([_field('Tags', set: true)], key: key));
    expect(find.text('Tags field'), findsOneWidget);
    expect(find.byKey(const Key('more-details-toggle')), findsNothing);
  });

  testWidgets('a field set inside the open section keeps its place', (
    tester,
  ) async {
    const key = Key('more');
    await tester.pumpWidget(
      _host([
        _field('Energy', set: false),
        _field('Tags', set: false),
      ], key: key),
    );
    await tester.tap(find.byKey(const Key('more-details-toggle')));
    await tester.pump();
    await tester.pumpWidget(
      _host([
        _field('Energy', set: true),
        _field('Tags', set: false),
      ], key: key),
    );
    final toggleY = tester
        .getTopLeft(find.byKey(const Key('more-details-toggle')))
        .dy;
    expect(
      tester.getTopLeft(find.text('Energy field')).dy,
      greaterThan(toggleY),
    );
  });

  test('a new appointment is offered the next whole hour', () {
    expect(
      nextFullHour(DateTime(2026, 12, 5, 7, 16)),
      DateTime(2026, 12, 5, 8),
    );
    expect(nextFullHour(DateTime(2026, 12, 5, 23, 40)), DateTime(2026, 12, 6));
  });
}

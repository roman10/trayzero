import 'package:cleartray/app/theme.dart';
import 'package:cleartray/core/appearance_preferences.dart';
import 'package:cleartray/core/platform_capabilities.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/engage/engage_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import '../support/harness.dart';

/// Thursday 14 May 2026, 9:11.
final _now = DateTime(2026, 5, 14, 9, 11);

/// intl 0.20 separates the time from AM/PM with a narrow no-break space.
String _jm(int h, [int m = 0]) =>
    DateFormat.jm('en').format(DateTime(2026, 5, 14, h, m));

Item _action(String id, {int? minutes, Energy? energy}) => Item(
  id: id,
  title: id,
  status: ItemStatus.nextAction,
  timeEstimateMinutes: minutes,
  energy: energy,
  createdAt: _now,
  updatedAt: _now,
);

Item _cal(
  String id,
  DateTime due, {
  int? minutes,
  bool allDay = false,
  String? title,
}) => Item(
  id: id,
  title: title ?? id,
  status: ItemStatus.calendar,
  dueAt: due,
  isAllDay: allDay,
  timeEstimateMinutes: minutes,
  createdAt: _now,
  updatedAt: _now,
);

void _window(WidgetTester tester, {double width = 1400}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 1000);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const _desktop = TargetPlatformVariant({TargetPlatform.macOS});
const _phone = TargetPlatformVariant({
  TargetPlatform.iOS,
  TargetPlatform.android,
});

/// Where a day line label draws: its text and check button. (Its tap area
/// runs down to the line, under the labels of lower rows.)
Rect _labelBox(WidgetTester tester, String id) {
  final parts = find.descendant(
    of: find.byKey(Key('day-line-event-$id')),
    matching: find.byWidgetPredicate((w) => w is Text || w is IconButton),
  );
  return parts
      .evaluate()
      .map((e) => tester.getRect(find.byWidget(e.widget).first))
      .reduce((a, b) => a.expandToInclude(b));
}

void main() {
  late TestEnv env;
  late ItemRepository items;

  setUp(() async {
    env = await TestEnv.create(now: _now);
    items = ItemRepository(env.db, env.clock);
  });
  tearDown(() => env.dispose());

  Future<void> seed(List<Item> list) => items.upsertAll(list);

  Future<void> open(WidgetTester tester, {ThemeData? theme}) async {
    await pumpApp(tester, const EngageScreen(), env: env, theme: theme);
    await tester.pumpAndSettle();
  }

  final lineKey = find.byKey(const Key('day-line'));
  final fit = find.byKey(const Key('day-line-fit'));

  Future<void> seedDay() => seed([
    _cal('Team sync', DateTime(2026, 5, 14, 10), minutes: 30),
    _cal('Dentist', DateTime(2026, 5, 14, 15, 30), minutes: 45),
    _cal('Dinner', DateTime(2026, 5, 14, 19), minutes: 120),
    _cal('Send the lease', DateTime(2026, 5, 12, 14)),
    _cal('Public holiday', DateTime(2026, 5, 14), allDay: true),
    _action('quick', minutes: 5),
    _action('medium', minutes: 30),
    _action('long', minutes: 90),
    _action('unknown'),
  ]);

  group('day line on desktop', () {
    testWidgets(
      'marks timed items and keeps overdue and all-day reachable',
      (tester) async {
        _window(tester);
        await seedDay();
        await open(tester);

        if (!isDesktop) {
          expect(lineKey, findsNothing);
          return;
        }
        expect(lineKey, findsOneWidget);
        for (final id in ['Team sync', 'Dentist', 'Dinner']) {
          expect(find.byKey(Key('day-line-event-$id')), findsOneWidget);
        }
        expect(find.text('${_jm(10)}, 30 min'), findsOneWidget);
        expect(find.text('${_jm(15, 30)}, 45 min'), findsOneWidget);
        expect(find.text('${_jm(19)}, 2 h'), findsOneWidget);
        // The now marker and its label.
        expect(find.byKey(const Key('day-line-now')), findsOneWidget);
        expect(find.text(_jm(9, 11)), findsOneWidget);
        // Items a ruler cannot hold stay in the band, with their actions.
        expect(find.text('Send the lease'), findsOneWidget);
        expect(find.text('Public holiday'), findsOneWidget);
        expect(
          find.textContaining('due today & overdue', findRichText: true),
          findsOneWidget,
        );
        // Timed items are not duplicated in the band.
        expect(find.text('Team sync'), findsOneWidget);
      },
      variant: _desktop,
    );

    testWidgets('hour labels keep calm room between them', (tester) async {
      _window(tester, width: 900);
      await seedDay();
      await open(tester);
      final hour = DateFormat.j('en');
      final xs = [
        for (var h = 0; h < 24; h++)
          for (final e
              in find
                  .descendant(
                    of: lineKey,
                    matching: find.text(hour.format(DateTime(2026, 5, 14, h))),
                  )
                  .evaluate())
            (e.renderObject! as RenderBox).localToGlobal(Offset.zero).dx +
                e.size!.width / 2,
      ]..sort();
      // Between the first and last labels, which sit at the line's ends.
      final inner = xs.sublist(1, xs.length - 1);
      expect(inner.length, greaterThan(2));
      for (var i = 1; i < inner.length; i++) {
        expect(inner[i] - inner[i - 1], greaterThanOrEqualTo(88));
      }
    }, variant: _desktop);

    testWidgets('a timed item can be completed from the line', (tester) async {
      _window(tester);
      await seedDay();
      await open(tester);

      await tester.tap(find.byKey(const Key('day-line-complete-Team sync')));
      await tester.pumpAndSettle();
      final done = await items.getById('Team sync');
      expect(done!.status, ItemStatus.done);
      // It stays on the line, struck through, with nothing left to tick.
      expect(find.byKey(const Key('day-line-event-Team sync')), findsOneWidget);
      expect(
        find.byKey(const Key('day-line-complete-Team sync')),
        findsNothing,
      );
      final title = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const Key('day-line-event-Team sync')),
          matching: find.text('Team sync'),
        ),
      );
      expect(title.style?.decoration, TextDecoration.lineThrough);
      // Done is not the next commitment.
      expect(find.textContaining('until Dentist'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    }, variant: _desktop);

    testWidgets('an open item whose time has passed reads "not done"', (
      tester,
    ) async {
      _window(tester);
      await seedDay();
      env.clock.setTo(DateTime(2026, 5, 14, 10, 45));
      await open(tester);
      expect(find.text('${_jm(10)} · not done'), findsOneWidget);
      expect(find.text('${_jm(15, 30)}, 45 min'), findsOneWidget);
    }, variant: _desktop);

    testWidgets('the now marker follows the clock', (tester) async {
      _window(tester);
      await seedDay();
      await open(tester);
      expect(find.text(_jm(9, 11)), findsOneWidget);
      expect(
        find.text('49 minutes until Team sync. Show what fits'),
        findsOneWidget,
      );

      env.clock.advance(const Duration(minutes: 2));
      await tester.pumpAndSettle();
      expect(find.text(_jm(9, 13)), findsOneWidget);
      expect(
        find.text('47 minutes until Team sync. Show what fits'),
        findsOneWidget,
      );
    }, variant: _desktop);

    testWidgets('the ruler widens for an early event', (tester) async {
      _window(tester);
      await seed([_cal('Flight', DateTime(2026, 5, 14, 6, 30), minutes: 60)]);
      await open(tester);
      expect(find.byKey(const Key('day-line-event-Flight')), findsOneWidget);
      expect(
        find.text(DateFormat.j('en').format(DateTime(2026, 5, 14, 6))),
        findsOneWidget,
      );
    }, variant: _desktop);

    testWidgets('two crowded labels stack instead of overlapping', (
      tester,
    ) async {
      _window(tester);
      await seed([
        _cal('A', DateTime(2026, 5, 14, 12), minutes: 30),
        _cal('B', DateTime(2026, 5, 14, 12, 30), minutes: 30),
      ]);
      await open(tester);
      final a = tester.getRect(find.byKey(const Key('day-line-event-A')));
      final b = tester.getRect(find.byKey(const Key('day-line-event-B')));
      expect(a.top, lessThan(b.top));
      expect(_labelBox(tester, 'A').overlaps(_labelBox(tester, 'B')), isFalse);
      expect(find.byKey(const Key('day-line-more-B')), findsNothing);
    }, variant: _desktop);

    testWidgets('a third crowded label folds into a "+N" chip', (tester) async {
      _window(tester);
      await seed([
        _cal('A', DateTime(2026, 5, 14, 12), minutes: 30),
        _cal('B', DateTime(2026, 5, 14, 12, 30), minutes: 30),
        _cal('C', DateTime(2026, 5, 14, 13), minutes: 30),
      ]);
      await open(tester);
      expect(find.byKey(const Key('day-line-event-A')), findsOneWidget);
      expect(find.byKey(const Key('day-line-event-B')), findsNothing);
      expect(find.byKey(const Key('day-line-event-C')), findsNothing);
      expect(find.text('+2 · ${_jm(12, 30)}–${_jm(13, 30)}'), findsOneWidget);
      final chip = tester.getRect(find.byKey(const Key('day-line-more-B')));
      expect(_labelBox(tester, 'A').overlaps(chip), isFalse);
    }, variant: _desktop);

    for (final width in const [700.0, 1000.0, 1400.0]) {
      testWidgets('five items within two hours never draw a label over '
          'another (${width.round()}px)', (tester) async {
        _window(tester, width: width);
        await seed([
          for (final (i, (h, m)) in const [
            (19, 0),
            (19, 24),
            (19, 30),
            (20, 1),
            (20, 30),
          ].indexed)
            _cal('e$i', DateTime(2026, 5, 14, h, m), minutes: 60),
        ]);
        await open(tester);
        final boxes = <String, Rect>{
          for (var i = 0; i < 5; i++)
            if (find.byKey(Key('day-line-event-e$i')).evaluate().isNotEmpty)
              'e$i': _labelBox(tester, 'e$i'),
          for (var i = 0; i < 5; i++)
            if (find.byKey(Key('day-line-more-e$i')).evaluate().isNotEmpty)
              'chip e$i': tester.getRect(find.byKey(Key('day-line-more-e$i'))),
        };
        final named = boxes.keys.where((k) => !k.startsWith('chip')).length;
        final chips = boxes.keys.where((k) => k.startsWith('chip')).toList();
        // Two label rows at most: one named item and a chip for the rest.
        expect(named, lessThanOrEqualTo(2));
        expect(chips, hasLength(1));
        expect(
          find.textContaining('+${5 - named} · '),
          findsOneWidget,
          reason: 'the chip counts the unnamed items',
        );
        final keys = boxes.keys.toList();
        for (var i = 0; i < keys.length; i++) {
          for (var j = i + 1; j < keys.length; j++) {
            expect(
              boxes[keys[i]]!.overlaps(boxes[keys[j]]!),
              isFalse,
              reason:
                  '${keys[i]} ${boxes[keys[i]]} / ${keys[j]} '
                  '${boxes[keys[j]]}',
            );
          }
        }
        expect(tester.takeException(), isNull);
      }, variant: _desktop);
    }

    for (final locale in const [Locale('de'), Locale('ru'), Locale('en')]) {
      for (final scale in const [1.0, 1.3, 1.6]) {
        for (final width in const [700.0, 1000.0, 1400.0]) {
          testWidgets(
            'no overflow in $locale at ${scale}x text, ${width.round()}px wide',
            (tester) async {
              _window(tester, width: width);
              await seedDay();
              await pumpApp(
                tester,
                const EngageScreen(),
                env: env,
                locale: locale,
                textScaler: TextScaler.linear(scale),
              );
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
            },
            variant: _desktop,
          );
        }
      }
    }

    testWidgets('works in dark theme and another palette', (tester) async {
      _window(tester);
      await seedDay();
      await open(tester, theme: AppTheme.dark(palette: AppPalette.values.last));
      expect(lineKey, findsOneWidget);
      expect(tester.takeException(), isNull);
    }, variant: _desktop);

    testWidgets('a narrow window falls back to the Calendar band', (
      tester,
    ) async {
      _window(tester, width: 480);
      await seedDay();
      await open(tester);
      expect(lineKey, findsNothing);
      expect(find.text('Team sync'), findsOneWidget);
      expect(find.text('Send the lease'), findsOneWidget);
      // The button stays reachable.
      expect(fit, findsOneWidget);
    }, variant: _desktop);

    testWidgets('no timed item today: no line and no button', (tester) async {
      _window(tester);
      await seed([
        _cal('Public holiday', DateTime(2026, 5, 14), allDay: true),
        _action('quick', minutes: 5),
      ]);
      await open(tester);
      expect(lineKey, findsNothing);
      expect(fit, findsNothing);
      expect(find.text('Public holiday'), findsOneWidget);
    }, variant: _desktop);
  });

  group('show what fits', () {
    testWidgets('filters to estimates that fit, and toggles off', (
      tester,
    ) async {
      _window(tester);
      await seedDay();
      await open(tester);
      expect(find.text('long'), findsOneWidget);

      await tester.tap(fit);
      await tester.pumpAndSettle();
      expect(find.text('Showing what fits in 49 minutes'), findsOneWidget);
      expect(find.text('quick'), findsOneWidget);
      expect(find.text('medium'), findsOneWidget);
      expect(find.text('long'), findsNothing);
      expect(find.text('unknown'), findsNothing, reason: 'no estimate');

      await tester.tap(fit);
      await tester.pumpAndSettle();
      expect(find.text('long'), findsOneWidget);
      expect(find.text('unknown'), findsOneWidget);
    }, variant: _desktop);

    testWidgets('choosing a time, or Reset, turns it off', (tester) async {
      _window(tester);
      await seedDay();
      await open(tester);

      await tester.tap(fit);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('engage-time-5')));
      await tester.pumpAndSettle();
      expect(find.text('Showing what fits in 49 minutes'), findsNothing);
      expect(find.text('quick'), findsOneWidget);
      expect(find.text('medium'), findsNothing);

      await tester.tap(find.byKey(const Key('engage-time-any')));
      await tester.tap(fit);
      await tester.pumpAndSettle();
      expect(find.text('long'), findsNothing);
      await tester.tap(find.byKey(const Key('engage-filter-reset')));
      await tester.pumpAndSettle();
      expect(find.text('long'), findsOneWidget);
      expect(find.text('Showing what fits in 49 minutes'), findsNothing);
    }, variant: _desktop);

    testWidgets('the window closes when the event starts', (tester) async {
      _window(tester);
      await seedDay();
      await open(tester);
      await tester.tap(fit);
      await tester.pumpAndSettle();
      expect(find.text('long'), findsNothing);

      env.clock.setTo(DateTime(2026, 5, 14, 10, 5));
      await tester.pumpAndSettle();
      expect(fit, findsNothing, reason: 'Team sync is in progress');
      expect(find.text('long'), findsOneWidget);
      expect(find.text('unknown'), findsOneWidget);

      // It does not switch itself back on for the next event.
      env.clock.setTo(DateTime(2026, 5, 14, 11));
      await tester.pumpAndSettle();
      expect(find.text('long'), findsOneWidget);
      expect(
        find.text('Showing what fits in 4 hours 30 minutes'),
        findsNothing,
      );
    }, variant: _desktop);
  });

  group('inline time and energy', () {
    testWidgets('drive the list, with Any resetting each', (tester) async {
      _window(tester);
      await seed([
        _action('quick-low', minutes: 5, energy: Energy.low),
        _action('half-high', minutes: 30, energy: Energy.high),
        _action('hour-high', minutes: 60, energy: Energy.high),
      ]);
      await open(tester);
      expect(find.byKey(const Key('engage-filter-time-energy')), findsNothing);

      await tester.tap(find.byKey(const Key('engage-time-30')));
      await tester.pumpAndSettle();
      expect(find.text('quick-low'), findsOneWidget);
      expect(find.text('half-high'), findsOneWidget);
      expect(find.text('hour-high'), findsNothing);

      await tester.tap(find.byKey(const Key('engage-energy-high')));
      await tester.pumpAndSettle();
      expect(find.text('quick-low'), findsNothing);
      expect(find.text('half-high'), findsOneWidget);

      await tester.tap(find.byKey(const Key('engage-time-any')));
      await tester.tap(find.byKey(const Key('engage-energy-any')));
      await tester.pumpAndSettle();
      expect(find.text('hour-high'), findsOneWidget);
      expect(find.text('quick-low'), findsOneWidget);
    }, variant: _desktop);
  });

  group('phones and tablets', () {
    testWidgets('keep the Calendar band, chips and sheet', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(900, 1000);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await seedDay();
      await open(tester);

      expect(lineKey, findsNothing);
      expect(fit, findsNothing);
      expect(find.byKey(const Key('engage-inline-time-energy')), findsNothing);
      // Every Calendar item is a card in the band.
      for (final t in ['Team sync', 'Dentist', 'Dinner', 'Send the lease']) {
        expect(find.text(t), findsOneWidget);
      }
      // Time & energy stay behind the sheet chip.
      await tester.tap(find.byKey(const Key('engage-filter-time-energy')));
      await tester.pumpAndSettle();
      expect(find.text('Time estimate'), findsOneWidget);
    }, variant: _phone);
  });
}

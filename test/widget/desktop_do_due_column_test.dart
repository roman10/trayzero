import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/item_row.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';
import '../support/real_fonts.dart';

/// Thursday 14 May 2026, 11:45: Team sync (11:00–11:30) was missed.
final _now = DateTime(2026, 5, 14, 11, 45);

Item _calendar(String id, String title, DateTime due, {int? minutes}) => anItem(
  id: id,
  title: title,
  status: ItemStatus.calendar,
  dueAt: due,
).copyWith(timeEstimateMinutes: minutes);

/// The due column of Do's desktop rows is as wide as the lateness it holds.
/// Needs real glyph widths (flutter_test's Ahem squares are far wider than
/// any real label), so it has a file, and a process, to itself.
void main() {
  var fonts = false;
  setUpAll(() async => fonts = await loadRealFonts());

  Future<void> open(
    WidgetTester tester,
    List<Item> items, {
    String locale = 'en',
    double scale = 1,
  }) async {
    ReceiveSharingIntent.setMockValues(
      initialMedia: [],
      mediaStream: const Stream.empty(),
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1400, 900);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final env = await TestEnv.create(
      now: _now,
      prefsValues: {
        'onboarding_complete_v1': true,
        'today_enabled': false,
        'app_locale': locale,
      },
    );
    addTearDown(env.dispose);
    final c = env.container();
    await c.read(itemRepositoryProvider).upsertAll(items);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const TrayzeroApp()),
    );
    await tester.pumpAndSettle();
    c.read(routerProvider).go('/do');
    await tester.pumpAndSettle();
  }

  Finder row(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(ItemRow));

  // Polish is not offered in releases yet (appSupportedLocales), so the app
  // cannot open in it; French and Spanish stand in for long Latin labels.
  for (final locale in const ['ru', 'de', 'fr', 'es', 'pt', 'en']) {
    for (final scale in const [1.0, 1.3]) {
      testWidgets(
        'in $locale at ${scale}x text every lateness fits whole and the rows '
        'keep one column',
        (tester) async {
          if (!fonts) {
            markTestSkipped('The SDK fonts are not available.');
            return;
          }
          await open(tester, locale: locale, scale: scale, [
            _calendar(
              'sync',
              'Team sync',
              DateTime(2026, 5, 14, 11),
              minutes: 30,
            ),
            _calendar('pills', 'Order pills', DateTime(2026, 5, 13, 16)),
            _calendar('lease', 'Send the lease', DateTime(2026, 5, 12, 14)),
            _calendar('tax', 'File the tax form', DateTime(2026, 5, 9)),
            _calendar(
              'plants',
              'Water the plants',
              DateTime(2026, 4, 28, 8),
            ).copyWith(recurrence: Recurrence.daily),
            anItem(id: 'a', title: 'Call Sam', status: ItemStatus.nextAction),
          ]);
          final l = lookupAppLocalizations(Locale(locale));
          final labels = {
            'Team sync': l.dueSinceTime(
              DateFormat.jm(locale).format(DateTime(2026, 5, 14, 11)),
            ),
            'Order pills': l.dueSinceYesterday,
            'Send the lease': l.dueDaysLate(2),
            'File the tax form': l.dueDaysLate(5),
            'Water the plants': l.dueMissedSince(
              DateFormat.MMMd(locale).format(DateTime(2026, 4, 28)),
            ),
          };
          final rights = <double>{};
          for (final MapEntry(key: title, value: label) in labels.entries) {
            final text = find.descendant(
              of: row(title),
              matching: find.text(label),
            );
            expect(text, findsOneWidget, reason: '$title: $label');
            final paragraph = tester.renderObject<RenderParagraph>(text);
            expect(paragraph.didExceedMaxLines, isFalse, reason: label);
            // The tooltip has it whole too, then when it was due.
            final tooltip = tester.widget<Tooltip>(
              find.ancestor(of: text, matching: find.byType(Tooltip)).first,
            );
            expect(tooltip.message, startsWith('$label · '));
            rights.add(tester.getRect(text).right.roundToDouble());
          }
          // One right edge: every row shares the column.
          expect(rights, hasLength(1));
          expect(tester.takeException(), isNull);
        },
        variant: const TargetPlatformVariant({TargetPlatform.macOS}),
      );
    }
  }

  testWidgets(
    'without a long label the column keeps its usual width',
    (tester) async {
      if (!fonts) {
        markTestSkipped('The SDK fonts are not available.');
        return;
      }
      await open(tester, [
        _calendar('bins', 'Bins out', DateTime(2026, 5, 14)),
      ]);
      final text = find.descendant(
        of: row('Bins out'),
        matching: find.text('Today'),
      );
      expect(text, findsOneWidget);
      expect(tester.getSize(text).width, ItemRowLayout.standardDueWidth);
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );
}

import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/time_estimate.dart';
import 'package:cleartray/features/common/localized_duration.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 10, 26, 9);
  var seq = 0;
  Item item({
    int? minutes,
    bool twoMin = false,
    ItemStatus status = ItemStatus.nextAction,
    DateTime? completedAt,
  }) => Item(
    id: 'i${seq++}',
    title: 'Task',
    status: status,
    timeEstimateMinutes: minutes,
    isTwoMin: twoMin,
    completedAt: completedAt,
    focusedAt: now,
    createdAt: now,
    updatedAt: now,
  );

  group('estimatedMinutes', () {
    test('uses the explicit estimate, else 2 for a two-minute task', () {
      expect(estimatedMinutes(item(minutes: 30)), 30);
      expect(estimatedMinutes(item(minutes: 30, twoMin: true)), 30);
      expect(estimatedMinutes(item(twoMin: true)), 2);
      expect(estimatedMinutes(item()), isNull);
    });
  });

  group('totalEstimate', () {
    test('sums estimates and counts tasks without one', () {
      final total = totalEstimate([
        item(minutes: 45),
        item(minutes: 70),
        item(twoMin: true),
        item(),
      ]);
      expect(total.minutes, 117);
      expect(total.withoutEstimate, 1);
      expect(total.hasEstimate, isTrue);
    });

    test('skips done and trashed tasks', () {
      final total = totalEstimate([
        item(minutes: 15),
        item(minutes: 60, status: ItemStatus.done, completedAt: now),
        item(minutes: 60, completedAt: now),
        item(minutes: 60, status: ItemStatus.trashed),
        item(status: ItemStatus.done, completedAt: now),
      ]);
      expect(total.minutes, 15);
      expect(total.withoutEstimate, 0);
    });

    test('has no estimate when nothing counted carries one', () {
      final total = totalEstimate([item(), item()]);
      expect(total.minutes, 0);
      expect(total.withoutEstimate, 2);
      expect(total.hasEstimate, isFalse);
      expect(totalEstimate(const []).hasEstimate, isFalse);
    });
  });

  group('formatting', () {
    late AppLocalizations l;
    setUpAll(() async {
      l = await AppLocalizations.delegate.load(const Locale('en'));
    });

    test('compact durations', () {
      expect(localizedDurationShort(45, l), '45 min');
      expect(localizedDurationShort(60, l), '1 h');
      expect(localizedDurationShort(117, l), '1 h 57 min');
      expect(localizedDurationShort(120, l), '2 h');
    });

    test('spoken durations', () {
      expect(localizedDurationSpoken(1, l), '1 minute');
      expect(localizedDurationSpoken(60, l), '1 hour');
      expect(localizedDurationSpoken(117, l), '1 hour 57 minutes');
    });

    test('total label shows the untimed count only when there is one', () {
      final both = estimateTotalLabel(
        const EstimateTotal(minutes: 117, withoutEstimate: 1),
        l,
      );
      expect(both?.text, '≈ 1 h 57 min · 1 without estimate');
      expect(
        both?.spoken,
        'Estimated: about 1 hour 57 minutes, 1 without estimate',
      );
      expect(
        estimateTotalLabel(
          const EstimateTotal(minutes: 45, withoutEstimate: 0),
          l,
        )?.text,
        '≈ 45 min',
      );
      expect(
        estimateTotalLabel(
          const EstimateTotal(minutes: 0, withoutEstimate: 3),
          l,
        ),
        isNull,
      );
    });

    test('every locale formats a total', () async {
      for (final locale in AppLocalizations.supportedLocales) {
        final ll = await AppLocalizations.delegate.load(locale);
        final label = estimateTotalLabel(
          const EstimateTotal(minutes: 125, withoutEstimate: 2),
          ll,
        );
        expect(label?.text, contains('2'), reason: '$locale');
        expect(label?.spoken, isNotEmpty, reason: '$locale');
      }
    });
  });
}

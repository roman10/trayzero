import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/item_row_labels.dart';
import 'package:cleartray/features/common/localized_dates.dart';
import 'package:cleartray/features/common/localized_due_label.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async => initializeDateFormatting());
  final en = lookupAppLocalizations(const Locale('en'));
  final now = DateTime(2026, 5, 14, 9);

  test('midnight defer shows weekday + date only', () {
    expect(
      localizedDeferLabel(DateTime(2026, 6, 5), en, now: now),
      'Fri, Jun 5',
    );
  });

  test('defer with a chosen time includes the time', () {
    final s = localizedDeferLabel(DateTime(2026, 6, 5, 14, 30), en, now: now);
    expect(s, startsWith('Fri, Jun 5'));
    expect(s, contains('2:30'));
  });

  test('year appears only when not the current year', () {
    expect(
      localizedDeferLabel(DateTime(2027, 1, 8), en, now: now),
      'Fri, Jan 8, 2027',
    );
  });

  test('isStartOfDay', () {
    expect(isStartOfDay(DateTime(2026, 6, 5)), isTrue);
    expect(isStartOfDay(DateTime(2026, 6, 5, 0, 1)), isFalse);
  });

  group('24-hour clock', () {
    final at = DateTime(2026, 6, 5, 14, 30);

    test('defer label uses 24-hour time when asked', () {
      final s = localizedDeferLabel(at, en, now: now, use24h: true);
      expect(s, contains('14:30'));
      expect(s, isNot(contains('PM')));
    });

    test('due chip, lateness and row labels follow it', () {
      expect(
        localizedDueChipLabel(at, now, en, dateOnly: false, use24h: true),
        contains('14:30'),
      );
      expect(
        localizedDueChipLabel(at, now, en, dateOnly: false),
        contains('2:30'),
      );
      final item = anItemAt(at);
      expect(itemRowWhen(item, now, en, use24h: true), contains('14:30'));
      expect(itemRowWhen(item, now, en), contains('2:30'));
    });

    test('time format helper', () {
      expect(localizedTimeFormat(en, use24h: true).format(at), '14:30');
      expect(localizedTimeFormat(en).format(at), startsWith('2:30'));
    });
  });
}

Item anItemAt(DateTime at) => Item(
  id: 'i',
  title: 't',
  status: ItemStatus.calendar,
  dueAt: at,
  createdAt: at,
  updatedAt: at,
);

import 'package:flutter/material.dart';

import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';

/// What to do with a hard deadline when its Item is filed as a next action.
enum DeadlineChoice {
  /// File the dated Item in Calendar instead, so its date and reminder stay.
  keepInCalendar,

  /// File it as a next action anyway; the date and its reminder are dropped.
  remove,
}

/// Asks what to do with the deadlines among [items] before they become next
/// actions, which cannot carry a hard date (`enforceStatusDateInvariant`).
///
/// Returns [DeadlineChoice.remove] without asking when no Item has a
/// deadline, so routine filing gains no extra tap. Returns null when the
/// person dismisses the sheet: the caller should then change nothing.
Future<DeadlineChoice?> askAboutDeadlines(
  BuildContext context,
  List<Item> items,
) async {
  final dated = items.where((i) => i.dueAt != null).length;
  if (dated == 0) return DeadlineChoice.remove;
  final total = items.length;
  return showModalBottomSheet<DeadlineChoice>(
    context: context,
    showDragHandle: true,
    builder: (sheet) {
      final l10n = AppLocalizations.of(sheet);
      final theme = Theme.of(sheet);
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(
                dated == total
                    ? l10n.deadlineSheetTitleAll(dated)
                    : l10n.deadlineSheetTitleSome(dated, total),
                style: theme.textTheme.titleLarge,
              ),
              subtitle: Text(l10n.deadlineSheetBody),
            ),
            ListTile(
              leading: const Icon(Icons.event),
              title: Text(l10n.deadlineKeepInCalendar(dated)),
              subtitle: Text(
                dated == total
                    ? l10n.deadlineKeepInCalendarHint
                    : l10n.deadlineKeepMixedHint,
              ),
              onTap: () => Navigator.pop(sheet, DeadlineChoice.keepInCalendar),
            ),
            ListTile(
              leading: const Icon(Icons.event_busy),
              title: Text(l10n.deadlineRemove(dated)),
              subtitle: Text(l10n.deadlineRemoveHint),
              onTap: () => Navigator.pop(sheet, DeadlineChoice.remove),
            ),
          ],
        ),
      );
    },
  );
}

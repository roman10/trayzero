import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../domain/calendar_slot.dart';
import '../../domain/entities/entities.dart';
import '../../domain/item_invariants.dart';
import '../../domain/recurrence/recurrence_policy.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/calendar_aware_date_picker.dart' show PickedDue;
import '../common/localized_dates.dart';
import '../common/localized_entity_labels.dart';
import '../common/undo_snack_bar.dart';
import '../contexts/new_context_sheet.dart';
import 'item_edit_controller.dart';
import 'recurrence_section.dart';
import 'sections.dart';

/// The item editor's field changes, shared by its two presentations: the
/// phone and tablet form and the desktop inspector's property list. Each
/// changes the draft through [update] and saves it with [commit], the
/// editor's own save (which reports a failure), so both presentations edit
/// an item in exactly the same way.
class ItemFieldEdits {
  const ItemFieldEdits({
    required this.item,
    required this.update,
    required this.commit,
  });

  /// The draft as the editor last built it.
  final Item item;
  final void Function(Item Function(Item current)) update;
  final Future<void> Function() commit;

  Future<void> _apply(Item Function(Item current) change) async {
    update(change);
    await commit();
  }

  /// Files the item on another list. Calendar asks for its date and time
  /// first; cancelling keeps the item where it is.
  Future<void> setStatus(
    BuildContext context,
    WidgetRef ref,
    ItemStatus status,
  ) async {
    if (status == item.status) return;
    DateTime? due;
    if (status == ItemStatus.calendar) {
      due = await pickDateTime(
        context,
        ref,
        initial: item.dueAt,
        initialIsDate: item.dueIsDate,
        excludeId: item.id,
      );
      if (due == null || !context.mounted) return;
    }
    await _apply((c) => changeItemStatus(c, status, dueAt: due));
  }

  Future<void> setContext(String? id) =>
      _apply((c) => c.copyWith(contextId: id, clearContext: id == null));

  /// Names a new context and gives it to the item (issue #14).
  Future<void> createContext(BuildContext context, WidgetRef ref) async {
    final created = await showNewContextSheet(context, ref);
    if (created == null || !context.mounted) return;
    await _apply((c) => c.copyWith(contextId: created.id));
  }

  /// A section belongs to one project, so a move starts in none.
  Future<void> setProject(String? id) => _apply(
    (c) => c.copyWith(
      projectId: id,
      clearProject: id == null,
      clearSection: id != c.projectId,
    ),
  );

  Future<void> setSection(String? id) =>
      _apply((c) => c.copyWith(sectionId: id, clearSection: id == null));

  /// The due date, Scheduled for a Calendar item. A Calendar item needs its
  /// date, so clearing it takes the item off the calendar (issue #18), with
  /// Undo.
  Future<void> setDue(BuildContext context, PickedDue? due) async {
    if (due == null && item.status == ItemStatus.calendar) {
      await _unschedule(context);
      return;
    }
    await _apply(
      (c) => c.copyWith(
        dueAt: due?.at,
        dueDateOnly: due?.dateOnly,
        clearDueAt: due == null,
      ),
    );
  }

  /// Turns this Calendar item into a Next action with no date, offering Undo.
  /// The snackbar can outlive the editor, so Undo goes through
  /// [undoUnschedule] with the app's container rather than this widget.
  Future<void> _unschedule(BuildContext context) async {
    final before = item;
    final container = ProviderScope.containerOf(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    update(unscheduleCalendarItem);
    await commit();
    if (!context.mounted || !messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        undoSnackBar(
          context,
          message: l10n.unscheduledSnackbar,
          onUndo: () => unawaited(undoUnschedule(container, before)),
        ),
      );
  }

  /// All day on keeps the day; off asks for a time on it, and cancelling
  /// leaves the item all day (ADR 0019).
  Future<void> setAllDay(BuildContext context, WidgetRef ref, bool on) async {
    final due = item.dueAt!;
    final DateTime next;
    if (on) {
      next = startOfDay(due);
    } else {
      final picked = await pickTimeOn(context, ref, due);
      if (picked == null || !context.mounted) return;
      next = picked;
    }
    await _apply((c) => c.copyWith(dueAt: next, dueDateOnly: on, isAllDay: on));
  }

  Future<void> setAppointment(bool value) =>
      _apply((c) => c.copyWith(isAppointment: value));

  Future<void> setDefer(DateTime? date) => _apply(
    (c) => c.copyWith(deferUntil: date, clearDeferUntil: date == null),
  );

  Future<void> setEnergy(Energy? energy) =>
      _apply((c) => c.copyWith(energy: energy, clearEnergy: energy == null));

  Future<void> setTimeEstimate(int? minutes) => _apply(
    (c) => c.copyWith(
      timeEstimateMinutes: minutes,
      clearTimeEstimate: minutes == null,
    ),
  );

  Future<void> setPriority(ActionPriority? priority) => _apply(
    (c) => c.copyWith(priority: priority, clearPriority: priority == null),
  );

  Future<void> setArea(String? id) =>
      _apply((c) => c.copyWith(areaId: id, clearArea: id == null));

  Future<void> clearRecurrence() =>
      _apply((c) => c.copyWith(clearRecurrence: true));

  Future<void> setRecurrence(Recurrence recurrence) =>
      _apply((c) => c.copyWith(recurrence: recurrence));

  Future<void> setRecurrenceInterval(int interval) =>
      _apply((c) => c.copyWith(recurrenceInterval: interval));

  Future<void> setRecurrenceWeekdays(List<int> days) =>
      _apply((c) => c.copyWith(recurrenceByWeekdays: days));

  /// Repeats on the date's own day of the month.
  Future<void> setRecurrenceDayOfMonth() => _apply(
    (c) => c.copyWith(
      clearRecurrenceMonthlyNth: true,
      clearRecurrenceMonthDay: true,
    ),
  );

  /// Repeats on every month's last day. The date the series counts from (the
  /// due date, else the start date) moves to its month's end, so the first
  /// occurrence follows the rule too.
  Future<void> setRecurrenceLastDay() => _apply((c) {
    final due = c.dueAt;
    final defer = c.deferUntil;
    return c.copyWith(
      clearRecurrenceMonthlyNth: true,
      recurrenceMonthDay: 31,
      dueAt: due == null ? null : lastDayOfMonth(due),
      deferUntil: due == null && defer != null ? lastDayOfMonth(defer) : null,
    );
  });

  Future<void> setRecurrenceNthWeekday(int week, int weekday) => _apply(
    (c) => c.copyWith(
      recurrenceMonthlyWeek: week,
      recurrenceMonthlyWeekday: weekday,
    ),
  );

  Future<void> setRecurrenceEndsNever() => _apply(
    (c) => c.copyWith(clearRecurrenceUntil: true, clearRecurrenceCount: true),
  );

  Future<void> setRecurrenceUntil(DateTime until) => _apply(
    (c) => c.copyWith(recurrenceUntil: until, clearRecurrenceCount: true),
  );

  Future<void> setRecurrenceCount(int count) => _apply(
    (c) => c.copyWith(recurrenceCount: count, clearRecurrenceUntil: true),
  );
}

/// The full repeat editor, shown when the Repeat row is opened: the rule,
/// its interval and pattern, when it ends, and what repeating will do.
List<Widget> recurrenceEditorFields(
  BuildContext context,
  ItemFieldEdits edits,
) {
  final item = edits.item;
  final l10n = AppLocalizations.of(context);
  final scheme = Theme.of(context).colorScheme;
  // Hard-block: recurrence shifts the due/defer date forward, so it cannot
  // be turned on without one. An item that already has recurrence (e.g. its
  // date was later cleared) keeps its chips live so the user can still turn
  // it Off — never trapped.
  final hasAnchor = item.dueAt != null || item.deferUntil != null;
  final canSetRecurrence = hasAnchor || item.recurrence != null;
  return [
    if (!canSetRecurrence) ...[
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          item.status == ItemStatus.nextAction
              ? l10n.recurrenceNeedsDeferHint
              : l10n.recurrenceNeedsDueDateHint,
          style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
        ),
      ),
      const SizedBox(height: 8),
    ],
    Wrap(
      spacing: 8,
      children: [
        ChoiceChip(
          label: Text(l10n.recurrenceOff),
          selected: item.recurrence == null,
          onSelected: (_) => edits.clearRecurrence(),
        ),
        for (final r in Recurrence.values)
          ChoiceChip(
            label: Text(r.localizedLabel(l10n)),
            selected: item.recurrence == r,
            onSelected: canSetRecurrence ? (_) => edits.setRecurrence(r) : null,
          ),
      ],
    ),
    if (item.recurrence != null) ...[
      const SizedBox(height: 12),
      IntervalStepper(
        recurrence: item.recurrence!,
        interval: item.recurrenceInterval,
        onChanged: edits.setRecurrenceInterval,
      ),
      RecurrencePatternEditor(
        recurrence: item.recurrence!,
        byWeekdays: item.recurrenceByWeekdays,
        monthlyWeek: item.recurrenceMonthlyWeek,
        monthlyWeekday: item.recurrenceMonthlyWeekday,
        anchor: item.dueAt ?? item.deferUntil,
        monthDay: item.recurrenceMonthDay,
        onWeekdaysChanged: edits.setRecurrenceWeekdays,
        onDayOfMonth: edits.setRecurrenceDayOfMonth,
        onLastDay: edits.setRecurrenceLastDay,
        onNthWeekday: edits.setRecurrenceNthWeekday,
      ),
      // A monthly rule in dates: what a short month does to it, and where
      // choosing the last day moved the first one.
      if (item.recurrence == Recurrence.monthly && hasAnchor)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            l10n.repeatDatesPreview(
              [
                for (final date in firstRepeats(item))
                  DateFormat.MMMd(l10n.dateLocaleName).format(date),
              ].join(l10n.weekdayListSeparator),
            ),
            style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
          ),
        ),
      const SizedBox(height: 16),
      RecurrenceEndPicker(
        until: item.recurrenceUntil,
        count: item.recurrenceCount,
        onNever: edits.setRecurrenceEndsNever,
        onUntil: edits.setRecurrenceUntil,
        onCount: edits.setRecurrenceCount,
        excludeId: item.id,
      ),
      const SizedBox(height: 8),
      if (item.dueAt == null && item.deferUntil == null)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline, size: 16, color: scheme.error),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item.status == ItemStatus.nextAction
                      ? l10n.recurrenceNoDateNextActionError
                      : l10n.recurrenceNoDateError,
                  style: TextStyle(fontSize: 12.5, color: scheme.error),
                ),
              ),
            ],
          ),
        )
      else
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            l10n.recurrenceExplanation,
            style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
          ),
        ),
    ],
  ];
}

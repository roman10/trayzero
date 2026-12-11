import '../calendar_slot.dart';
import '../entities/entities.dart';
import '../item_invariants.dart';
import '../today_focus.dart';

/// What an assistant can ask to change about an Item (ADR 0023 §4). Nothing
/// here deletes or trashes.
enum AssistantChangeKind {
  complete('complete'),
  moveToSomeday('move_to_someday'),
  moveToNext('move_to_next'),
  setContext('set_context'),
  setProject('set_project'),
  setDates('set_dates'),
  rename('rename'),
  setNotes('set_notes'),
  addToToday('add_to_today'),
  removeFromToday('remove_from_today');

  const AssistantChangeKind(this.wireName);

  /// The name in the `change_items` tool.
  final String wireName;
}

/// The parts of an Item a change can touch. Each is compared and put back on
/// its own, so an edit to one never blocks or undoes another.
enum AssistantItemField {
  list('list'),
  context('context'),
  project('project'),
  due('due date'),
  defer('defer date'),
  title('title'),
  notes('notes'),
  today('place in Today');

  const AssistantItemField(this.label);

  /// The name used in messages to the assistant.
  final String label;

  bool same(Item a, Item b) => switch (this) {
    list => a.status == b.status && a.completedAt == b.completedAt,
    context => a.contextId == b.contextId,
    project => a.projectId == b.projectId && a.sectionId == b.sectionId,
    due => a.dueAt == b.dueAt && a.isAllDay == b.isAllDay,
    defer => a.deferUntil == b.deferUntil,
    title => a.title == b.title,
    notes => a.notes == b.notes,
    today => a.focusedAt == b.focusedAt,
  };

  /// [current] with this field as it is in [from]. Today focus is written
  /// on its own (ADR 0007), so [today] leaves the Item as it is.
  Item copy(Item current, {required Item from}) => switch (this) {
    list => current.copyWith(
      status: from.status,
      completedAt: from.completedAt,
      clearCompletedAt: from.completedAt == null,
      previousStatus: from.previousStatus,
      clearPreviousStatus: from.previousStatus == null,
    ),
    context => current.copyWith(
      contextId: from.contextId,
      clearContext: from.contextId == null,
    ),
    project => current.copyWith(
      projectId: from.projectId,
      clearProject: from.projectId == null,
      sectionId: from.sectionId,
      clearSection: from.sectionId == null,
    ),
    due => current.copyWith(
      dueAt: from.dueAt,
      clearDueAt: from.dueAt == null,
      isAllDay: from.isAllDay,
    ),
    defer => current.copyWith(
      deferUntil: from.deferUntil,
      clearDeferUntil: from.deferUntil == null,
    ),
    title => current.copyWith(title: from.title),
    notes => current.copyWith(
      notes: from.notes,
      clearNotes: from.notes == null,
    ),
    today => current,
  };
}

/// A date an assistant gave: a day, or a day and a time.
final class AssistantDate {
  const AssistantDate(this.at, {required this.dateOnly});

  /// Local time; midnight when [dateOnly].
  final DateTime at;
  final bool dateOnly;

  static final _pattern = RegExp(
    r'^(\d{4})-(\d\d)-(\d\d)'
    r'(?:[T ](\d\d):(\d\d)(?::(\d\d)(?:\.\d+)?)?(Z|[+-]\d\d:?\d\d)?)?$',
  );

  /// Reads `2026-12-12` or an ISO 8601 date and time, with or without an
  /// offset (without one it is this device's time). Null when [text] is
  /// neither, or names a day or time that does not exist.
  static AssistantDate? tryParse(String text) {
    final match = _pattern.firstMatch(text.trim());
    if (match == null) return null;
    int part(int group) => int.parse(match.group(group) ?? '0');
    final (year, month, day) = (part(1), part(2), part(3));
    // DateTime would roll February 30 over into March.
    final date = DateTime(year, month, day);
    if (date.month != month || date.day != day) return null;
    if (match.group(4) == null) return AssistantDate(date, dateOnly: true);
    if (part(4) > 23 || part(5) > 59 || part(6) > 59) return null;
    final at = match.group(7) == null
        ? DateTime(year, month, day, part(4), part(5))
        : DateTime.tryParse(text.trim())?.toLocal();
    if (at == null) return null;
    return AssistantDate(
      DateTime(at.year, at.month, at.day, at.hour, at.minute),
      dateOnly: false,
    );
  }
}

/// A new value for a field that can also be emptied: a null [value] clears
/// it. No [SetTo] at all leaves the field as it is.
final class SetTo<T extends Object> {
  const SetTo(this.value);
  final T? value;
}

/// One change to one Item, with its arguments already read and resolved.
final class AssistantItemChange {
  const AssistantItemChange(
    this.kind,
    this.itemId, {
    this.text,
    this.targetId,
    this.due,
    this.defer,
  });

  final AssistantChangeKind kind;
  final String itemId;

  /// The new title or notes; null clears the notes.
  final String? text;

  /// The new context or Project; null for none.
  final String? targetId;
  final SetTo<AssistantDate>? due;
  final SetTo<AssistantDate>? defer;

  /// What this change sets.
  Set<AssistantItemField> get fields => switch (kind) {
    AssistantChangeKind.complete ||
    AssistantChangeKind.moveToSomeday ||
    AssistantChangeKind.moveToNext => const {AssistantItemField.list},
    AssistantChangeKind.setContext => const {AssistantItemField.context},
    AssistantChangeKind.setProject => const {AssistantItemField.project},
    AssistantChangeKind.setDates => {
      if (due != null) AssistantItemField.due,
      if (defer != null) AssistantItemField.defer,
    },
    AssistantChangeKind.rename => const {AssistantItemField.title},
    AssistantChangeKind.setNotes => const {AssistantItemField.notes},
    AssistantChangeKind.addToToday ||
    AssistantChangeKind.removeFromToday => const {AssistantItemField.today},
  };

  /// [item] after this change, by the rules the item editor follows.
  ///
  /// A due day without a time makes a Calendar item all day (ADR 0019); on
  /// any other list it lands at [dueMinutesOfDay], as in quick capture, so
  /// its reminder never fires at midnight.
  ///
  /// Completing and Today focus have their own use cases; for those this
  /// only tells what a later change in the same call will find.
  Item applyTo(
    Item item, {
    required DateTime now,
    required int dueMinutesOfDay,
  }) {
    switch (kind) {
      case AssistantChangeKind.complete:
        return item.copyWith(status: ItemStatus.done, completedAt: now);
      case AssistantChangeKind.moveToSomeday:
        return changeItemStatus(item, ItemStatus.someday);
      case AssistantChangeKind.moveToNext:
        return changeItemStatus(item, ItemStatus.nextAction);
      case AssistantChangeKind.setContext:
        return item.copyWith(
          contextId: targetId,
          clearContext: targetId == null,
        );
      case AssistantChangeKind.setProject:
        // A section belongs to one Project, so a move starts in none.
        return item.copyWith(
          projectId: targetId,
          clearProject: targetId == null,
          clearSection: true,
        );
      case AssistantChangeKind.setDates:
        var next = item;
        if (due case SetTo(:final value)) {
          final allDay =
              value != null &&
              value.dateOnly &&
              item.status == ItemStatus.calendar;
          final at = value?.at;
          next = next.copyWith(
            dueAt: at == null || allDay || !value!.dateOnly
                ? at
                : DateTime(
                    at.year,
                    at.month,
                    at.day,
                    dueMinutesOfDay ~/ 60,
                    dueMinutesOfDay % 60,
                  ),
            clearDueAt: at == null,
            isAllDay: allDay,
          );
        }
        if (defer case SetTo(:final value)) {
          next = next.copyWith(
            deferUntil: value?.at,
            clearDeferUntil: value == null,
          );
        }
        return next;
      case AssistantChangeKind.rename:
        return item.copyWith(title: text);
      case AssistantChangeKind.setNotes:
        return item.copyWith(notes: text, clearNotes: text == null);
      case AssistantChangeKind.addToToday:
        return item.copyWith(focusedAt: now);
      case AssistantChangeKind.removeFromToday:
        return item.copyWith(clearFocusedAt: true);
    }
  }

  /// As far ahead as the app's own date pickers go.
  static const _maxYearsAhead = 5;

  static const _todayOff = 'Today is turned off in Trayzero settings.';

  /// Why this change makes no sense for [item] as it is now, in words for
  /// the assistant; null when it can go ahead. Checked when the change is
  /// asked for, and again right before it is applied.
  String? problemWith(
    Item item, {
    required DateTime now,
    required bool todayEnabled,
    required int dueMinutesOfDay,
  }) {
    final status = item.status;
    if (status == ItemStatus.trashed) return 'This item is in Trash.';
    if (status == ItemStatus.done || item.completedAt != null) {
      return 'This item is already completed.';
    }
    if (status == ItemStatus.project) {
      return 'This is the record of a project, not an action.';
    }
    final reference = status == ItemStatus.reference;
    final next = applyTo(item, now: now, dueMinutesOfDay: dueMinutesOfDay);
    final unchanged = fields.every((f) => f.same(item, next));
    switch (kind) {
      case AssistantChangeKind.complete:
        if (reference) return 'Reference items are not actions.';
      case AssistantChangeKind.moveToSomeday || AssistantChangeKind.moveToNext:
        if (reference) return 'Reference items stay in Reference.';
        if (unchanged) return 'This item is already on that list.';
      case AssistantChangeKind.setContext:
        if (reference) return 'Reference items have no context.';
        if (unchanged) {
          return targetId == null
              ? 'This item has no context.'
              : 'This item already has that context.';
        }
      case AssistantChangeKind.setProject:
        if (item.projectId == targetId) {
          return targetId == null
              ? 'This item is not in a project.'
              : 'This item is already in that project.';
        }
      case AssistantChangeKind.setDates:
        if (reference) return 'Reference items have no dates.';
        final latest = DateTime(now.year + _maxYearsAhead, now.month, now.day);
        for (final (name, date) in [
          ('due', due?.value),
          ('defer', defer?.value),
        ]) {
          if (date == null) continue;
          if (date.at.isBefore(startOfDay(now))) return '$name is in the past.';
          if (date.at.isAfter(latest)) {
            return '$name is more than $_maxYearsAhead years ahead.';
          }
        }
        if (unchanged) return 'This item already has those dates.';
        if (status == ItemStatus.calendar && next.dueAt == null) {
          return 'Scheduled items need a due date. Use move_to_next to take '
              'this one off the calendar.';
        }
        if (item.recurrence != null &&
            next.dueAt == null &&
            next.deferUntil == null) {
          return 'This item repeats, so it needs a due or defer date.';
        }
      case AssistantChangeKind.rename:
        if (unchanged) return 'This item already has that title.';
      case AssistantChangeKind.setNotes:
        if (unchanged) {
          return text == null
              ? 'This item has no notes.'
              : 'This item already has those notes.';
        }
      case AssistantChangeKind.addToToday:
        if (!todayEnabled) return _todayOff;
        if (!canFocus(item)) {
          return 'Only next actions, Waiting for items and scheduled items '
              'can be in Today.';
        }
        if (isFocusedToday(item, now)) return 'This item is already in Today.';
      case AssistantChangeKind.removeFromToday:
        if (!todayEnabled) return _todayOff;
        if (item.focusedAt == null) return 'This item is not in Today.';
    }
    return null;
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/platform_capabilities.dart';
import '../common/calendar_aware_date_picker.dart';
import '../../core/clock.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/localized_entity_labels.dart';
import '../common/adaptive_sheet.dart';
import '../common/localized_dates.dart';
import '../projects/adaptive_project_field.dart';
import '../projects/project_picker.dart';

/// A field label, in sentence case like the Process step's [StepSection].
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Semantics(
      header: true,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          letterSpacing: isDesktop ? 0 : 0.6,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}

/// The item's status as one row; tapping it offers the other statuses.
class StatusSelector extends StatelessWidget {
  const StatusSelector({
    required this.current,
    required this.onChanged,
    super.key,
  });
  final ItemStatus current;
  final ValueChanged<ItemStatus> onChanged;

  static const visible = [
    ItemStatus.inbox,
    ItemStatus.nextAction,
    ItemStatus.waiting,
    ItemStatus.someday,
    ItemStatus.reference,
    ItemStatus.calendar,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      key: const Key('status-field'),
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.checklist, color: scheme.primary),
      title: Text(l10n.statusSection),
      subtitle: Text(current.localizedLabel(l10n)),
      trailing: const Icon(Icons.expand_more),
      onTap: () async {
        final picked = await showAdaptiveSheet<ItemStatus>(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          builder: (sheetContext) => SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final s in visible)
                    ListTile(
                      title: Text(s.localizedLabel(l10n)),
                      selected: s == current,
                      trailing: s == current ? const Icon(Icons.check) : null,
                      onTap: () => Navigator.pop(sheetContext, s),
                    ),
                ],
              ),
            ),
          ),
        );
        if (picked != null) onChanged(picked);
      },
    );
  }
}

class ContextSelector extends StatelessWidget {
  const ContextSelector({
    required this.contexts,
    required this.currentId,
    required this.onChanged,
    this.onCreate,
    super.key,
  });
  final List<GtdContext> contexts;
  final String? currentId;
  final ValueChanged<String?> onChanged;

  /// Names a new context and selects it (issue #14); null hides the chip.
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (contexts.isEmpty && onCreate == null) {
      return Text(l10n.noContextsAvailable);
    }
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        // Tapping the selected context again clears it, as in Process.
        for (final c in contexts)
          ChoiceChip(
            label: Text(c.name),
            selected: currentId == c.id,
            onSelected: (sel) => onChanged(sel ? c.id : null),
          ),
        if (onCreate != null)
          ActionChip(
            avatar: const Icon(Icons.add, size: 18),
            label: Text(l10n.newContext),
            onPressed: onCreate,
          ),
      ],
    );
  }
}

class ProjectSelector extends StatelessWidget {
  const ProjectSelector({
    required this.projects,
    required this.currentId,
    required this.itemAreaId,
    required this.onChanged,
    super.key,
  });
  final List<Project> projects;
  final String? currentId;

  /// The item's own Area, which a project created here starts with.
  final String? itemAreaId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget section(Widget content) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [SectionHeader(l10n.projectSection), content],
    );
    if (projects.isEmpty) return section(Text(l10n.noActiveProjects));
    return AdaptiveProjectField(
      projects: projects,
      selectedId: currentId,
      onProject: onChanged,
      inlineSection: section,
      onPick: () async {
        final pick = await showProjectPicker(
          context,
          currentId: currentId,
          newProjectAreaId: itemAreaId,
        );
        if (!context.mounted || pick == null) return;
        onChanged(switch (pick) {
          ProjectPickNone() => null,
          ProjectPickId(:final id) => id,
        });
      },
    );
  }
}

/// The days a picker offers, and the one it opens on: [initial] (or today),
/// clamped into range so a far-past due date (a reschedule target) doesn't
/// crash the picker.
({DateTime first, DateTime last, DateTime initial}) _pickerRange(
  DateTime now,
  DateTime? initial,
) {
  final first = now.subtract(const Duration(days: 1));
  final last = now.add(const Duration(days: 365 * 5));
  final seed = initial ?? now;
  return (
    first: first,
    last: last,
    initial: seed.isBefore(first)
        ? now
        : seed.isAfter(last)
        ? last
        : seed,
  );
}

/// Asks for a day, then a time: when a Calendar item happens. Returns the
/// composed [DateTime], or null if the user cancelled either step. [initial]
/// seeds both pickers; with [initialIsDate] it has no time, so the next whole
/// hour is offered instead of 12:00 AM.
Future<DateTime?> pickDateTime(
  BuildContext context,
  WidgetRef ref, {
  DateTime? initial,
  bool initialIsDate = false,
  String? excludeId,
}) async {
  final now = ref.read(clockProvider).now();
  final range = _pickerRange(now, initial);
  final date = await showCalendarAwareDatePicker(
    context: context,
    firstDate: range.first,
    lastDate: range.last,
    initialDate: range.initial,
    excludeId: excludeId,
  );
  if (date == null) return null;
  if (!context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(
      initial == null || initialIsDate ? nextFullHour(now) : initial,
    ),
  );
  if (time == null) return null;
  return DateTime(date.year, date.month, date.day, time.hour, time.minute);
}

/// Asks for a time on [day]'s date, offering the next whole hour. Returns the
/// composed [DateTime], or null if cancelled. Used when a Calendar item stops
/// being all day (ADR 0019).
Future<DateTime?> pickTimeOn(
  BuildContext context,
  WidgetRef ref,
  DateTime day,
) async {
  final now = ref.read(clockProvider).now();
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(nextFullHour(now)),
  );
  if (time == null) return null;
  return DateTime(day.year, day.month, day.day, time.hour, time.minute);
}

/// Date-only counterpart of [pickDateTime] (the GTD tickler): returns local
/// start-of-day, or null if cancelled.
Future<DateTime?> pickDateOnly(
  BuildContext context,
  WidgetRef ref, {
  DateTime? initial,
  String? excludeId,
}) {
  final range = _pickerRange(ref.read(clockProvider).now(), initial);
  return showCalendarAwareDatePicker(
    context: context,
    firstDate: range.first,
    lastDate: range.last,
    initialDate: range.initial,
    excludeId: excludeId,
  );
}

/// Asks when something off the Calendar is due: a day, with a time if one is
/// added. Opens on [initial], or today without a time. Null if cancelled.
Future<PickedDue?> pickDue(
  BuildContext context,
  WidgetRef ref, {
  PickedDue? initial,
  String? excludeId,
}) {
  final range = _pickerRange(ref.read(clockProvider).now(), initial?.at);
  return showDueDatePicker(
    context: context,
    firstDate: range.first,
    lastDate: range.last,
    initialDate: range.initial,
    initialTime: initial == null || initial.dateOnly
        ? null
        : TimeOfDay.fromDateTime(initial.at),
    excludeId: excludeId,
  );
}

/// Asks for [item]'s new date the way its list needs it: the day of an
/// all-day Calendar item, the day and time of any other Calendar item, and
/// [pickDue] everywhere else.
Future<PickedDue?> pickItemDue(
  BuildContext context,
  WidgetRef ref,
  Item item,
) async {
  final due = item.dueAt;
  if (!Item.isFromCalendar(item.status, item.previousStatus)) {
    return pickDue(
      context,
      ref,
      initial: due == null ? null : (at: due, dateOnly: item.dueIsDate),
      excludeId: item.id,
    );
  }
  final at = item.isAllDay
      ? await pickDateOnly(context, ref, initial: due, excludeId: item.id)
      : await pickDateTime(
          context,
          ref,
          initial: due,
          initialIsDate: item.dueIsDate,
          excludeId: item.id,
        );
  return at == null ? null : (at: at, dateOnly: item.isAllDay);
}

/// A date with its label: tapping it picks a date, × clears it.
class DateTile extends ConsumerWidget {
  const DateTile({
    required this.label,
    required this.icon,
    required this.value,
    required this.onPick,
    required this.onClear,
    this.dateOnly = false,
    this.clearTooltip,
    super.key,
  });

  /// Whether [value] is a day without a time, shown as the day alone.
  final bool dateOnly;

  /// What the clear button says to screen readers; defaults to Clear date.
  final String? clearTooltip;
  final String label;
  final IconData icon;
  final DateTime? value;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: scheme.primary),
      title: Text(label),
      subtitle: value == null
          ? Text(l10n.notSet)
          : Text(
              dateOnly
                  ? localizedDeferLabel(
                      value!,
                      l10n,
                      now: ref.read(clockProvider).now(),
                      use24h: use24HourOf(context),
                    )
                  : dayWithTime(
                      DateFormat.yMMMd(l10n.dateLocaleName),
                      use24h: use24HourOf(context),
                    ).format(value!),
            ),
      trailing: value == null
          ? const Icon(Icons.add)
          : IconButton(
              tooltip: clearTooltip ?? l10n.clearDate,
              icon: const Icon(Icons.close),
              onPressed: onClear,
            ),
      onTap: onPick,
    );
  }
}

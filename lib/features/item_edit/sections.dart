import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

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
          letterSpacing: 0.6,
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
    required this.onChanged,
    super.key,
  });
  final List<Project> projects;
  final String? currentId;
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
        final pick = await showProjectPicker(context, currentId: currentId);
        if (!context.mounted || pick == null) return;
        onChanged(switch (pick) {
          ProjectPickNone() => null,
          ProjectPickId(:final id) => id,
        });
      },
    );
  }
}

/// Shared date+time picker used by [DateTile] and the Review screen's
/// "Reschedule" action. Returns the composed [DateTime], or null if the
/// user cancelled either step. [initial] seeds both pickers; it is clamped
/// into the selectable range so a far-past due date (a reschedule target)
/// doesn't crash showDatePicker.
Future<DateTime?> pickDateTime(
  BuildContext context,
  WidgetRef ref, {
  DateTime? initial,
  String? excludeId,
}) async {
  final now = ref.read(clockProvider).now();
  final firstDate = now.subtract(const Duration(days: 1));
  final lastDate = now.add(const Duration(days: 365 * 5));
  final seed = initial ?? now;
  final initialDate = seed.isBefore(firstDate)
      ? now
      : (seed.isAfter(lastDate) ? lastDate : seed);
  final date = await showCalendarAwareDatePicker(
    context: context,
    firstDate: firstDate,
    lastDate: lastDate,
    initialDate: initialDate,
    excludeId: excludeId,
  );
  if (date == null) return null;
  if (!context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initial ?? nextFullHour(now)),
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

/// The default time a new appointment is offered: the next whole hour, so
/// 7:16 suggests 8:00 rather than an odd 8:16.
DateTime nextFullHour(DateTime now) =>
    DateTime(now.year, now.month, now.day, now.hour + 1);

/// Date-only counterpart of [pickDateTime] (the GTD tickler): returns local
/// start-of-day, or null if cancelled. Same range clamping as [pickDateTime].
Future<DateTime?> pickDateOnly(
  BuildContext context,
  WidgetRef ref, {
  DateTime? initial,
  String? excludeId,
}) async {
  final now = ref.read(clockProvider).now();
  final firstDate = now.subtract(const Duration(days: 1));
  final lastDate = now.add(const Duration(days: 365 * 5));
  final seed = initial ?? now;
  final initialDate = seed.isBefore(firstDate)
      ? now
      : (seed.isAfter(lastDate) ? lastDate : seed);
  final date = await showCalendarAwareDatePicker(
    context: context,
    firstDate: firstDate,
    lastDate: lastDate,
    initialDate: initialDate,
    excludeId: excludeId,
  );
  if (date == null) return null;
  return DateTime(date.year, date.month, date.day);
}

class DateTile extends ConsumerWidget {
  const DateTile({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChange,
    this.dateOnly = false,
    this.clearTooltip,
    this.excludeId,
    super.key,
  });

  /// When true the tile only asks for a day (stored as local start-of-day).
  final bool dateOnly;

  /// What the clear button says to screen readers; defaults to Clear date.
  final String? clearTooltip;

  /// The item being dated, left out of the picker's day markers.
  final String? excludeId;
  final String label;
  final IconData icon;
  final DateTime? value;
  final ValueChanged<DateTime?> onChange;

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
                  ? localizedDeferLabel(value!, l10n)
                  : DateFormat.yMMMd(
                      l10n.dateLocaleName,
                    ).add_jm().format(value!),
            ),
      trailing: value == null
          ? const Icon(Icons.add)
          : IconButton(
              tooltip: clearTooltip ?? l10n.clearDate,
              icon: const Icon(Icons.close),
              onPressed: () => onChange(null),
            ),
      onTap: () async {
        final picked = dateOnly
            ? await pickDateOnly(
                context,
                ref,
                initial: value,
                excludeId: excludeId,
              )
            : await pickDateTime(
                context,
                ref,
                initial: value,
                excludeId: excludeId,
              );
        if (picked != null && context.mounted) onChange(picked);
      },
    );
  }
}

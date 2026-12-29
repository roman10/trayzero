import 'package:material_ui/material_ui.dart';

import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../checklist/checklist_inline.dart';
import '../common/calendar_length_chips.dart';
import '../common/localized_dates.dart';
import '../common/more_details_section.dart';
import '../projects/adaptive_project_field.dart';
import '../common/notes_text.dart';
import '../common/localized_entity_labels.dart';

class CapturedCard extends StatefulWidget {
  const CapturedCard({
    required this.item,
    this.assignment,
    this.onEdit,
    super.key,
  });
  final Item item;
  final String? assignment;

  /// Opens the title and notes editor, from the edit button or a tap anywhere
  /// on the card. Null disables both, e.g. while a decision is saving.
  final VoidCallback? onEdit;

  @override
  State<CapturedCard> createState() => _CapturedCardState();
}

class _CapturedCardState extends State<CapturedCard> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    // Keep long captures bounded so reaching a decision does not require
    // scrolling through the whole note. The card and page scroll independently.
    final maxHeight = MediaQuery.sizeOf(context).height * 0.4;
    return Material(
      color: scheme.surfaceContainerHighest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        onTap: widget.onEdit,
        // Screen readers get the labelled edit button instead.
        excludeFromSemantics: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 6, 18),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Outside the scroll view so editing stays one tap away
                // however long the note.
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.capturedLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.processEditCaptured,
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      visualDensity: VisualDensity.compact,
                      onPressed: widget.onEdit,
                    ),
                  ],
                ),
                Flexible(child: _content(context, item, scheme)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, Item item, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Scrollbar(
        controller: _scrollController,
        child: SingleChildScrollView(
          controller: _scrollController,
          primary: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
              if (widget.assignment case final label?) ...[
                const SizedBox(height: 4),
                Text(label, style: Theme.of(context).textTheme.bodyMedium),
              ],
              if (item.notes != null && item.notes!.isNotEmpty) ...[
                const SizedBox(height: 6),
                NotesText(
                  text: item.notes!,
                  baseStyle: TextStyle(
                    fontSize: 14,
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
              ChecklistInline(itemId: item.id),
            ],
          ),
        ),
      ),
    );
  }
}

class StepQuestion extends StatelessWidget {
  const StepQuestion(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class StepActionable extends StatelessWidget {
  const StepActionable({
    required this.onYes,
    required this.onAppointment,
    required this.onReference,
    required this.onFileIn,
    required this.onSomeday,
    required this.onTrash,
    required this.hasSections,
    super.key,
  });
  final VoidCallback onYes;

  /// "Appointment or event to attend": asks for the date and time, then
  /// goes straight to the details of an appointment (ADR 0016). Attending
  /// is an action, so it sits with Yes, above the "No" answers.
  final VoidCallback onAppointment;

  /// Files the reference unsectioned, without asking.
  final VoidCallback onReference;

  /// Asks where to file the reference: the section picker once sections
  /// exist, otherwise straight to naming the first section.
  final VoidCallback onFileIn;

  /// With sections, the only reference button asks for one, so a stray tap
  /// can't file a reference unsectioned. Without, there is nothing to choose
  /// and filing stays one tap.
  final bool hasSections;
  final VoidCallback onSomeday;
  final VoidCallback onTrash;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepQuestion(l10n.actionableQuestion),
        const SizedBox(height: 28),
        FilledButton.icon(
          icon: const Icon(Icons.bolt),
          label: Text(l10n.actionableYes),
          onPressed: onYes,
        ),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          key: const Key('process-appointment-door'),
          icon: const Icon(Icons.event_available_outlined),
          label: Text(l10n.clarifyAppointmentDoor),
          onPressed: onAppointment,
        ),
        const SizedBox(height: 12),
        const Divider(),
        const SizedBox(height: 4),
        if (hasSections)
          OutlinedButton.icon(
            icon: const Icon(Icons.folder_outlined),
            label: Text(l10n.actionableReference),
            onPressed: onFileIn,
          )
        else
          Material(
            shape: StadiumBorder(
              side: BorderSide(color: Theme.of(context).colorScheme.outline),
            ),
            clipBehavior: Clip.antiAlias,
            color: Colors.transparent,
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextButton(
                      onPressed: onReference,
                      child: Text(
                        l10n.actionableReference,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: TextButton(
                      onPressed: onFileIn,
                      child: Text(
                        l10n.referenceNewSectionAction,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.cloud_outlined),
          label: Text(l10n.actionableSomeday),
          onPressed: onSomeday,
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          icon: const Icon(Icons.delete_outline),
          label: Text(l10n.actionableTrash),
          onPressed: onTrash,
        ),
      ],
    );
  }
}

class StepTwoMin extends StatelessWidget {
  const StepTwoMin({required this.onYes, required this.onNo, super.key});
  final VoidCallback onYes;
  final VoidCallback onNo;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepQuestion(l10n.twoMinQuestion),
        const SizedBox(height: 28),
        FilledButton.icon(
          icon: const Icon(Icons.check),
          label: Text(l10n.twoMinYes),
          onPressed: onYes,
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: onNo, child: Text(l10n.processTwoMinNo)),
        const SizedBox(height: 18),
        Center(
          child: Text(
            l10n.twoMinRule,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class StepDelegate extends StatelessWidget {
  const StepDelegate({required this.onYes, required this.onNo, super.key});
  final VoidCallback onYes;
  final VoidCallback onNo;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepQuestion(l10n.delegateQuestion),
        const SizedBox(height: 28),
        FilledButton.icon(
          icon: const Icon(Icons.person_add_outlined),
          label: Text(l10n.delegateYes),
          onPressed: onYes,
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: onNo, child: Text(l10n.delegateNo)),
      ],
    );
  }
}

class StepSingleStep extends StatelessWidget {
  const StepSingleStep({
    required this.onProject,
    required this.onSingle,
    super.key,
  });
  final VoidCallback onProject;
  final VoidCallback onSingle;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepQuestion(l10n.singleStepQuestion),
        const SizedBox(height: 28),
        FilledButton(onPressed: onSingle, child: Text(l10n.singleStepYes)),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.folder_outlined),
          label: Text(l10n.singleStepProject),
          onPressed: onProject,
        ),
        const SizedBox(height: 18),
        Center(
          child: Text(
            l10n.projectRule,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class StepDefer extends StatelessWidget {
  const StepDefer({
    required this.onCalendar,
    required this.onSetDefer,
    required this.onSkip,
    this.capturedStart,
    this.capturedStartIsDate = true,
    this.capturedDue,
    this.capturedDueIsDate = true,
    this.onUseCapturedStart,
    super.key,
  });
  final VoidCallback onCalendar;
  final VoidCallback onSetDefer;
  final VoidCallback onSkip;

  /// Dates the item arrived with (ADR 0007, calendar import). A start date
  /// is a one-tap answer; a due date stays the deadline of "Available now"
  /// (issue #16). The Calendar picker opens on either.
  final DateTime? capturedStart;
  final bool capturedStartIsDate;
  final DateTime? capturedDue;
  final bool capturedDueIsDate;
  final VoidCallback? onUseCapturedStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final start = capturedStart;
    final due = capturedDue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepQuestion(l10n.deferQuestion),
        const SizedBox(height: 28),
        if (start != null && onUseCapturedStart != null) ...[
          FilledButton.tonalIcon(
            icon: const Icon(Icons.schedule_send_outlined),
            label: Text(
              l10n.deferUseStartDate(
                localizedCapturedDate(
                  context,
                  start,
                  isDate: capturedStartIsDate,
                ),
              ),
            ),
            onPressed: onUseCapturedStart,
          ),
          const SizedBox(height: 8),
        ],
        FilledButton.icon(
          icon: const Icon(Icons.bolt),
          label: due == null
              ? Text(l10n.deferAsap)
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.deferAsap),
                      Text(
                        l10n.dueByDate(
                          localizedCapturedDate(
                            context,
                            due,
                            isDate: capturedDueIsDate,
                          ),
                        ),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
          onPressed: onSkip,
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.event),
          label: Text(l10n.deferCalendar),
          onPressed: onCalendar,
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          icon: const Icon(Icons.snooze),
          label: Text(l10n.deferChooseDate),
          onPressed: onSetDefer,
        ),
      ],
    );
  }
}

class StepDetail extends StatelessWidget {
  const StepDetail({
    required this.contexts,
    required this.projects,
    required this.selectedContextId,
    required this.selectedProjectId,
    required this.energy,
    required this.timeEstimate,
    required this.deferUntil,
    required this.onContext,
    required this.onProject,
    required this.onCreateProject,
    required this.onPickProject,
    required this.onEnergy,
    required this.onTime,
    this.actions,
    this.calendarSummary,
    this.allDayField,
    this.appointmentField,
    this.deadlineField,
    this.capturedTimeEstimate,
    this.prioritySelector,
    this.areaField,
    this.tags,
    this.hasTags = false,
    this.selectedAreaId,
    this.priority,
    this.onCreateContext,
    this.onChangeCalendarDate,
    this.onChangeDefer,
    this.onClearDefer,
    this.deferDateOnly,
    this.inline = false,
    this.appointment = false,
    this.calendarAllDay = false,
    super.key,
  });

  /// Shown inside the desktop one-screen Clarify, under the outcome it
  /// details: no "Add details" heading, and time, energy and priority sit
  /// with context and project instead of under "More details".
  final bool inline;
  final List<GtdContext> contexts;
  final List<Project> projects;
  final String? selectedContextId;
  final String? selectedProjectId;
  final Energy? energy;
  final int? timeEstimate;
  final int? capturedTimeEstimate;
  final DateTime? deferUntil;

  /// Whether [deferUntil] is a day without a time; null goes by its midnight.
  final bool? deferDateOnly;
  final ValueChanged<String?> onContext;

  /// An appointment's details (ADR 0016): Energy and Priority, which say
  /// how to choose among actions, only show when already set.
  final bool appointment;

  /// The Calendar filing is all day, so it has no length to set.
  final bool calendarAllDay;

  /// Names a new context and selects it (issue #14); null hides the chip.
  final VoidCallback? onCreateContext;
  final ValueChanged<String?> onProject;
  final VoidCallback onCreateProject;
  final VoidCallback onPickProject;
  final ValueChanged<Energy?> onEnergy;
  final ValueChanged<int?> onTime;
  final Widget? actions;
  final ({String date, String repeat})? calendarSummary;

  /// The "All day" switch under a Calendar filing's date (ADR 0019).
  final Widget? allDayField;

  /// What happens to an appointment, under its date (ADR 0016).
  final Widget? appointmentField;
  final Widget? deadlineField;

  /// The optional Tags row (ADR 0010); null hides it, as when no tag exists.
  final Widget? tags;
  final Widget? prioritySelector;
  final Widget? areaField;

  /// Whether the item already has tags, area or priority: a set field shows
  /// above "More details" instead of folded inside it.
  final bool hasTags;
  final String? selectedAreaId;
  final ActionPriority? priority;

  /// Re-picks a Calendar filing's date and repeat from this step.
  final VoidCallback? onChangeCalendarDate;

  /// Picks a defer date for a next action ("Available now" until then).
  final VoidCallback? onChangeDefer;
  final VoidCallback? onClearDefer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final estimates = {5, 15, 30, 60, 120, ?capturedTimeEstimate}.toList()
      ..sort();
    final summary = calendarSummary;
    // A timed Calendar filing's time estimate is how long it lasts
    // (ADR 0019), so it is chosen with the date.
    final lengthWithDate = summary != null && !calendarAllDay;
    // The repeat has its own row under the deadline.
    final availability = deferUntil == null
        ? l10n.deferAsap
        : l10n.deferredUntilSummary(
            localizedDeferLabel(
              deferUntil!,
              l10n,
              alwaysShowTime: deferDateOnly == false,
              use24h: use24HourOf(context),
            ),
          );
    // When the item happens: the date that defines a Calendar filing, or a
    // next action's availability and deadline, together in one card.
    final whenCard = Card.filled(
      margin: const EdgeInsets.only(bottom: 16),
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (summary != null) ...[
              ListTile(
                key: const Key('process-calendar-date'),
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.event, color: scheme.primary),
                title: Text(
                  summary.date,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(summary.repeat),
                trailing: onChangeCalendarDate == null
                    ? null
                    : Icon(Icons.edit_outlined, color: scheme.onSurfaceVariant),
                onTap: onChangeCalendarDate,
              ),
              if (allDayField case final field?) ...[
                const Divider(height: 1),
                field,
              ],
              if (lengthWithDate) ...[
                const Divider(height: 1),
                Padding(
                  key: const Key('process-calendar-length'),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StepSection(
                        label: l10n.timeEstimateSection,
                        child: CalendarLengthChips(
                          value: timeEstimate,
                          onChanged: onTime,
                        ),
                      ),
                      Text(
                        l10n.calendarLengthHint,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (appointmentField case final field?) ...[
                const Divider(height: 1),
                field,
              ],
            ] else ...[
              ListTile(
                key: const Key('process-availability'),
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  deferUntil == null ? Icons.bolt : Icons.snooze,
                  color: scheme.primary,
                ),
                title: Text(availability),
                trailing: deferUntil != null && onClearDefer != null
                    ? IconButton(
                        tooltip: l10n.clearDate,
                        icon: const Icon(Icons.close),
                        onPressed: onClearDefer,
                      )
                    : onChangeDefer == null
                    ? null
                    : const Icon(Icons.chevron_right),
                onTap: onChangeDefer,
              ),
              if (deadlineField case final field?) ...[
                const Divider(height: 1),
                field,
              ],
            ],
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!inline) StepQuestion(l10n.processDetailsTitle),
        // A Calendar filing is defined by its date: put that card, with All
        // day, its length and what happens to an appointment, above the
        // fold. Next actions keep Context
        // first, since context is how they get done.
        if (summary != null) whenCard,
        StepSection(
          label: l10n.contextSection,
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final c in contexts)
                ChoiceChip(
                  label: Text(c.name),
                  selected: selectedContextId == c.id,
                  onSelected: (sel) => onContext(sel ? c.id : null),
                ),
              if (onCreateContext != null)
                ActionChip(
                  avatar: const Icon(Icons.add, size: 18),
                  label: Text(l10n.newContext),
                  onPressed: onCreateContext,
                ),
            ],
          ),
        ),
        AdaptiveProjectField(
          inlineSection: (chips) =>
              StepSection(label: l10n.projectSection, child: chips),
          projects: projects,
          selectedId: selectedProjectId,
          onProject: onProject,
          onCreate: onCreateProject,
          onPick: onPickProject,
        ),
        if (summary == null) ...[const SizedBox(height: 8), whenCard],
        MoreDetailsSection(
          fields: [
            if (!appointment || energy != null)
              DetailField(
                id: 'energy',
                label: l10n.energySection,
                hasValue: inline || energy != null,
                child: StepSection(
                  label: l10n.energySection,
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final e in Energy.values)
                        ChoiceChip(
                          label: Text(e.localizedLabel(l10n)),
                          selected: energy == e,
                          onSelected: (sel) => onEnergy(sel ? e : null),
                        ),
                    ],
                  ),
                ),
              ),
            if (!lengthWithDate)
              DetailField(
                id: 'time',
                label: l10n.timeEstimateSection,
                hasValue: inline || timeEstimate != null,
                child: StepSection(
                  label: l10n.timeEstimateSection,
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final mins in estimates)
                        ChoiceChip(
                          label: Text(l10n.minutesShort(mins)),
                          selected: timeEstimate == mins,
                          onSelected: (sel) => onTime(sel ? mins : null),
                        ),
                    ],
                  ),
                ),
              ),
            if (areaField case final field?)
              DetailField(
                id: 'area',
                label: l10n.areaOfFocus,
                hasValue: selectedAreaId != null,
                child: field,
              ),
            if (prioritySelector case final selector?
                when !appointment || priority != null)
              DetailField(
                id: 'priority',
                label: l10n.prioritySection,
                hasValue: inline || priority != null,
                child: StepSection(
                  label: l10n.prioritySection,
                  child: selector,
                ),
              ),
            if (tags case final field?)
              DetailField(
                id: 'tags',
                label: l10n.tagsSection,
                hasValue: hasTags,
                child: StepSection(label: l10n.tagsSection, child: field),
              ),
          ],
        ),
        if (actions != null) ...[const SizedBox(height: 16), actions!],
      ],
    );
  }
}

class StepSection extends StatelessWidget {
  const StepSection({required this.label, required this.child, super.key});
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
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
          ),
          child,
        ],
      ),
    );
  }
}

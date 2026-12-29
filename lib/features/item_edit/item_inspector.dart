import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../application/current_time.dart';
import '../../application/providers.dart';
import '../../domain/calendar_slot.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/added_by_label.dart';
import '../common/area_picker.dart';
import '../common/desktop_menu.dart';
import '../common/item_row.dart' show EnergyBars;
import '../common/item_row_labels.dart';
import '../common/localized_dates.dart';
import '../common/localized_entity_labels.dart';
import '../common/localized_recurrence.dart';
import '../common/calendar_length_chips.dart';
import '../common/localized_duration.dart';
import '../common/priority_selector.dart';
import '../common/reference_section_field.dart';
import '../common/tag_picker.dart';
import '../projects/project_picker.dart';
import '../review/someday_sections.dart';
import '../settings/settings_controller.dart';
import '../shell/desktop_toolbar.dart' show ShellAppBar;
import 'attachments_section.dart';
import 'item_field_edits.dart';
import 'sections.dart';
import 'snoozed_reminder_row.dart';

/// Where the editor's autosave stands, as the desktop inspector's foot
/// shows it.
enum ItemSaveState {
  /// Changes are waiting for the save delay or being written.
  saving,

  /// Everything shown is in the database.
  saved,

  /// The last save failed; the editor's snackbar offers Retry.
  failed,
}

/// The time estimates offered in a menu, as the phone form's chips.
const _estimatePresets = [5, 15, 30, 60, 120];

/// The time menu's "Other" choice, which asks for a Calendar length.
const _otherLength = -1;

/// The item editor as the desktop inspector shows it beside a list (the
/// desktop workspace proposal's inspector): the title and notes edited in
/// place, then one line per property whose value opens its picker, and a
/// foot with Mark complete, Move…, the remaining actions and the autosave
/// state.
///
/// A presentation of the editor, not a second one: it edits the draft the
/// screen holds through the same [ItemFieldEdits] and text controllers as
/// the phone form, so saving, the save delay and draft safety are the
/// screen's. Every field and action of the phone form is here.
///
/// Rows that always show: Status, Project, Repeat, Tags, Attachments, the
/// due date (Scheduled on Calendar, with All day and Just show up), and as
/// the list needs them Waiting on, Reference section, Section, Context,
/// Time estimate, Energy and Defer until. Priority, Area of focus, and a
/// Calendar item's Defer until show once set; until then "More details"
/// offers them.
class ItemInspectorView extends ConsumerStatefulWidget {
  const ItemInspectorView({
    required this.leading,
    required this.item,
    required this.edits,
    required this.title,
    required this.notes,
    required this.waitingOn,
    required this.titleFocus,
    required this.notesFocus,
    required this.waitingFocus,
    required this.restoredTitle,
    required this.saveState,
    required this.onTextChange,
    required this.onTitleChanged,
    required this.onNotesChanged,
    required this.onWaitingChanged,
    required this.onDelete,
    required this.onRemoveFromProject,
    required this.onComplete,
    required this.onReopen,
    required this.checklist,
    this.footer,
    super.key,
  });

  final Widget? leading;
  final Item item;
  final ItemFieldEdits edits;
  final TextEditingController title;
  final TextEditingController notes;
  final TextEditingController waitingOn;
  final FocusNode titleFocus;
  final FocusNode notesFocus;
  final FocusNode waitingFocus;

  /// Set while the title field is empty: the title that leaving restores.
  final String? restoredTitle;
  final ItemSaveState saveState;
  final VoidCallback onTextChange;
  final ValueChanged<String> onTitleChanged;
  final ValueChanged<String> onNotesChanged;
  final ValueChanged<String> onWaitingChanged;
  final VoidCallback onDelete;
  final VoidCallback? onRemoveFromProject;
  final VoidCallback onComplete;
  final VoidCallback onReopen;

  /// The checklist, under the notes.
  final Widget checklist;
  final Widget? footer;

  @override
  ConsumerState<ItemInspectorView> createState() => _ItemInspectorViewState();
}

/// The rows that show only once set, offered by "More details" until then.
enum _Optional { priority, area, defer }

/// A menu choice that may itself be null ("None").
class _Choice<T> {
  const _Choice(this.value);
  final T value;
}

/// The context menu's "New context" entry.
const _newContext = Object();

class _ItemInspectorViewState extends ConsumerState<ItemInspectorView> {
  bool _repeatOpen = false;
  final _revealed = <_Optional>{};

  /// The optional rows' focus, so one revealed from "More details" takes
  /// the keyboard and anchors its picker.
  final _optionalFocus = {
    for (final field in _Optional.values)
      field: FocusNode(debugLabel: 'Inspector ${field.name}'),
  };

  @override
  void dispose() {
    for (final node in _optionalFocus.values) {
      node.dispose();
    }
    super.dispose();
  }

  Item get _item => widget.item;
  ItemFieldEdits get _edits => widget.edits;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final item = _item;
    final status = item.status;
    final isCalendar = status == ItemStatus.calendar;
    final isProjectCapture = status == ItemStatus.project;
    final showContext =
        status == ItemStatus.nextAction ||
        status == ItemStatus.someday ||
        isCalendar ||
        isProjectCapture;
    // Energy and Priority choose among actions; an appointment is attended,
    // not chosen, so they only show when already set (ADR 0016).
    final isAppointment = isCalendar && item.isAppointment;
    final showPriority =
        (status == ItemStatus.nextAction || isCalendar || isProjectCapture) &&
        (!isAppointment || item.priority != null) &&
        ref.watch(actionPriorityModeProvider) != ActionPriorityMode.disabled;
    final canComplete = status != ItemStatus.done && !isProjectCapture;
    final areaLabel = taskAreaLabel(
      ref,
      l10n,
      areaId: item.areaId,
      projectId: item.projectId,
    );
    final shown = {
      if (showPriority &&
          (item.priority != null || _revealed.contains(_Optional.priority)))
        _Optional.priority,
      if (areaLabel != null &&
          (item.areaId != null || _revealed.contains(_Optional.area)))
        _Optional.area,
      if (!isCalendar ||
          item.deferUntil != null ||
          _revealed.contains(_Optional.defer))
        _Optional.defer,
    };
    final folded = [
      if (showPriority && !shown.contains(_Optional.priority))
        _Optional.priority,
      if (areaLabel != null && !shown.contains(_Optional.area)) _Optional.area,
      if (!shown.contains(_Optional.defer)) _Optional.defer,
    ];

    final rows = <Widget>[
      _statusRow(l10n),
      if (status == ItemStatus.waiting) _waitingRow(l10n),
      if (status == ItemStatus.reference) _referenceSectionRow(l10n),
      if (status == ItemStatus.someday) _somedaySectionRow(l10n),
      _projectRow(l10n),
      if (item.projectId case final projectId?
          when status != ItemStatus.reference)
        _sectionRow(l10n, projectId),
      if (showContext) _contextRow(l10n),
      _dueRow(l10n, scheme),
      SnoozedReminderRow(item: _item, inspector: true),
      if (isCalendar) ...[
        _switchRow(
          id: 'all-day',
          label: l10n.allDaySwitch,
          tooltip: l10n.allDaySwitchHelp,
          value: isAllDayCalendarItem(item),
          onChanged: (on) => _edits.setAllDay(context, ref, on),
        ),
        _switchRow(
          id: 'appointment',
          label: l10n.appointmentSwitch,
          tooltip: l10n.appointmentSwitchHelp,
          value: item.isAppointment,
          onChanged: _edits.setAppointment,
        ),
      ],
      if (showContext) ...[
        _timeRow(l10n),
        if (!isAppointment || item.energy != null) _energyRow(l10n),
      ],
      if (shown.contains(_Optional.defer)) _deferRow(l10n),
      _repeatRow(l10n),
      if (_repeatOpen)
        Padding(
          key: const Key('inspector-repeat-editor'),
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: recurrenceEditorFields(context, _edits),
          ),
        ),
      if (shown.contains(_Optional.priority)) _priorityRow(l10n),
      _tagsRow(l10n),
      if (shown.contains(_Optional.area)) _areaRow(l10n, areaLabel!),
      AttachmentsSection(
        itemId: item.id,
        denseRow: (buttons) => InspectorPropertyRow(
          key: const Key('inspector-row-attachments'),
          label: l10n.attachmentsSection,
          value: Align(
            alignment: AlignmentDirectional.centerStart,
            child: buttons,
          ),
        ),
      ),
      if (item.addedBy case final app?)
        Padding(
          key: const Key('inspector-added-by'),
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: AddedByChip(app: app, maxWidth: 280),
          ),
        ),
      if (folded.isNotEmpty) _moreDetails(l10n, folded),
    ];
    final labels = [
      l10n.statusSection,
      l10n.waitingOnSection,
      l10n.referenceSectionLabel,
      if (status == ItemStatus.someday) l10n.somedaySectionLabel,
      l10n.projectSection,
      l10n.itemProjectSection,
      l10n.contextSection,
      _dueLabel(l10n),
      if (isCalendar) ...[l10n.allDaySwitch, l10n.appointmentSwitch],
      l10n.timeEstimateSection,
      l10n.energySection,
      l10n.deferUntilLabel,
      l10n.repeatSection,
      l10n.prioritySection,
      l10n.tagsSection,
      l10n.areaOfFocus,
      l10n.attachmentsSection,
    ];

    final body = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _titleField(l10n, scheme),
          const SizedBox(height: 2),
          _notesField(l10n, scheme),
          const SizedBox(height: 4),
          widget.checklist,
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) => InspectorPropertyGrid(
              labelWidth: _labelColumnWidth(
                context,
                labels,
                constraints.maxWidth,
              ),
              child: Column(
                key: const Key('inspector-properties'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              ),
            ),
          ),
          ?widget.footer,
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        leading: widget.leading,
        title: _StatusHeading(status: status),
      ).inShell(context),
      // Tab goes title, notes, the properties top to bottom, then the foot
      // (reading order: the property list is built during layout).
      body: FocusTraversalGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: body),
            _foot(l10n, scheme, canComplete: canComplete),
          ],
        ),
      ),
    );
  }

  Widget _titleField(AppLocalizations l10n, ColorScheme scheme) {
    final restored = widget.restoredTitle;
    return Semantics(
      label: l10n.titleLabel,
      child: TextField(
        key: const Key('inspector-title'),
        controller: widget.title,
        focusNode: widget.titleFocus,
        textCapitalization: TextCapitalization.sentences,
        // Wraps a long title; Enter still ends editing, as a title holds
        // one line of text.
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.done,
        minLines: 1,
        maxLines: 6,
        style: TextStyle(
          fontSize: 18,
          height: 1.3,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: scheme.onSurface,
        ),
        decoration: _bareDecoration(
          hint: l10n.titleLabel,
          error: restored == null
              ? null
              : l10n.titleRequiredKeepsPrevious(restored),
        ),
        onChanged: (v) {
          widget.onTitleChanged(v);
          widget.onTextChange();
        },
      ),
    );
  }

  Widget _notesField(AppLocalizations l10n, ColorScheme scheme) => Semantics(
    label: l10n.notesLabel,
    child: TextField(
      key: const Key('inspector-notes'),
      controller: widget.notes,
      focusNode: widget.notesFocus,
      textCapitalization: TextCapitalization.sentences,
      keyboardType: TextInputType.multiline,
      minLines: 1,
      maxLines: null,
      style: TextStyle(
        fontSize: 13.5,
        height: 1.5,
        color: scheme.onSurfaceVariant,
      ),
      decoration: _bareDecoration(hint: l10n.notesLabel),
      onChanged: (v) {
        widget.onNotesChanged(v);
        widget.onTextChange();
      },
    ),
  );

  // ---------------------------------------------------------------- rows

  String _dueLabel(AppLocalizations l10n) => switch (_item.status) {
    ItemStatus.nextAction => l10n.dueByLabel,
    ItemStatus.calendar => l10n.scheduled,
    ItemStatus.done when _item.previousStatus == ItemStatus.calendar =>
      l10n.scheduled,
    _ => l10n.dueLabel,
  };

  Widget _statusRow(AppLocalizations l10n) => InspectorPropertyRow(
    key: const Key('inspector-row-status'),
    label: l10n.statusSection,
    value: Row(
      children: [
        _StatusDot(status: _item.status),
        const SizedBox(width: 7),
        Flexible(child: Text(_item.status.localizedLabel(l10n))),
      ],
    ),
    onOpen: (anchor) => _chooseStatus(anchor, l10n),
  );

  Widget _waitingRow(AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return InspectorPropertyRow(
      key: const Key('inspector-row-waiting'),
      label: l10n.waitingOnSection,
      value: TextField(
        key: const Key('inspector-waiting-on'),
        controller: widget.waitingOn,
        focusNode: widget.waitingFocus,
        textCapitalization: TextCapitalization.words,
        style: TextStyle(fontSize: 13, color: scheme.onSurface),
        decoration: _bareDecoration(hint: l10n.waitingOnHint),
        onChanged: (v) {
          widget.onWaitingChanged(v);
          widget.onTextChange();
        },
      ),
    );
  }

  Widget _referenceSectionRow(AppLocalizations l10n) {
    final sections = ref.watch(referenceSectionsProvider).valueOrNull;
    final filings = ref.watch(referenceFilingsProvider).valueOrNull;
    final current = filings?[_item.id] ?? '';
    final label = sections?[current];
    return InspectorPropertyRow(
      key: const Key('inspector-row-reference-section'),
      label: l10n.referenceSectionLabel,
      empty: label == null,
      value: Text(label ?? l10n.referenceUnfiled),
      onOpen: sections == null || filings == null
          ? null
          : (_) => chooseItemReferenceSection(
              context,
              ref,
              itemId: _item.id,
              title: _item.title,
              sections: sections,
              current: current,
            ),
    );
  }

  /// Someday / Maybe's own sections (ADR 0025), as Reference has its own.
  Widget _somedaySectionRow(AppLocalizations l10n) {
    final sections = ref.watch(somedaySectionsProvider).valueOrNull;
    final filings = ref.watch(somedayFilingsProvider).valueOrNull;
    final current = filings?[_item.id] ?? '';
    final label = sections?[current];
    return InspectorPropertyRow(
      key: const Key('inspector-row-someday-section'),
      label: somedaySectionFieldLabel(ref, l10n, _item.projectId),
      empty: label == null,
      value: Text(label ?? l10n.somedayNoSection),
      onOpen: sections == null || filings == null
          ? null
          : (_) => moveToSomedaySection(
              context,
              ref,
              [_item.id],
              subtitle: _item.title,
              current: current,
              undo: false,
            ),
    );
  }

  Widget _projectRow(AppLocalizations l10n) {
    final projectId = _item.projectId;
    final projects =
        ref.watch(projectChoicesProvider(projectId)).valueOrNull ??
        const <Project>[];
    final areas = ref.watch(areasProvider).valueOrNull ?? const <Area>[];
    final label = projectId == null
        ? null
        : projectChoiceLabels(projects, areas, l10n)[projectId];
    return InspectorPropertyRow(
      key: const Key('inspector-row-project'),
      label: l10n.projectSection,
      empty: projectId == null,
      tooltip: label,
      value: Text(projectId == null ? l10n.noProject : label ?? ''),
      onOpen: (_) => _chooseProject(),
    );
  }

  /// Takes no room until the project has a section, as on the phone.
  Widget _sectionRow(AppLocalizations l10n, String projectId) {
    final sections =
        ref.watch(projectSectionListProvider(projectId)).valueOrNull ??
        const <Section>[];
    if (sections.isEmpty) return const SizedBox.shrink();
    // A section deleted meanwhile reads as none; the next save drops it.
    final current = sections.where((s) => s.id == _item.sectionId).firstOrNull;
    return InspectorPropertyRow(
      key: const Key('inspector-row-section'),
      label: l10n.itemProjectSection,
      empty: current == null,
      value: Text(current?.title ?? l10n.itemProjectSectionNone),
      onOpen: (anchor) async {
        final picked = await showInspectorMenu<_Choice<String?>>(anchor, [
          _option(
            const _Choice<String?>(null),
            l10n.itemProjectSectionNone,
            checked: current == null,
          ),
          for (final s in sections)
            _option(_Choice<String?>(s.id), s.title, checked: s == current),
        ]);
        if (picked == null || picked.value == current?.id) return;
        await _edits.setSection(picked.value);
      },
    );
  }

  Widget _contextRow(AppLocalizations l10n) {
    final contexts = ref.watch(contextsProvider).valueOrNull ?? const [];
    final current = contexts.where((c) => c.id == _item.contextId).firstOrNull;
    return InspectorPropertyRow(
      key: const Key('inspector-row-context'),
      label: l10n.contextSection,
      empty: current == null,
      value: Text(current?.name ?? l10n.none),
      onOpen: (anchor) async {
        final picked = await showInspectorMenu<Object>(anchor, [
          _option<Object>(
            const _Choice<String?>(null),
            l10n.filterNoContext,
            checked: current == null,
          ),
          for (final c in contexts)
            _option<Object>(
              _Choice<String?>(c.id),
              c.name,
              checked: c.id == current?.id,
            ),
          AppMenuDivider(),
          _option<Object>(_newContext, l10n.newContext, icon: Icons.add),
        ]);
        if (!mounted) return;
        if (identical(picked, _newContext)) {
          await _edits.createContext(context, ref);
        } else if (picked is _Choice<String?> && picked.value != current?.id) {
          await _edits.setContext(picked.value);
        }
      },
    );
  }

  Widget _dueRow(AppLocalizations l10n, ColorScheme scheme) {
    final due = _item.dueAt;
    final now = ref.watch(currentTimeProvider);
    final isCalendar = _item.status == ItemStatus.calendar;
    // A due day without a time reads as the day alone.
    return InspectorPropertyRow(
      key: const Key('inspector-row-due'),
      label: _dueLabel(l10n),
      empty: due == null,
      value: Text(
        due == null
            ? l10n.none
            : localizedDeferLabel(
                due,
                l10n,
                now: now,
                alwaysShowTime: !_item.dueIsDate,
                use24h: use24HourOf(context),
              ),
        style:
            due != null &&
                itemRowDateTone(_item, due, now) == ItemRowDateTone.late
            ? TextStyle(color: scheme.error)
            : null,
      ),
      onOpen: (_) async {
        final picked = await pickItemDue(context, ref, _item);
        if (picked == null || !mounted) return;
        await _edits.setDue(context, picked);
      },
      onClear: due == null ? null : () => _edits.setDue(context, null),
      clearTooltip: isCalendar ? l10n.unscheduleTooltip : l10n.clearDate,
    );
  }

  Widget _switchRow({
    required String id,
    required String label,
    required String tooltip,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => InspectorPropertyRow(
    key: Key('inspector-row-$id'),
    label: label,
    tooltip: tooltip,
    value: Align(
      alignment: AlignmentDirectional.centerStart,
      // The row is the control: Space or a click anywhere on it toggles.
      child: ExcludeFocus(
        child: SizedBox(
          height: 20,
          child: FittedBox(
            child: Switch(
              value: value,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onChanged: onChanged,
            ),
          ),
        ),
      ),
    ),
    toggled: value,
    onOpen: (_) => onChanged(!value),
  );

  Widget _timeRow(AppLocalizations l10n) {
    final estimate = _item.timeEstimateMinutes;
    final isTimedCalendar =
        _item.status == ItemStatus.calendar && !isAllDayCalendarItem(_item);
    return InspectorPropertyRow(
      key: const Key('inspector-row-time'),
      label: l10n.timeEstimateSection,
      // A timed Calendar item's estimate is its length (ADR 0019).
      tooltip: isTimedCalendar ? l10n.calendarLengthHint : null,
      empty: estimate == null,
      value: Text(
        estimate == null
            ? l10n.none
            : isTimedCalendar
            ? localizedDurationShort(estimate, l10n)
            : l10n.minutesShort(estimate),
      ),
      onOpen: (anchor) async {
        // A timed Calendar item offers lengths, and any number of minutes.
        final presets = isTimedCalendar
            ? calendarLengthPresets
            : _estimatePresets;
        final picked = await showInspectorMenu<_Choice<int?>>(anchor, [
          _option(
            const _Choice<int?>(null),
            l10n.none,
            checked: estimate == null,
          ),
          for (final mins in [
            ...presets,
            if (estimate != null && !presets.contains(estimate)) estimate,
          ])
            _option(
              _Choice<int?>(mins),
              isTimedCalendar
                  ? localizedDurationShort(mins, l10n)
                  : l10n.minutesShort(mins),
              checked: mins == estimate,
            ),
          if (isTimedCalendar)
            _option(
              const _Choice<int?>(_otherLength),
              l10n.calendarLengthOther,
            ),
        ]);
        if (picked == null || picked.value == estimate) return;
        var minutes = picked.value;
        if (minutes == _otherLength) {
          if (!mounted) return;
          minutes = await askCalendarLengthMinutes(context, estimate);
          if (minutes == null || minutes == estimate) return;
        }
        await _edits.setTimeEstimate(minutes);
      },
    );
  }

  Widget _energyRow(AppLocalizations l10n) {
    final energy = _item.energy;
    return InspectorPropertyRow(
      key: const Key('inspector-row-energy'),
      label: l10n.energySection,
      empty: energy == null,
      value: energy == null
          ? Text(l10n.none)
          : Row(
              children: [
                ExcludeSemantics(child: EnergyBars(energy: energy)),
                const SizedBox(width: 7),
                Flexible(child: Text(energy.localizedLabel(l10n))),
              ],
            ),
      onOpen: (anchor) async {
        final picked = await showInspectorMenu<_Choice<Energy?>>(anchor, [
          _option(
            const _Choice<Energy?>(null),
            l10n.none,
            checked: energy == null,
          ),
          for (final e in Energy.values)
            _option(
              _Choice<Energy?>(e),
              e.localizedLabel(l10n),
              checked: e == energy,
            ),
        ]);
        if (picked == null || picked.value == energy) return;
        await _edits.setEnergy(picked.value);
      },
    );
  }

  Widget _deferRow(AppLocalizations l10n) {
    final defer = _item.deferUntil;
    final now = ref.watch(currentTimeProvider);
    return InspectorPropertyRow(
      key: const Key('inspector-row-defer'),
      focusNode: _optionalFocus[_Optional.defer],
      label: l10n.deferUntilLabel,
      empty: defer == null,
      value: Text(
        defer != null
            ? localizedDeferLabel(
                defer,
                l10n,
                now: now,
                alwaysShowTime: !_item.deferIsDate,
                use24h: use24HourOf(context),
              )
            : _item.status == ItemStatus.nextAction
            ? l10n.deferAsap
            : l10n.none,
      ),
      onOpen: (_) => _pickDefer(),
      onClear: defer == null ? null : () => _edits.setDefer(null),
      clearTooltip: l10n.clearDate,
    );
  }

  Widget _repeatRow(AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    final recurrence = _item.recurrence;
    return InspectorPropertyRow(
      key: const Key('inspector-row-repeat'),
      label: l10n.repeatSection,
      empty: recurrence == null,
      expanded: _repeatOpen,
      value: Text(
        recurrence == null
            ? l10n.recurrenceOff
            : _item.localizedRecurrenceSummary(l10n),
      ),
      trailing: Icon(
        _repeatOpen ? Icons.expand_less : Icons.expand_more,
        size: 18,
        color: scheme.onSurfaceVariant,
      ),
      onOpen: (_) => setState(() => _repeatOpen = !_repeatOpen),
    );
  }

  Widget _priorityRow(AppLocalizations l10n) {
    final priority = _item.priority;
    return InspectorPropertyRow(
      key: const Key('inspector-row-priority'),
      focusNode: _optionalFocus[_Optional.priority],
      label: l10n.prioritySection,
      empty: priority == null,
      value: priority == null
          ? Text(l10n.none)
          : Row(
              children: [
                Icon(priority.icon, size: 14),
                const SizedBox(width: 6),
                Flexible(child: Text(priority.localizedLabel(l10n))),
              ],
            ),
      onOpen: _choosePriority,
    );
  }

  Widget _tagsRow(AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    final all = ref.watch(tagsProvider).valueOrNull ?? const <Tag>[];
    final ids =
        ref.watch(itemTagIdsProvider).valueOrNull?[_item.id] ?? const [];
    final tags = [
      for (final t in all)
        if (ids.contains(t.id)) t,
    ];
    return InspectorPropertyRow(
      key: const Key('inspector-row-tags'),
      label: l10n.tagsSection,
      empty: tags.isEmpty,
      value: tags.isEmpty
          ? Text(l10n.none)
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Wrap(
                spacing: 5,
                runSpacing: 4,
                children: [
                  for (final t in tags)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        t.name,
                        style: const TextStyle(fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
      onOpen: (_) => showTagPicker(context, itemId: _item.id),
    );
  }

  Widget _areaRow(AppLocalizations l10n, String label) => InspectorPropertyRow(
    key: const Key('inspector-row-area'),
    focusNode: _optionalFocus[_Optional.area],
    label: l10n.areaOfFocus,
    empty: _item.areaId == null,
    value: Text(label),
    onOpen: (_) => _chooseArea(),
  );

  Widget _moreDetails(AppLocalizations l10n, List<_Optional> folded) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Builder(
        builder: (anchor) => TextButton.icon(
          key: const Key('inspector-more-details'),
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            minimumSize: const Size(0, 30),
            textStyle: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontSize: 13),
            foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          icon: const Icon(Icons.add, size: 16),
          label: Text(l10n.moreDetails),
          onPressed: () => _addDetail(anchor, l10n, folded),
        ),
      ),
    ),
  );

  // -------------------------------------------------------------- choices

  Future<void> _chooseStatus(BuildContext anchor, AppLocalizations l10n) async {
    final picked = await showInspectorMenu<ItemStatus>(anchor, [
      for (final s in StatusSelector.visible)
        _option(
          s,
          s.localizedLabel(l10n),
          checked: s == _item.status,
          leading: _StatusDot(status: s),
        ),
    ]);
    if (picked == null || !mounted) return;
    await _edits.setStatus(context, ref, picked);
  }

  Future<void> _chooseProject() async {
    final pick = await showProjectPicker(
      context,
      currentId: _item.projectId,
      newProjectAreaId: _item.areaId,
    );
    if (pick == null || !mounted) return;
    final id = switch (pick) {
      ProjectPickNone() => null,
      ProjectPickId(:final id) => id,
    };
    if (id == _item.projectId) return;
    await _edits.setProject(id);
  }

  Future<void> _pickDefer() async {
    final picked = await pickDateOnly(
      context,
      ref,
      initial: _item.deferUntil,
      excludeId: _item.id,
    );
    if (picked == null || !mounted) return;
    await _edits.setDefer(picked);
  }

  Future<void> _choosePriority(BuildContext anchor) async {
    final l10n = AppLocalizations.of(context);
    final priority = _item.priority;
    final picked = await showInspectorMenu<_Choice<ActionPriority?>>(anchor, [
      _option(
        const _Choice<ActionPriority?>(null),
        l10n.none,
        checked: priority == null,
      ),
      for (final p in ActionPriority.values)
        _option(
          _Choice<ActionPriority?>(p),
          p.localizedLabel(l10n),
          checked: p == priority,
          icon: p.icon,
        ),
    ]);
    if (picked == null || picked.value == priority) return;
    await _edits.setPriority(picked.value);
  }

  Future<void> _chooseArea() => chooseTaskArea(
    context,
    ref,
    areaId: _item.areaId,
    projectId: _item.projectId,
    onChanged: _edits.setArea,
  );

  /// Shows the row [field] folded and opens its picker on it.
  Future<void> _addDetail(
    BuildContext anchor,
    AppLocalizations l10n,
    List<_Optional> folded,
  ) async {
    final picked = await showInspectorMenu<_Optional>(anchor, [
      for (final field in folded)
        _option(field, switch (field) {
          _Optional.priority => l10n.prioritySection,
          _Optional.area => l10n.areaOfFocus,
          _Optional.defer => l10n.deferUntilLabel,
        }),
    ], alignToValue: false);
    if (picked == null || !mounted) return;
    setState(() => _revealed.add(picked));
    await WidgetsBinding.instance.endOfFrame;
    final focus = _optionalFocus[picked]!;
    final row = focus.context;
    if (!mounted || row == null || !row.mounted) return;
    // The picker hands focus back to the new row when it closes.
    focus.requestFocus();
    switch (picked) {
      case _Optional.priority:
        await _choosePriority(row);
      case _Optional.area:
        await _chooseArea();
      case _Optional.defer:
        await _pickDefer();
    }
  }

  /// Files the item on another list, or in a project.
  Future<void> _move(BuildContext anchor, AppLocalizations l10n) async {
    const toProject = Object();
    final picked = await showInspectorMenu<Object>(
      anchor,
      [
        for (final s in StatusSelector.visible)
          _option<Object>(
            s,
            s.localizedLabel(l10n),
            checked: s == _item.status,
            leading: _StatusDot(status: s),
          ),
        AppMenuDivider(),
        _option<Object>(
          toProject,
          l10n.projectPickerTitle,
          icon: Icons.drive_file_move_outline,
        ),
      ],
      below: false,
      alignToValue: false,
    );
    if (picked == null || !mounted) return;
    if (picked is ItemStatus) {
      await _edits.setStatus(context, ref, picked);
    } else {
      await _chooseProject();
    }
  }

  // ----------------------------------------------------------------- foot

  Widget _foot(
    AppLocalizations l10n,
    ColorScheme scheme, {
    required bool canComplete,
  }) {
    // A button's text style replaces the theme's, so start from it.
    final compact = ButtonStyle(
      visualDensity: VisualDensity.compact,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      minimumSize: const WidgetStatePropertyAll(Size(0, 32)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 11),
      ),
      textStyle: WidgetStatePropertyAll(
        Theme.of(context).textTheme.labelLarge?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    final isReference = _item.status == ItemStatus.reference;
    final detach = widget.onRemoveFromProject;
    final more = PopupMenuButton<String>(
      key: const Key('inspector-more-actions'),
      icon: const Icon(Icons.more_horiz, size: 18),
      style: IconButton.styleFrom(
        minimumSize: const Size.square(30),
        maximumSize: const Size.square(30),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      padding: EdgeInsets.zero,
      onSelected: (v) {
        if (v == 'delete') widget.onDelete();
        if (v == 'detach') detach?.call();
      },
      itemBuilder: (_) => [
        if (detach != null)
          AppMenuItem(
            value: 'detach',
            child: Text(l10n.projectRemoveReference),
          ),
        AppMenuItem(
          value: 'delete',
          child: Text(isReference ? l10n.projectDeleteReference : l10n.delete),
        ),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 8, 10),
        child: Row(
          children: [
            Expanded(
              // Long labels (German, enlarged text) flow onto a second line;
              // the save state and the other actions stay at the end.
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (_item.status == ItemStatus.done)
                    OutlinedButton.icon(
                      key: const Key('inspector-reopen'),
                      style: compact,
                      onPressed: widget.onReopen,
                      icon: const Icon(Icons.refresh, size: 16),
                      label: Text(l10n.reopen),
                    )
                  else if (canComplete)
                    FilledButton.icon(
                      // The form's key, so the editor's Mark complete is
                      // found the same way in either presentation.
                      key: const Key('app-bar-complete'),
                      style: compact,
                      onPressed: widget.onComplete,
                      icon: const Icon(Icons.check, size: 16),
                      label: Text(l10n.markComplete),
                    ),
                  Builder(
                    builder: (anchor) => OutlinedButton(
                      key: const Key('inspector-move'),
                      style: compact,
                      onPressed: () => _move(anchor, l10n),
                      child: Text(l10n.inspectorMove),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _SaveIndicator(state: widget.saveState),
            const SizedBox(width: 2),
            more,
          ],
        ),
      ),
    );
  }
}

/// An unboxed text field for the inspector: the text reads as the value
/// itself.
InputDecoration _bareDecoration({required String hint, String? error}) =>
    InputDecoration(
      hintText: hint,
      hintMaxLines: 1,
      errorText: error,
      errorMaxLines: 4,
      isDense: true,
      filled: false,
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
    );

/// Wide enough for the longest label shown, within limits, so values line
/// up in one column; a longer label wraps instead of being cut.
double _labelColumnWidth(
  BuildContext context,
  List<String> labels,
  double rowWidth,
) {
  final scaler = MediaQuery.textScalerOf(context);
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: scaler,
    maxLines: 1,
  );
  var widest = 0.0;
  try {
    for (final label in labels) {
      painter.text = TextSpan(text: label, style: _labelStyle);
      painter.layout();
      widest = math.max(widest, painter.width);
    }
  } finally {
    painter.dispose();
  }
  final least = scaler.scale(84);
  final most = math.max(least, rowWidth * .42);
  return (widest.ceilToDouble() + 14).clamp(least, most);
}

const _labelStyle = TextStyle(fontSize: 12.5);

/// The width of the label column the [InspectorPropertyRow]s below share.
class InspectorPropertyGrid extends InheritedWidget {
  const InspectorPropertyGrid({
    required this.labelWidth,
    required super.child,
    super.key,
  });

  final double labelWidth;

  static InspectorPropertyGrid? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InspectorPropertyGrid>();

  @override
  bool updateShouldNotify(InspectorPropertyGrid oldWidget) =>
      labelWidth != oldWidget.labelWidth;
}

/// One property of the inspector: its label, then its value on one line.
/// The row opens the value's picker on a click, or on Enter or Space when
/// focused (Tab moves from row to row); a set value it can clear shows ×
/// on hover and clears on Delete or Backspace.
class InspectorPropertyRow extends StatefulWidget {
  const InspectorPropertyRow({
    required this.label,
    required this.value,
    this.onOpen,
    this.onClear,
    this.clearTooltip,
    this.tooltip,
    this.empty = false,
    this.trailing,
    this.expanded,
    this.toggled,
    this.focusNode,
    super.key,
  });

  final String label;
  final Widget value;
  final FocusNode? focusNode;

  /// Opens the picker, anchored to [anchor], the row.
  final void Function(BuildContext anchor)? onOpen;
  final VoidCallback? onClear;
  final String? clearTooltip;
  final String? tooltip;

  /// The value is a placeholder ("None"), shown muted.
  final bool empty;
  final Widget? trailing;

  /// For a row that unfolds an editor below it.
  final bool? expanded;

  /// For a row that is a switch.
  final bool? toggled;

  @override
  State<InspectorPropertyRow> createState() => _InspectorPropertyRowState();
}

class _InspectorPropertyRowState extends State<InspectorPropertyRow> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final scaler = MediaQuery.textScalerOf(context);
    final labelWidth = InspectorPropertyGrid.maybeOf(context)?.labelWidth ?? 96;
    final clear = widget.onClear;
    final open = widget.onOpen;
    Widget content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: scaler.scale(32)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: labelWidth,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 10),
                child: Text(
                  widget.label,
                  style: _labelStyle.copyWith(color: scheme.onSurfaceVariant),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            Expanded(
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  fontSize: 13,
                  color: widget.empty
                      ? scheme.onSurfaceVariant
                      : scheme.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                child: IconTheme.merge(
                  data: IconThemeData(color: scheme.onSurfaceVariant),
                  child: widget.value,
                ),
              ),
            ),
            if (clear != null)
              // Hidden, it keeps its room but takes no clicks, so a click
              // at the row's end opens the picker rather than clearing.
              Visibility(
                visible: _hovered || _focused,
                maintainState: true,
                maintainAnimation: true,
                maintainSize: true,
                maintainSemantics: true,
                // Delete or Backspace on the row clears it from the keyboard.
                child: ExcludeFocus(
                  child: IconButton(
                    tooltip: widget.clearTooltip,
                    visualDensity: VisualDensity.compact,
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(24),
                      maximumSize: const Size.square(24),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: EdgeInsets.zero,
                    ),
                    iconSize: 15,
                    icon: Icon(Icons.close, color: scheme.onSurfaceVariant),
                    onPressed: clear,
                  ),
                ),
              ),
            ?widget.trailing,
          ],
        ),
      ),
    );
    if (widget.tooltip case final tooltip?) {
      content = Tooltip(
        message: tooltip,
        waitDuration: const Duration(milliseconds: 600),
        child: content,
      );
    }
    if (open != null) {
      content = InkWell(
        focusNode: widget.focusNode,
        borderRadius: BorderRadius.circular(6),
        focusColor: scheme.primary.withValues(alpha: 0.12),
        hoverColor: scheme.onSurface.withValues(alpha: 0.04),
        onTap: () => open(context),
        onHover: (hovered) => setState(() => _hovered = hovered),
        onFocusChange: (focused) => setState(() => _focused = focused),
        child: content,
      );
    } else {
      content = MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: content,
      );
    }
    if (clear != null) {
      content = CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.delete): clear,
          const SingleActivator(LogicalKeyboardKey.backspace): clear,
        },
        child: content,
      );
    }
    return Semantics(
      expanded: widget.expanded,
      toggled: widget.toggled,
      child: content,
    );
  }
}

/// Opens a menu just below [anchor], a property row, lined up with its
/// value. [alignToValue] false lines it up with the anchor's start, and
/// [below] false opens it over the anchor (the foot's buttons). Resolves to
/// the chosen value, or null when dismissed.
Future<T?> showInspectorMenu<T>(
  BuildContext anchor,
  List<PopupMenuEntry<T>> items, {
  bool below = true,
  bool alignToValue = true,
}) {
  final box = anchor.findRenderObject()! as RenderBox;
  final overlay = Overlay.of(anchor).context.findRenderObject()! as RenderBox;
  final start = alignToValue
      ? InspectorPropertyGrid.maybeOf(anchor)?.labelWidth ?? 0
      : 0.0;
  final y = below ? box.size.height : 0.0;
  final origin = box.localToGlobal(Offset(start, y), ancestor: overlay);
  return showMenu<T>(
    context: anchor,
    requestFocus: true,
    position: RelativeRect.fromRect(
      origin & Size(math.max(0, box.size.width - start), 0),
      Offset.zero & overlay.size,
    ),
    items: items,
  );
}

/// A menu entry, the desktop's compact size, with a check on the current
/// choice.
PopupMenuItem<T> _option<T>(
  T value,
  String label, {
  bool checked = false,
  IconData? icon,
  Widget? leading,
}) => AppMenuItem<T>(
  value: value,
  child: Builder(
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return Semantics(
        selected: checked,
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: checked
                  ? Icon(Icons.check, size: 16, color: scheme.primary)
                  : null,
            ),
            if (leading != null) ...[leading, const SizedBox(width: 8)],
            if (icon != null) ...[
              Icon(icon, size: 16, color: scheme.onSurfaceVariant),
              const SizedBox(width: 8),
            ],
            Flexible(child: Text(label)),
          ],
        ),
      );
    },
  ),
);

/// The item's list as the inspector's bar names it: its colour and name.
class _StatusHeading extends StatelessWidget {
  const _StatusHeading({required this.status});

  final ItemStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StatusDot(status: status),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            status.localizedLabel(AppLocalizations.of(context)),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.status});

  final ItemStatus status;

  @override
  Widget build(BuildContext context) {
    final gtd = context.gtd;
    final color = switch (status) {
      ItemStatus.inbox => gtd.inbox,
      ItemStatus.nextAction => gtd.nextAction,
      ItemStatus.project => gtd.project,
      ItemStatus.waiting => gtd.waiting,
      ItemStatus.someday => gtd.someday,
      ItemStatus.reference => gtd.reference,
      ItemStatus.calendar => gtd.calendar,
      ItemStatus.done ||
      ItemStatus.trashed => Theme.of(context).colorScheme.outline,
    };
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _SaveIndicator extends StatelessWidget {
  const _SaveIndicator({required this.state});

  final ItemSaveState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final failed = state == ItemSaveState.failed;
    final text = Text(
      switch (state) {
        ItemSaveState.saving => l10n.inspectorSaving,
        ItemSaveState.saved => l10n.savedIndicator,
        ItemSaveState.failed => l10n.inspectorNotSaved,
      },
      key: const Key('inspector-save-state'),
      maxLines: 1,
      style: TextStyle(
        fontSize: 12,
        color: failed ? scheme.error : scheme.onSurfaceVariant,
        fontWeight: failed ? FontWeight.w600 : null,
      ),
    );
    return Semantics(
      liveRegion: failed,
      child: failed ? Tooltip(message: l10n.saveError, child: text) : text,
    );
  }
}

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/current_time.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../../domain/project_sequence.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/complete_with_undo.dart';
import '../common/delete_with_undo.dart';
import '../common/desktop_menu.dart';
import '../common/focus_star.dart';
import '../common/item_list_keys.dart';
import '../common/item_list_selection.dart';
import '../common/item_row.dart';
import '../common/item_row_labels.dart';
import '../common/keyboard_shortcut_actions.dart' show returnKeyGlyph;
import '../common/pick_due_date.dart';
import '../engage/do_desktop_layout.dart' show doListMaxWidth;
import 'project_detail_screen.dart';
import 'project_outline_action_draft.dart';
import 'project_outline_rows.dart';
import 'project_picker.dart';

/// Whether a pane this wide (at 1x text) has room for the project outline;
/// narrower ones keep the card layout.
const projectOutlineMinWidth = 420.0;

/// The widest the outline's header and steps grow, as Do's rows do: past it
/// a row's columns drift far from its title, so a wide window's spare width
/// stays empty after them.
double projectOutlineMaxWidth(BuildContext context) =>
    doListMaxWidth *
    math.max(1.0, MediaQuery.textScalerOf(context).scale(14) / 14);

/// A project as an outline, on desktop (idea 11 of the desktop workspace
/// proposal): a header with the outcome, status and progress, then the steps
/// as dense rows under their sections with Next / Queued / Waiting in the
/// state column, then the project's reference in the same scroll.
///
/// It renders the inline add draft. The screen keeps the project data, the
/// ordering rules (`reorderableSteps`, `stepListRows`, `projectStepStates`)
/// and every write.
class ProjectOutline extends ConsumerStatefulWidget {
  const ProjectOutline({
    required this.actionDraft,
    required this.project,
    required this.header,
    required this.banners,
    required this.rows,
    required this.sections,
    required this.stepStates,
    required this.unsequenced,
    required this.waiting,
    required this.scheduled,
    required this.needsClarifying,
    required this.someday,
    required this.completed,
    required this.references,
    required this.showAllReferences,
    required this.qualifiers,
    required this.onOpen,
    required this.onReorder,
    required this.onAddAction,
    required this.onSectionMenu,
    required this.onAddReference,
    required this.onToggleReferences,
    required this.onAddFirstAction,
    required this.bottomPadding,
    this.hasNextAction = true,
    this.stalled = false,
    this.selectedItemId,
    super.key,
  });

  final ProjectOutlineActionDraft actionDraft;
  final Project project;
  final Widget Function(VoidCallback? addAction, FocusNode addActionFocus)
  header;

  /// Notices above the header (inactive, awaiting).
  final List<Widget> banners;
  final List<StepListRow> rows;
  final List<Section> sections;
  final Map<String, ProjectStepState> stepStates;
  final List<Item> unsequenced;
  final List<Item> waiting;
  final List<Item> scheduled;
  final List<Item> needsClarifying;
  final List<Item> someday;
  final List<Item> completed;
  final List<Item> references;
  final bool showAllReferences;
  final Map<String, String?> qualifiers;

  /// Whether the project has a next action; when not, the outline asks for
  /// one ([stalled] picks the warning tone).
  final bool hasNextAction;
  final bool stalled;
  final String? selectedItemId;
  final double bottomPadding;

  /// Opens an item (a Reference item when [reference]).
  final void Function(String id, {bool reference}) onOpen;
  final void Function(int oldIndex, int newIndex) onReorder;
  final Future<void> Function(String title, String? sectionId) onAddAction;
  final void Function(ProjectSectionAction action, Section section)
  onSectionMenu;
  final VoidCallback onAddReference;
  final VoidCallback onToggleReferences;
  final Future<void> Function(String title) onAddFirstAction;

  static const referencePreviewLimit = 2;

  @override
  ConsumerState<ProjectOutline> createState() => _ProjectOutlineState();
}

class _ProjectOutlineState extends ConsumerState<ProjectOutline> {
  final _projectAddFocus = FocusNode();
  final _titleFocus = FocusNode();
  final _composerKey = GlobalKey();
  final _scroll = ScrollController();
  ({FocusNode trigger, double scrollOffset})? _origin;

  ProjectOutlineActionDraft get _draft => widget.actionDraft;

  @override
  void initState() {
    super.initState();
    _discardMissingSectionDraft();
    _draft.addListener(_onDraftChanged);
    if (_draft.isOpen) _focusComposer();
  }

  @override
  void didUpdateWidget(ProjectOutline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.actionDraft != _draft) {
      oldWidget.actionDraft.removeListener(_onDraftChanged);
      _draft.addListener(_onDraftChanged);
      _origin = null;
    } else if (oldWidget.project.id != widget.project.id) {
      _origin = null;
      _draft.close();
    }
    _discardMissingSectionDraft();
  }

  void _discardMissingSectionDraft() {
    final sectionId = _draft.sectionId;
    if (sectionId != null &&
        !widget.sections.any((section) => section.id == sectionId)) {
      _origin = null;
      _draft.close();
    }
  }

  void _onDraftChanged() => setState(() {});

  @override
  void dispose() {
    _draft.removeListener(_onDraftChanged);
    _projectAddFocus.dispose();
    _titleFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _showComposer(FocusNode trigger, {String? sectionId}) {
    if (_draft.isSaving) return;
    if (_draft.open(sectionId)) {
      _origin = (trigger: trigger, scrollOffset: _scroll.offset);
    }
    _focusComposer();
  }

  void _focusComposer() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final composer = _composerKey.currentContext;
      if (!mounted || !_draft.isOpen || composer == null) return;
      _titleFocus.requestFocus();
      unawaited(
        Scrollable.ensureVisible(
          composer,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ),
      );
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _cancelComposer() {
    if (_draft.isSaving) return;
    final origin = _origin;
    _origin = null;
    _draft.close();
    // Return to the button even if revealing the composer scrolled it out.
    if (origin != null && _scroll.hasClients) {
      final position = _scroll.position;
      _scroll.jumpTo(
        origin.scrollOffset.clamp(
          position.minScrollExtent,
          position.maxScrollExtent,
        ),
      );
    }
    _restoreTriggerFocus(origin?.trigger);
  }

  Future<void> _submitAction() async {
    final saved = await _draft.submit(widget.onAddAction);
    if (!mounted || !saved || _draft.isOpen) return;
    final origin = _origin;
    _origin = null;
    // Keep the new row visible when opening the composer moved the scroll.
    if (origin != null &&
        _scroll.hasClients &&
        _scroll.offset == origin.scrollOffset) {
      _restoreTriggerFocus(origin.trigger);
    }
  }

  void _restoreTriggerFocus(FocusNode? trigger) {
    if (trigger == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          !_draft.isOpen &&
          trigger.context != null &&
          ModalRoute.of(context)?.isCurrent != false) {
        trigger.requestFocus();
      }
    });
  }

  KeyEventResult _composerKeyEvent(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    final composing = _draft.title.value.composing;
    if (event is KeyUpEvent ||
        keyboard.isMetaPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isShiftPressed ||
        (composing.isValid && !composing.isCollapsed)) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.escape:
        if (event is KeyDownEvent) _cancelComposer();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter
          when _titleFocus.hasPrimaryFocus:
        if (event is KeyDownEvent) unawaited(_submitAction());
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  Widget _composer(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Focus(
      key: _composerKey,
      canRequestFocus: false,
      onKeyEvent: _composerKeyEvent,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          border: Border.all(color: scheme.outlineVariant),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('project-outline-action-title'),
                    controller: _draft.title,
                    focusNode: _titleFocus,
                    readOnly: _draft.isSaving,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: l10n.nextAction,
                      hintText: l10n.addNextActionHint,
                      errorText: _draft.failed ? l10n.saveError : null,
                      errorMaxLines: 3,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) => _draft.clearError(),
                    onSubmitted: (_) => _submitAction(),
                  ),
                ),
                const SizedBox(width: 8),
                ValueListenableBuilder(
                  valueListenable: _draft.title,
                  builder: (context, value, child) => Tooltip(
                    message: '${l10n.add} ($returnKeyGlyph)',
                    excludeFromSemantics: true,
                    child: FilledButton(
                      key: const Key('project-outline-action-submit'),
                      onPressed: _draft.isSaving || value.text.trim().isEmpty
                          ? null
                          : _submitAction,
                      child: Text(l10n.add),
                    ),
                  ),
                ),
              ],
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Tooltip(
                message:
                    '${l10n.cancel} (${LogicalKeyboardKey.escape.keyLabel})',
                excludeFromSemantics: true,
                child: TextButton(
                  onPressed: _draft.isSaving ? null : _cancelComposer,
                  child: Text(l10n.cancel),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // On desktop with no item open, the outline gets its own selection and
    // keys; beside an open item the workspace provides them.
    if (isDesktop && ItemListSelectionScope.maybeOf(context) == null) {
      return StandaloneItemListKeys(
        list: 'project',
        onOpen: (id) => widget.onOpen(
          id,
          reference: widget.references.any((i) => i.id == id),
        ),
        child: Consumer(builder: (context, ref, _) => _outline(context, ref)),
      );
    }
    return _outline(context, ref);
  }

  Widget _outline(BuildContext context, WidgetRef ref) {
    final ProjectOutline(
      :project,
      :rows,
      :sections,
      :references,
      :showAllReferences,
      :unsequenced,
      :waiting,
      :selectedItemId,
      :qualifiers,
      :stepStates,
      :onOpen,
      :scheduled,
      :needsClarifying,
      :someday,
      :completed,
    ) = widget;
    const referencePreviewLimit = ProjectOutline.referencePreviewLimit;
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final now = ref.watch(currentTimeProvider);
    final visibleReferences = showAllReferences
        ? references
        : references.take(referencePreviewLimit).toList();

    // The rows in the order shown, for keyboard navigation beside the
    // inspector, with what Space, M and the command palette do on each:
    // steps complete as their circle does, and steps and waiting items can
    // move to another project or get a due date.
    ItemListRowActions stepActions(Item item, {bool completes = true}) =>
        ItemListRowActions(
          complete: completes
              ? () => completeWithUndo(context, ref, item.id)
              : null,
          moveToProject: () => pickAndMoveToProject(context, ref, item),
          setDueDate: () => pickAndSetDueDate(context, ref, item),
        );
    ItemListSelectionScope.maybeOf(context)?.publishRows(
      [
        for (final row in rows)
          if (row is StepListItem) row.item.id,
        for (final i in unsequenced) i.id,
        for (final i in waiting) i.id,
        for (final i in visibleReferences) i.id,
      ],
      // A new project clears rows selected together; the reference rows
      // are not among them.
      scope: project.id,
      batchRows: [
        for (final row in rows)
          if (row is StepListItem) row.item.id,
        for (final i in unsequenced) i.id,
        for (final i in waiting) i.id,
      ],
      actions: {
        for (final row in rows)
          if (row is StepListItem) row.item.id: stepActions(row.item),
        for (final i in unsequenced) i.id: stepActions(i),
        for (final i in waiting) i.id: stepActions(i, completes: false),
      },
    );

    Widget? badge(Item item, {ProjectStepState? step}) {
      switch (item.status) {
        case ItemStatus.waiting:
          final who = item.waitingOn?.trim() ?? '';
          return ProjectStepBadge(
            kind: ProjectBadgeKind.waiting,
            label: who.isEmpty
                ? l10n.projectStepWaiting
                : l10n.waitingOnPerson(who),
          );
        case ItemStatus.calendar:
          final due = item.dueAt;
          return Text(
            due == null ? l10n.scheduled : itemRowWhen(item, now, l10n),
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          );
        case ItemStatus.nextAction:
          final queued = step == ProjectStepState.queued;
          return ProjectStepBadge(
            kind: queued ? ProjectBadgeKind.queued : ProjectBadgeKind.next,
            label: queued ? l10n.projectStepQueued : l10n.projectStepNext,
          );
        default:
          return null;
      }
    }

    Widget row(
      Item item, {
      ProjectStepState? step,
      bool withBadge = true,
      bool actions = true,
      bool completes = false,
    }) {
      final selected = item.id == selectedItemId;
      return ItemRow(
        key: ValueKey('row-${item.id}'),
        item: item,
        showProject: false,
        areaQualifier: qualifiers[item.id],
        projectStep: step,
        secondary: withBadge ? ItemRowSecondary.when : ItemRowSecondary.project,
        secondaryBadge: withBadge ? badge(item, step: step) : null,
        highlighted: selected,
        onTap: selected ? null : () => onOpen(item.id),
        onComplete: completes
            ? () => completeWithUndo(context, ref, item.id)
            : null,
        onDelete: actions ? () => deleteWithUndo(context, ref, item.id) : null,
        onToggleFocus: actions
            ? () => toggleTodayFocus(context, ref, item)
            : null,
      );
    }

    final int? composerIndex;
    if (_draft.isOpen) {
      // The save appends within the destination. The root group's insertion
      // point is before the first section, even when it has no actions.
      var end = 0;
      String? sectionId;
      for (final (index, step) in rows.indexed) {
        if (step is StepListHeader) sectionId = step.section.id;
        if (sectionId == _draft.sectionId) end = index + 1;
      }
      composerIndex = end;
    } else {
      composerIndex = null;
    }

    Widget stepRow(int index) => switch (rows[index]) {
      StepListHeader(:final section) => _SectionHeader(
        key: ValueKey('project-section-${section.id}'),
        section: section,
        sections: sections,
        count: [
          for (final other in rows)
            if (other is StepListItem && other.item.sectionId == section.id)
              other,
        ].length,
        onAdd: _draft.isSaving
            ? null
            : (trigger) => _showComposer(trigger, sectionId: section.id),
        onMenu: (action) => widget.onSectionMenu(action, section),
      ),
      StepListItem(:final item) => ProjectStepRow(
        key: ValueKey(item.id),
        index: composerIndex != null && index >= composerIndex
            ? index + 1
            : index,
        child: row(item, step: stepStates[item.id], completes: true),
      ),
    };

    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final steps = <Widget>[
      if (!widget.hasNextAction)
        Visibility(
          maintainState: true,
          visible: !_draft.isOpen,
          child: ProjectNoNextAction(
            onAdd: widget.onAddFirstAction,
            alarming: widget.stalled,
          ),
        ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (rows.isNotEmpty || composerIndex != null)
              ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                // The row being dragged keeps the list's own look.
                proxyDecorator: (child, _, _) =>
                    Material(color: Colors.transparent, child: child),
                onReorderItem: (oldIndex, newIndex) {
                  final composer = composerIndex;
                  if (composer != null) {
                    if (oldIndex == composer) return;
                    // Flutter's destination is measured after the dragged
                    // row has been removed, which can shift the composer.
                    final composerAfterRemoval = oldIndex < composer
                        ? composer - 1
                        : composer;
                    if (oldIndex > composer) oldIndex--;
                    if (newIndex > composerAfterRemoval) newIndex--;
                    if (oldIndex == newIndex) return;
                  }
                  widget.onReorder(oldIndex, newIndex);
                },
                children: [
                  for (var index = 0; index <= rows.length; index++) ...[
                    if (index == composerIndex) _composer(context),
                    if (index < rows.length) stepRow(index),
                  ],
                ],
              ),
            for (final item in unsequenced)
              row(item, completes: true, step: null),
            if (waiting.isNotEmpty) ...[
              ProjectOutlineGroupHeader(
                label: l10n.waitingFor,
                count: waiting.length,
              ),
              for (final item in waiting) row(item),
            ],
            Padding(
              padding: EdgeInsets.only(top: 4 * scale),
              child: Row(
                children: [
                  Expanded(
                    child: ProjectOutlineGroupHeader(
                      label: l10n.reference,
                      count: references.isEmpty ? null : references.length,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(top: 8),
                    child: TextButton.icon(
                      onPressed: widget.onAddReference,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        textStyle: const TextStyle(fontSize: 12.5),
                      ),
                      icon: const Icon(Icons.add, size: 16),
                      label: Text(l10n.projectAddReference),
                    ),
                  ),
                ],
              ),
            ),
            for (final item in visibleReferences)
              ProjectReferenceOutlineRow(
                key: ValueKey(item.id),
                item: item,
                highlighted: item.id == selectedItemId,
                onTap: item.id == selectedItemId
                    ? null
                    : () => onOpen(item.id, reference: true),
              ),
            if (references.length > referencePreviewLimit)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    textStyle: const TextStyle(fontSize: 12.5),
                  ),
                  onPressed: widget.onToggleReferences,
                  child: Text(
                    showAllReferences
                        ? l10n.projectShowFewerReferences
                        : l10n.projectShowAllReferences(references.length),
                  ),
                ),
              ),
            // Deferred and finished items stay collapsed so the steps stay
            // in view.
            if (scheduled.isNotEmpty)
              ProjectOutlineGroup(
                key: const ValueKey('section-scheduled'),
                label: l10n.scheduled,
                children: [for (final i in scheduled) row(i, actions: true)],
              ),
            if (needsClarifying.isNotEmpty)
              ProjectOutlineGroup(
                key: const ValueKey('section-needs-clarifying'),
                label: l10n.needsClarifying,
                children: [
                  for (final i in needsClarifying) row(i, withBadge: false),
                ],
              ),
            if (someday.isNotEmpty)
              ProjectOutlineGroup(
                key: const ValueKey('section-someday'),
                label: l10n.someday,
                children: [for (final i in someday) row(i, withBadge: false)],
              ),
            if (completed.isNotEmpty)
              ProjectOutlineGroup(
                key: const ValueKey('section-completed'),
                label: l10n.completed,
                children: [
                  for (final i in completed)
                    row(i, withBadge: false, actions: false),
                ],
              ),
          ],
        ),
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final spare = math.max(
          0.0,
          constraints.maxWidth - projectOutlineMaxWidth(context),
        );
        return ListView(
          controller: _scroll,
          padding: EdgeInsets.only(bottom: widget.bottomPadding),
          children: [
            ...widget.banners,
            widget.header(
              _draft.isSaving ? null : () => _showComposer(_projectAddFocus),
              _projectAddFocus,
            ),
            for (final child in steps)
              Padding(
                padding: EdgeInsetsDirectional.only(end: spare),
                child: child,
              ),
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatefulWidget {
  const _SectionHeader({
    required this.section,
    required this.sections,
    required this.count,
    required this.onAdd,
    required this.onMenu,
    super.key,
  });

  final Section section;
  final List<Section> sections;
  final int count;
  final ValueChanged<FocusNode>? onAdd;
  final ValueChanged<ProjectSectionAction> onMenu;

  @override
  State<_SectionHeader> createState() => _SectionHeaderState();
}

class _SectionHeaderState extends State<_SectionHeader> {
  final _addFocus = FocusNode();

  @override
  void dispose() {
    _addFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _SectionHeader(:section, :sections, :count, :onAdd, :onMenu) = widget;
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return ProjectOutlineGroupHeader(
      label: section.title,
      count: count,
      trailing: [
        IconButton(
          tooltip: l10n.projectSectionAddAction(section.title),
          visualDensity: VisualDensity.compact,
          iconSize: 18,
          color: scheme.onSurfaceVariant,
          focusNode: _addFocus,
          onPressed: onAdd == null ? null : () => onAdd(_addFocus),
          icon: const Icon(Icons.add),
        ),
        PopupMenuButton<ProjectSectionAction>(
          tooltip: l10n.projectSectionOptions,
          style: const ButtonStyle(visualDensity: VisualDensity.compact),
          iconSize: 18,
          iconColor: scheme.onSurfaceVariant,
          onSelected: onMenu,
          itemBuilder: (_) => [
            AppMenuItem(
              value: ProjectSectionAction.rename,
              child: Text(l10n.projectSectionRename),
            ),
            if (section != sections.first)
              AppMenuItem(
                value: ProjectSectionAction.moveUp,
                child: Text(l10n.projectSectionMoveUp),
              ),
            if (section != sections.last)
              AppMenuItem(
                value: ProjectSectionAction.moveDown,
                child: Text(l10n.projectSectionMoveDown),
              ),
            AppMenuItem(
              value: ProjectSectionAction.delete,
              child: Text(
                l10n.projectSectionDelete,
                style: TextStyle(color: scheme.error),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Chooses between the outline and the card layout by the pane's width, and
/// tells [fits] which it picked (the screen hides its add button when the
/// outline's header has one).
class ProjectOutlineSwitch extends StatefulWidget {
  const ProjectOutlineSwitch({
    required this.enabled,
    required this.fits,
    required this.outline,
    required this.fallback,
    super.key,
  });

  /// False off desktop: the fallback always shows.
  final bool enabled;
  final ValueNotifier<bool> fits;
  final WidgetBuilder outline;
  final Widget fallback;

  @override
  State<ProjectOutlineSwitch> createState() => _ProjectOutlineSwitchState();
}

class _ProjectOutlineSwitchState extends State<ProjectOutlineSwitch> {
  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.fallback;
    final scale = (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(
      1.0,
      double.infinity,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final fits = constraints.maxWidth >= projectOutlineMinWidth * scale;
        if (widget.fits.value != fits) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) widget.fits.value = fits;
          });
        }
        return fits ? widget.outline(context) : widget.fallback;
      },
    );
  }
}

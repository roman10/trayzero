import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../application/current_time.dart';
import '../../application/providers.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../../domain/project_sequence.dart';
import '../../domain/today_focus.dart';
import '../../l10n/gen/app_localizations.dart';
import '../settings/settings_controller.dart';
import '../checklist/checklist_inline.dart';
import 'added_by_label.dart';
import 'complete_circle.dart';
import 'desktop_capture_scope.dart';
import 'desktop_item_actions.dart';
import 'desktop_menu.dart';
import 'focus_star.dart';
import 'item_list_selection.dart';
import 'item_row_labels.dart';
import 'keyboard_shortcut_actions.dart';
import 'localized_dates.dart';
import 'localized_due_label.dart';
import 'localized_duration.dart';
import 'localized_entity_labels.dart';
import 'localized_recurrence.dart';
import 'notes_text.dart';
import 'priority_selector.dart';
import 'project_display_labels.dart';

/// What a dense row's secondary column says.
enum ItemRowSecondary {
  /// The project (and section), the Area when it tells two tasks apart, and
  /// the context unless the list already groups by it.
  project,

  /// Who the item waits on (Waiting for).
  waitingOn,

  /// When a Calendar item happens (Calendar), in the error colour once past.
  when,
}

/// An extra entry in a row's menu, such as filing a Reference item.
typedef ItemRowAction = ({String label, VoidCallback onSelected});

/// A row's due column written by its list: the text, its tooltip and tone.
typedef ItemRowDueLabel = ({
  String text,
  String? tooltip,
  ItemRowDateTone tone,
});

/// How the dense rows below it lay out, for a list that reads differently
/// from the usual one (Do's desktop pages). Every row under it gets the same
/// columns, so they stay aligned.
class ItemRowLayout extends InheritedWidget {
  const ItemRowLayout({
    super.key,
    this.dueWidth = standardDueWidth,
    this.detailsBelow = false,
    this.markUnsetEstimate = false,
    required super.child,
  });

  /// The usual width of the due column, at 1x text.
  static const standardDueWidth = 76.0;

  /// The due column's width at 1x text: wider for lists whose due column
  /// says more than a day ("since yesterday").
  final double dueWidth;

  /// Whether a row says its project and @context on a muted second line
  /// under the title, in place of the secondary column: on a page meant to
  /// answer "what can I do here, now?" the context belongs with the title.
  final bool detailsBelow;

  /// Whether a row with an energy or a date but no time estimate shows a
  /// muted "—" in the time column, so the missing estimate reads as not
  /// yet set rather than as a gap. A row with nothing in its columns stays
  /// blank: a column of dashes down plain actions would only add noise.
  final bool markUnsetEstimate;

  static ItemRowLayout? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ItemRowLayout>();

  @override
  bool updateShouldNotify(ItemRowLayout oldWidget) =>
      dueWidth != oldWidget.dueWidth ||
      detailsBelow != oldWidget.detailsBelow ||
      markUnsetEstimate != oldWidget.markUnsetEstimate;
}

/// Row height at 1x text.
const itemRowHeight = 30.0;

/// The desktop list row: one line per item, with the title first and
/// right-aligned columns for the secondary text, time estimate, energy and
/// due date (idea 3 of the desktop workspace proposal). The desktop
/// counterpart of `ItemCard`, with the same actions: what has no column of
/// its own is a small marker with a tooltip after the title, and every
/// action is in the row's menu (the ⋯ button on hover, a secondary click,
/// or the context-menu key), with ⌘↩ / ⌘⌫ while the row has focus.
///
/// Lists choose between the two through `ItemListTile`.
class ItemRow extends ConsumerStatefulWidget {
  const ItemRow({
    required this.item,
    this.onTap,
    this.tapLabel,
    this.onComplete,
    this.onDelete,
    this.onMoveToProject,
    this.showPriority = false,
    this.showContext = true,
    this.showProject = true,
    this.areaQualifier,
    this.selectionMode = false,
    this.highlighted = false,
    this.selected = false,
    this.onToggleSelected,
    this.onStartSelection,
    this.onToggleFocus,
    this.hiddenTagId,
    this.projectStep,
    this.referenceSection,
    this.secondary = ItemRowSecondary.project,
    this.secondaryBadge,
    this.actions = const [],
    this.dueColumn = true,
    this.dueLabel,
    this.ringColor,
    this.fixedHeight = false,
    this.focusNode,
    super.key,
  });

  final Item item;
  final VoidCallback? onTap;

  /// What the menu calls [onTap] when it is not "Edit" (the Inbox
  /// workbench's rows are clarified, not edited).
  final String? tapLabel;
  final VoidCallback? onComplete;
  final VoidCallback? onDelete;
  final VoidCallback? onMoveToProject;
  final bool showPriority;
  final bool showContext;
  final bool showProject;
  final String? areaQualifier;
  final bool selectionMode;

  /// The item open in the inspector.
  final bool highlighted;
  final bool selected;
  final VoidCallback? onToggleSelected;
  final VoidCallback? onStartSelection;
  final VoidCallback? onToggleFocus;
  final String? hiddenTagId;
  final ProjectStepState? projectStep;

  /// The Reference section the item is filed in, as the secondary text.
  final String? referenceSection;
  final ItemRowSecondary secondary;

  /// Replaces the secondary text with a widget (the project outline's Next /
  /// Queued / Waiting badge). The step marker after the title is then left
  /// out, since the badge says the same.
  final Widget? secondaryBadge;

  /// Extra menu entries, after the item's own.
  final List<ItemRowAction> actions;

  /// Whether the row keeps its column for the due date. A list where no
  /// item has one (often the Inbox) gives that room to the titles instead.
  final bool dueColumn;

  /// Shown in the due column in place of the due day ("5 days late",
  /// "Now"), with its tooltip and tone.
  final ItemRowDueLabel? dueLabel;

  /// The completion ring's colour; the theme's outline when null.
  final Color? ringColor;

  /// Whether the list gives every row the same height, so that a checklist
  /// cannot open under this one: its pill then only shows the count.
  final bool fixedHeight;
  final FocusNode? focusNode;

  @override
  ConsumerState<ItemRow> createState() => _ItemRowState();
}

class _ItemRowState extends ConsumerState<ItemRow> {
  bool _hovered = false;
  bool _focused = false;

  Item get item => widget.item;

  /// The list's selection when this row can be one of several selected
  /// together: on desktop beside the sidebar, in a list that publishes its
  /// rows, and not while the list picks rows its own way (Inbox, Reference).
  ItemListSelection? _batchSelection(BuildContext context) {
    if (widget.selectionMode || widget.onStartSelection != null) return null;
    final selection = ItemListSelectionScope.maybeOf(context);
    if (selection == null ||
        !selection.supportsBatch ||
        !selection.hasRow(item.id) ||
        !DesktopCaptureScope.isActive(context)) {
      return null;
    }
    return selection;
  }

  @override
  Widget build(BuildContext context) {
    final selection = _batchSelection(context);
    if (selection == null) return _build(context, null, const {});
    return ValueListenableBuilder<Set<String>>(
      valueListenable: selection.batch,
      builder: (context, batch, _) => _build(context, selection, batch),
    );
  }

  /// ⌘-click toggles the row in the selection, Shift-click selects the
  /// range up to it, and a plain click while rows are selected together
  /// opens just this one.
  void _tapInBatch(
    ItemListSelection selection,
    TargetPlatform platform,
    VoidCallback? open,
  ) {
    if (isCommandModifierPressed(platform)) {
      selection.toggle(item.id);
    } else if (HardwareKeyboard.instance.isShiftPressed) {
      selection.extendTo(item.id);
    } else if (selection.batching) {
      selection.openOnly(item.id).ignore();
    } else {
      open?.call();
    }
  }

  Widget _build(
    BuildContext context,
    ItemListSelection? selection,
    Set<String> batch,
  ) {
    // While rows are selected together, they are the selected ones; the
    // open row is not, unless it is one of them.
    final highlighted = batch.isEmpty
        ? widget.highlighted
        : batch.contains(item.id);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(currentTimeProvider);
    final platform = theme.platform;
    final scale = math.max(
      1.0,
      MediaQuery.textScalerOf(context).scale(14) / 14,
    );

    final projectId = item.projectId;
    final projectLabel =
        projectId == null || projectId.isEmpty || !widget.showProject
        ? null
        : ref.watch(
            projectDisplayLabelsProvider(
              l10n,
            ).select((labels) => labels[projectId]),
          );
    final sectionId = item.status == ItemStatus.reference
        ? null
        : item.sectionId;
    final sectionTitle = projectLabel == null || sectionId == null
        ? null
        : ref.watch(
            projectSectionTitlesProvider.select(
              (titles) => titles.valueOrNull?[sectionId],
            ),
          );
    final contextName = !widget.showContext || item.contextId == null
        ? null
        : ref.watch(
            contextsProvider.select(
              (contexts) => contexts.valueOrNull
                  ?.where((c) => c.id == item.contextId)
                  .firstOrNull
                  ?.name,
            ),
          );
    final actionTitle = [
      item.title,
      if (projectLabel?.qualified == true) projectLabel!.text,
      ?widget.areaQualifier,
    ].join(' · ');
    final layout = ItemRowLayout.maybeOf(context);
    // The project and context move under the title; other secondary texts
    // (who it waits on, when it happens) keep their column.
    final detailsBelow =
        (layout?.detailsBelow ?? false) &&
        widget.secondary == ItemRowSecondary.project &&
        widget.secondaryBadge == null &&
        widget.referenceSection == null;

    final canComplete = !widget.selectionMode && widget.onComplete != null;
    final checklist = ref.watch(checklistOfProvider(item.id));
    final canOpenChecklist =
        checklist.isNotEmpty && !widget.selectionMode && !widget.fixedHeight;
    final checklistOpen =
        canOpenChecklist &&
        ref.watch(
          openChecklistsProvider.select((open) => open.contains(item.id)),
        );
    final canStar =
        !widget.selectionMode &&
        widget.onToggleFocus != null &&
        ref.watch(todayEnabledProvider) &&
        canFocus(item);
    final focusedToday = isFocusedToday(item, now);

    // Secondary column.
    final waitingOn = item.waitingOn?.trim() ?? '';
    final (secondaryText, secondaryTone) = switch (widget.secondary) {
      ItemRowSecondary.when when item.dueAt != null => (
        itemRowWhen(item, now, l10n, use24h: use24HourOf(context)),
        itemRowDateTone(item, item.dueAt!, now),
      ),
      ItemRowSecondary.waitingOn when waitingOn.isNotEmpty => (
        waitingOn,
        ItemRowDateTone.plain,
      ),
      _ => (
        [
          ?widget.referenceSection,
          if (projectLabel != null)
            [projectLabel.text, ?sectionTitle].join(' › '),
          if (projectLabel?.qualified != true) ?widget.areaQualifier,
          // Under the title the context reads as a context: "@home".
          if (contextName != null)
            detailsBelow && !contextName.startsWith('@')
                ? '@$contextName'
                : contextName,
        ].join(' · '),
        ItemRowDateTone.plain,
      ),
    };
    final waitingShown =
        (widget.secondary == ItemRowSecondary.waitingOn ||
            widget.secondaryBadge != null) &&
        waitingOn.isNotEmpty;

    // Due column: the Calendar list shows the date as its secondary text, so
    // the column would only repeat it. That holds for a next action's
    // deadline listed there too; the outline's badge in place of the text
    // keeps the column for anything but Calendar items.
    final due = item.dueAt;
    final whenShown =
        widget.secondary == ItemRowSecondary.when &&
        (widget.secondaryBadge == null || item.status == ItemStatus.calendar);
    final dueInColumn = due != null && !whenShown;

    final menuItems = _menuItems(
      context,
      l10n,
      platform,
      canStar: canStar,
      focusedToday: focusedToday,
      checklistOpen: canOpenChecklist ? checklistOpen : null,
    );
    final hasMenu = isDesktop && !widget.selectionMode && menuItems.isNotEmpty;

    final markers = _markers(
      context,
      l10n,
      now,
      canStar: canStar,
      focusedToday: focusedToday,
      showWaitingOn: !waitingShown,
      actionTitle: actionTitle,
    );

    Color toneColor(ItemRowDateTone tone) => switch (tone) {
      ItemRowDateTone.late => scheme.error,
      ItemRowDateTone.soon => scheme.primary,
      ItemRowDateTone.plain => scheme.onSurfaceVariant,
    };
    TextStyle columnStyle(ItemRowDateTone tone) => TextStyle(
      fontSize: 12,
      color: toneColor(tone),
      fontWeight: tone == ItemRowDateTone.plain
          ? FontWeight.w400
          : FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final row = LayoutBuilder(
      builder: (context, constraints) {
        // Columns give way, least important first, as the list narrows.
        final width = constraints.maxWidth / scale;
        final showDue = widget.dueColumn && width >= 300;
        final showSecondary = width >= 380 && !detailsBelow;
        final showTime = width >= 460;
        final showEnergy = width >= 500;
        final secondaryWidth = (width * .28).clamp(90.0, 170.0) * scale;
        final addedBy = showsAddedBy(item) && (showSecondary || detailsBelow)
            ? AddedByChip(
                app: item.addedBy!,
                maxWidth: secondaryWidth,
                nameOnly: true,
              )
            : null;
        // An Inbox item rarely has text for this column; the title keeps the
        // room the label would take beside it.
        final addedByInColumn =
            !detailsBelow &&
            secondaryText.isEmpty &&
            widget.secondaryBadge == null;
        Widget column(double w, Widget child) => Padding(
          padding: const EdgeInsetsDirectional.only(start: 10),
          child: SizedBox(width: w * scale, child: child),
        );
        Widget columnText(String text, TextStyle style, {String? tooltip}) {
          final label = Text(
            text,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: style,
          );
          return tooltip == null || tooltip.isEmpty
              ? label
              : Tooltip(message: tooltip, child: label);
        }

        final estimate = item.timeEstimateMinutes;
        final energy = item.energy;
        final dueLabel = widget.dueLabel;
        final dueWidth = layout?.dueWidth ?? ItemRowLayout.standardDueWidth;
        final dueShown = showDue && (dueLabel != null || dueInColumn);
        final unsetEstimate =
            estimate == null &&
            (layout?.markUnsetEstimate ?? false) &&
            ((showEnergy && energy != null) || dueShown);
        return Row(
          children: [
            if (widget.selectionMode)
              SizedBox.square(
                dimension: 28,
                child: Icon(
                  widget.selected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  size: 18,
                  color: widget.selected ? scheme.primary : scheme.outline,
                ),
              )
            else if (canComplete)
              // The row is the Tab stop; Space, ⌘↩ and the menu complete it.
              ExcludeFocus(
                child: CompleteCircle(
                  key: ValueKey(item.id),
                  title: actionTitle,
                  onComplete: widget.onComplete!,
                  color: widget.ringColor,
                  ringDiameter: 16,
                  tapTarget: 28,
                ),
              )
            else
              const SizedBox(width: 28),
            const SizedBox(width: 6),
            Expanded(
              child: _TitleWithMarkers(
                title: item.title,
                details: detailsBelow && secondaryText.isNotEmpty
                    ? secondaryText
                    : null,
                reference: item.status == ItemStatus.reference,
                enableLinks: !widget.selectionMode,
                // The menu opens it from the keyboard; the row stays one Tab
                // stop.
                pill: checklist.isEmpty
                    ? null
                    : ChecklistPill(
                        checklist: checklist,
                        open: checklistOpen,
                        dense: true,
                        onPressed: canOpenChecklist
                            ? () => toggleChecklist(ref, item.id)
                            : null,
                      ),
                markers: [
                  // Where the label has no room.
                  if (showsAddedBy(item) && addedBy == null)
                    _RowMarker(
                      icon: addedByIcon,
                      tooltip: l10n.addedByLabel(item.addedBy!),
                      color: scheme.tertiary,
                    ),
                  ...markers,
                ],
                style: TextStyle(
                  fontSize: 13,
                  height: 1.3,
                  color: scheme.onSurface,
                  fontWeight: highlighted ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            if (addedBy != null && !addedByInColumn)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: addedBy,
              ),
            if (widget.secondaryBadge != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 12),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: secondaryWidth),
                  // As wide as the badge, so the title keeps the rest.
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    widthFactor: 1,
                    child: widget.secondaryBadge,
                  ),
                ),
              )
            else if (showSecondary)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 12),
                child: SizedBox(
                  width: secondaryWidth,
                  child: secondaryText.isEmpty
                      ? addedBy == null
                            ? null
                            : Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: addedBy,
                              )
                      : columnText(
                          secondaryText,
                          columnStyle(secondaryTone).copyWith(
                            color: secondaryTone == ItemRowDateTone.plain
                                ? scheme.onSurfaceVariant
                                : null,
                          ),
                          tooltip: secondaryText,
                        ),
                ),
              ),
            if (showTime)
              column(
                48,
                unsetEstimate
                    ? Tooltip(
                        message: l10n.itemRowNoEstimate,
                        child: Text(
                          '—',
                          key: const Key('item-row-no-estimate'),
                          textAlign: TextAlign.end,
                          style: columnStyle(ItemRowDateTone.plain).copyWith(
                            color: scheme.onSurfaceVariant.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                      )
                    : estimate == null
                    ? const SizedBox.shrink()
                    : columnText(
                        localizedDurationCompact(estimate, l10n),
                        columnStyle(ItemRowDateTone.plain),
                        tooltip: localizedDurationSpoken(estimate, l10n),
                      ),
              ),
            if (showEnergy)
              column(
                22,
                energy == null
                    ? const SizedBox.shrink()
                    : Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: EnergyBars(energy: energy),
                      ),
              ),
            if (showDue)
              column(
                dueWidth,
                dueLabel != null
                    ? columnText(
                        dueLabel.text,
                        columnStyle(dueLabel.tone),
                        tooltip: dueLabel.tooltip,
                      )
                    : !dueInColumn
                    ? const SizedBox.shrink()
                    : columnText(
                        itemRowDay(due, now, l10n),
                        columnStyle(itemRowDateTone(item, due, now)),
                        tooltip: localizedDueChipLabel(
                          due,
                          now,
                          l10n,
                          dateOnly: item.dueIsDate,
                          deadline: item.status == ItemStatus.nextAction,
                          use24h: use24HourOf(context),
                        ),
                      ),
              ),
            const SizedBox(width: 4),
            if (hasMenu)
              Visibility(
                visible: _hovered || _focused || highlighted,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                // Not a Tab stop: the menu key and Shift+F10 open it from the
                // row.
                child: ExcludeFocus(
                  child: PopupMenuButton<VoidCallback>(
                    icon: const Icon(Icons.more_horiz, size: 18),
                    tooltip:
                        '${MaterialLocalizations.of(context).showMenuTooltip} · $actionTitle',
                    requestFocus: true,
                    // Below the button, so the menu never covers its row.
                    position: PopupMenuPosition.under,
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(28),
                      maximumSize: const Size.square(28),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    padding: EdgeInsets.zero,
                    itemBuilder: (_) => menuItems,
                    onSelected: (action) => action(),
                  ),
                ),
              )
            else
              const SizedBox(width: 28),
          ],
        );
      },
    );

    final startSelection = widget.onStartSelection;
    VoidCallback? open = !widget.selectionMode && startSelection != null
        ? () => isCommandModifierPressed(platform)
              ? startSelection()
              : widget.onTap?.call()
        : widget.onTap;
    if (selection != null) {
      final single = open;
      open = () => _tapInBatch(selection, platform, single);
    }
    final background = highlighted || (widget.selectionMode && widget.selected)
        ? scheme.secondaryContainer
        : Colors.transparent;
    const radius = BorderRadius.all(Radius.circular(7));
    final line = InkWell(
      focusNode: widget.focusNode,
      borderRadius: radius,
      onTap: widget.selectionMode ? widget.onToggleSelected : open,
      onHover: (hovered) => setState(() => _hovered = hovered),
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: itemRowHeight * scale),
        child: Padding(
          // With a second line the row is taller than its minimum: 35px.
          padding: EdgeInsets.symmetric(
            horizontal: 4,
            vertical: detailsBelow && secondaryText.isNotEmpty ? 2 : 1,
          ),
          child: row,
        ),
      ),
    );
    Widget body = Material(
      color: background,
      borderRadius: radius,
      child: !checklistOpen
          ? line
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                line,
                Padding(
                  // Under the title.
                  padding: const EdgeInsetsDirectional.fromSTEB(34, 0, 34, 6),
                  child: ChecklistInline(
                    itemId: item.id,
                    onComplete: canComplete ? widget.onComplete : null,
                  ),
                ),
              ],
            ),
    );
    if (widget.projectStep == ProjectStepState.queued) {
      body = Opacity(opacity: 0.65, child: body);
    }
    if (widget.selectionMode) {
      return Semantics(
        label: l10n.selectItem(actionTitle),
        selected: widget.selected,
        button: true,
        child: body,
      );
    }
    if (hasMenu) {
      body = DesktopItemActions(
        menuItems: () => _menuItems(
          context,
          l10n,
          platform,
          canStar: canStar,
          focusedToday: focusedToday,
          checklistOpen: canOpenChecklist ? checklistOpen : null,
        ),
        onComplete: widget.onComplete,
        onDelete: widget.onDelete,
        child: body,
      );
    }
    return highlighted ? Semantics(selected: true, child: body) : body;
  }

  List<PopupMenuEntry<VoidCallback>> _menuItems(
    BuildContext context,
    AppLocalizations l10n,
    TargetPlatform platform, {
    required bool canStar,
    required bool focusedToday,

    /// Null without a checklist to open.
    required bool? checklistOpen,
  }) {
    final projectId = widget.showProject ? item.projectId : null;
    final onTap = widget.onTap;
    final onComplete = widget.onComplete;
    final onToggleFocus = widget.onToggleFocus;
    final onMove = widget.onMoveToProject;
    final onSelect = widget.onStartSelection;
    final onDelete = widget.onDelete;
    // Groups, with a separator between them: the item's own actions, where it
    // goes, and Trash.
    final groups = <List<PopupMenuEntry<VoidCallback>>>[
      [
        if (onTap != null)
          AppMenuItem(
            value: onTap,
            child: Text(widget.tapLabel ?? l10n.editTitle),
          ),
        if (onComplete != null)
          AppMenuItem(
            value: onComplete,
            child: ItemMenuLabel(
              l10n.markComplete,
              shortcut: completeItemShortcut(platform),
            ),
          ),
        if (canStar && onToggleFocus != null)
          AppMenuItem(
            value: onToggleFocus,
            child: Text(
              focusedToday ? l10n.focusRemoveTooltip : l10n.focusAddTooltip,
            ),
          ),
        if (checklistOpen != null)
          AppMenuItem(
            value: () => toggleChecklist(ref, item.id),
            child: Text(
              checklistOpen ? l10n.checklistHide : l10n.checklistShow,
            ),
          ),
      ],
      [
        if (onMove != null)
          AppMenuItem(value: onMove, child: Text(l10n.projectPickerTitle)),
        if (projectId != null && projectId.isNotEmpty)
          AppMenuItem(
            value: () => context.push('/project/$projectId'),
            child: Text(l10n.itemRowOpenProject),
          ),
        for (final action in widget.actions)
          AppMenuItem(value: action.onSelected, child: Text(action.label)),
        if (onSelect != null)
          AppMenuItem(value: onSelect, child: Text(l10n.select)),
      ],
      [
        if (onDelete != null)
          AppMenuItem(
            value: onDelete,
            child: ItemMenuLabel(
              l10n.trash,
              shortcut: trashItemShortcuts(platform).first,
            ),
          ),
      ],
    ].where((group) => group.isNotEmpty).toList();
    return [
      for (var i = 0; i < groups.length; i++) ...[
        if (i > 0) AppMenuDivider(),
        ...groups[i],
      ],
    ];
  }

  /// Small markers after the title for what has no column: the Today star,
  /// the step state, two minutes, priority, repeat, start date, waiting on,
  /// notes, tags and attachments. Each says what it is in its tooltip.
  List<Widget> _markers(
    BuildContext context,
    AppLocalizations l10n,
    DateTime now, {
    required bool canStar,
    required bool focusedToday,
    required bool showWaitingOn,
    required String actionTitle,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    Widget marker(IconData icon, String tooltip, {Color? color}) =>
        _RowMarker(icon: icon, tooltip: tooltip, color: color ?? muted);
    final out = <Widget>[];
    if (canStar && (focusedToday || _hovered || _focused)) {
      out.add(
        SizedBox.square(
          dimension: _RowMarker.extent,
          child: ExcludeFocus(
            child: FocusStar(
              title: actionTitle,
              focused: focusedToday,
              onToggle: widget.onToggleFocus!,
              starSize: 15,
              tapTarget: _RowMarker.extent,
            ),
          ),
        ),
      );
    }
    switch (widget.secondaryBadge == null ? widget.projectStep : null) {
      case ProjectStepState.current:
        out.add(
          marker(
            Icons.play_arrow_rounded,
            l10n.projectStepNext,
            color: scheme.primary,
          ),
        );
      case ProjectStepState.queued:
        out.add(marker(Icons.hourglass_empty_rounded, l10n.projectStepQueued));
      case null:
        break;
    }
    if (item.isTwoMin) {
      out.add(
        marker(
          Icons.bolt_rounded,
          l10n.minutesShort(2),
          color: scheme.tertiary,
        ),
      );
    }
    final priority = item.priority;
    if (widget.showPriority && priority != null) {
      out.add(
        marker(
          priority.icon,
          l10n.priorityLabel(priority.localizedLabel(l10n)),
          color: scheme.primary,
        ),
      );
    }
    if (item.recurrence != null) {
      out.add(marker(Icons.repeat, item.localizedRecurrenceSummary(l10n)));
    }
    final defer = item.deferUntil;
    if (defer != null && defer.isAfter(now)) {
      out.add(
        marker(
          Icons.schedule_send_outlined,
          l10n.startsOnDate(
            localizedDeferLabel(
              defer,
              l10n,
              now: now,
              alwaysShowTime: !item.deferIsDate,
              use24h: use24HourOf(context),
            ),
          ),
        ),
      );
    }
    final waitingOn = item.waitingOn?.trim() ?? '';
    if (showWaitingOn && waitingOn.isNotEmpty) {
      out.add(
        marker(
          Icons.hourglass_top,
          l10n.waitingOnPerson(waitingOn),
          color: context.gtd.waiting,
        ),
      );
    }
    final notes = item.notes?.trim() ?? '';
    if (notes.isNotEmpty) {
      // A page, fainter than the other markers: the ≡ "notes" icon read
      // like the energy bars from across the row.
      out.add(
        _RowMarker(
          key: const Key('item-row-notes'),
          icon: Icons.sticky_note_2_outlined,
          tooltip: notes.length > 280 ? '${notes.substring(0, 280)}…' : notes,
          color: muted.withValues(alpha: 0.6),
          size: 13,
        ),
      );
    }
    // Selected as one string (a fresh List is never ==), so only a change to
    // this row's tags rebuilds it.
    final tagIds = ref
        .watch(
          itemTagIdsProvider.select(
            (map) => map.valueOrNull?[item.id]?.join('\u0000'),
          ),
        )
        ?.split('\u0000');
    if (tagIds != null && tagIds.isNotEmpty && tagIds.first.isNotEmpty) {
      final names = [
        for (final tag in ref.watch(tagsProvider).valueOrNull ?? const <Tag>[])
          if (tag.id != widget.hiddenTagId && tagIds.contains(tag.id)) tag.name,
      ];
      if (names.isNotEmpty) {
        out.add(marker(Icons.sell_outlined, names.join(', ')));
      }
    }
    final attachments = ref.watch(
      attachmentSummariesProvider.select((m) {
        final a = m.valueOrNull?[item.id];
        return a == null
            ? null
            : (images: a.images, audio: a.audio, files: a.files);
      }),
    );
    if (attachments != null &&
        attachments.images + attachments.audio + attachments.files > 0) {
      out.add(
        marker(
          Icons.attach_file,
          [
            if (attachments.images > 0)
              l10n.attachmentPhotoCount(attachments.images),
            if (attachments.audio > 0)
              l10n.attachmentAudioCount(attachments.audio),
            if (attachments.files > 0)
              l10n.attachmentFileCount(attachments.files),
          ].join(', '),
        ),
      );
    }
    return out;
  }
}

/// The title, cut to one line, with the row's markers after it. The markers
/// keep their natural width up to 45% of the space; the title takes the rest.
class _TitleWithMarkers extends StatelessWidget {
  const _TitleWithMarkers({
    required this.title,
    required this.markers,
    required this.style,
    this.details,
    this.pill,
    this.reference = false,
    this.enableLinks = true,
  });

  final String title;

  /// A muted second line under the title: the project and @context.
  final String? details;

  /// The checklist's count, right after the title; it is never cut off.
  final Widget? pill;
  final List<Widget> markers;
  final TextStyle style;

  /// A Reference title can be a link, which opens on a click.
  final bool reference;
  final bool enableLinks;

  @override
  Widget build(BuildContext context) {
    final details = this.details;
    final line = _line(context);
    if (details == null) return line;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        line,
        Text(
          details,
          key: const Key('item-row-details'),
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            height: 1.25,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _line(BuildContext context) {
    final text = reference
        ? ReferenceTitle(
            title,
            style: style,
            enableLinks: enableLinks,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          )
        : Text(
            title,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: style,
          );
    final pill = this.pill;
    if (markers.isEmpty && pill == null) return text;
    return LayoutBuilder(
      builder: (context, constraints) {
        final natural = markers.isEmpty
            ? 0.0
            : markers.length * _RowMarker.extent + 4;
        final width = math.min(natural, constraints.maxWidth * .45);
        return Row(
          children: [
            Flexible(child: text),
            if (pill != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 6),
                child: pill,
              ),
            SizedBox(
              width: width,
              height: _RowMarker.extent,
              child: ClipRect(
                child: OverflowBox(
                  alignment: AlignmentDirectional.centerStart,
                  maxWidth: natural,
                  child: Row(children: [const SizedBox(width: 4), ...markers]),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RowMarker extends StatelessWidget {
  const _RowMarker({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.color,
    this.size = 14,
  });

  static const extent = 20.0;

  final IconData icon;
  final String tooltip;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: SizedBox.square(
      dimension: extent,
      child: Icon(icon, size: size, color: color),
    ),
  );
}

/// Energy as three small bars, filled up to the item's level.
class EnergyBars extends StatelessWidget {
  const EnergyBars({required this.energy, super.key});

  final Energy energy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final level = switch (energy) {
      Energy.low => 1,
      Energy.medium => 2,
      Energy.high => 3,
    };
    final label = l10n.itemEnergyLabel(energy.localizedLabel(l10n));
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        label: label,
        child: SizedBox(
          height: 12,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, height) in const [5.0, 8.0, 11.0].indexed) ...[
                if (i > 0) const SizedBox(width: 2),
                Container(
                  width: 3,
                  height: height,
                  decoration: BoxDecoration(
                    // The unlit bars must show on the selected row too.
                    color: i < level
                        ? scheme.onSurfaceVariant
                        : scheme.onSurfaceVariant.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

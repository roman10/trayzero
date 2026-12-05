import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/theme.dart';
import '../../application/providers.dart';
import '../../application/current_time.dart';
import '../../core/due_status.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/project_sequence.dart';
import '../../domain/today_focus.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../settings/settings_controller.dart';
import 'complete_circle.dart';
import 'focus_star.dart';
import 'item_card_appearance.dart';
import 'item_metadata_label.dart';
import 'keyboard_shortcut_actions.dart';
import 'localized_dates.dart';
import 'localized_due_label.dart';
import 'localized_entity_labels.dart';
import 'localized_recurrence.dart';
import 'notes_text.dart';
import 'project_display_labels.dart';

const _cardPadding = ItemCardAppearance.padding;
const _cardBorderWidth = ItemCardAppearance.borderWidth;

/// Distance from the card's outer edge to its content.
const _cardInset = _cardPadding + _cardBorderWidth;

/// Space between the completion circle and the title.
const _circleGap = 10.0;

/// How far [CompleteCircle]'s touch target extends past the visible ring.
const _circleOverhang =
    (CompleteCircle.targetSize - CompleteCircle.diameter) / 2;

/// Tag chips shown before the rest collapse into "+N".
const _maxTagChips = 2;

/// How far [FocusStar]'s touch target extends past the visible star.
const _starOverhang = (FocusStar.targetSize - FocusStar.iconSize) / 2;

class ItemCard extends ConsumerWidget {
  const ItemCard({
    required this.item,
    this.onTap,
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
    this.focusNode,
    super.key,
  });

  final Item item;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;
  final VoidCallback? onDelete;
  final VoidCallback? onMoveToProject;
  final bool showPriority;
  final bool showContext;

  /// Whether to show the Item's Project as a chip that opens the Project.
  /// Off on the Project's own screen, which already implies it.
  final bool showProject;
  final String? areaQualifier;

  /// When true the card shows a leading selection indicator, taps toggle
  /// selection instead of opening the item, and the swipe actions are
  /// suppressed so bulk triage and per-item gestures never fight each other.
  final bool selectionMode;

  /// Current editor selection, independent of bulk-selection controls.
  final bool highlighted;
  final bool selected;
  final VoidCallback? onToggleSelected;
  final VoidCallback? onStartSelection;

  /// When set, the card shows a Today star (ADR 0007), filled while the Item
  /// is focused today. Hidden for Items that cannot be focused and while
  /// Today is turned off in settings.
  final VoidCallback? onToggleFocus;

  /// A tag the surrounding screen already implies (the person on their own
  /// Agenda), left off the card's tag chips.
  final String? hiddenTagId;

  /// The Item's place in a sequential Project, labelled on the card. A
  /// queued step is also muted: it is not available in Do yet.
  final ProjectStepState? projectStep;

  /// Name of the Reference section the Item is filed in, for screens that
  /// mix Reference with other statuses (Search).
  final String? referenceSection;

  /// Focus for the card's tap target, so a list can move keyboard focus
  /// between cards (desktop Search).
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(currentTimeProvider);
    final contexts = ref.watch(contextsProvider).valueOrNull ?? const [];
    final GtdContext? ctx = item.contextId == null
        ? null
        : contexts.cast<GtdContext?>().firstWhere(
            (c) => c?.id == item.contextId,
            orElse: () => null,
          );
    final summary = ref
        .watch(attachmentSummariesProvider)
        .valueOrNull?[item.id];
    final projectId = item.projectId;
    final projectLabel = projectId == null || projectId.isEmpty || !showProject
        ? null
        : ref.watch(
            projectDisplayLabelsProvider(
              l10n,
            ).select((labels) => labels[projectId]),
          );
    // A step's section reads as part of its Project, hidden until used and
    // like the editor's Section row not offered for Reference (ADR 0015).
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
    final actionTitle = [
      item.title,
      if (projectLabel?.qualified == true) projectLabel!.text,
      ?areaQualifier,
    ].join(' · ');
    final tags = _tagsOf(
      ref.watch(itemTagIdsProvider).valueOrNull?[item.id],
      ref.watch(tagsProvider).valueOrNull ?? const [],
    );

    final canComplete = !selectionMode && onComplete != null;
    // The Today star is part of the opt-in Today layer (ADR 0007).
    final canStar =
        !selectionMode &&
        onToggleFocus != null &&
        ref.watch(todayEnabledProvider) &&
        canFocus(item);
    final desktop = isDesktop;
    final hasMenu =
        desktop &&
        !selectionMode &&
        (onComplete != null ||
            onDelete != null ||
            onMoveToProject != null ||
            onStartSelection != null);
    const menuWidth = 42.0;
    final platform = Theme.of(context).platform;
    List<PopupMenuEntry<VoidCallback>> menuItems() => [
      if (onTap != null)
        PopupMenuItem(value: onTap, child: Text(l10n.editTitle)),
      if (onComplete != null)
        PopupMenuItem(
          value: onComplete,
          child: _MenuLabel(
            l10n.markComplete,
            shortcut: completeItemShortcut(platform),
          ),
        ),
      if (onMoveToProject != null)
        PopupMenuItem(
          value: onMoveToProject,
          child: Text(l10n.projectPickerTitle),
        ),
      if (onStartSelection != null)
        PopupMenuItem(value: onStartSelection, child: Text(l10n.select)),
      if (onDelete != null)
        PopupMenuItem(
          value: onDelete,
          child: _MenuLabel(
            l10n.trash,
            shortcut: trashItemShortcuts(platform).first,
          ),
        ),
    ];

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (selectionMode)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Icon(
                  selected ? Icons.check_circle : Icons.radio_button_unchecked,
                  size: 22,
                  color: selected ? scheme.primary : scheme.outline,
                ),
              ),
            // Reserves the circle's footprint; the circle itself is drawn
            // by the overlay below so its touch target can exceed it.
            if (canComplete)
              const SizedBox(
                width: CompleteCircle.diameter + _circleGap,
                height: CompleteCircle.diameter,
              ),
            Expanded(
              child: item.status == ItemStatus.reference
                  ? ReferenceTitle(
                      item.title,
                      style: ItemCardAppearance.titleStyle,
                      enableLinks: !selectionMode,
                    )
                  : Text(item.title, style: ItemCardAppearance.titleStyle),
            ),
            if (item.isTwoMin)
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: scheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  l10n.minutesShort(2),
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onTertiaryContainer,
                  ),
                ),
              ),
            // Reserves the star's footprint; drawn by the overlay below.
            if (canStar)
              const SizedBox(
                width: _circleGap + FocusStar.iconSize,
                height: FocusStar.iconSize,
              ),
            if (hasMenu) const SizedBox(width: menuWidth),
          ],
        ),
        if (item.notes != null && item.notes!.isNotEmpty) ...[
          const SizedBox(height: 6),
          NotesText(
            text: item.notes!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            baseStyle: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final meta = _metaItems(
              context,
              ctx,
              projectLabel?.text,
              sectionTitle,
              scheme,
              constraints.maxWidth,
              now,
              summary,
              tags,
            );
            if (meta.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(spacing: 6, runSpacing: 6, children: meta),
            );
          },
        ),
      ],
    );
    final decoration = ItemCardAppearance.decoration(
      scheme,
      highlighted: (selectionMode && selected) || highlighted,
    );
    // Desktop: ⌘-click (Ctrl-click) starts selecting with this card, the
    // pointer counterpart of the phone's long-press.
    final startSelection = onStartSelection;
    final VoidCallback? open =
        desktop && !selectionMode && startSelection != null
        ? () => isCommandModifierPressed(platform)
              ? startSelection()
              : onTap?.call()
        : onTap;
    final body = InkWell(
      focusNode: focusNode,
      onTap: selectionMode ? onToggleSelected : open,
      borderRadius: ItemCardAppearance.radius,
      child: desktop
          ? Ink(
              padding: const EdgeInsets.all(_cardPadding),
              decoration: decoration,
              child: content,
            )
          : Container(
              padding: const EdgeInsets.all(_cardPadding),
              decoration: decoration,
              child: content,
            ),
    );

    // The circle is an overlay rather than part of the title row: a widget
    // can't receive taps outside its parent's bounds, and the touch target
    // (48dp) is bigger than the row's slot for the ring.
    final layered = !canComplete && !canStar && !hasMenu
        ? body
        : Stack(
            children: [
              body,
              if (canComplete)
                Positioned(
                  left: _cardInset - _circleOverhang,
                  top: _cardInset - _circleOverhang,
                  child: CompleteCircle(
                    key: ValueKey(item.id),
                    title: actionTitle,
                    onComplete: onComplete!,
                  ),
                ),
              if (canStar)
                Positioned(
                  right: _cardInset - _starOverhang + (hasMenu ? menuWidth : 0),
                  top: _cardInset - _starOverhang,
                  child: FocusStar(
                    title: actionTitle,
                    focused: isFocusedToday(item, now),
                    onToggle: onToggleFocus!,
                  ),
                ),
              if (hasMenu)
                PositionedDirectional(
                  end: _cardInset - 6,
                  top: _cardInset - 6,
                  child: PopupMenuButton<VoidCallback>(
                    icon: const Icon(Icons.more_horiz, size: 20),
                    tooltip:
                        '${MaterialLocalizations.of(context).showMenuTooltip} · $actionTitle',
                    requestFocus: true,
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(36),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    padding: EdgeInsets.zero,
                    itemBuilder: (_) => menuItems(),
                    onSelected: (action) => action(),
                  ),
                ),
            ],
          );
    final surface = desktop
        ? Material(
            type: MaterialType.transparency,
            borderRadius: ItemCardAppearance.radius,
            clipBehavior: Clip.antiAlias,
            child: layered,
          )
        : layered;
    final card = projectStep == ProjectStepState.queued
        ? Opacity(opacity: 0.65, child: surface)
        : surface;

    if (selectionMode) {
      return Semantics(
        label: l10n.selectItem(actionTitle),
        selected: selected,
        button: true,
        child: card,
      );
    }

    if (desktop) {
      final actions = hasMenu
          ? _DesktopItemActions(
              menuItems: menuItems,
              onComplete: onComplete,
              onDelete: onDelete,
              child: card,
            )
          : card;
      return highlighted ? Semantics(selected: true, child: actions) : actions;
    }

    if (onComplete == null && onDelete == null && onMoveToProject == null) {
      return highlighted ? Semantics(selected: true, child: card) : card;
    }

    return Slidable(
      key: ValueKey(item.id),
      startActionPane: onMoveToProject == null
          ? null
          : ActionPane(
              motion: const DrawerMotion(),
              extentRatio: 0.3,
              children: [
                SlidableAction(
                  onPressed: (_) => onMoveToProject!(),
                  backgroundColor: scheme.secondary,
                  foregroundColor: scheme.onSecondary,
                  icon: Icons.folder_outlined,
                  label: l10n.project,
                ),
              ],
            ),
      endActionPane: onComplete == null && onDelete == null
          ? null
          : ActionPane(
              motion: const DrawerMotion(),
              extentRatio: onDelete == null ? 0.25 : 0.5,
              children: [
                if (onComplete != null)
                  SlidableAction(
                    onPressed: (_) => onComplete!(),
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    icon: Icons.check,
                    label: l10n.done,
                  ),
                if (onDelete != null)
                  SlidableAction(
                    onPressed: (_) => onDelete!(),
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                    icon: Icons.delete,
                    label: l10n.delete,
                  ),
              ],
            ),
      child: card,
    );
  }

  List<Widget> _metaItems(
    BuildContext context,
    GtdContext? ctx,
    String? projectLabel,
    String? sectionTitle,
    ColorScheme scheme,
    double maxWidth,
    DateTime now,
    AttachmentSummary? attachments,
    List<Tag> tags,
  ) {
    final out = <Widget>[];
    final l10n = AppLocalizations.of(context);
    if (projectStep case final step?) {
      out.add(
        _chip(
          context,
          switch (step) {
            ProjectStepState.current => l10n.projectStepNext,
            ProjectStepState.queued => l10n.projectStepQueued,
          },
          step == ProjectStepState.current
              ? scheme.primary
              : scheme.onSurfaceVariant,
          icon: step == ProjectStepState.current
              ? Icons.play_arrow_rounded
              : Icons.hourglass_empty_rounded,
          maxWidth: maxWidth,
        ),
      );
    }
    if (showContext && ctx != null) {
      out.add(
        _chip(
          context,
          ctx.name,
          Color(ctx.color).onSurfaceOf(scheme.brightness),
          maxWidth: maxWidth,
        ),
      );
    }
    if (referenceSection case final section?) {
      out.add(
        _chip(
          context,
          section,
          scheme.onSurfaceVariant,
          icon: Icons.folder_outlined,
          maxWidth: maxWidth,
        ),
      );
    }
    if (projectLabel != null) {
      final projectId = item.projectId!;
      out.add(
        _chip(
          context,
          projectLabel,
          scheme.primary,
          icon: Icons.folder,
          // Project titles are free-form and can be long; give them two lines
          // before ellipsizing, with the full name in the tooltip. With a
          // section the label keeps to one line. A tap opens the Project.
          maxLines: 2,
          suffix: sectionTitle,
          maxWidth: maxWidth,
          onTap: () => context.push('/project/$projectId'),
        ),
      );
    }
    if (areaQualifier case final area?) {
      out.add(
        _chip(
          context,
          area,
          scheme.secondary,
          icon: Icons.layers_outlined,
          maxLines: 2,
          maxWidth: maxWidth,
        ),
      );
    }
    if (showPriority && item.priority != null) {
      out.add(
        Text(
          l10n.priorityLabel(item.priority!.localizedLabel(l10n)),
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      );
    }
    if (item.energy != null) {
      out.add(
        _chip(
          context,
          l10n.itemEnergyLabel(item.energy!.localizedLabel(l10n)),
          scheme.tertiary,
          maxWidth: maxWidth,
          icon: switch (item.energy!) {
            Energy.low => Icons.battery_2_bar,
            Energy.medium => Icons.battery_4_bar,
            Energy.high => Icons.battery_full,
          },
        ),
      );
    }
    if (item.timeEstimateMinutes != null) {
      out.add(
        _chip(
          context,
          l10n.minutesShort(item.timeEstimateMinutes!),
          scheme.secondary,
          icon: Icons.schedule,
          maxWidth: maxWidth,
        ),
      );
    }
    if (item.dueAt != null && item.status == ItemStatus.done) {
      // Finished work is never late: a plain date, with the same quiet tint
      // as the other metadata chips, so red keeps meaning "needs attention".
      out.add(
        _chip(
          context,
          _shortDate(item.dueAt!, now, l10n),
          scheme.onSurfaceVariant,
          icon: Icons.event_available,
          maxWidth: maxWidth,
        ),
      );
    } else if (item.dueAt != null) {
      final overdue = dueStatusOf(item.dueAt!, now).phase == DuePhase.overdue;
      out.add(
        _chip(
          context,
          localizedDueChipLabel(
            item.dueAt!,
            now,
            l10n,
            deadline: item.status == ItemStatus.nextAction,
          ),
          scheme.error,
          icon: overdue ? Icons.event_busy : Icons.event,
          maxWidth: maxWidth,
          filled: overdue,
        ),
      );
    }
    final defer = item.deferUntil;
    if (defer != null && defer.isAfter(now)) {
      out.add(
        _chip(
          context,
          l10n.startsOnDate(_shortDate(defer, now, l10n)),
          scheme.secondary,
          icon: Icons.schedule_send_outlined,
          maxWidth: maxWidth,
        ),
      );
    }
    if (item.recurrence != null) {
      // Sits next to the due/defer chip it is anchored to. The chip stays
      // terse (cadence word only); a tap surfaces the full pattern, weekday
      // and monthly qualifiers included, without crowding the row.
      final rule = item.recurrenceRule!;
      out.add(
        _chip(
          context,
          rule.localizedShortLabel(l10n),
          scheme.primary,
          icon: Icons.repeat,
          maxWidth: maxWidth,
          onTap: () {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(item.localizedRecurrenceSummary(l10n))),
              );
          },
        ),
      );
    }
    if (item.waitingOn != null && item.waitingOn!.isNotEmpty) {
      out.add(
        _chip(
          context,
          l10n.waitingOnPerson(item.waitingOn!),
          context.gtd.waiting,
          icon: Icons.hourglass_top,
          maxWidth: maxWidth,
        ),
      );
    }
    // At most two tag chips and a "+N": tags label, they don't dominate.
    for (final tag in tags.take(_maxTagChips)) {
      out.add(
        Semantics(
          label: tag.isPerson
              ? l10n.personChipSemantics(tag.name)
              : l10n.tagChipSemantics(tag.name),
          excludeSemantics: true,
          child: _chip(
            context,
            tag.name,
            scheme.onSurfaceVariant,
            icon: tag.isPerson ? Icons.person_outline : Icons.sell_outlined,
            maxWidth: maxWidth,
          ),
        ),
      );
    }
    if (tags.length > _maxTagChips) {
      final rest = tags.skip(_maxTagChips).map((t) => t.name).join(', ');
      out.add(
        Semantics(
          label: l10n.moreTags(tags.length - _maxTagChips),
          excludeSemantics: true,
          child: _chip(
            context,
            '+${tags.length - _maxTagChips}',
            scheme.onSurfaceVariant,
            maxWidth: maxWidth,
            onTap: () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(rest)));
            },
          ),
        ),
      );
    }
    if (attachments != null && !attachments.isEmpty) {
      void add(int count, IconData icon, String semantic) {
        if (count == 0) return;
        out.add(
          Semantics(
            label: semantic,
            child: _chip(
              context,
              '$count',
              scheme.secondary,
              icon: icon,
              maxWidth: maxWidth,
            ),
          ),
        );
      }

      add(
        attachments.images,
        Icons.image_outlined,
        l10n.attachmentPhotoCount(attachments.images),
      );
      add(
        attachments.audio,
        Icons.mic_none,
        l10n.attachmentAudioCount(attachments.audio),
      );
      add(
        attachments.files,
        Icons.attach_file,
        l10n.attachmentFileCount(attachments.files),
      );
    }
    return out;
  }

  /// The Item's tags, alphabetical, without [hiddenTagId].
  List<Tag> _tagsOf(List<String>? ids, List<Tag> all) {
    if (ids == null || ids.isEmpty) return const [];
    return [
      for (final t in all)
        if (t.id != hiddenTagId && ids.contains(t.id)) t,
    ];
  }

  /// A terse future date: "Fri, Oct 30", with the time when one was set.
  static String _shortDate(DateTime at, DateTime now, AppLocalizations l10n) {
    final format = at.year == now.year
        ? DateFormat.MMMEd(l10n.dateLocaleName)
        : DateFormat.yMMMEd(l10n.dateLocaleName);
    final hasTime = at.hour != 0 || at.minute != 0;
    return (hasTime ? format.add_jm() : format).format(at);
  }

  Widget _chip(
    BuildContext context,
    String text,
    Color color, {
    IconData? icon,
    int maxLines = 1,
    String? suffix,
    required double maxWidth,
    VoidCallback? onTap,
    bool filled = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final backdrop = (selectionMode && selected) || highlighted
        ? scheme.primaryContainer
        : scheme.surfaceContainerLow;
    final fill = filled ? color : color.withValues(alpha: 0.12);
    final background = Color.alphaBlend(fill, backdrop);
    final fg = filled
        ? background.contrastingForeground
        : color.foregroundOn(background);
    final chip = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(20),
        ),
        child: ItemMetadataLabel(
          text: text,
          icon: icon,
          maxLines: maxLines,
          suffix: suffix,
          style: TextStyle(
            fontSize: 11.5,
            color: fg,
            fontWeight: filled ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );

    // In selection mode a tap anywhere on the card toggles its selection.
    if (onTap == null || selectionMode) return chip;
    return Semantics(
      button: true,
      child: Tooltip(
        message: ItemMetadataLabel.joined(text, suffix),
        child: GestureDetector(onTap: onTap, child: chip),
      ),
    );
  }
}

/// A desktop menu entry with its keyboard shortcut trailing the label.
class _MenuLabel extends StatelessWidget {
  const _MenuLabel(this.label, {required this.shortcut});

  final String label;
  final SingleActivator shortcut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 24),
        Text(
          shortcutLabel(shortcut),
          textDirection: TextDirection.ltr,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _DesktopItemActions extends StatelessWidget {
  const _DesktopItemActions({
    required this.menuItems,
    required this.onComplete,
    required this.onDelete,
    required this.child,
  });

  final List<PopupMenuEntry<VoidCallback>> Function() menuItems;

  /// The same handlers the menu offers, bound to ⌘↩ and ⌘⌫ while the card
  /// (or a control inside it) has focus.
  final VoidCallback? onComplete;
  final VoidCallback? onDelete;
  final Widget child;

  Future<void> _open(BuildContext context, Offset? pointer) async {
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final card = context.findRenderObject()! as RenderBox;
    final target = pointer == null
        ? card.localToGlobal(card.size.topRight(Offset.zero), ancestor: overlay)
        : overlay.globalToLocal(pointer);
    final action = await showMenu<VoidCallback>(
      context: context,
      requestFocus: true,
      position: RelativeRect.fromSize(target & Size.zero, overlay.size),
      items: menuItems(),
    );
    if (context.mounted) action?.call();
  }

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    final complete = onComplete;
    final delete = onDelete;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.contextMenu): () =>
            _open(context, null),
        const SingleActivator(LogicalKeyboardKey.f10, shift: true): () =>
            _open(context, null),
        completeItemShortcut(platform): ?complete,
        if (delete != null)
          for (final shortcut in trashItemShortcuts(platform)) shortcut: delete,
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onSecondaryTapUp: (event) => _open(context, event.globalPosition),
        child: child,
      ),
    );
  }
}

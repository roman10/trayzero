import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/desktop_menu.dart';
import '../common/item_row.dart' show ItemRowLayout;
import '../common/localized_duration.dart';
import '../common/tag_picker.dart';
import '../settings/settings_controller.dart';
import 'engage_controller.dart';

// Do's pages (Next actions and Today) on desktop beside the sidebar: the
// pieces of their compact header (the mock's `horizon()` and `.fbar`), the
// Calendar group's header, and the column they share with the list.

/// The widest Do's header and rows grow beside the desktop sidebar, at 1x
/// text: past it a row's columns would drift far from its title. The column
/// stays left-aligned with the list; the window's spare width stays empty.
const doListMaxWidth = 880.0;

/// Where a Do header's content starts: in line with the list's group
/// headers and its rows' completion rings.
const doHeaderStart = 18.0;

/// Where it ends: in line with the rows' menu buttons.
const doHeaderEnd = 12.0;

/// The list's own side padding (rows add 4 more inside).
const doListSidePadding = 8.0;

/// Height of the filter bar (and the plan bar) at 1x text.
const doBarHeight = 40.0;

double _textScale(BuildContext context) =>
    math.max(1.0, MediaQuery.textScalerOf(context).scale(14) / 14);

/// The column of a Do page beside the desktop sidebar: [available] wide,
/// with its content [content] wide at the start.
@immutable
class DoColumn {
  const DoColumn(this.available, this.content);

  /// [doListMaxWidth] grows with the text size, as rows' columns do.
  factory DoColumn.of(BuildContext context, double available) => DoColumn(
    available,
    math.min(available, doListMaxWidth * _textScale(context)),
  );

  final double available;
  final double content;

  /// The empty width after the content on a wide window.
  double get trailing => available - content;

  /// [child] at the content's width, at the start of the column.
  Widget box(Widget child) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: SizedBox(width: content, child: child),
  );

  /// The list's padding: rows run the content's width.
  EdgeInsetsDirectional listPadding({double top = 0, double bottom = 0}) =>
      EdgeInsetsDirectional.fromSTEB(
        doListSidePadding,
        top,
        doListSidePadding + trailing,
        bottom,
      );
}

/// The widest the due column of Do's desktop rows grows to, at 1x text.
/// Past it a label is cut, and its tooltip has it whole.
const doDueColumnMaxWidth = 150.0;

/// The due column's width, at 1x text, for rows whose due labels are
/// [labels]: the widest of them as a row draws it (bold, 12), at least the
/// usual width ([ItemRowLayout.standardDueWidth]) and at most
/// [doDueColumnMaxWidth]. Measured at the current text size and language,
/// so "со вчерашнего дня" gets the room it needs and an English list keeps
/// the usual column.
double doDueColumnWidthFor(BuildContext context, Iterable<String> labels) {
  final measure = _Measure(context);
  var widest = 0.0;
  for (final label in labels) {
    if (label.isEmpty) continue;
    widest = math.max(widest, measure.text(label, _dueStyle));
  }
  // The row scales the column with the text; [widest] already is.
  final width = widest / _textScale(context) + 2;
  return width.clamp(ItemRowLayout.standardDueWidth, doDueColumnMaxWidth);
}

const _dueStyle = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w600,
  fontFeatures: [FontFeature.tabularFigures()],
);

/// Whether the Calendar group at the top of Do's desktop lists is open.
/// Remembered for the session, and shared by Next actions and Today.
final doCalendarGroupExpandedProvider = StateProvider<bool>((ref) => true);

/// The Due group's header in a dense Do list: "Due  4 · 3 late", the late
/// count in the error colour, and a chevron that folds the group away. The
/// only place the page says how many items are late.
class DoCalendarGroupHeader extends ConsumerWidget {
  const DoCalendarGroupHeader({
    super.key,
    required this.count,
    required this.late,
  });

  final int count;
  final int late;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final expanded = ref.watch(doCalendarGroupExpandedProvider);
    final muted = scheme.onSurfaceVariant;
    void toggle() =>
        ref.read(doCalendarGroupExpandedProvider.notifier).state = !expanded;
    final material = MaterialLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(2, 10, 2, 1),
      child: Semantics(
        header: true,
        button: true,
        expanded: expanded,
        onTapHint: expanded
            ? material.expandedIconTapHint
            : material.collapsedIconTapHint,
        child: InkWell(
          key: const Key('do-calendar-group'),
          borderRadius: BorderRadius.circular(6),
          onTap: toggle,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(0, 4, 8, 4),
            child: Row(
              children: [
                SizedBox(
                  width: 16,
                  child: Icon(
                    expanded
                        ? Icons.expand_more_rounded
                        : Icons.chevron_right_rounded,
                    size: 16,
                    color: muted,
                  ),
                ),
                const SizedBox(width: 2),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: l.doDueGroupTitle,
                          style: TextStyle(
                            color: context.gtd.calendar,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const TextSpan(text: '  '),
                        TextSpan(
                          text: '$count',
                          style: TextStyle(
                            color: muted,
                            fontWeight: FontWeight.w500,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (late > 0) ...[
                          TextSpan(
                            text: ' · ',
                            style: TextStyle(color: muted),
                          ),
                          TextSpan(
                            text: l.doDueGroupLate(late),
                            style: TextStyle(
                              color: scheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                    style: const TextStyle(fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Today's plan entry beside the desktop sidebar: one bar in place of the
/// phone's "Plan your day" card, with the carry-over count when there is
/// one and the Plan today button.
class TodayPlanBar extends StatelessWidget {
  const TodayPlanBar({super.key, required this.carryOverCount});

  final int carryOverCount;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: doBarHeight * _textScale(context)),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          doHeaderStart,
          6,
          doHeaderEnd,
          6,
        ),
        child: Row(
          key: const Key('today-plan-bar'),
          children: [
            Icon(Icons.star_outline_rounded, size: 17, color: scheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: l.todayPlanCardTitle,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    const TextSpan(text: '   '),
                    if (carryOverCount > 0)
                      TextSpan(
                        text: l.todayCarryOverLine(carryOverCount),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: scheme.primary,
                        ),
                      )
                    else
                      TextSpan(
                        text: l.todayPlanCardBody,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                  ],
                ),
                style: const TextStyle(fontSize: 13),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              style: FilledButton.styleFrom(
                visualDensity: VisualDensity.compact,
                minimumSize: const Size(0, 30),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              onPressed: () => context.push('/today/plan'),
              child: Text(l.todayPlanAction),
            ),
          ],
        ),
      ),
    );
  }
}

/// The filter bar under the day line on Next actions beside the desktop
/// sidebar (the mock's `.fbar`): one row of compact chips, left-aligned:
/// Context, Time, Energy and Area, each "Name  Choice ⌄" opening a menu,
/// then the tag menu, the sort, and Reset while any filter is set. While a
/// filter narrows the list, "4 of 6 shown" ends the bar, so a filtered list
/// is never mistaken for a short one.
///
/// The Context chip and the sidebar's context rows are one choice
/// ([EngageFilter.contextId]): picking either selects the other. The chips
/// wrap to a second row only when one row cannot hold them.
class EngageFilterBar extends ConsumerWidget {
  const EngageFilterBar({super.key, required this.onHighestFirst});

  /// Called after the sort switches to highest priority first.
  final VoidCallback onHighestFirst;

  static const _gap = 6.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final filter = ref.watch(effectiveEngageFilterProvider);
    final controller = ref.read(engageFilterProvider.notifier);
    final areas = ref.watch(areasProvider).valueOrNull ?? const <Area>[];
    final tags = ref.watch(tagsProvider).valueOrNull ?? const <Tag>[];
    final tag = ref.watch(engageFilterTagProvider);
    final mode = ref.watch(actionPriorityModeProvider);
    final contexts = ref.watch(contextsProvider).valueOrNull ?? const [];
    final chosenContext = contexts
        .where((c) => c.id == filter.contextId)
        .firstOrNull;
    final shown = ref.watch(filteredNextActionsProvider).valueOrNull?.length;
    final total = ref.watch(nextActionsProvider).valueOrNull?.length;

    // "Show what fits" owns the time limit while it is on: the chip shows
    // the window it fits, and no choice in its menu is checked.
    final fitting = filter.fitNextEvent;
    final fitMinutes = filter.fitMinutes;
    final maxTime = filter.maxTimeMinutes;
    final timeValue = fitting && fitMinutes != null
        ? '≤ ${localizedDurationCompact(fitMinutes, l)}'
        : maxTime != null
        ? '< ${localizedDurationCompact(maxTime, l)}'
        : l.filterTimeAny;
    final under = {
      5: l.filterUnder5m,
      15: l.filterUnder15m,
      30: l.filterUnder30m,
      60: l.filterUnder1h,
    };
    String energyName(Energy e) => switch (e) {
      Energy.low => l.energyLow,
      Energy.medium => l.energyMedium,
      Energy.high => l.energyHigh,
    };
    final area = areas.where((a) => a.id == filter.area?.id).firstOrNull;

    final chips = <Widget>[
      if (contexts.isNotEmpty)
        _BarChip<String?>(
          key: const Key('engage-bar-context'),
          label: l.contextSection,
          value: chosenContext == null
              ? l.filterContextAll
              : atContextName(chosenContext),
          tooltip: l.contextSection,
          active: chosenContext != null,
          entries: [
            (
              value: null,
              text: l.filterAllContexts,
              checked: chosenContext == null,
              key: null,
            ),
            for (final c in contexts)
              (
                value: c.id,
                text: atContextName(c),
                checked: c.id == chosenContext?.id,
                key: null,
              ),
          ],
          onPick: controller.setContext,
          onClear: chosenContext == null
              ? null
              : () => controller.setContext(null),
          clearTooltip: l.filterClearContext,
        ),
      _BarChip<int?>(
        key: const Key('engage-bar-time'),
        label: l.filterTime,
        value: timeValue,
        tooltip: l.filterTime,
        active: fitting || filter.maxTimeMinutes != null,
        entries: [
          (
            value: null,
            text: l.filterAnyTime,
            checked: !fitting && filter.maxTimeMinutes == null,
            key: const Key('engage-time-any'),
          ),
          for (final MapEntry(key: minutes, value: spoken) in under.entries)
            (
              value: minutes,
              text: spoken,
              checked: !fitting && filter.maxTimeMinutes == minutes,
              key: Key('engage-time-$minutes'),
            ),
        ],
        onPick: controller.setMaxTime,
      ),
      _BarChip<Energy?>(
        key: const Key('engage-bar-energy'),
        label: l.energySection,
        value: switch (filter.energy) {
          final e? => energyName(e),
          null => l.filterEnergyAny,
        },
        tooltip: l.energySection,
        active: filter.energy != null,
        entries: [
          (
            value: null,
            text: l.filterAnyEnergy,
            checked: filter.energy == null,
            key: const Key('engage-energy-any'),
          ),
          for (final e in Energy.values)
            (
              value: e,
              text: energyName(e),
              checked: filter.energy == e,
              key: Key('engage-energy-${e.name}'),
            ),
        ],
        onPick: controller.setEnergy,
      ),
      if (areas.isNotEmpty)
        _BarChip<({String? id})?>(
          key: const Key('engage-bar-area'),
          label: l.filterArea,
          value: filter.area == null
              ? l.filterAreaAll
              : area?.name ?? l.filterNoArea,
          tooltip: l.areaOfFocus,
          active: filter.area != null,
          entries: [
            (
              value: null,
              text: l.filterAllAreas,
              checked: filter.area == null,
              key: null,
            ),
            for (final a in areas)
              (
                value: (id: a.id),
                text: a.name,
                checked: area?.id == a.id,
                key: null,
              ),
            (
              value: (id: null),
              text: l.filterNoArea,
              checked: filter.area != null && filter.area?.id == null,
              key: null,
            ),
          ],
          onPick: controller.setArea,
        ),
      if (tags.isNotEmpty)
        _TagMenu(tags: tags, selected: tag, onPick: controller.setTag),
      if (mode != ActionPriorityMode.disabled)
        _SortMenu(mode: mode, onHighestFirst: onHighestFirst),
      if (!filter.isEmptyButContext)
        _BarTextButton(
          key: const Key('engage-filter-reset'),
          label: l.filterReset,
          onPressed: controller.clearKeepingContext,
        ),
    ];
    final count = !filter.isEmpty && shown != null && total != null
        ? Text(
            l.filterShownOfTotal(shown, total),
            key: const Key('engage-filter-shown'),
            maxLines: 1,
            style: TextStyle(
              fontSize: 12,
              color: scheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          )
        : null;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: doBarHeight * _textScale(context)),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          doHeaderStart,
          5,
          doHeaderEnd,
          5,
        ),
        child: Row(
          key: const Key('engage-filter-bar'),
          children: [
            Expanded(
              child: Wrap(
                spacing: _gap,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: chips,
              ),
            ),
            if (count != null) ...[const SizedBox(width: 12), count],
          ],
        ),
      ),
    );
  }
}

/// Text widths as rows and the bar draw them.
class _Measure {
  _Measure(BuildContext context)
    : _base = DefaultTextStyle.of(context).style,
      _scaler = MediaQuery.textScalerOf(context),
      _direction = Directionality.of(context);

  final TextStyle _base;
  final TextScaler _scaler;
  final TextDirection _direction;

  double text(String s, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: s, style: _base.merge(style)),
      textDirection: _direction,
      textScaler: _scaler,
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width.ceilToDouble();
  }
}

const _iconButtonSize = 28.0;

/// A quiet text button in the bar ("Reset").
class _BarTextButton extends StatelessWidget {
  const _BarTextButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  static const padding = 8.0;

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      minimumSize: const Size(0, 28),
      padding: const EdgeInsets.symmetric(horizontal: padding),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    onPressed: onPressed,
    child: Text(label),
  );
}

typedef _MenuEntry<T> = ({T value, String text, bool checked});

/// A choice in a [_BarChip]'s menu; [key] finds it in tests.
typedef _ChipEntry<T> = ({T value, String text, bool checked, Key? key});

/// A context's name as a filter shows it: "@calls", its own "@" kept.
String atContextName(GtdContext c) =>
    c.name.startsWith('@') ? c.name : '@${c.name}';

/// A compact filter chip in the bar: "Context  All ⌄", opening a menu of
/// the choices (Enter, Space or a click; ↑↓ and Enter in the menu). Once it
/// filters ([active]) it is tinted and, with [onClear], ends in an ✕ that
/// clears it in one click.
class _BarChip<T> extends StatelessWidget {
  const _BarChip({
    super.key,
    required this.label,
    required this.value,
    required this.tooltip,
    required this.entries,
    required this.onPick,
    this.active = false,
    this.onClear,
    this.clearTooltip,
  });

  static const maxLabelWidth = 90.0;
  static const maxValueWidth = 140.0;
  static const gap = 5.0;
  static const _padding = 10.0;
  static const _clearSize = 22.0;

  static const labelStyle = TextStyle(fontSize: 12.5);
  static TextStyle valueStyle({required bool active}) => TextStyle(
    fontSize: 12.5,
    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
  );

  final String label;
  final String value;
  final String tooltip;
  final List<_ChipEntry<T>> entries;
  final ValueChanged<T> onPick;
  final bool active;
  final VoidCallback? onClear;
  final String? clearTooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onClear = this.onClear;
    final ink = active ? scheme.onSecondaryContainer : scheme.onSurface;
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(6)),
    );
    final menu = PopupMenuButton<(T,)>(
      tooltip: tooltip,
      position: PopupMenuPosition.under,
      itemBuilder: (_) => [
        for (final e in entries)
          appCheckedMenuItem<(T,)>(
            key: e.key,
            value: (e.value,),
            checked: e.checked,
            child: Text(e.text),
          ),
      ],
      onSelected: (picked) => onPick(picked.$1),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          _padding,
          3,
          onClear == null ? _padding : 2,
          3,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxLabelWidth),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: labelStyle.copyWith(
                  color: active ? ink : scheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: gap),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxValueWidth),
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: valueStyle(active: active).copyWith(color: ink),
              ),
            ),
            if (onClear == null) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.expand_more_rounded,
                size: 14,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ],
        ),
      ),
    );
    return Material(
      color: active ? scheme.secondaryContainer : Colors.transparent,
      shape: shape.copyWith(
        side: BorderSide(
          color: active ? scheme.secondaryContainer : scheme.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          menu,
          if (onClear != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 3),
              child: IconButton(
                key: key is ValueKey<String>
                    ? Key('${(key! as ValueKey<String>).value}-clear')
                    : null,
                tooltip: clearTooltip,
                onPressed: onClear,
                icon: Icon(Icons.close_rounded, size: 14, color: ink),
                style: IconButton.styleFrom(
                  minimumSize: const Size.square(_clearSize),
                  maximumSize: const Size.square(_clearSize),
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "All areas ⌄": the current choice and a menu of the others. [highlighted]
/// marks a choice that filters the list.
class _DropMenu<T> extends StatelessWidget {
  const _DropMenu({
    super.key,
    required this.label,
    required this.tooltip,
    required this.entries,
    required this.onPick,
    this.leading,
    this.highlighted = false,
  });

  static const maxLabelWidth = 160.0;

  final String label;
  final String tooltip;
  final List<_MenuEntry<T>> entries;
  final ValueChanged<T> onPick;
  final IconData? leading;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = highlighted ? scheme.primary : scheme.onSurface;
    return PopupMenuButton<(T,)>(
      tooltip: tooltip,
      position: PopupMenuPosition.under,
      itemBuilder: (_) => [
        for (final e in entries)
          appCheckedMenuItem<(T,)>(
            value: (e.value,),
            checked: e.checked,
            child: Text(e.text),
          ),
      ],
      onSelected: (picked) => onPick(picked.$1),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              Icon(leading, size: 14, color: color),
              const SizedBox(width: 4),
            ],
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxLabelWidth),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: highlighted ? FontWeight.w600 : FontWeight.w500,
                  color: color,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.expand_more_rounded,
              size: 14,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// The tag filter: an icon while no tag is chosen, the tag's name once one
/// is.
class _TagMenu extends StatelessWidget {
  const _TagMenu({
    required this.tags,
    required this.selected,
    required this.onPick,
  });

  final List<Tag> tags;
  final Tag? selected;
  final ValueChanged<String?> onPick;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final entries = <_MenuEntry<String?>>[
      (value: null, text: l.filterAnyTag, checked: selected == null),
      for (final t in tags)
        (value: t.id, text: t.name, checked: selected?.id == t.id),
    ];
    final tag = selected;
    if (tag != null) {
      return _DropMenu<String?>(
        key: const Key('engage-bar-tag'),
        label: tag.name,
        tooltip: l.filterTag,
        leading: tagIcon(tag),
        highlighted: true,
        entries: entries,
        onPick: onPick,
      );
    }
    return PopupMenuButton<(String?,)>(
      key: const Key('engage-bar-tag'),
      tooltip: l.filterTag,
      position: PopupMenuPosition.under,
      icon: const Icon(Icons.sell_outlined, size: 16),
      style: IconButton.styleFrom(
        minimumSize: const Size.square(_iconButtonSize),
        maximumSize: const Size.square(_iconButtonSize),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      padding: EdgeInsets.zero,
      itemBuilder: (_) => [
        for (final e in entries)
          appCheckedMenuItem<(String?,)>(
            value: (e.value,),
            checked: e.checked,
            child: Text(e.text),
          ),
      ],
      onSelected: (picked) => onPick(picked.$1),
    );
  }
}

/// The sort: usual order or highest priority first, while priorities are
/// on (Settings). Tinted while sorted by priority.
class _SortMenu extends ConsumerWidget {
  const _SortMenu({required this.mode, required this.onHighestFirst});

  final ActionPriorityMode mode;
  final VoidCallback onHighestFirst;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final highest = mode == ActionPriorityMode.highestFirst;
    return PopupMenuButton<ActionPriorityMode>(
      key: const Key('engage-bar-sort'),
      tooltip: highest ? l.highestPriorityFirst : l.usualOrder,
      position: PopupMenuPosition.under,
      icon: Icon(
        Icons.sort_rounded,
        size: 17,
        color: highest ? scheme.primary : scheme.onSurfaceVariant,
      ),
      style: IconButton.styleFrom(
        minimumSize: const Size.square(_iconButtonSize),
        maximumSize: const Size.square(_iconButtonSize),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      padding: EdgeInsets.zero,
      itemBuilder: (_) => [
        appCheckedMenuItem(
          value: ActionPriorityMode.usualOrder,
          checked: !highest,
          child: Text(l.usualOrder),
        ),
        appCheckedMenuItem(
          value: ActionPriorityMode.highestFirst,
          checked: highest,
          child: Text(l.highestPriorityFirst),
        ),
      ],
      onSelected: (picked) {
        ref.read(actionPriorityModeProvider.notifier).set(picked);
        if (picked == ActionPriorityMode.highestFirst) onHighestFirst();
      },
    );
  }
}

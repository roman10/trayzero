import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/platform_capabilities.dart';
import '../../app/theme.dart';
import '../../core/due_status.dart';
import '../../domain/day_horizon.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/localized_dates.dart';
import '../common/complete_circle.dart';
import '../common/localized_duration.dart';
import '../shell/shell_destinations.dart';
import 'day_line_controller.dart';
import 'engage_controller.dart';

/// Below this width the day line would be cramped: the Do screen keeps the
/// Calendar band instead.
const dayLineMinWidth = 520.0;

const _labelWidth = 150.0;
const _laneHeight = 36.0;

/// The narrowest a label is drawn, whatever it says.
const _labelMinWidth = 56.0;

const _labelTitleStyle = TextStyle(
  fontSize: 12,
  height: 1.3,
  fontWeight: FontWeight.w600,
);
const _labelTimeStyle = TextStyle(
  fontSize: 11.5,
  height: 1.3,
  fontFeatures: [FontFeature.tabularFigures()],
);

/// Label rows above the line. Past them a crowded cluster's later items
/// fold into one "+N" chip in the lowest row (see [_place]), which keeps the
/// line short beside the list.
const _maxLanes = 2;
const _axisHeight = 22.0;

/// Desktop's replacement for the Calendar band on the Next actions view
/// (design idea 7): today's timed Calendar items on a time ruler with a
/// marker for now, the "N min until X. Show what fits" button, and the items
/// a ruler cannot hold (all day, date-only, overdue) in the ordinary band
/// beneath it, built by [bandBuilder] so they keep every action the band has.
///
/// Falls back to the plain band, plus the button, when narrower than
/// [dayLineMinWidth].
class DayLineSection extends ConsumerWidget {
  const DayLineSection({
    super.key,
    required this.band,
    required this.bandBuilder,
    required this.onOpenItem,
    this.onComplete,
    this.selectedItemId,
  });

  /// The whole Calendar band, as the phone layout shows it.
  final List<Item> band;
  final Widget Function(List<Item> items) bandBuilder;
  final ValueChanged<String> onOpenItem;

  /// Null in read-only layouts: no completing from the line.
  final ValueChanged<String>? onComplete;
  final String? selectedItemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final horizon = ref.watch(dayHorizonProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= dayLineMinWidth;
        if (!wide || !horizon.hasEvents) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!wide) const _FitRow(compact: true),
              bandBuilder(wide ? horizon.others : band),
            ],
          );
        }
        final scheme = Theme.of(context).colorScheme;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              key: const Key('day-line'),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: context.gtd.calendar.withValues(alpha: 0.25),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Ruler(
                    horizon: horizon,
                    now: ref.watch(minuteClockProvider),
                    width: constraints.maxWidth - 42,
                    onOpenItem: onOpenItem,
                    onComplete: onComplete,
                    selectedItemId: selectedItemId,
                  ),
                  const _FitRow(),
                ],
              ),
            ),
            if (horizon.others.isNotEmpty) ...[
              const SizedBox(height: 12),
              bandBuilder(horizon.others),
            ],
          ],
        );
      },
    );
  }
}

/// Whether a Calendar band item is past its time (see [DuePhase.overdue]).
bool isPastDue(Item item, DateTime now) =>
    item.dueAt != null &&
    dueStatusOf(item.dueAt!, now).phase == DuePhase.overdue;

/// Desktop beside the sidebar: the flat day line at the head of Do's pages
/// (design idea 7, the mock's `horizon()`). No card: a time ruler with
/// today's timed Calendar items and "now", then one line with the free time
/// before the next commitment ("Show what fits" on Next actions, plain text
/// on Today), and today's all-day and date-only items as chips.
///
/// Past-due items are not counted here: the list's Due group says how many
/// are late, once (see [buildDueGroup]). The items the ruler cannot hold are
/// rows of that group, where they keep their menu, keys and inspector; the
/// chips here only open them. [rulerFits] tells whether the ruler is drawn at
/// [width]: when not, the group lists every band item instead.
///
/// Nothing at all when today has no timed or all-day Calendar item and no
/// free time to show.
class DayLineHeader extends ConsumerWidget {
  const DayLineHeader({
    super.key,
    required this.onOpenItem,
    this.onComplete,
    this.selectedItemId,
    this.showFitButton = true,
    this.padding = const EdgeInsetsDirectional.fromSTEB(18, 12, 12, 10),
  });

  final ValueChanged<String> onOpenItem;

  /// Null in read-only layouts: no completing from the line.
  final ValueChanged<String>? onComplete;
  final String? selectedItemId;

  /// Next actions: the free time is the "Show what fits" button. Today:
  /// plain text, since Today's list is not filtered by time.
  final bool showFitButton;
  final EdgeInsetsDirectional padding;

  /// Whether a ruler [width] wide is drawn for [horizon].
  static bool rulerFits(DayHorizon horizon, double width) =>
      horizon.hasEvents && width >= dayLineMinWidth;

  /// Whether the header shows anything for [horizon] at [now] with its
  /// content [width] wide (its width less [padding]).
  static bool showsAnything(DayHorizon horizon, double width, DateTime now) =>
      rulerFits(horizon, width) ||
      horizon.others.any((item) => !isPastDue(item, now)) ||
      (horizon.fitMinutes != null && horizon.next != null);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final horizon = ref.watch(dayHorizonProvider);
    final now = ref.watch(minuteClockProvider);
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final allDay = [
      for (final item in horizon.others)
        if (!isPastDue(item, now)) item,
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final inner = constraints.maxWidth - padding.horizontal;
        final ruler = rulerFits(horizon, inner);
        final free = horizon.fitMinutes != null && horizon.next != null;
        if (!showsAnything(horizon, inner, now)) {
          return const SizedBox.shrink();
        }
        final calendar = context.gtd.calendar;
        final line = <Widget>[
          if (free)
            showFitButton
                ? const _FitRow(flat: true)
                : Text(
                    l.dayLineFreeUntil(
                      localizedDurationSpoken(horizon.fitMinutes!, l),
                      horizon.next!.item.title,
                    ),
                    key: const Key('day-line-free'),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
          if (allDay.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l.allDaySwitch,
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                for (final item in allDay)
                  _AllDayChip(
                    item: item,
                    color: calendar,
                    selected: item.id == selectedItemId,
                    onOpen: () => onOpenItem(item.id),
                  ),
              ],
            ),
        ];
        return Padding(
          key: const Key('day-line'),
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (ruler)
                _Ruler(
                  horizon: horizon,
                  now: now,
                  width: inner,
                  onOpenItem: onOpenItem,
                  onComplete: onComplete,
                  selectedItemId: selectedItemId,
                ),
              if (line.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: ruler ? 8 : 0),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: line,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// An all-day (or date-only) item due today, as a chip on the day line.
class _AllDayChip extends StatelessWidget {
  const _AllDayChip({
    required this.item,
    required this.color,
    required this.selected,
    required this.onOpen,
  });
  final Item item;
  final Color color;
  final bool selected;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const radius = BorderRadius.all(Radius.circular(6));
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 220),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: color.withValues(alpha: selected ? 0.22 : 0.1),
          borderRadius: radius,
          child: InkWell(
            key: Key('day-line-all-day-${item.id}'),
            borderRadius: radius,
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_outlined, size: 13, color: color),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "N min until X. Show what fits": a toggle that limits Next actions to
/// those whose estimate fits before the next timed Calendar item. Absent when
/// there is no such item (or one is in progress).
class _FitRow extends ConsumerWidget {
  const _FitRow({this.compact = false, this.flat = false});
  final bool compact;

  /// In [DayLineHeader]'s line: no padding of its own.
  final bool flat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final horizon = ref.watch(dayHorizonProvider);
    final active = ref.watch(
      effectiveEngageFilterProvider.select((f) => f.fitMinutes != null),
    );
    final minutes = horizon.fitMinutes;
    final next = horizon.next;
    if (minutes == null || next == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final duration = localizedDurationSpoken(minutes, l);
    final label = active
        ? l.dayLineFitActive(duration)
        : l.dayLineFitButton(duration, next.item.title);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Desktop keeps the line quiet until it filters: plain text, with the
    // action in the accent colour. Both strings start with the same words in
    // every language, so what follows them is the action.
    final quiet = isDesktop && !active;
    final free = l.dayLineFreeUntil(duration, next.item.title);
    final rest = quiet && label.startsWith(free)
        ? RegExp(r'^([.。]\s*)(.+)$').firstMatch(label.substring(free.length))
        : null;
    final action = rest?.group(2);
    final style = ButtonStyle(
      visualDensity: VisualDensity.compact,
      textStyle: WidgetStatePropertyAll(
        theme.textTheme.labelLarge?.copyWith(
          fontSize: 12.5,
          fontWeight: quiet ? FontWeight.w400 : FontWeight.w600,
        ),
      ),
      backgroundColor: WidgetStatePropertyAll(
        quiet
            ? Colors.transparent
            : active && !isDesktop
            ? scheme.primary
            : scheme.secondaryContainer,
      ),
      foregroundColor: WidgetStatePropertyAll(
        quiet
            ? scheme.onSurfaceVariant
            : active && !isDesktop
            ? scheme.onPrimary
            : scheme.onSecondaryContainer,
      ),
    );
    final button = Semantics(
      toggled: active,
      child: TextButton(
        key: const Key('day-line-fit'),
        style: flat
            ? style.copyWith(
                minimumSize: const WidgetStatePropertyAll(Size(0, 28)),
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: quiet ? 4 : 10),
                ),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              )
            : style,
        onPressed: () =>
            ref.read(engageFilterProvider.notifier).setFitNextEvent(!active),
        child: Text.rich(
          TextSpan(
            text: action == null ? label : '$free${rest!.group(1)}',
            // Without an action part of its own, the whole line is the link.
            style: quiet && action == null
                ? TextStyle(color: scheme.primary)
                : null,
            children: [
              if (action != null)
                TextSpan(
                  text: action,
                  style: TextStyle(
                    color: scheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
    if (flat) return button;
    return Padding(
      padding: EdgeInsets.only(top: compact ? 0 : 8, bottom: compact ? 8 : 0),
      child: Align(alignment: AlignmentDirectional.centerStart, child: button),
    );
  }
}

class _Placed {
  const _Placed(this.event, this.x, this.lane, this.flip, this.labelWidth);
  final DayLineEvent event;
  final double x;

  /// How wide this item's label is: its text, up to [_labelWidth] at 1x.
  final double labelWidth;

  /// Label row (0 nearest the line); null when the cluster is too crowded to
  /// name this item. It still has its block and a tooltip, and is listed by
  /// its cluster's chip.
  final int? lane;

  /// The label sits left of [x] because it would run off the right edge.
  final bool flip;
}

/// The items of a crowded cluster that have no label, drawn as one "+N"
/// chip in the lowest label row from [left], [width] wide.
class _Cluster {
  const _Cluster(this.events, this.left, this.width);
  final List<DayLineEvent> events;
  final double left;
  final double width;

  double get right => left + width;
}

/// Lays out the labels of items that start close together so none overlap.
///
/// A run is a series of labels that would overlap one another. Within a run
/// of up to [_maxLanes] the earliest gets the top lane, so a later item's
/// stem never crosses an earlier label. A longer run names its first
/// `_maxLanes - 1` items the same way and leaves the rest unnamed
/// (`lane == null`), listed by one chip in lane 0 that starts at the first
/// unnamed item. The run stays open while the next label would overlap any
/// label or the chip, so a later label never lands on an earlier one.
({List<_Placed> placed, List<_Cluster> clusters}) _place(
  List<DayLineEvent> events,
  double Function(int) xOf,
  double width,
  double Function(DayLineEvent) labelWidthOf,
  double Function(List<DayLineEvent>) chipWidthOf,
) {
  final placed = <_Placed>[];
  final clusters = <_Cluster>[];
  var run = <int>[];
  double? runEnd;
  double xAt(DayLineEvent e) => xOf(e.start.hour * 60 + e.start.minute);

  _Cluster clusterOf(List<int> unnamed) {
    final members = [for (final i in unnamed) events[i]];
    final chipWidth = math.min(chipWidthOf(members), width);
    final x = xAt(members.first);
    // At the right edge the chip ends at the item instead, as labels flip.
    final left = x + chipWidth > width ? math.max(0.0, x - chipWidth) : x;
    return _Cluster(members, left, chipWidth);
  }

  void flush() {
    final n = run.length;
    final crowded = n > _maxLanes;
    final named = crowded ? _maxLanes - 1 : n;
    for (var i = 0; i < n; i++) {
      final e = events[run[i]];
      final x = xAt(e);
      final labelWidth = labelWidthOf(e);
      final flip = x + labelWidth > width;
      final int? lane = i >= named
          ? null
          : crowded
          ? _maxLanes - 1 - i
          : n - 1 - i;
      placed.add(_Placed(e, x, lane, flip, labelWidth));
    }
    if (crowded) clusters.add(clusterOf(run.sublist(named)));
    run = [];
    runEnd = null;
  }

  for (var i = 0; i < events.length; i++) {
    final x = xAt(events[i]);
    final labelWidth = labelWidthOf(events[i]);
    final flip = x + labelWidth > width;
    final start = flip ? x - labelWidth : x;
    final end = flip ? x : x + labelWidth;
    if (runEnd != null && start >= runEnd!) flush();
    run.add(i);
    runEnd = math.max(runEnd ?? 0, end);
    if (run.length > _maxLanes) {
      runEnd = math.max(runEnd!, clusterOf(run.sublist(_maxLanes - 1)).right);
    }
  }
  flush();
  return (placed: placed, clusters: clusters);
}

class _Ruler extends StatelessWidget {
  const _Ruler({
    required this.horizon,
    required this.now,
    required this.width,
    required this.onOpenItem,
    required this.onComplete,
    required this.selectedItemId,
  });
  final DayHorizon horizon;
  final DateTime now;
  final double width;
  final ValueChanged<String> onOpenItem;
  final ValueChanged<String>? onComplete;
  final String? selectedItemId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final calendar = context.gtd.calendar;
    final hourFormat = DateFormat.j(l.dateLocaleName);
    final timeFormat = localizedTimeFormat(l, use24h: use24HourOf(context));
    final span = horizon.rangeEndMinutes - horizon.rangeStartMinutes;
    double xOf(int minutes) =>
        ((minutes - horizon.rangeStartMinutes) / span * width).clamp(
          0.0,
          width,
        );
    final nowMinute = now.hour * 60 + now.minute;
    final nowX = xOf(nowMinute);
    // Lanes and the hour labels grow with the text, so two lines of label
    // always fit their lane.
    final scale = math.max(
      1.0,
      MediaQuery.textScalerOf(context).scale(12) / 12,
    );
    // A label is as wide as its text (up to a cap), so items start close
    // together share a lane when their labels fit side by side.
    final textScaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final base = DefaultTextStyle.of(context).style;
    double textWidth(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: base.merge(style)),
        textDirection: direction,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    double labelWidthOf(DayLineEvent e) {
      final text = math.max(
        textWidth(e.item.title, _labelTitleStyle),
        textWidth(_eventTimeLine(e, now, timeFormat, l), _labelTimeStyle),
      );
      // The stem's gap, the text, and the check button when there is one.
      final check = onComplete == null || e.done ? 0 : 24;
      final needed = 7 + text + 4 + check;
      return needed.clamp(_labelMinWidth, _labelWidth * scale);
    }

    double chipWidthOf(List<DayLineEvent> events) =>
        textWidth(_clusterChipText(events, timeFormat, l), _chipTextStyle) +
        2 * _chipPadding +
        2;

    final (:placed, :clusters) = _place(
      horizon.events,
      xOf,
      width,
      labelWidthOf,
      chipWidthOf,
    );
    final lanes = placed.map((p) => (p.lane ?? 0) + 1).fold<int>(1, math.max);
    final laneHeight = _laneHeight * scale;
    final axisHeight = _axisHeight * scale;
    final height = lanes * laneHeight + axisHeight + 8;
    final baseY = height - axisHeight;

    // Hour labels: pick a step that leaves calm room between them (a label
    // every hour reads as a dense scale), skip any that would sit on the
    // first, last or current-time label.
    final pxPerHour = width / (span / 60);
    final step = const [
      1,
      2,
      3,
      4,
      6,
      12,
    ].firstWhere((s) => s * pxPerHour >= 88 * scale, orElse: () => 12);
    final ticks = <Widget>[];
    for (
      var h = horizon.rangeStartMinutes ~/ 60 + 1;
      h < horizon.rangeEndMinutes ~/ 60;
      h++
    ) {
      if (h % step != 0) continue;
      final x = xOf(h * 60);
      if (x < 48 * scale ||
          x > width - 48 * scale ||
          (x - nowX).abs() < 56 * scale) {
        continue;
      }
      ticks.add(
        Positioned(
          left: x - 24 * scale,
          width: 48 * scale,
          bottom: 0,
          child: Text(
            hourFormat.format(DateTime(2000, 1, 1, h)),
            textAlign: TextAlign.center,
            maxLines: 1,
            softWrap: false,
            style: _tickStyle(scheme),
          ),
        ),
      );
    }
    final nowText = timeFormat.format(now);
    final edgeLabels = <Widget>[
      if (nowX >= 52 * scale)
        Positioned(
          left: 0,
          bottom: 0,
          child: Text(
            hourFormat.format(
              DateTime(2000, 1, 1, horizon.rangeStartMinutes ~/ 60),
            ),
            style: _tickStyle(scheme),
          ),
        ),
      if (nowX <= width - 52 * scale && horizon.rangeEndMinutes < 24 * 60)
        Positioned(
          right: 0,
          bottom: 0,
          child: Text(
            hourFormat.format(
              DateTime(2000, 1, 1, horizon.rangeEndMinutes ~/ 60),
            ),
            style: _tickStyle(scheme),
          ),
        ),
    ];

    return Semantics(
      container: true,
      label: l.dayLineLabel,
      child: SizedBox(
        height: height,
        width: width,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: baseY - 1,
              height: 2,
              child: ColoredBox(color: scheme.outlineVariant),
            ),
            Positioned(
              left: 0,
              width: nowX,
              top: baseY - 1,
              height: 2,
              child: ColoredBox(color: scheme.onSurfaceVariant),
            ),
            for (final p in placed)
              _EventMark(
                placed: p,
                xEnd: xOf(
                  math.min(
                    24 * 60,
                    p.event.start.hour * 60 +
                        p.event.start.minute +
                        p.event.lengthMinutes,
                  ),
                ),
                baseY: baseY,
                laneHeight: laneHeight,
                now: now,
                color: calendar,
                timeFormat: timeFormat,
                selected: p.event.item.id == selectedItemId,
                onOpen: () => onOpenItem(p.event.item.id),
                onComplete: onComplete == null || p.event.done
                    ? null
                    : () => onComplete!(p.event.item.id),
              ),
            for (final c in clusters)
              Positioned(
                left: c.left,
                width: c.width,
                top:
                    baseY - laneHeight + (laneHeight - _chipHeight * scale) / 2,
                height: _chipHeight * scale,
                child: _ClusterChip(
                  cluster: c,
                  now: now,
                  timeFormat: timeFormat,
                  color: calendar,
                  onOpenItem: onOpenItem,
                  onComplete: onComplete,
                ),
              ),
            ...ticks,
            ...edgeLabels,
            Positioned(
              left: nowX,
              bottom: 0,
              child: FractionalTranslation(
                translation: Offset(
                  nowX < 28 ? 0 : (nowX > width - 28 ? -1 : -0.5),
                  0,
                ),
                child: Text(
                  nowText,
                  key: const Key('day-line-now-label'),
                  style: TextStyle(
                    fontSize: 11,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            Positioned(
              left: nowX - 7,
              top: baseY - 7,
              child: Semantics(
                label: l.dayLineNow(nowText),
                child: Container(
                  key: const Key('day-line-now'),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.primary,
                    boxShadow: [
                      BoxShadow(
                        color: scheme.primary.withValues(alpha: 0.22),
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextStyle _tickStyle(ColorScheme scheme) => TextStyle(
    fontSize: 11,
    height: 1,
    color: scheme.onSurfaceVariant,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// A label's second line: "9:00 AM, 1 h", or "9:00 AM · not done" once an
/// open item's time has passed.
String _eventTimeLine(
  DayLineEvent e,
  DateTime now,
  DateFormat timeFormat,
  AppLocalizations l,
) {
  final time = timeFormat.format(e.start);
  if (!e.done && !e.end.isAfter(now)) return l.dayLineNotDone(time);
  return '$time, ${localizedDurationShort(e.lengthMinutes, l)}';
}

/// The first start and the last end of a cluster's items.
(DateTime, DateTime) _clusterSpan(List<DayLineEvent> events) => (
  events.map((e) => e.start).reduce((a, b) => a.isBefore(b) ? a : b),
  events.map((e) => e.end).reduce((a, b) => a.isAfter(b) ? a : b),
);

/// "+4 · 7:00 PM–9:30 PM".
String _clusterChipText(
  List<DayLineEvent> events,
  DateFormat timeFormat,
  AppLocalizations l,
) {
  final (start, end) = _clusterSpan(events);
  return l.dayLineMoreChip(
    events.length,
    timeFormat.format(start),
    timeFormat.format(end),
  );
}

const _chipHeight = 22.0;
const _chipPadding = 8.0;
const _chipTextStyle = TextStyle(
  fontSize: 11.5,
  height: 1.2,
  fontWeight: FontWeight.w600,
  fontFeatures: [FontFeature.tabularFigures()],
);

/// One timed item: its block on the line, a stem up to its label (title,
/// time and length), tap to open, and a check button to complete it. Muted
/// once its time has passed; struck through once done.
class _EventMark extends StatelessWidget {
  const _EventMark({
    required this.placed,
    required this.xEnd,
    required this.baseY,
    required this.laneHeight,
    required this.now,
    required this.color,
    required this.timeFormat,
    required this.selected,
    required this.onOpen,
    required this.onComplete,
  });
  final _Placed placed;
  final double xEnd;
  final double baseY;
  final double laneHeight;
  final DateTime now;
  final Color color;
  final DateFormat timeFormat;
  final bool selected;
  final VoidCallback onOpen;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final event = placed.event;
    final done = event.done;
    final past = done || !event.end.isAfter(now);
    final accent = done
        ? scheme.outline.withValues(alpha: 0.6)
        : past
        ? color.withValues(alpha: 0.5)
        : color;
    final time = timeFormat.format(event.start);
    final timeLine = _eventTimeLine(event, now, timeFormat, l);
    final spoken =
        '${event.item.title}, $time, '
        '${localizedDurationSpoken(event.lengthMinutes, l)}';
    final lane = placed.lane;
    final labelTop = lane == null ? baseY : baseY - (lane + 1) * laneHeight;
    final blockBar = DecoratedBox(
      decoration: BoxDecoration(
        color: accent,
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(2)),
      ),
    );
    final block = Positioned(
      left: placed.x,
      width: math.max(4, xEnd - placed.x),
      top: baseY - 3,
      height: 6,
      // A crowded item has no label: its block carries the name instead.
      child: lane == null
          ? Tooltip(message: spoken, child: blockBar)
          : blockBar,
    );
    if (lane == null) {
      return block;
    }
    final labelLeft = placed.flip ? placed.x - placed.labelWidth : placed.x;
    final stem = Border(
      left: placed.flip ? BorderSide.none : BorderSide(color: accent, width: 2),
      right: placed.flip
          ? BorderSide(color: accent, width: 2)
          : BorderSide.none,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        block,
        Positioned(
          key: Key('day-line-event-${event.item.id}'),
          left: labelLeft,
          width: placed.labelWidth,
          top: labelTop,
          height: baseY - labelTop,
          child: Semantics(
            button: true,
            selected: selected,
            label: spoken,
            onTap: onOpen,
            child: Tooltip(
              message: event.item.title,
              child: InkWell(
                onTap: onOpen,
                borderRadius: BorderRadius.circular(4),
                child: Container(
                  decoration: BoxDecoration(
                    border: stem,
                    color: selected
                        ? color.withValues(alpha: 0.12)
                        : Colors.transparent,
                  ),
                  padding: EdgeInsetsDirectional.only(
                    start: placed.flip ? 0 : 7,
                    end: placed.flip ? 7 : 0,
                  ),
                  alignment: placed.flip
                      ? Alignment.topRight
                      : Alignment.topLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    textDirection: placed.flip
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: placed.flip
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              event.item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _labelTitleStyle.copyWith(
                                color: past
                                    ? scheme.onSurfaceVariant
                                    : scheme.onSurface,
                                decoration: done
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            Text(
                              timeLine,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _labelTimeStyle.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (onComplete != null)
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: IconButton(
                            key: Key('day-line-complete-${event.item.id}'),
                            padding: EdgeInsets.zero,
                            iconSize: 16,
                            tooltip: l.markComplete,
                            onPressed: onComplete,
                            icon: const Icon(Icons.check_circle_outline),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The "+N · 7:00 PM–9:30 PM" chip for a crowded cluster's unnamed items. It
/// opens a panel listing each of them: a ring that completes it (as the
/// line's check button does), its time, its title (which opens it) and its
/// length, then "Open in Calendar". Esc or a click outside closes the panel.
/// From the keyboard ↑↓ move between titles and Enter opens one; Tab or ←
/// reaches a row's ring, which Space or Enter completes.
class _ClusterChip extends StatefulWidget {
  const _ClusterChip({
    required this.cluster,
    required this.now,
    required this.timeFormat,
    required this.color,
    required this.onOpenItem,
    required this.onComplete,
  });
  final _Cluster cluster;
  final DateTime now;
  final DateFormat timeFormat;
  final Color color;
  final ValueChanged<String> onOpenItem;

  /// Null in read-only layouts: the panel shows no rings.
  final ValueChanged<String>? onComplete;

  @override
  State<_ClusterChip> createState() => _ClusterChipState();
}

class _ClusterChipState extends State<_ClusterChip> {
  final _menu = MenuController();

  /// The first row's title: focused as the panel opens, so ↑↓ move through
  /// the rows and Esc closes it from the keyboard.
  final _firstRow = FocusNode(debugLabel: 'day-line-more-first');

  @override
  void dispose() {
    _firstRow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final events = widget.cluster.events;
    final (start, end) = _clusterSpan(events);
    final from = widget.timeFormat.format(start);
    final to = widget.timeFormat.format(end);
    final router = GoRouter.maybeOf(context);
    final label = l.dayLineMoreLabel(events.length, from, to);
    const radius = BorderRadius.all(Radius.circular(_chipHeight / 2));
    return MenuAnchor(
      controller: _menu,
      onOpen: () => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _firstRow.requestFocus();
      }),
      alignmentOffset: const Offset(0, 4),
      style: const MenuStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 6)),
      ),
      menuChildren: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 14, 6),
          child: Text(
            l.dayLineClusterTitle(events.length, from, to),
            key: const Key('day-line-more-title'),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        for (final (i, e) in events.indexed)
          _ClusterRow(
            event: e,
            focusNode: i == 0 ? _firstRow : null,
            now: widget.now,
            timeFormat: widget.timeFormat,
            color: widget.color,
            onOpen: () => widget.onOpenItem(e.item.id),
            onComplete: widget.onComplete == null || e.done
                ? null
                : () {
                    _menu.close();
                    widget.onComplete!(e.item.id);
                  },
          ),
        if (router != null) ...[
          const Divider(height: 9),
          MenuItemButton(
            key: const Key('day-line-more-calendar'),
            trailingIcon: Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: widget.color,
            ),
            onPressed: () =>
                router.go(sidebarListLocation(SidebarList.calendar)),
            child: Text(
              l.dayLineOpenCalendar,
              style: TextStyle(fontSize: 12.5, color: widget.color),
            ),
          ),
        ],
      ],
      builder: (context, controller, _) => Semantics(
        button: true,
        expanded: controller.isOpen,
        label: label,
        excludeSemantics: true,
        child: Tooltip(
          message: label,
          child: Material(
            color: widget.color.withValues(
              alpha: controller.isOpen ? 0.28 : 0.16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: controller.isOpen
                  ? BorderSide(color: widget.color, width: 1.5)
                  : BorderSide.none,
            ),
            child: InkWell(
              key: Key('day-line-more-${events.first.item.id}'),
              borderRadius: radius,
              onTap: () =>
                  controller.isOpen ? controller.close() : controller.open(),
              child: Center(
                child: Text(
                  _clusterChipText(events, widget.timeFormat, l),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: _chipTextStyle.copyWith(color: scheme.onSurface),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One row of a cluster's panel: ring, time, title and length.
class _ClusterRow extends StatelessWidget {
  const _ClusterRow({
    required this.event,
    required this.now,
    required this.timeFormat,
    required this.color,
    required this.onOpen,
    required this.onComplete,
    this.focusNode,
  });
  final DayLineEvent event;
  final FocusNode? focusNode;
  final DateTime now;
  final DateFormat timeFormat;
  final Color color;
  final VoidCallback onOpen;
  final VoidCallback? onComplete;

  static const width = 340.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final done = event.done;
    final past = done || !event.end.isAfter(now);
    final muted = TextStyle(
      fontSize: 12.5,
      color: scheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final scale = math.max(
      1.0,
      MediaQuery.textScalerOf(context).scale(12) / 12,
    );
    final complete = onComplete;
    return SizedBox(
      key: Key('day-line-more-row-${event.item.id}'),
      width: width * scale,
      child: Row(
        children: [
          const SizedBox(width: 4),
          SizedBox.square(
            dimension: 28,
            child: done
                ? Icon(Icons.check_circle, size: 16, color: scheme.outline)
                : complete == null
                ? null
                // A Tab stop of its own (unlike a list row's ring, whose row
                // completes with Space): ← from the title, or Tab, reaches it,
                // and Space or Enter completes the item. ↑↓ keep moving
                // between titles, rings between rings.
                : CompleteCircle(
                    key: Key('day-line-more-complete-${event.item.id}'),
                    title: event.item.title,
                    onComplete: complete,
                    color: color,
                    ringDiameter: 15,
                    tapTarget: 28,
                  ),
          ),
          Expanded(
            child: MenuItemButton(
              key: Key('day-line-more-open-${event.item.id}'),
              focusNode: focusNode,
              onPressed: onOpen,
              style: const ButtonStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsetsDirectional.fromSTEB(4, 0, 12, 0),
                ),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 68 * scale,
                    child: Text(
                      timeFormat.format(event.start),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.fade,
                      style: muted,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      event.item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: past
                            ? scheme.onSurfaceVariant
                            : scheme.onSurface,
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    localizedDurationCompact(event.lengthMinutes, l),
                    style: muted,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

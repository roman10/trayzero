import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/clock.dart';
import '../../core/first_weekday.dart';
import '../../core/platform_capabilities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../settings/settings_controller.dart';

/// A chosen due date: the local midnight of a day, or a moment. [dateOnly]
/// says which, as a chosen 12:00 AM is a moment too (ADR 0032).
typedef PickedDue = ({DateTime at, bool dateOnly});

/// The time first offered when one is asked for: the next whole hour, so
/// 7:16 suggests 8:00 rather than an odd 8:16.
DateTime nextFullHour(DateTime now) =>
    DateTime(now.year, now.month, now.day, now.hour + 1);

/// The day date pickers start their weeks on ([DateTime.monday]..
/// [DateTime.sunday]): the one chosen in Settings, else the device region's,
/// else the app language's. [automatic] skips the one chosen in Settings.
int firstWeekdayOf(
  BuildContext context,
  WidgetRef ref, {
  bool automatic = false,
}) {
  final chosen = ref.watch(firstWeekdayProvider).weekday;
  if (chosen != null && !automatic) return chosen;
  final locales = View.of(context).platformDispatcher.locales;
  return firstWeekdayOfRegion(locales.firstOrNull?.countryCode) ??
      // Material counts Sunday as 0.
      switch (MaterialLocalizations.of(context).firstDayOfWeekIndex) {
        0 => DateTime.sunday,
        final index => index,
      };
}

/// Every date picker in the app: the Material date picker's layout, with a
/// dot under each day that already has something on it (an open Calendar
/// item, or a next action's or project's deadline) and, for the selected
/// day, what that is under the grid (issue #12), so a date can be planned
/// around what's already fixed and deadlines can be spread out.
///
/// [excludeId] is the item or project being dated; it doesn't count toward
/// its own current day. Returns the chosen day at local midnight, or null if
/// cancelled. Dates outside [firstDate]..[lastDate] can't be chosen.
Future<DateTime?> showCalendarAwareDatePicker({
  required BuildContext context,
  required DateTime firstDate,
  required DateTime lastDate,
  required DateTime initialDate,
  String? excludeId,
}) async {
  final picked = await showDialog<PickedDue>(
    context: context,
    builder: (_) => CalendarAwareDatePickerDialog(
      firstDate: firstDate,
      lastDate: lastDate,
      initialDate: initialDate,
      excludeId: excludeId,
    ),
  );
  return picked?.at;
}

/// [showCalendarAwareDatePicker] for a due date, where a day is enough and a
/// time can be added. It opens with [initialTime], or with none.
Future<PickedDue?> showDueDatePicker({
  required BuildContext context,
  required DateTime firstDate,
  required DateTime lastDate,
  required DateTime initialDate,
  TimeOfDay? initialTime,
  String? excludeId,
}) => showDialog<PickedDue>(
  context: context,
  builder: (_) => CalendarAwareDatePickerDialog(
    firstDate: firstDate,
    lastDate: lastDate,
    initialDate: initialDate,
    offerTime: true,
    initialTime: initialTime,
    excludeId: excludeId,
  ),
);

enum _Mode { calendar, year, input }

class CalendarAwareDatePickerDialog extends ConsumerStatefulWidget {
  CalendarAwareDatePickerDialog({
    required DateTime firstDate,
    required DateTime lastDate,
    required DateTime initialDate,
    this.offerTime = false,
    this.initialTime,
    this.excludeId,
    super.key,
  }) : firstDate = DateUtils.dateOnly(firstDate),
       lastDate = DateUtils.dateOnly(lastDate),
       initialDate = DateUtils.dateOnly(initialDate);

  final DateTime firstDate;
  final DateTime lastDate;
  final DateTime initialDate;

  /// Whether a time can be added to the day.
  final bool offerTime;
  final TimeOfDay? initialTime;
  final String? excludeId;

  @override
  ConsumerState<CalendarAwareDatePickerDialog> createState() =>
      _CalendarAwareDatePickerDialogState();
}

class _CalendarAwareDatePickerDialogState
    extends ConsumerState<CalendarAwareDatePickerDialog> {
  static const _rowHeight = 42.0;
  static const _maxEventRows = 3;
  static const _maxDots = 3;

  /// The least dialog height, at 1x text, that keeps the time row in view
  /// below the calendar. Shorter (landscape, the keyboard is up, large text
  /// on a small phone) it scrolls with the rest, so it does not squeeze the
  /// calendar out.
  static const _pinnedTimeMinHeight = 480.0;

  final _formKey = GlobalKey<FormState>();
  late DateTime _selected = _clamp(widget.initialDate);
  late DateTime _month = DateTime(_selected.year, _selected.month);
  late TimeOfDay? _time = widget.initialTime;
  _Mode _mode = _Mode.calendar;

  /// Whether the selected day's list shows every entry, not just the first
  /// [_maxEventRows]. Back to collapsed whenever the day, month or mode
  /// changes.
  bool _expanded = false;

  /// Whether the middle of the dialog is taller than the room it has, so
  /// the pinned actions get a hairline above them.
  bool _bodyScrolls = false;

  DateTime _clamp(DateTime d) => d.isBefore(widget.firstDate)
      ? widget.firstDate
      : d.isAfter(widget.lastDate)
      ? widget.lastDate
      : d;

  bool get _hasPrevMonth =>
      _month.isAfter(DateTime(widget.firstDate.year, widget.firstDate.month));
  bool get _hasNextMonth =>
      _month.isBefore(DateTime(widget.lastDate.year, widget.lastDate.month));

  void _showMonth(int delta) {
    if (delta < 0 && !_hasPrevMonth) return;
    if (delta > 0 && !_hasNextMonth) return;
    setState(() {
      _month = DateUtils.addMonthsToMonthDate(_month, delta);
      _expanded = false;
    });
  }

  void _submit() {
    if (_mode == _Mode.input) {
      final form = _formKey.currentState!;
      if (!form.validate()) return;
      form.save();
    }
    _finish();
  }

  void _finish() {
    final (day, time) = (_selected, _time);
    final PickedDue picked = time == null
        ? (at: day, dateOnly: true)
        : (
            at: DateTime(day.year, day.month, day.day, time.hour, time.minute),
            dateOnly: false,
          );
    Navigator.pop(context, picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime:
          _time ??
          TimeOfDay.fromDateTime(nextFullHour(ref.read(clockProvider).now())),
    );
    if (picked != null && mounted) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final excluded = widget.excludeId;
    final all = ref.watch(datePickerDaysProvider);
    final byDay = excluded == null
        ? all
        : {
            for (final MapEntry(:key, :value) in all.entries)
              key: [
                for (final e in value)
                  if (e.id != excluded) e,
              ],
          };
    final dayItems = byDay[_selected] ?? const <DatePickerEntry>[];

    final header = Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            material.datePickerHelpText,
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  material.formatMediumDate(_selected),
                  style: theme.textTheme.headlineMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                tooltip: _mode == _Mode.input
                    ? material.calendarModeButtonLabel
                    : material.inputDateModeButtonLabel,
                icon: Icon(
                  _mode == _Mode.input
                      ? Icons.calendar_today_outlined
                      : Icons.edit_outlined,
                ),
                onPressed: () => setState(() {
                  _mode = _mode == _Mode.input ? _Mode.calendar : _Mode.input;
                  _month = DateTime(_selected.year, _selected.month);
                  _expanded = false;
                }),
              ),
            ],
          ),
        ],
      ),
    );

    final Widget body = switch (_mode) {
      _Mode.input => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
        child: Form(
          key: _formKey,
          child: InputDatePickerFormField(
            firstDate: widget.firstDate,
            lastDate: widget.lastDate,
            initialDate: _selected,
            autofocus: true,
            onDateSaved: (d) => _selected = DateUtils.dateOnly(d),
            onDateSubmitted: (d) {
              _selected = DateUtils.dateOnly(d);
              _finish();
            },
          ),
        ),
      ),
      _Mode.year => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _monthBar(context),
          SizedBox(
            height: _rowHeight * 7,
            child: YearPicker(
              firstDate: widget.firstDate,
              lastDate: widget.lastDate,
              selectedDate: _month,
              currentDate: DateUtils.dateOnly(ref.read(clockProvider).now()),
              onChanged: (d) => setState(() {
                final m = DateTime(d.year, _month.month);
                final first = DateTime(
                  widget.firstDate.year,
                  widget.firstDate.month,
                );
                final last = DateTime(
                  widget.lastDate.year,
                  widget.lastDate.month,
                );
                _month = m.isBefore(first)
                    ? first
                    : m.isAfter(last)
                    ? last
                    : m;
                _mode = _Mode.calendar;
                _expanded = false;
              }),
            ),
          ),
        ],
      ),
      _Mode.calendar => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _monthBar(context),
          _grid(context, byDay),
          AnimatedSize(
            duration: const Duration(milliseconds: 150),
            alignment: Alignment.topCenter,
            child: dayItems.isEmpty
                ? const SizedBox(width: double.infinity)
                : _dayItems(context, dayItems),
          ),
        ],
      ),
    };

    // Fixed day cells: cap text growth as the Material picker does.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Dialog(
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          // The header and actions stay put; only the middle scrolls when
          // the dialog runs out of height (a long day list, big text).
          child: LayoutBuilder(
            builder: (context, constraints) {
              final pinTime =
                  constraints.maxHeight >=
                  MediaQuery.textScalerOf(context).scale(_pinnedTimeMinHeight);
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  const Divider(height: 1),
                  Flexible(
                    child: NotificationListener<ScrollMetricsNotification>(
                      onNotification: (n) {
                        // Only this scroll view, not the grid or year list.
                        if (n.depth == 0) {
                          final scrolls = n.metrics.maxScrollExtent > 0;
                          if (scrolls != _bodyScrolls) {
                            setState(() => _bodyScrolls = scrolls);
                          }
                        }
                        return false;
                      },
                      child: SingleChildScrollView(
                        child: widget.offerTime && !pinTime
                            ? Column(children: [body, _timeRow(context)])
                            : body,
                      ),
                    ),
                  ),
                  if (_bodyScrolls) const Divider(height: 1),
                  if (widget.offerTime && pinTime) _timeRow(context),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                    child: OverflowBar(
                      alignment: MainAxisAlignment.end,
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(material.cancelButtonLabel),
                        ),
                        TextButton(
                          onPressed: _submit,
                          child: Text(material.okButtonLabel),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// "Add a time", or the chosen time with a button to remove it.
  Widget _timeRow(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final time = _time;
    final morning = ref.watch(deferSurfaceMinutesProvider);
    final reminder = DateTime(
      _selected.year,
      _selected.month,
      _selected.day,
      morning ~/ 60,
      morning % 60,
    );
    // Desktop delivers no reminders, and a time already past gets none: no
    // promise then.
    final reminds =
        !isDesktop && reminder.isAfter(ref.read(clockProvider).now());
    // Its own button to a screen reader, not part of the dialog's title.
    return Semantics(
      container: true,
      child: ListTile(
        key: const Key('date-picker-time'),
        contentPadding: const EdgeInsetsDirectional.fromSTEB(24, 0, 12, 0),
        leading: Icon(Icons.schedule, color: scheme.primary),
        title: Text(time?.format(context) ?? l10n.datePickerAddTime),
        subtitle: time != null || !reminds
            ? null
            : Text(
                l10n.datePickerNoTimeHelp(
                  TimeOfDay.fromDateTime(reminder).format(context),
                ),
              ),
        trailing: time == null
            ? null
            : IconButton(
                tooltip: l10n.datePickerRemoveTime,
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => _time = null),
              ),
        onTap: _pickTime,
      ),
    );
  }

  Widget _monthBar(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final yearMode = _mode == _Mode.year;
    void toggleYears() => setState(() {
      _mode = yearMode ? _Mode.calendar : _Mode.year;
      _expanded = false;
    });
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 4, 0),
      child: Row(
        children: [
          // The month label takes the free width; the arrows sit at the end.
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Semantics(
                button: true,
                label:
                    '${material.formatMonthYear(_month)}, '
                    '${material.selectYearSemanticsLabel}',
                onTap: toggleYears,
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: toggleYears,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            material.formatMonthYear(_month),
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(
                          yearMode
                              ? Icons.arrow_drop_up
                              : Icons.arrow_drop_down,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!yearMode) ...[
            IconButton(
              tooltip: material.previousMonthTooltip,
              icon: const Icon(Icons.chevron_left),
              onPressed: _hasPrevMonth ? () => _showMonth(-1) : null,
            ),
            IconButton(
              tooltip: material.nextMonthTooltip,
              icon: const Icon(Icons.chevron_right),
              onPressed: _hasNextMonth ? () => _showMonth(1) : null,
            ),
          ],
        ],
      ),
    );
  }

  Widget _grid(
    BuildContext context,
    Map<DateTime, List<DatePickerEntry>> byDay,
  ) {
    final material = MaterialLocalizations.of(context);
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final today = DateUtils.dateOnly(ref.read(clockProvider).now());
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final firstWeekday = firstWeekdayOf(context, ref);
    final offset =
        (DateTime(_month.year, _month.month).weekday - firstWeekday + 7) % 7;
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);

    final cells = <Widget>[
      for (var i = 0; i < 7; i++)
        Center(
          child: ExcludeSemantics(
            child: Text(
              material.narrowWeekdays[(firstWeekday + i) % 7],
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      for (var i = 0; i < offset; i++) const SizedBox.shrink(),
      for (var d = 1; d <= days; d++)
        _dayCell(
          context,
          DateTime(_month.year, _month.month, d),
          today: today,
          count: byDay[DateTime(_month.year, _month.month, d)]?.length ?? 0,
          material: material,
          l10n: l10n,
        ),
    ];

    return GestureDetector(
      // Swipe between months, like the Material picker.
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0;
        if (v.abs() < 200) return;
        final forward = rtl ? v > 0 : v < 0;
        _showMonth(forward ? 1 : -1);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          // Header row + 6 week rows, so the dialog keeps its height
          // between months.
          height: _rowHeight * 7,
          child: GridView(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: _rowHeight,
            ),
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: cells,
          ),
        ),
      ),
    );
  }

  Widget _dayCell(
    BuildContext context,
    DateTime day, {
    required DateTime today,
    required int count,
    required MaterialLocalizations material,
    required AppLocalizations l10n,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final enabled =
        !day.isBefore(widget.firstDate) && !day.isAfter(widget.lastDate);
    final selected = day == _selected;
    final isToday = day == today;
    final fg = selected
        ? scheme.onPrimary
        : !enabled
        ? scheme.onSurface.withValues(alpha: 0.38)
        : isToday
        ? scheme.primary
        : scheme.onSurface;
    final label = [
      material.formatFullDate(day),
      if (isToday) material.currentDateLabel,
      if (count > 0) l10n.datePickerDayItems(count),
    ].join(', ');
    final onTap = enabled
        ? () => setState(() {
            _selected = day;
            _expanded = false;
          })
        : null;
    return Semantics(
      key: ValueKey('date-picker-day-${day.day}'),
      label: label,
      button: true,
      selected: selected,
      enabled: enabled,
      // The child's semantics are replaced, so the tap is declared here.
      onTap: onTap,
      excludeSemantics: true,
      child: InkResponse(
        radius: 20,
        onTap: onTap,
        child: Center(
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? scheme.primary : null,
              border: isToday && !selected
                  ? Border.all(color: scheme.primary)
                  : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  material.formatDecimal(day.day),
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: fg),
                ),
                if (count > 0)
                  Positioned(
                    bottom: 4,
                    // One dot per entry, up to three: a busy day reads as
                    // busier at a glance.
                    child: Row(
                      key: ValueKey('date-picker-dot-${day.day}'),
                      mainAxisSize: MainAxisSize.min,
                      spacing: 2,
                      children: [
                        for (var i = 0; i < count && i < _maxDots; i++)
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected
                                  ? scheme.onPrimary
                                  : enabled
                                  ? scheme.primary
                                  : scheme.onSurface.withValues(alpha: 0.38),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dayItems(BuildContext context, List<DatePickerEntry> items) {
    final material = MaterialLocalizations.of(context);
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final use24h = MediaQuery.alwaysUse24HourFormatOf(context);
    final overflow = items.length - _maxEventRows;
    final shown = overflow > 0 && !_expanded
        ? items.take(_maxEventRows).toList()
        : items;
    final whenStyle = textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Container(
      key: const Key('date-picker-day-items'),
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final item in shown)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 64),
                          child: Text(
                            switch (item.kind) {
                              DatePickerEntryKind.allDay => l10n.allDaySwitch,
                              DatePickerEntryKind.due => l10n.dueLabel,
                              DatePickerEntryKind.scheduled =>
                                material.formatTimeOfDay(
                                  TimeOfDay.fromDateTime(item.at),
                                  alwaysUse24HourFormat: use24h,
                                ),
                            },
                            style: item.kind == DatePickerEntryKind.due
                                ? whenStyle?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w600,
                                  )
                                : whenStyle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.title,
                            style: textTheme.bodyMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (overflow > 0) ...[
            Divider(height: 1, color: scheme.outlineVariant),
            // Merged so the button reads as one control that also says
            // whether the list is open.
            MergeSemantics(
              child: Semantics(
                expanded: _expanded,
                child: TextButton.icon(
                  key: const Key('date-picker-day-items-toggle'),
                  onPressed: () => setState(() => _expanded = !_expanded),
                  iconAlignment: IconAlignment.end,
                  icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
                  label: Text(
                    _expanded
                        ? l10n.datePickerShowLess
                        : l10n.datePickerShowMore(overflow),
                  ),
                  style: TextButton.styleFrom(
                    minimumSize: const Size.fromHeight(40),
                    shape: const RoundedRectangleBorder(),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

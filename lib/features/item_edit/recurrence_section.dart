import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/clock.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/calendar_aware_date_picker.dart';
import '../common/localized_recurrence.dart';
import '../common/localized_dates.dart';

/// Edit a repeat interval directly or adjust it one step at a time.
class IntervalStepper extends StatelessWidget {
  const IntervalStepper({
    required this.recurrence,
    required this.interval,
    required this.onChanged,
    super.key,
  });

  final Recurrence recurrence;
  final int interval;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _RepeatNumberField(
      value: interval,
      minimum: 1,
      label: (n) => recurrence.localizedInterval(l10n, n),
      decreaseTooltip: l10n.decreaseRepeatInterval,
      increaseTooltip: l10n.increaseRepeatInterval,
      onChanged: onChanged,
    );
  }
}

class _RepeatNumberField extends StatefulWidget {
  const _RepeatNumberField({
    required this.value,
    required this.minimum,
    required this.label,
    required this.decreaseTooltip,
    required this.increaseTooltip,
    required this.onChanged,
  });

  final int value;
  final int minimum;
  final String Function(int) label;
  final String decreaseTooltip;
  final String increaseTooltip;
  final ValueChanged<int> onChanged;

  @override
  State<_RepeatNumberField> createState() => _RepeatNumberFieldState();
}

class _RepeatNumberFieldState extends State<_RepeatNumberField> {
  static const _max = 999;
  late final _controller = TextEditingController(text: widget.value.toString());
  late final FocusNode _focus = FocusNode(
    onKeyEvent: (_, event) {
      if (event is KeyDownEvent &&
          event.logicalKey == LogicalKeyboardKey.escape) {
        _controller.text = widget.value.toString();
        _focus.unfocus();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    },
  )..addListener(_onFocusChange);

  @override
  void didUpdateWidget(_RepeatNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value &&
        widget.value.toString() != _controller.text) {
      _controller.text = widget.value.toString();
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  int? get _validDraft {
    final value = int.tryParse(_controller.text, radix: 10);
    // Preserve imported rules, including COUNT=1 and values above 999.
    if (value == null || value < 1) return null;
    if (value == widget.value) return value;
    return value >= widget.minimum && value <= _max ? value : null;
  }

  void _onFocusChange() {
    final next = _validDraft;
    if (!_focus.hasFocus && next != null) _apply(next);
  }

  void _step(int delta) {
    final value = _validDraft;
    if (value == null ||
        (delta < 0 ? value <= widget.minimum : value >= _max)) {
      return;
    }
    _apply(value + delta);
  }

  void _apply(int next) {
    _controller.text = next.toString();
    if (next != widget.value) widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final errorColor = Theme.of(context).colorScheme.error;
    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: errorColor, width: 1.5),
    );
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, _, _) {
        final value = _validDraft;
        final base = int.tryParse(_controller.text, radix: 10) ?? widget.value;
        final label = widget.label(base);
        // Some singular forms omit the number entirely (e.g. "Every day").
        final parts = label.split(base.toString());
        final prefix = parts.first.trim();
        final suffix = parts.length > 1 ? parts.last.trim() : '';
        return TextFieldTapRegion(
          groupId: _focus,
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              if (prefix.isNotEmpty) Text(prefix),
              Row(
                key: const ValueKey('number-controls'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: widget.decreaseTooltip,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: value == null || value <= widget.minimum
                        ? null
                        : () => _step(-1),
                  ),
                  SizedBox(
                    width: 32 + MediaQuery.textScalerOf(context).scale(40),
                    child: Semantics(
                      label: label,
                      child: TextField(
                        groupId: _focus,
                        controller: _controller,
                        focusNode: _focus,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        selectAllOnFocus: true,
                        textAlign: TextAlign.center,
                        onTapOutside: (_) => _focus.unfocus(),
                        decoration: InputDecoration(
                          enabledBorder: value == null ? errorBorder : null,
                          focusedBorder: value == null ? errorBorder : null,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: widget.increaseTooltip,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: value == null || value >= _max
                        ? null
                        : () => _step(1),
                  ),
                ],
              ),
              if (suffix.isNotEmpty) Text(suffix),
              if (value == null)
                SizedBox(
                  width: double.infinity,
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.repeatNumberRangeError(widget.minimum),
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: errorColor),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Structured-pattern qualifier editor. Weekly → which weekdays; monthly →
/// day-of-month vs Nth-weekday. Daily/yearly have no qualifier and render
/// nothing. State is derived from the item, never held locally, so it stays
/// in sync with the committed draft (matching the other recurrence pickers).
class RecurrencePatternEditor extends StatelessWidget {
  const RecurrencePatternEditor({
    required this.recurrence,
    required this.byWeekdays,
    required this.monthlyWeek,
    required this.monthlyWeekday,
    required this.onWeekdaysChanged,
    required this.onDayOfMonth,
    required this.onNthWeekday,
    this.anchor,
    this.monthDay,
    this.onLastDay,
    super.key,
  });

  final Recurrence recurrence;
  final List<int> byWeekdays;
  final int? monthlyWeek;
  final int? monthlyWeekday;

  /// The date the series counts from and its [RecurrenceRule.monthDay]:
  /// which day of the month the chips name.
  final DateTime? anchor;
  final int? monthDay;
  final ValueChanged<List<int>> onWeekdaysChanged;
  final VoidCallback onDayOfMonth;

  /// Repeats on every month's last day, or null where that is not offered.
  final VoidCallback? onLastDay;
  final void Function(int week, int weekday) onNthWeekday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    Widget labelled(String label, Widget child) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );

    switch (recurrence) {
      case Recurrence.weekly:
        return labelled(
          l10n.repeatOn,
          Wrap(
            spacing: 6,
            children: [
              for (var d = 1; d <= 7; d++)
                FilterChip(
                  label: Text(localizedWeekday(d, l10n, short: true)),
                  selected: byWeekdays.contains(d),
                  onSelected: (sel) {
                    final next = [...byWeekdays];
                    sel ? next.add(d) : next.remove(d);
                    next.sort();
                    onWeekdaysChanged(next);
                  },
                ),
            ],
          ),
        );
      case Recurrence.monthly:
        final isNth = monthlyWeek != null && monthlyWeekday != null;
        final rule = RecurrenceRule(
          frequency: recurrence,
          monthlyWeek: monthlyWeek,
          monthlyWeekday: monthlyWeekday,
          monthDay: monthDay,
        );
        final anchor = this.anchor;
        final isLast = anchor != null && rule.isOnLastDay(anchor);
        final day = anchor == null
            ? null
            : isNth || isLast
            ? anchor.day
            : rule.intendedDay(anchor);
        return labelled(
          l10n.repeatMonthlyOn,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  // On the 31st this is the last day, which has its own chip.
                  if (day != 31 || onLastDay == null)
                    ChoiceChip(
                      label: Text(
                        day == null
                            ? l10n.repeatDayOfMonth
                            : l10n.repeatOnDayNumber(day),
                      ),
                      selected: !isNth && !isLast,
                      onSelected: (selected) {
                        if (selected) onDayOfMonth();
                      },
                    ),
                  if (anchor != null && onLastDay != null)
                    ChoiceChip(
                      label: Text(l10n.repeatLastDay),
                      selected: isLast,
                      onSelected: (selected) {
                        if (selected) onLastDay!();
                      },
                    ),
                  ChoiceChip(
                    label: Text(l10n.repeatDayOfWeek),
                    selected: isNth,
                    onSelected: (_) => onNthWeekday(
                      monthlyWeek ?? 1,
                      monthlyWeekday ?? DateTime.monday,
                    ),
                  ),
                ],
              ),
              if (isNth)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      DropdownButton<int>(
                        isExpanded: true,
                        itemHeight: null,
                        value: monthlyWeek,
                        onChanged: (v) => onNthWeekday(v!, monthlyWeekday!),
                        items: [
                          for (final week in const [1, 2, 3, 4, 5, -1])
                            DropdownMenuItem(
                              value: week,
                              child: Text(localizedMonthlyOrdinal(week, l10n)),
                            ),
                        ],
                      ),
                      DropdownButton<int>(
                        isExpanded: true,
                        itemHeight: null,
                        value: monthlyWeekday,
                        onChanged: (v) => onNthWeekday(monthlyWeek!, v!),
                        items: [
                          for (var d = 1; d <= 7; d++)
                            DropdownMenuItem(
                              value: d,
                              child: Text(
                                localizedWeekday(d, l10n, short: true),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      case Recurrence.daily:
      case Recurrence.yearly:
        return const SizedBox.shrink();
    }
  }
}

/// "Ends" control for a recurring item: Never / On date / After N times.
///
/// The mode is derived from the item (`until` set → date, `count` set →
/// count, neither → never) rather than held as local state, so it always
/// reflects the committed draft. Count is floored at 2 — "after 1" would
/// mean the item never repeats, which is just turning recurrence off.
class RecurrenceEndPicker extends ConsumerWidget {
  const RecurrenceEndPicker({
    required this.until,
    required this.count,
    required this.onNever,
    required this.onUntil,
    required this.onCount,
    this.excludeId,
    super.key,
  });

  /// The repeating item, left out of what the date picker marks as busy.
  final String? excludeId;
  final DateTime? until;
  final int? count;
  final VoidCallback onNever;
  final ValueChanged<DateTime> onUntil;
  final ValueChanged<int> onCount;

  static const _minCount = 2;

  Future<void> _pickDate(BuildContext context, WidgetRef ref) async {
    final now = ref.read(clockProvider).now();
    final lastDate = now.add(const Duration(days: 365 * 10));
    final seed = until ?? now.add(const Duration(days: 30));
    final picked = await showCalendarAwareDatePicker(
      context: context,
      firstDate: now,
      lastDate: lastDate,
      initialDate: seed.isBefore(now)
          ? now
          : (seed.isAfter(lastDate) ? lastDate : seed),
      excludeId: excludeId,
    );
    if (picked != null) onUntil(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.repeatEnds,
          style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: Text(l10n.repeatNever),
              selected: until == null && count == null,
              onSelected: (_) => onNever(),
            ),
            ChoiceChip(
              label: Text(l10n.repeatOnDate),
              selected: until != null,
              onSelected: (_) => _pickDate(context, ref),
            ),
            ChoiceChip(
              label: Text(l10n.repeatAfterCount),
              selected: count != null,
              onSelected: (_) => onCount(count ?? _minCount),
            ),
          ],
        ),
        if (until != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: InkWell(
              onTap: () => _pickDate(context, ref),
              child: Row(
                children: [
                  Icon(Icons.event_busy, size: 18, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.repeatLastOnDate(
                        DateFormat.yMMMd(l10n.dateLocaleName).format(until!),
                      ),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (count != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: _RepeatNumberField(
              value: count!,
              minimum: _minCount,
              label: l10n.repeatAfterOccurrences,
              decreaseTooltip: l10n.decreaseRepeatCount,
              increaseTooltip: l10n.increaseRepeatCount,
              onChanged: onCount,
            ),
          ),
      ],
    );
  }
}

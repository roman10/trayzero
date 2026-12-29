import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import 'engage_controller.dart';

/// Desktop's Time and Energy filters, always visible above the Next actions
/// list instead of behind the Time & energy sheet. They drive the same
/// [EngageFilter] fields the sheet does.
class InlineTimeEnergy extends ConsumerWidget {
  const InlineTimeEnergy({super.key, required this.filter});
  final EngageFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final controller = ref.read(engageFilterProvider.notifier);
    // "Show what fits" owns the time limit while it is on, so no time choice
    // reads as selected.
    final fitting = filter.fitNextEvent;
    final times = <(int?, String)>[
      (null, l.filterAnyTime),
      (5, l.filterUnder5m),
      (15, l.filterUnder15m),
      (30, l.filterUnder30m),
      (60, l.filterUnder1h),
    ];
    final energies = <(Energy?, String)>[
      (null, l.filterAnyEnergy),
      (Energy.low, l.energyLow),
      (Energy.medium, l.energyMedium),
      (Energy.high, l.energyHigh),
    ];
    return LayoutBuilder(
      builder: (context, constraints) => _buildWrap(
        constraints.maxWidth,
        l,
        controller,
        fitting,
        times,
        energies,
      ),
    );
  }

  Widget _buildWrap(
    double maxWidth,
    AppLocalizations l,
    EngageFilterController controller,
    bool fitting,
    List<(int?, String)> times,
    List<(Energy?, String)> energies,
  ) {
    return Wrap(
      key: const Key('engage-inline-time-energy'),
      spacing: 20,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilterPicker<int?>(
          maxWidth: maxWidth,
          label: l.filterTime,
          options: [
            for (final (v, text) in times)
              (
                value: v,
                text: text,
                key: Key('engage-time-${v ?? 'any'}'),
                selected: !fitting && filter.maxTimeMinutes == v,
                semanticsLabel: null,
              ),
          ],
          onPick: controller.setMaxTime,
        ),
        FilterPicker<Energy?>(
          maxWidth: maxWidth,
          label: l.energySection,
          options: [
            for (final (v, text) in energies)
              (
                value: v,
                text: text,
                key: Key('engage-energy-${v?.name ?? 'any'}'),
                selected: filter.energy == v,
                semanticsLabel: null,
              ),
          ],
          onPick: controller.setEnergy,
        ),
      ],
    );
  }
}

/// One choice of a [FilterPicker]. [semanticsLabel], when set, is what a
/// screen reader says instead of [text] (a bare "15m" needs words).
typedef FilterOption<T> = ({
  T value,
  String text,
  Key key,
  bool selected,
  String? semanticsLabel,
});

/// A label and a row of mutually exclusive options in one rounded track.
class FilterPicker<T> extends StatelessWidget {
  const FilterPicker({
    super.key,
    required this.maxWidth,
    required this.label,
    required this.options,
    required this.onPick,
    this.optionPadding = defaultOptionPadding,
  });
  final double maxWidth;
  final String label;
  final List<FilterOption<T>> options;
  final ValueChanged<T> onPick;

  /// Space either side of each option's text.
  final double optionPadding;

  static const defaultOptionPadding = 10.0;

  /// Room between the label and the track, and around the track's options.
  static const labelGap = 8.0;
  static const trackPadding = 2.0;

  /// The options' text style; [selected] is bolder.
  static TextStyle optionStyle({required bool selected}) => TextStyle(
    fontSize: 12.5,
    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // In a very narrow window the options scroll sideways rather than overflow.
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: _row(scheme),
      ),
    );
  }

  Widget _row(ColorScheme scheme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(width: labelGap),
        Container(
          padding: const EdgeInsets.all(trackPadding),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final o in options)
                Semantics(
                  button: true,
                  selected: o.selected,
                  child: InkWell(
                    key: o.key,
                    borderRadius: BorderRadius.circular(6),
                    onTap: () => onPick(o.value),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: optionPadding,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: o.selected ? scheme.surface : null,
                        border: o.selected
                            ? Border.all(color: scheme.outlineVariant)
                            : null,
                      ),
                      child: Text(
                        o.text,
                        semanticsLabel: o.semanticsLabel,
                        style: optionStyle(selected: o.selected).copyWith(
                          color: o.selected
                              ? scheme.onSurface
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

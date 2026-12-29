import 'package:material_ui/material_ui.dart';

import 'desktop_menu.dart';

/// A quiet text button in the bar ("Reset").
class FilterBarTextButton extends StatelessWidget {
  const FilterBarTextButton({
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

/// A choice in a [FilterBarChip]'s menu; [key] finds it in tests.
typedef FilterChipEntry<T> = ({T value, String text, bool checked, Key? key});

/// A compact filter chip in the bar: "Context  All ⌄", opening a menu of
/// the choices (Enter, Space or a click; ↑↓ and Enter in the menu). Once it
/// filters ([active]) it is tinted and, with [onClear], ends in an ✕ that
/// clears it in one click.
class FilterBarChip<T> extends StatelessWidget {
  const FilterBarChip({
    super.key,
    required this.label,
    required this.value,
    required this.tooltip,
    required this.entries,
    required this.onPick,
    this.active = false,
    this.onClear,
    this.clearTooltip,
    this.maxLabelWidth = 90,
  });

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
  final List<FilterChipEntry<T>> entries;
  final ValueChanged<T> onPick;
  final bool active;
  final VoidCallback? onClear;
  final String? clearTooltip;

  /// Room for [label], at any text size, before it is cut short.
  final double maxLabelWidth;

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
              constraints: BoxConstraints(maxWidth: maxLabelWidth),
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

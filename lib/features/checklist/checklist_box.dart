import 'package:material_ui/material_ui.dart';

/// The square a checklist item is ticked with. Tasks have a round one
/// ([CompleteCircle]), so the two never read as the same thing.
class ChecklistBox extends StatelessWidget {
  const ChecklistBox({required this.done, this.size = 18, super.key});

  final bool done;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 120),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: done ? scheme.primary : scheme.primary.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(size * .26),
        border: Border.all(
          color: done ? scheme.primary : scheme.outline,
          width: 1.5,
        ),
      ),
      child: done
          ? Icon(Icons.check, size: size * .72, color: scheme.onPrimary)
          : null,
    );
  }
}

/// [style] for an item that is ticked: struck through and quieter, in place.
TextStyle checklistItemStyle(
  BuildContext context,
  TextStyle style, {
  required bool done,
}) {
  if (!done) return style;
  final muted = Theme.of(context).colorScheme.onSurfaceVariant;
  return style.copyWith(
    color: muted,
    decoration: TextDecoration.lineThrough,
    decorationColor: muted,
  );
}

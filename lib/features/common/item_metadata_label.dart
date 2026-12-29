import 'package:material_ui/material_ui.dart';

/// An icon and label that can wrap within a card's available width.
class ItemMetadataLabel extends StatelessWidget {
  const ItemMetadataLabel({
    required this.text,
    required this.style,
    this.icon,
    this.iconSize = 12,
    this.maxLines,
    this.suffix,
    super.key,
  });

  final String text;
  final TextStyle style;
  final IconData? icon;
  final double iconSize;
  final int? maxLines;

  /// A detail of [text] shown after it, such as a step's section within its
  /// Project (ADR 0015). The label then keeps to one line: [text] ellipsizes
  /// first, and the suffix keeps up to half the width.
  final String? suffix;

  /// Joins [text] and [suffix] where the full label is spelled out.
  static String joined(String text, String? suffix) =>
      suffix == null ? text : '$text$_separator$suffix';

  static const _separator = ' › ';

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (icon != null) ...[
        // Align the icon with the first text line as text scales.
        Padding(
          padding: EdgeInsets.only(
            top:
                (MediaQuery.textScalerOf(context).scale(style.fontSize ?? 12) *
                            (style.height ?? 1.2) -
                        iconSize)
                    .clamp(0, double.infinity) /
                2,
          ),
          child: Icon(icon, size: iconSize, color: style.color),
        ),
        const SizedBox(width: 4),
      ],
      Flexible(
        child: switch (suffix) {
          null => Text(
            text,
            style: style,
            maxLines: maxLines,
            overflow: maxLines == null
                ? TextOverflow.clip
                : TextOverflow.ellipsis,
          ),
          final suffix => Semantics(
            label: joined(text, suffix),
            excludeSemantics: true,
            child: LayoutBuilder(
              builder: (context, constraints) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(child: _line(text, hug: true)),
                  _line(_separator),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth / 2,
                    ),
                    child: _line(suffix, hug: true),
                  ),
                ],
              ),
            ),
          ),
        },
      ),
    ],
  );

  // [hug] sizes the line to its glyphs, so a shortened text leaves no gap
  // after its ellipsis. The separator keeps its spaces, which hugging drops.
  Widget _line(String text, {bool hug = false}) => Text(
    text,
    style: style,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    textWidthBasis: hug ? TextWidthBasis.longestLine : TextWidthBasis.parent,
  );
}

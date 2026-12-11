import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import 'desktop_capture_scope.dart';
import 'item_list_selection.dart';

/// The keys a desktop list's status bar can name (see `ItemListKeys`).
enum ItemListKeyHint {
  /// J and K.
  move,

  /// Space.
  complete,

  /// E.
  edit,

  /// M.
  moveToProject,

  /// S: to a section, in a list that has sections (ADR 0025).
  moveToSection,
}

/// Height of the status bar at 1x text.
const itemListStatusBarHeight = 30.0;

/// The strip at the foot of a desktop list (idea 8 of the desktop workspace
/// proposal): on the left how many items show and, when filters hide some,
/// how many with a way to clear them; on the right the keys that work on the
/// page. The keys give way first when the list is narrow. Only in the full
/// desktop shell, beside the sidebar.
class ItemListStatusBar extends StatelessWidget {
  const ItemListStatusBar({
    required this.summary,
    required this.keys,
    this.hidden,
    this.onClearFilters,
    super.key,
  });

  /// How many items show ("7 next actions").
  final String summary;

  /// How many filters hide, in words, or null when none.
  final String? hidden;

  /// Shown as "Clear filters" after [hidden].
  final VoidCallback? onClearFilters;

  /// The keys that work on this list, in this order. Space and M drop out
  /// while the selected row offers no such action (a past-due Calendar item
  /// needs a new decision instead).
  final List<ItemListKeyHint> keys;

  @override
  Widget build(BuildContext context) {
    // Only beside the sidebar: the full desktop shell, whose toolbar has the
    // capture field. A window that falls back to the navigation rail (narrow,
    // or at large text) shows its lists as it does on a tablet.
    if (!DesktopCaptureScope.isActive(context)) return const SizedBox.shrink();
    final selection = ItemListSelectionScope.maybeOf(context);
    if (selection == null) return _build(context, keys);
    return ListenableBuilder(
      listenable: selection,
      builder: (context, _) => _build(
        context,
        _keysFor(selection),
        selected: selection.batch.value.length,
      ),
    );
  }

  List<ItemListKeyHint> _keysFor(ItemListSelection selection) {
    // Rows selected together: the keys for one item do nothing.
    final sections = selection.moveToSection != null;
    if (selection.batching) {
      return [
        for (final key in keys)
          if (key == ItemListKeyHint.move ||
              (key == ItemListKeyHint.moveToSection && sections))
            key,
      ];
    }
    final selected = selection.selectedId;
    if (selected == null || !selection.rows.contains(selected)) {
      return [
        for (final key in keys)
          if (key != ItemListKeyHint.moveToSection || sections) key,
      ];
    }
    final actions = selection.actionsFor(selected);
    return [
      for (final key in keys)
        if (switch (key) {
          ItemListKeyHint.complete => actions.complete != null,
          ItemListKeyHint.moveToProject => actions.moveToProject != null,
          ItemListKeyHint.moveToSection => sections,
          ItemListKeyHint.move || ItemListKeyHint.edit => true,
        })
          key,
    ];
  }

  /// [selected] is how many rows are selected together, shown after the
  /// count ("7 next actions · 3 selected").
  Widget _build(
    BuildContext context,
    List<ItemListKeyHint> keys, {
    int selected = 0,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final summary = selected >= 2
        ? '${this.summary} · ${l.selectionCountTitle(selected)}'
        : this.summary;
    final textScaler = MediaQuery.textScalerOf(context);
    final scale = math.max(1.0, textScaler.scale(12) / 12);
    final style = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
    final clear = onClearFilters;
    final hints = [
      for (final key in keys)
        switch (key) {
          ItemListKeyHint.move => (const ['J', 'K'], l.listKeysMoveHint),
          ItemListKeyHint.complete => ([l.keySpace], l.complete),
          ItemListKeyHint.edit => (const ['E'], l.editTitle),
          ItemListKeyHint.moveToProject => (const ['M'], l.projectPickerTitle),
          ItemListKeyHint.moveToSection => (
            const ['S'],
            l.somedayMoveToSection,
          ),
        },
    ];
    final left = Text.rich(
      TextSpan(
        children: [
          TextSpan(text: summary),
          if (hidden case final hidden?) TextSpan(text: ' · $hidden'),
        ],
      ),
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    final clearStyle = (theme.textTheme.labelLarge ?? const TextStyle())
        .copyWith(fontSize: 12, fontWeight: FontWeight.w600);
    return Container(
      constraints: BoxConstraints(minHeight: itemListStatusBarHeight * scale),
      padding: const EdgeInsetsDirectional.fromSTEB(18, 2, 14, 2),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // The counts come first: the hints show only when both fit.
          final base = DefaultTextStyle.of(context).style;
          double measure(String text, TextStyle style) {
            final painter = TextPainter(
              text: TextSpan(text: text, style: base.merge(style)),
              textDirection: Directionality.of(context),
              textScaler: textScaler,
              maxLines: 1,
            )..layout();
            final width = painter.width;
            painter.dispose();
            return width;
          }

          final countsWidth =
              measure(hidden == null ? summary : '$summary · $hidden', style) +
              (clear == null
                  ? 0
                  : 6 + 12 + measure(l.clearFilters, clearStyle));
          final showHints =
              hints.isNotEmpty &&
              countsWidth +
                      _hintGap +
                      _hintsWidth(hints, style, measure, scale) <=
                  constraints.maxWidth;
          return Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(child: left),
                    if (clear != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 6),
                        child: TextButton(
                          onPressed: clear,
                          style: TextButton.styleFrom(
                            foregroundColor: scheme.primary,
                            visualDensity: VisualDensity.compact,
                            minimumSize: Size(0, 24 * scale),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            textStyle: clearStyle,
                          ),
                          child: Text(l.clearFilters),
                        ),
                      ),
                  ],
                ),
              ),
              if (showHints)
                for (final (caps, label) in hints) ...[
                  const SizedBox(width: _hintGap),
                  _Hint(caps: caps, label: label, style: style),
                ],
            ],
          );
        },
      ),
    );
  }

  static const _hintGap = 14.0;

  static double _hintsWidth(
    List<(List<String>, String)> hints,
    TextStyle style,
    double Function(String text, TextStyle style) measure,
    double scale,
  ) {
    var width = _hintGap * math.max(0, hints.length - 1);
    for (final (caps, label) in hints) {
      for (final cap in caps) {
        width +=
            math.max(
              KeyCap.minWidth * scale,
              measure(cap, KeyCap.textStyle) + KeyCap.horizontalPadding * 2,
            ) +
            KeyCap.gap;
      }
      width += 1 + measure(label, style);
    }
    // Room for rounding.
    return width + 4;
  }
}

/// One key hint: its key caps, then what it does.
class _Hint extends StatelessWidget {
  const _Hint({required this.caps, required this.label, required this.style});

  final List<String> caps;
  final String label;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${caps.join(' ')}: $label',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final cap in caps) ...[
          KeyCap(cap),
          const SizedBox(width: KeyCap.gap),
        ],
        const SizedBox(width: 1),
        Text(label, style: style, maxLines: 1, softWrap: false),
      ],
    ),
  );
}

/// A key name in a small box, as on the keyboard.
class KeyCap extends StatelessWidget {
  const KeyCap(this.text, {super.key});

  final String text;

  static const minWidth = 18.0;
  static const horizontalPadding = 5.0;
  static const gap = 4.0;
  static const textStyle = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1,
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final scale = math.max(
      1.0,
      MediaQuery.textScalerOf(context).scale(11) / 11,
    );
    return Container(
      constraints: BoxConstraints(minWidth: minWidth * scale),
      padding: const EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(4),
        // The key's lower edge.
        boxShadow: [
          BoxShadow(color: scheme.outlineVariant, offset: const Offset(0, 1)),
        ],
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        style: textStyle.copyWith(color: scheme.onSurfaceVariant),
      ),
    );
  }
}

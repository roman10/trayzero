import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gen/app_localizations.dart';
import '../settings/settings_controller.dart' show showKeyHintsProvider;
import 'compact_close_button.dart';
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
/// proposal): how many rows are selected together, how many items filters
/// hide with a way to clear them, and the keys that work on the page, with a
/// ✕ that closes them everywhere (see [showKeyHintsProvider]). The page's bar
/// already says how many items show. Keys give way, last first, when the list
/// is narrow; with nothing to say the strip is not there. Only in the full
/// desktop shell, beside the sidebar.
class ItemListStatusBar extends ConsumerWidget {
  // Not const: the list publishes its rows' actions without notifying, so the
  // strip must rebuild whenever the list does.
  // ignore: prefer_const_constructors_in_immutables
  ItemListStatusBar({
    required this.keys,
    this.hidden,
    this.onClearFilters,
    super.key,
  });

  /// How many filters hide, in words, or null when none.
  final String? hidden;

  /// Shown as "Clear filters" after [hidden].
  final VoidCallback? onClearFilters;

  /// The keys that work on this list, in this order. Space and M drop out
  /// while the selected row offers no such action (a past-due Calendar item
  /// needs a new decision instead).
  final List<ItemListKeyHint> keys;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Only beside the sidebar: the full desktop shell, whose toolbar has the
    // capture field. A window that falls back to the navigation rail (narrow,
    // or at large text) shows its lists as it does on a tablet.
    if (!DesktopCaptureScope.isActive(context)) return const SizedBox.shrink();
    final showHints = ref.watch(showKeyHintsProvider);
    final selection = ItemListSelectionScope.maybeOf(context);
    if (selection == null) return _build(context, showHints ? keys : const []);
    return ListenableBuilder(
      listenable: selection,
      builder: (context, _) => _build(
        context,
        showHints ? _keysFor(selection) : const [],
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

  /// [selected] is how many rows are selected together ("3 selected").
  Widget _build(
    BuildContext context,
    List<ItemListKeyHint> keys, {
    int selected = 0,
  }) {
    final clear = onClearFilters;
    final l = AppLocalizations.of(context);
    final info = [
      if (selected >= 2) l.selectionCountTitle(selected),
      ?hidden,
    ].join(' · ');
    final hasInfo = info.isNotEmpty || clear != null;
    if (!hasInfo && keys.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textScaler = MediaQuery.textScalerOf(context);
    final scale = math.max(1.0, textScaler.scale(12) / 12);
    final style = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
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
    final clearStyle = (theme.textTheme.labelLarge ?? const TextStyle())
        .copyWith(fontSize: 12, fontWeight: FontWeight.w600);
    return LayoutBuilder(
      builder: (context, constraints) {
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

        // What the filters hide comes first: the hints that still fit beside
        // it show, with their ✕.
        final infoWidth = !hasInfo
            ? 0.0
            : measure(info, style) +
                  (clear == null
                      ? 0
                      : 6 + 12 + measure(l.clearFilters, clearStyle)) +
                  _hintGap;
        final room =
            constraints.maxWidth -
            _padding.horizontal -
            infoWidth -
            CompactCloseButton.extent(context);
        var fitting = hints.length;
        while (fitting > 0 &&
            _hintsWidth(hints.take(fitting), style, measure, scale) > room) {
          fitting--;
        }
        if (!hasInfo && fitting == 0) return const SizedBox.shrink();
        return Container(
          constraints: BoxConstraints(
            minHeight: itemListStatusBarHeight * scale,
          ),
          padding: _padding,
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            children: [
              if (hasInfo)
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          info,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
                      ),
                      if (clear != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 6),
                          child: TextButton(
                            onPressed: clear,
                            style: TextButton.styleFrom(
                              foregroundColor: scheme.primary,
                              visualDensity: VisualDensity.compact,
                              minimumSize: Size(0, 24 * scale),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              textStyle: clearStyle,
                            ),
                            child: Text(l.clearFilters),
                          ),
                        ),
                    ],
                  ),
                ),
              for (final (i, (caps, label)) in hints.take(fitting).indexed) ...[
                if (hasInfo || i > 0) const SizedBox(width: _hintGap),
                _Hint(caps: caps, label: label, style: style),
              ],
              if (fitting > 0) ...[
                if (!hasInfo) const Spacer(),
                const HideKeyHintsButton(),
              ],
            ],
          ),
        );
      },
    );
  }

  static const _padding = EdgeInsetsDirectional.fromSTEB(18, 0, 8, 0);
  static const _hintGap = 14.0;

  static double _hintsWidth(
    Iterable<(List<String>, String)> hints,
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

/// The ✕ after the key hints: closes them under every desktop list and in
/// Clarify, until the macOS View menu or the command palette shows them
/// again.
class HideKeyHintsButton extends ConsumerWidget {
  const HideKeyHintsButton({this.onHidden, super.key});

  /// Runs once they are hidden: the button, and any focus on it, is gone.
  final VoidCallback? onHidden;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CompactCloseButton(
    tooltip: AppLocalizations.of(context).hideKeyHints,
    onPressed: () {
      ref.read(showKeyHintsProvider.notifier).set(false);
      onHidden?.call();
    },
  );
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

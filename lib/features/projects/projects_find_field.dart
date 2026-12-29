import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/platform_capabilities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/page_find_field.dart';

/// Width of the find field in the desktop page bar.
const projectsFindBarWidth = 200.0;

/// "Find a project": narrows a list of projects to those whose title,
/// outcome or Area matches (see `projectsMatchingQuery`). [compact] is the
/// desktop page bar's field; otherwise it is the phone field under the app
/// bar. The text is the caller's, and is not kept when the page closes.
///
/// Esc clears the text, then (with [escapeLeavesField]) leaves the field.
/// With [findShortcut], ⌘F
/// (Ctrl+F) on the page focuses this field instead of opening Search.
class ProjectsFindField extends StatefulWidget {
  const ProjectsFindField({
    required this.controller,
    required this.focusNode,
    this.compact = false,
    this.findShortcut = false,
    this.autofocus = false,
    this.escapeLeavesField = true,
    this.onSubmitted,
    this.fieldKey,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool compact;
  final bool findShortcut;
  final bool autofocus;

  /// False in a dialog, so Esc in an empty field closes the dialog.
  final bool escapeLeavesField;
  final ValueChanged<String>? onSubmitted;
  final Key? fieldKey;

  @override
  State<ProjectsFindField> createState() => _ProjectsFindFieldState();
}

class _ProjectsFindFieldState extends State<ProjectsFindField>
    with WidgetsBindingObserver {
  /// Whether the on-screen keyboard was up at the last metrics change.
  bool _keyboardUp = false;

  @override
  void initState() {
    super.initState();
    if (!isDesktop) WidgetsBinding.instance.addObserver(this);
    widget.controller.addListener(_changed);
    if (widget.findShortcut) registerPageFindField(widget.focusNode);
  }

  @override
  void didUpdateWidget(ProjectsFindField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
    if (old.findShortcut != widget.findShortcut ||
        old.focusNode != widget.focusNode) {
      if (old.findShortcut) unregisterPageFindField(old.focusNode);
      if (widget.findShortcut) registerPageFindField(widget.focusNode);
    }
  }

  /// On a phone, hiding the keyboard (Back on Android, the keyboard's own
  /// dismiss key) leaves the field focused, and a menu or page that closes
  /// later hands focus back to it, raising the keyboard again unasked. So
  /// the field lets go of focus when the keyboard goes away.
  @override
  void didChangeMetrics() {
    final view = View.maybeOf(context);
    if (view == null) return;
    final up = view.viewInsets.bottom > 0;
    if (_keyboardUp && !up && widget.focusNode.hasFocus) {
      widget.focusNode.unfocus();
    }
    _keyboardUp = up;
  }

  @override
  void dispose() {
    if (!isDesktop) WidgetsBinding.instance.removeObserver(this);
    widget.controller.removeListener(_changed);
    if (widget.findShortcut) unregisterPageFindField(widget.focusNode);
    super.dispose();
  }

  /// The clear button follows the text.
  void _changed() {
    if (mounted) setState(() {});
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        // An input method uses Esc to cancel its candidate.
        widget.controller.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    if (widget.controller.text.isNotEmpty) {
      widget.controller.clear();
    } else if (!widget.escapeLeavesField) {
      return KeyEventResult.ignored;
    } else {
      widget.focusNode.unfocus(
        disposition: UnfocusDisposition.previouslyFocusedChild,
      );
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final compact = widget.compact;
    final radius = BorderRadius.circular(compact ? 7 : 12);
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: compact
          ? BorderSide(color: color, width: width)
          : BorderSide.none,
    );
    final clear = widget.controller.text.isEmpty
        ? null
        : IconButton(
            key: const Key('projects-find-clear'),
            tooltip: l10n.clearSearch,
            iconSize: compact ? 16 : 20,
            style: compact
                ? IconButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    minimumSize: const Size.square(26),
                    maximumSize: const Size.square(26),
                    padding: EdgeInsets.zero,
                  )
                : null,
            icon: const Icon(Icons.close),
            onPressed: () {
              widget.controller.clear();
              widget.focusNode.requestFocus();
            },
          );
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: TextField(
        key: widget.fieldKey,
        controller: widget.controller,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        textInputAction: TextInputAction.search,
        onSubmitted: widget.onSubmitted,
        style: compact ? const TextStyle(fontSize: 13) : null,
        decoration: InputDecoration(
          isDense: compact,
          filled: true,
          fillColor: compact
              ? scheme.surfaceContainerLowest
              : scheme.surfaceContainerHigh,
          hintText: l10n.projectsFindHint,
          hintMaxLines: 1,
          hintStyle: TextStyle(
            color: scheme.onSurfaceVariant,
            overflow: TextOverflow.ellipsis,
          ),
          contentPadding: compact
              ? const EdgeInsets.symmetric(vertical: 8)
              : const EdgeInsets.symmetric(vertical: 12),
          prefixIcon: Icon(
            Icons.search,
            size: compact ? 17 : 22,
            color: scheme.onSurfaceVariant,
          ),
          prefixIconConstraints: BoxConstraints(minWidth: compact ? 32 : 48),
          suffixIcon: clear == null
              ? null
              : Padding(
                  padding: EdgeInsetsDirectional.only(end: compact ? 4 : 0),
                  child: clear,
                ),
          suffixIconConstraints: compact ? const BoxConstraints() : null,
          border: border(scheme.outlineVariant, 1),
          enabledBorder: border(scheme.outlineVariant, 1),
          focusedBorder: border(scheme.primary, compact ? 2 : 0),
        ),
      ),
    );
  }
}

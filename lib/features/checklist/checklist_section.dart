import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/platform_capabilities.dart';
import '../../domain/checklist_text.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/desktop_menu.dart';
import 'checklist_box.dart';
import 'checklist_draft.dart';
import 'checklist_inline.dart';

/// The checklist in the item editor, under the notes, in both of its layouts
/// (ADR 0037). Nothing while the task has no checklist, except the offer to
/// take one from the notes.
class ChecklistSection extends StatelessWidget {
  const ChecklistSection({
    required this.draft,
    required this.notes,
    required this.onFromNotes,
    required this.onRemoved,
    required this.onDeleted,
    required this.onTurnIntoProject,
    required this.onComplete,
    this.addButton = false,
    super.key,
  });

  final ChecklistDraft draft;

  /// The notes as typed, checked for `[ ]` lines.
  final TextEditingController notes;
  final VoidCallback onFromNotes;

  /// A stored line, or all of them, went: the editor offers Undo.
  final ValueChanged<ChecklistItem> onRemoved;
  final ValueChanged<List<ChecklistItem>> onDeleted;

  /// Null where the task cannot become a project.
  final VoidCallback? onTurnIntoProject;

  /// Null once the task is complete.
  final VoidCallback? onComplete;

  /// Whether to show "Add checklist" here while there is none. The phone
  /// form has it beside the attachment buttons.
  final bool addButton;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      ValueListenableBuilder(
        valueListenable: notes,
        builder: (context, value, _) {
          final count = splitChecklistNotes(value.text).lines.length;
          if (count == 0) return const SizedBox.shrink();
          return Align(
            alignment: AlignmentDirectional.centerStart,
            child: _QuietButton(
              key: const Key('checklist-from-notes'),
              icon: Icons.checklist_rounded,
              label: AppLocalizations.of(context).checklistFromNotes(count),
              onPressed: onFromNotes,
            ),
          );
        },
      ),
      ListenableBuilder(
        listenable: draft,
        builder: (context, _) => draft.lines.isEmpty
            ? addButton
                  ? Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AddChecklistButton(draft: draft),
                    )
                  : const SizedBox.shrink()
            : _list(context),
      ),
    ],
  );

  Widget _list(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final lines = draft.lines;
    return Column(
      key: const Key('checklist-section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text.rich(
                  TextSpan(
                    text: l10n.checklistTitle,
                    children: [
                      const TextSpan(text: '  '),
                      TextSpan(
                        text: l10n.checklistProgress(
                          draft.doneCount,
                          draft.total,
                        ),
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          color: draft.allDone ? scheme.primary : null,
                        ),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: isDesktop ? 12.5 : 14,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            PopupMenuButton<VoidCallback>(
              key: const Key('checklist-menu'),
              icon: Icon(
                Icons.more_horiz,
                size: isDesktop ? 18 : 22,
                color: scheme.onSurfaceVariant,
              ),
              tooltip:
                  '${MaterialLocalizations.of(context).showMenuTooltip} · '
                  '${l10n.checklistTitle}',
              requestFocus: true,
              position: PopupMenuPosition.under,
              padding: EdgeInsets.zero,
              style: isDesktop
                  ? IconButton.styleFrom(
                      minimumSize: const Size.square(28),
                      maximumSize: const Size.square(28),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    )
                  : null,
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                if (onTurnIntoProject case final turn?)
                  AppMenuItem(
                    value: turn,
                    enabled: draft.total > draft.doneCount,
                    child: Text(l10n.checklistTurnIntoProject),
                  ),
                AppMenuItem(
                  value: draft.clearDone,
                  enabled: draft.doneCount > 0,
                  child: Text(l10n.checklistUntickAll),
                ),
                AppMenuItem(
                  value: () => onDeleted(draft.removeAll()),
                  child: Text(l10n.checklistDelete),
                ),
              ],
            ),
          ],
        ),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          buildDefaultDragHandles: false,
          onReorderItem: draft.move,
          itemCount: lines.length,
          itemBuilder: (context, index) => _LineEditor(
            key: ValueKey(lines[index].id),
            draft: draft,
            line: lines[index],
            index: index,
            onRemoved: onRemoved,
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: _QuietButton(
            key: const Key('checklist-add-item'),
            icon: Icons.add,
            label: l10n.checklistAddItem,
            onPressed: draft.addLine,
          ),
        ),
        if (draft.allDone && onComplete != null)
          ChecklistAllTicked(onComplete: onComplete!),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Starts a checklist; gone while there is one.
class AddChecklistButton extends StatelessWidget {
  const AddChecklistButton({required this.draft, super.key});

  final ChecklistDraft draft;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) {
      if (draft.lines.isNotEmpty) return const SizedBox.shrink();
      final l10n = AppLocalizations.of(context);
      const key = Key('add-checklist');
      return isDesktop
          ? _QuietButton(
              key: key,
              icon: Icons.checklist_rounded,
              label: l10n.checklistAdd,
              onPressed: draft.addLine,
            )
          : OutlinedButton.icon(
              key: key,
              icon: const Icon(Icons.checklist_rounded),
              label: Text(l10n.checklistTitle),
              onPressed: draft.addLine,
            );
    },
  );
}

class _QuietButton extends StatelessWidget {
  const _QuietButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    style: isDesktop
        ? TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            minimumSize: const Size(0, 28),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            textStyle: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontSize: 13),
          )
        : TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
    icon: Icon(icon, size: isDesktop ? 16 : 20),
    label: Text(label),
    onPressed: onPressed,
  );
}

class _LineEditor extends StatefulWidget {
  const _LineEditor({
    required this.draft,
    required this.line,
    required this.index,
    required this.onRemoved,
    super.key,
  });

  final ChecklistDraft draft;
  final ChecklistDraftLine line;
  final int index;
  final ValueChanged<ChecklistItem> onRemoved;

  @override
  State<_LineEditor> createState() => _LineEditorState();
}

class _LineEditorState extends State<_LineEditor> {
  bool _hovered = false;
  bool _gripFocused = false;

  ChecklistDraft get _draft => widget.draft;
  ChecklistDraftLine get _line => widget.line;

  @override
  void initState() {
    super.initState();
    _line.focus
      ..onKeyEvent = _onKey
      ..addListener(_onFocus);
  }

  @override
  void dispose() {
    _line.focus
      ..onKeyEvent = null
      ..removeListener(_onFocus);
    super.dispose();
  }

  void _onFocus() {
    if (!mounted) return;
    setState(() {});
    if (!_line.focus.hasFocus) _removed(_draft.left(_line));
  }

  void _removed(ChecklistItem? stored) {
    if (stored != null) widget.onRemoved(stored);
  }

  /// Backspace on an empty line and the arrows between lines.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    final value = _line.text.value;
    if (keyboard.isMetaPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isShiftPressed ||
        // An input method is choosing characters with these keys.
        (value.composing.isValid && !value.composing.isCollapsed)) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.backspace
          when value.text.isEmpty && event is KeyDownEvent:
        _removed(_draft.removeEmpty(_line));
      case LogicalKeyboardKey.arrowUp when widget.index > 0 && _onEdge(true):
        _draft.focusBy(_line, -1);
      case LogicalKeyboardKey.arrowDown
          when widget.index < _draft.lines.length - 1 && _onEdge(false):
        _draft.focusBy(_line, 1);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  /// Whether the cursor is in the first ([top]) or last row of a wrapped
  /// line, where an arrow leaves it.
  bool _onEdge(bool top) {
    final editable = _line.focus.context
        ?.findAncestorStateOfType<EditableTextState>()
        ?.renderEditable;
    final selection = _line.text.selection;
    if (editable == null || !selection.isValid) return true;
    double rowOf(int offset) =>
        editable.getLocalRectForCaret(TextPosition(offset: offset)).center.dy;
    final edge = rowOf(top ? 0 : _line.text.text.length);
    return (rowOf(selection.extentOffset) - edge).abs() <
        editable.preferredLineHeight / 2;
  }

  KeyEventResult _onGripKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final delta = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => -1,
      LogicalKeyboardKey.arrowDown => 1,
      _ => 0,
    };
    if (delta == 0) return KeyEventResult.ignored;
    _draft.moveBy(_line, delta);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final dense = isDesktop;
    final active = _hovered || _gripFocused || _line.focus.hasFocus;
    final removeShown =
        active || (!dense && MediaQuery.accessibleNavigationOf(context));
    final target = dense ? 28.0 : 44.0;
    final style = TextStyle(
      fontSize: dense ? 13.5 : 16,
      height: 1.35,
      color: scheme.onSurface,
    );
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Focus(
            onKeyEvent: _onGripKey,
            onFocusChange: (on) => setState(() => _gripFocused = on),
            // With a finger the grip is dragged; only keys need it focused.
            canRequestFocus: dense && _draft.lines.length > 1,
            child: ReorderableDragStartListener(
              index: widget.index,
              enabled: _draft.lines.length > 1,
              child: Semantics(
                label: l10n.reorderHandle,
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: Container(
                    key: Key('checklist-grip-${_line.id}'),
                    width: dense ? 18 : 28,
                    height: target,
                    alignment: Alignment.center,
                    decoration: _gripFocused
                        ? BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: scheme.primary),
                          )
                        : null,
                    child: Icon(
                      Icons.drag_indicator,
                      size: dense ? 14 : 18,
                      color: scheme.outline.withValues(
                        alpha: _draft.lines.length < 2
                            ? 0
                            : dense && !active
                            ? .35
                            : 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Semantics(
            checked: _line.done,
            label: _line.title,
            onTap: () => _draft.toggle(_line),
            excludeSemantics: true,
            child: InkWell(
              key: Key('checklist-box-${_line.id}'),
              borderRadius: BorderRadius.circular(6),
              onTap: () => _draft.toggle(_line),
              child: SizedBox(
                width: dense ? 26 : 40,
                height: target,
                child: Center(
                  child: ChecklistBox(done: _line.done, size: dense ? 16 : 22),
                ),
              ),
            ),
          ),
          SizedBox(width: dense ? 4 : 6),
          Expanded(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: target),
              child: Center(
                heightFactor: 1,
                child: TextField(
                  key: Key('checklist-text-${_line.id}'),
                  controller: _line.text,
                  focusNode: _line.focus,
                  textCapitalization: TextCapitalization.sentences,
                  // A long item wraps; Return starts the next one.
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  minLines: 1,
                  maxLines: null,
                  style: checklistItemStyle(context, style, done: _line.done),
                  decoration: InputDecoration(
                    hintText: l10n.checklistNewItem,
                    isDense: true,
                    filled: false,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: dense ? 4 : 10,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                  onChanged: (_) => _draft.typed(_line),
                  // Replaces moving to the next field of the form.
                  onEditingComplete: () => _draft.split(_line),
                ),
              ),
            ),
          ),
          Visibility(
            visible: removeShown,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            // Tab reaches the button only while its line has focus, so hiding
            // it as the text field loses focus must not drop the focus.
            maintainFocusability: true,
            child: IconButton(
              key: Key('checklist-remove-${_line.id}'),
              tooltip: l10n.checklistRemoveItem,
              icon: Icon(
                Icons.close,
                size: dense ? 15 : 20,
                color: scheme.onSurfaceVariant,
              ),
              padding: EdgeInsets.zero,
              style: IconButton.styleFrom(
                minimumSize: Size.square(target),
                maximumSize: Size.square(target),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () => _removed(_draft.remove(_line)),
            ),
          ),
        ],
      ),
    );
  }
}

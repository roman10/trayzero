import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/clock.dart';
import '../../domain/entities/entities.dart';
import '../../domain/next_action_draft.dart';
import '../../l10n/gen/app_localizations.dart';
import 'project_row_menu.dart';
import 'project_table_controller.dart';
import 'projects_table.dart';
import 'projects_table_state.dart';

/// The Next action cell of a project with none, open for writing one: a
/// field in the row, and the other things to do with the project.
///
/// Return saves and opens the next project without a next action; Up and
/// Down move between those without saving; Esc closes. Text left behind
/// stays as the row's draft. The field's text, focus and caret live here, so
/// they survive the list rebuilding from the database.
class ProjectNextActionEditor extends ConsumerStatefulWidget {
  const ProjectNextActionEditor({
    required this.project,
    required this.onClosed,
    super.key,
  });

  final Project project;

  /// The field was closed with Esc; the row takes focus back.
  final VoidCallback onClosed;

  @override
  ConsumerState<ProjectNextActionEditor> createState() =>
      _ProjectNextActionEditorState();
}

class _ProjectNextActionEditorState
    extends ConsumerState<ProjectNextActionEditor> {
  late final _text = TextEditingController(
    text: ref.read(projectsTableProvider.notifier).draftOf(widget.project.id),
  );
  late final _focus = FocusNode(
    debugLabel: 'Next action field',
    onKeyEvent: _onKey,
  );

  String get _id => widget.project.id;

  @override
  void initState() {
    super.initState();
    _text.selection = TextSelection.collapsed(offset: _text.text.length);
    _text.addListener(_changed);
  }

  @override
  void dispose() {
    _text.removeListener(_changed);
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  ProjectsTableController get _controller =>
      ref.read(projectsTableProvider.notifier);

  void _changed() {
    _controller.typed(_id, _text.text);
    setState(() {});
  }

  NextActionDraft _parse(List<GtdContext> contexts) => parseNextActionDraft(
    _text.text,
    now: ref.read(clockProvider).now(),
    contexts: contexts,
  );

  /// An input method confirms its candidate with Return and cancels it with
  /// Esc; arrows pick among candidates. While it composes, they are its.
  bool get _composing {
    final range = _text.value.composing;
    return range.isValid && !range.isCollapsed;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || _composing) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isShiftPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed ||
        keyboard.isControlPressed) {
      return KeyEventResult.ignored;
    }
    final down = event is KeyDownEvent;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      if (down) _submit();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      if (down) {
        _controller.close(_id);
        widget.onClosed();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp) {
      if (down) {
        _controller.move(_id, key == LogicalKeyboardKey.arrowDown ? 1 : -1);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _submit() {
    if (_composing) return;
    final draft = _parse(ref.read(contextsProvider).valueOrNull ?? const []);
    if (draft.title.isEmpty) return;
    ref
        .read(projectsTableProvider.notifier)
        .save(_id, draft.title, typedContextId: draft.contextId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (saving, failed) = ref.watch(
      projectsTableProvider.select((s) => (s.saving, s.saveFailed)),
    );
    final contextId = _parse(
      ref.watch(contextsProvider).valueOrNull ?? const [],
    ).contextId;
    final contextName = contextId == null
        ? null
        : ref.watch(contextNamesProvider.select((names) => names[contextId]));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: projectsTableRowHeight),
          padding: const EdgeInsetsDirectional.only(
            start: projectsMarkInset - 1.5,
            end: 8,
          ),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: scheme.primary, width: 1.5),
          ),
          child: Row(
            children: [
              const SizedBox(
                width: projectsMarkBox,
                child: Center(child: _EmptyCircle()),
              ),
              const SizedBox(width: projectsMarkGap),
              Expanded(
                child: Semantics(
                  textField: true,
                  label: l10n.projectAddNextActionFor(widget.project.title),
                  child: TextField(
                    controller: _text,
                    focusNode: _focus,
                    autofocus: true,
                    readOnly: saving,
                    maxLines: 1,
                    cursorColor: scheme.primary,
                    textInputAction: TextInputAction.done,
                    onEditingComplete: _submit,
                    textCapitalization: TextCapitalization.sentences,
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      hintText: l10n.projectRowNextActionHint,
                      hintStyle: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
              if (contextName != null) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    atContext(contextName),
                    key: const Key('project-next-action-context'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: scheme.primary,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              Tooltip(
                message: l10n.projectNextActionSaveHint,
                excludeFromSemantics: true,
                child: ExcludeSemantics(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(
                      Icons.keyboard_return,
                      size: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (failed)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: projectsNextTextInset,
              top: 4,
            ),
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.saveError,
                key: const Key('project-next-action-error'),
                style: TextStyle(fontSize: 12.5, color: scheme.error),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: projectsNextTextInset,
            top: 6,
          ),
          child: _OtherChoices(project: widget.project),
        ),
      ],
    );
  }
}

/// The unfilled circle that stands where a done action's circle will be.
class _EmptyCircle extends StatelessWidget {
  const _EmptyCircle();

  @override
  Widget build(BuildContext context) => Container(
    width: 16,
    height: 16,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: Theme.of(context).colorScheme.outline,
        width: 1.5,
      ),
    ),
  );
}

/// "Or  Move to Someday  Put on hold  Mark done": a project with no next
/// action is sometimes not one to work on.
class _OtherChoices extends ConsumerWidget {
  const _OtherChoices({required this.project});
  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final style = TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant);
    Widget choice(String label, ProjectStatus status) => TextButton(
      onPressed: () => parkProject(context, ref, project, status),
      style: TextButton.styleFrom(
        foregroundColor: scheme.onSurface,
        minimumSize: const Size(0, 28),
        padding: const EdgeInsets.symmetric(horizontal: 9),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      child: Text(label),
    );
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 2,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 2),
          child: Text(l10n.projectEditorOr, style: style),
        ),
        choice(l10n.batchMoveToSomeday, ProjectStatus.someday),
        choice(l10n.projectPutOnHold, ProjectStatus.onHold),
        choice(l10n.projectMarkDone, ProjectStatus.done),
      ],
    );
  }
}

/// A context's name as it is written in text: with one leading "@".
String atContext(String name) => name.startsWith('@') ? name : '@$name';

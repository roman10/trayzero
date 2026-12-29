import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../domain/new_action_context.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_sheet.dart';
import 'typed_context.dart';

/// What the user chose in [showNextStepPrompt]. `null` from the future means
/// "Not now" or a dismissal: the project stays stalled until it is reviewed.
enum NextStepPromptResult { addedNextAction, completedProject }

/// Asks what comes next for [project] right after its last open step was
/// completed: add the next action, close the project, or leave it for the
/// Weekly Review. The action gets a typed context, else the project's default,
/// else [contextId], the finished step's.
Future<NextStepPromptResult?> showNextStepPrompt(
  BuildContext context, {
  required Project project,
  String? contextId,
}) => showAdaptiveSheet<NextStepPromptResult>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _NextStepPromptSheet(project: project, contextId: contextId),
);

class _NextStepPromptSheet extends ConsumerStatefulWidget {
  const _NextStepPromptSheet({required this.project, required this.contextId});
  final Project project;
  final String? contextId;

  @override
  ConsumerState<_NextStepPromptSheet> createState() =>
      _NextStepPromptSheetState();
}

class _NextStepPromptSheetState extends ConsumerState<_NextStepPromptSheet> {
  final _title = TextEditingController();
  bool _saving = false;
  bool _failed = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _run(
    Future<void> Function() action,
    NextStepPromptResult result,
  ) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await action();
      if (mounted) Navigator.of(context).pop(result);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addNextAction() {
    final draft = readNextActionDraft(ref, _title.text);
    if (draft.title.isEmpty) return Future.value();
    final add = ref.read(addProjectNextActionProvider);
    return _run(
      () => add(
        widget.project.id,
        draft.title,
        context: NewActionContext.byDefault(
          fallback: widget.contextId,
        ).orTyped(draft.contextId),
      ),
      NextStepPromptResult.addedNextAction,
    );
  }

  Future<void> _completeProject() {
    final change = ref.read(changeProjectStatusProvider);
    return _run(
      () => change(widget.project.id, ProjectStatus.done),
      NextStepPromptResult.completedProject,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final canAdd = !_saving && _title.text.trim().isNotEmpty;
    return PopScope(
      canPop: !_saving,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.nextStepPromptTitle(widget.project.title),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.nextStepPromptMessage,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _title,
                    enabled: !_saving,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: l10n.addNextActionHint,
                      errorText: _failed ? l10n.weeklyReviewActionError : null,
                      errorMaxLines: 3,
                    ),
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _addNextAction(),
                  ),
                  TypedContextLabel(
                    controller: _title,
                    padding: const EdgeInsets.only(top: 6),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    icon: const Icon(Icons.add_task),
                    label: Text(l10n.addNextActionTitle),
                    onPressed: canAdd ? _addNextAction : null,
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(l10n.nextStepPromptCompleteProject),
                    onPressed: _saving ? null : _completeProject,
                  ),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text(l10n.nextStepPromptNotNow),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

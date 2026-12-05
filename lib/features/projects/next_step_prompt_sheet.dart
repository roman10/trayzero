import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_sheet.dart';

/// What the user chose in [showNextStepPrompt]. `null` from the future means
/// "Not now" or a dismissal: the project stays stalled until it is reviewed.
enum NextStepPromptResult { addedNextAction, completedProject }

/// Asks what comes next for [project] right after its last open step was
/// completed: add the next action (filed under [contextId] when given), close
/// the project, or leave it for the Weekly Review.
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
    final title = _title.text.trim();
    if (title.isEmpty) return Future.value();
    final add = ref.read(addProjectNextActionProvider);
    return _run(
      () => add(widget.project.id, title, contextId: widget.contextId),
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

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../domain/new_action_context.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_sheet.dart';
import '../contexts/new_context_sheet.dart';
import '../item_edit/sections.dart' show ContextSelector, SectionHeader;
import 'typed_context.dart';

/// Asks for a next action of project [projectId] (in section [sectionId], if
/// given) and saves it. With [canContinue] the dialog also offers Add &
/// continue, which saves and stays open for another.
///
/// Returns the Item that Add saved as it closed the dialog, or null when the
/// dialog was closed another way.
Future<Item?> showAddNextActionDialog(
  BuildContext context, {
  required String projectId,
  String? sectionId,
  bool canContinue = false,
}) => showDialog<Item>(
  context: context,
  builder: (_) => _AddNextActionDialog(
    projectId: projectId,
    sectionId: sectionId,
    canContinue: canContinue,
  ),
);

class _AddNextActionDialog extends ConsumerStatefulWidget {
  const _AddNextActionDialog({
    required this.projectId,
    required this.sectionId,
    required this.canContinue,
  });

  final String projectId;
  final String? sectionId;
  final bool canContinue;

  @override
  ConsumerState<_AddNextActionDialog> createState() =>
      _AddNextActionDialogState();
}

class _AddNextActionDialogState extends ConsumerState<_AddNextActionDialog> {
  final _title = TextEditingController();
  final _focus = FocusNode();

  /// The context chosen with the chip; a typed `@context` beats it.
  var _context = const NewActionContext.byDefault();
  bool _saving = false;
  bool _failed = false;

  /// The title Add & continue saved last.
  String? _added;

  @override
  void dispose() {
    _title.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _save({bool andContinue = false}) async {
    if (_saving) return;
    final draft = readNextActionDraft(ref, _title.text);
    if (draft.title.isEmpty) {
      // Add with nothing typed closes the dialog.
      if (!andContinue) Navigator.pop(context);
      return;
    }
    final add = ref.read(addProjectNextActionProvider);
    setState(() {
      _saving = true;
      _failed = false;
    });
    final Item item;
    try {
      item = await add(
        widget.projectId,
        draft.title,
        context: _context.orTyped(draft.contextId),
        sectionId: widget.sectionId,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true;
      });
      _focus.requestFocus();
      return;
    }
    if (!mounted) return;
    if (!andContinue) {
      Navigator.pop(context, item);
      return;
    }
    _title.clear();
    setState(() {
      _saving = false;
      _added = item.title;
      _context = const NewActionContext.byDefault();
    });
    _focus.requestFocus();
  }

  Future<void> _pickContext(String? currentId) async {
    final picked = await showAdaptiveSheet<({String? id})>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ContextPickerSheet(currentId: currentId),
    );
    if (picked == null || !mounted) return;
    setState(() => _context = NewActionContext.chosen(picked.id));
  }

  /// The context the action will get. Null when the app has no contexts.
  Widget? _contextChip(AppLocalizations l10n, String? typedId) {
    final contexts = ref.watch(contextsProvider).valueOrNull ?? const [];
    if (contexts.isEmpty) return null;
    final id = _context
        .orTyped(typedId)
        .resolve(ref.watch(projectDefaultContextProvider(widget.projectId)));
    final current = contexts.where((c) => c.id == id).firstOrNull;
    if (current == null) {
      return ActionChip(
        key: const Key('add-next-action-context'),
        avatar: const Icon(Icons.label_outline, size: 18),
        label: Text(l10n.batchSetContext),
        onPressed: _saving ? null : () => _pickContext(null),
      );
    }
    // A typed context is changed in the text, not on the chip.
    final editable = typedId == null && !_saving;
    return InputChip(
      key: const Key('add-next-action-context'),
      avatar: const Icon(Icons.label_outline, size: 18),
      label: Text(current.name),
      onPressed: editable ? () => _pickContext(current.id) : null,
      onDeleted: editable
          ? () => setState(() => _context = const NewActionContext.chosen(null))
          : null,
      deleteIcon: const Icon(Icons.close, size: 18),
      deleteButtonTooltipMessage: l10n.filterNoContext,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final draft = readNextActionDraft(ref, _title.text);
    final chip = _contextChip(l10n, draft.contextId);
    final added = _added;
    return PopScope(
      // A save in flight finishes, or says why it failed, before the dialog
      // can be dismissed.
      canPop: !_saving,
      child: AlertDialog(
        scrollable: true,
        title: Text(l10n.addNextActionTitle),
        // The buttons are part of the content, so that they scroll with it
        // when large text or the keyboard leaves too little height.
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (added != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.projectActionAdded(added),
                      key: const Key('add-next-action-added'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ),
              TextField(
                controller: _title,
                focusNode: _focus,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                // Read-only would close the keyboard for each save.
                inputFormatters: [
                  TextInputFormatter.withFunction(
                    (before, after) => _saving ? before : after,
                  ),
                ],
                decoration: InputDecoration(
                  hintText: l10n.addNextActionHint,
                  errorText: _failed ? l10n.weeklyReviewActionError : null,
                  errorMaxLines: 3,
                ),
                onChanged: (_) => setState(() => _failed = false),
                // Keep the focus; the keyboard's Done / Enter acts like Add.
                onEditingComplete: () {},
                onSubmitted: (_) => _save(),
              ),
              if (chip != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: chip,
                  ),
                ),
              const SizedBox(height: 20),
              // Where the three don't fit one row, as on most phones, the two
              // ways to add stay side by side and Cancel goes below them.
              OverflowBar(
                alignment: MainAxisAlignment.end,
                overflowAlignment: OverflowBarAlignment.end,
                overflowDirection: VerticalDirection.up,
                spacing: 8,
                overflowSpacing: 4,
                children: [
                  TextButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    child: Text(l10n.cancel),
                  ),
                  // No alignment: that would take the whole row.
                  OverflowBar(
                    overflowAlignment: OverflowBarAlignment.end,
                    spacing: 8,
                    overflowSpacing: 4,
                    children: [
                      if (widget.canContinue)
                        TextButton(
                          onPressed: _saving || draft.title.isEmpty
                              ? null
                              : () => _save(andContinue: true),
                          child: Text(l10n.captureAddContinue),
                        ),
                      FilledButton(
                        onPressed: _saving ? null : _save,
                        child: Text(l10n.add),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The app's context chips in a sheet. Pops with the chosen context, or a
/// null id when the selected one was tapped again.
class _ContextPickerSheet extends ConsumerWidget {
  const _ContextPickerSheet({required this.currentId});
  final String? currentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(l10n.contextSection),
            ContextSelector(
              contexts: ref.watch(contextsProvider).valueOrNull ?? const [],
              currentId: currentId,
              onChanged: (id) => Navigator.pop(context, (id: id)),
              onCreate: () async {
                final created = await showNewContextSheet(context, ref);
                if (created != null && context.mounted) {
                  Navigator.pop(context, (id: created.id));
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

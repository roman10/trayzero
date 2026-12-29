import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_sheet.dart';
import 'process_inbox_controller.dart';

/// Rewords [item], the capture being clarified, without leaving the flow.
/// The edit is saved before the sheet closes, so the next decision sees it.
Future<void> showEditCapturedSheet(BuildContext context, Item item) =>
    showAdaptiveSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => EditCapturedSheet(item: item),
    );

class EditCapturedSheet extends ConsumerStatefulWidget {
  const EditCapturedSheet({required this.item, super.key});

  final Item item;

  @override
  ConsumerState<EditCapturedSheet> createState() => _EditCapturedSheetState();
}

class _EditCapturedSheetState extends ConsumerState<EditCapturedSheet> {
  late final _title = TextEditingController(text: widget.item.title);
  late final _notes = TextEditingController(text: widget.item.notes ?? '');

  /// Keyboard Done on an empty title; shows the error until text is typed.
  bool _emptySubmitted = false;
  bool _saving = false;
  bool _saveFailed = false;

  bool get _hasTitle => _title.text.trim().isNotEmpty;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_hasTitle) {
      setState(() => _emptySubmitted = true);
      return;
    }
    final item = widget.item;
    final title = _title.text.trim();
    final notes = _notes.text.trim();
    if (title == item.title && notes == (item.notes ?? '').trim()) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await ref
          .read(processInboxControllerProvider.notifier)
          .reword(item, title: title, notes: notes.isEmpty ? null : notes);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveFailed = true;
        });
      }
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Only the fields scroll; Cancel/Save stay pinned above the keyboard
          // so they are reachable at large text sizes with long notes.
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.processEditCaptured,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _title,
                    autofocus: true,
                    readOnly: _saving,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: l10n.titleLabel,
                      errorText: _saveFailed
                          ? l10n.saveError
                          : (_emptySubmitted ? l10n.titleRequired : null),
                      errorMaxLines: 3,
                    ),
                    onChanged: (_) => setState(() {
                      if (_hasTitle) _emptySubmitted = false;
                    }),
                    // Keep the keyboard up when Done meets an empty title.
                    onEditingComplete: () {},
                    onSubmitted: (_) => _save(),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _notes,
                    readOnly: _saving,
                    minLines: 2,
                    maxLines: 6,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(labelText: l10n.notesLabel),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            // Larger of the inset and 20 pt, not their sum.
            minimum: const EdgeInsets.only(bottom: 20),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 12,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    child: Text(l10n.cancel),
                  ),
                  FilledButton(
                    onPressed: _saving || !_hasTitle ? null : _save,
                    child: Text(l10n.save),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

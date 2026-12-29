import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/convert_to_project.dart';
import '../../core/clock.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/calendar_aware_date_picker.dart';
import '../common/localized_dates.dart';
import '../projects/project_detail_screen.dart' show projectDueDatePickerRange;

/// The New project dialog's answer: what to create, and whether to open the
/// project to set it up before returning to the inbox.
typedef NewProjectChoice = ({ProjectDraft draft, bool setUp});

/// Turns an inbox capture into a Project. The name starts as the capture's
/// title and can be rewritten as an outcome; the due date is optional and
/// either button keeps it (issue #12).
Future<NewProjectChoice?> showNewProjectDialog(
  BuildContext context, {
  required String title,
  DateTime? dueAt,
}) => showDialog<NewProjectChoice>(
  context: context,
  builder: (_) => _NewProjectDialog(title: title, dueAt: dueAt),
);

class _NewProjectDialog extends ConsumerStatefulWidget {
  const _NewProjectDialog({required this.title, this.dueAt});

  final String title;
  final DateTime? dueAt;

  @override
  ConsumerState<_NewProjectDialog> createState() => _NewProjectDialogState();
}

class _NewProjectDialogState extends ConsumerState<_NewProjectDialog> {
  late final _name = TextEditingController(text: widget.title);
  late DateTime? _dueAt = widget.dueAt;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final now = ref.read(clockProvider).now();
    final range = projectDueDatePickerRange(now, _dueAt);
    final picked = await showCalendarAwareDatePicker(
      context: context,
      firstDate: range.first,
      lastDate: range.last,
      initialDate: range.initial,
    );
    if (picked != null && mounted) setState(() => _dueAt = picked);
  }

  void _finish({required bool setUp}) {
    final title = _name.text.trim();
    if (title.isEmpty) return;
    Navigator.pop<NewProjectChoice>(context, (
      draft: (title: title, dueAt: _dueAt),
      setUp: setUp,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final due = _dueAt;
    final canCreate = _name.text.trim().isNotEmpty;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.newProject),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('new-project-name'),
            controller: _name,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            // Done closes the keyboard so the due date row is in view.
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.projectName,
              hintText: l10n.projectNameHint,
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            key: const Key('new-project-due'),
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.event_outlined, color: scheme.primary),
            title: Text(l10n.dueDate),
            subtitle: Text(
              due == null
                  ? l10n.notSet
                  : DateFormat.yMMMEd(l10n.dateLocaleName).format(due),
            ),
            trailing: due == null
                ? Icon(Icons.add, color: scheme.onSurfaceVariant)
                : IconButton(
                    tooltip: l10n.clearDate,
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _dueAt = null),
                  ),
            onTap: _pickDue,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: canCreate ? () => _finish(setUp: false) : null,
          child: Text(l10n.processCreateProjectAndContinue),
        ),
        FilledButton(
          onPressed: canCreate ? () => _finish(setUp: true) : null,
          child: Text(l10n.processCreateAndSetUpProject),
        ),
      ],
    );
  }
}

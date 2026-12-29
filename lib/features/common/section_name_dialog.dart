import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';

/// Asks for a Reference or Someday section's name: [title] heads the dialog,
/// [initial] fills the field (renaming), and a name in [taken] (lowercase
/// ids of the list's other sections) is refused. Null when cancelled.
Future<String?> showSectionNameDialog(
  BuildContext context, {
  required String title,
  String initial = '',
  Set<String> taken = const {},
}) {
  final l = AppLocalizations.of(context);
  var name = initial.trim();
  bool valid() => name.isNotEmpty && !taken.contains(name.toLowerCase());
  return showDialog<String>(
    context: context,
    builder: (dialog) => StatefulBuilder(
      builder: (context, update) => AlertDialog(
        title: Text(title),
        content: TextFormField(
          initialValue: initial,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l.nameLabel,
            errorText: taken.contains(name.toLowerCase())
                ? l.referenceNameTaken
                : null,
          ),
          onChanged: (value) => update(() => name = value.trim()),
          onFieldSubmitted: (_) {
            if (valid()) Navigator.pop(dialog, name);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: valid() ? () => Navigator.pop(dialog, name) : null,
            child: Text(l.save),
          ),
        ],
      ),
    ),
  );
}

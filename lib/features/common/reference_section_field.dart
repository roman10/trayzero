import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../l10n/gen/app_localizations.dart';
import 'reference_section_picker.dart';

/// The Reference section of an Item, shown while its status is Reference.
/// Changes save immediately to the filing and never touch the Item's other
/// fields. "Unfiled" removes the filing.
class ItemReferenceSectionField extends ConsumerWidget {
  const ItemReferenceSectionField({
    required this.itemId,
    required this.title,
    super.key,
  });

  final String itemId;
  final String title;

  Future<String?> _askName(BuildContext context) {
    final l = AppLocalizations.of(context);
    var name = '';
    return showDialog<String>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(l.referenceNewSection),
          content: TextField(
            autofocus: true,
            decoration: InputDecoration(labelText: l.nameLabel),
            onChanged: (value) => update(() => name = value.trim()),
            onSubmitted: (_) {
              if (name.isNotEmpty) Navigator.pop(dialog, name);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: Text(l.cancel),
            ),
            TextButton(
              onPressed: name.isEmpty
                  ? null
                  : () => Navigator.pop(dialog, name),
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    Map<String, String> sections,
    String current,
  ) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final choice = await showReferenceSectionPicker(
      context,
      sections: sections,
      subtitle: title,
      includeUnfiled: true,
      current: current,
    );
    if (choice == null || !context.mounted) return;
    var name = choice.newName;
    if (choice.id == null && name == null) {
      name = await _askName(context);
      if (name == null) return;
    }
    try {
      await ref
          .read(referenceSectionRepositoryProvider)
          .moveWithUndo(
            [itemId],
            sectionId: choice.id == '' ? null : choice.id,
            newName: name,
          );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.saveError)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final sections = ref.watch(referenceSectionsProvider).valueOrNull;
    final filings = ref.watch(referenceFilingsProvider).valueOrNull;
    final current = filings?[itemId] ?? '';
    final label = sections?[current] ?? l.referenceUnfiled;
    final ready = sections != null && filings != null;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.folder_outlined),
      title: Text(l.referenceSectionLabel),
      subtitle: Text(label),
      trailing: const Icon(Icons.chevron_right),
      enabled: ready,
      onTap: ready ? () => _choose(context, ref, sections, current) : null,
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../l10n/gen/app_localizations.dart';
import 'reference_section_picker.dart';
import 'section_name_dialog.dart';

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
      onTap: ready
          ? () => chooseItemReferenceSection(
              context,
              ref,
              itemId: itemId,
              title: title,
              sections: sections,
              current: current,
            )
          : null,
    );
  }
}

/// Files Reference item [itemId] in another of [sections] (or a new one, or
/// Unfiled), as [ItemReferenceSectionField] does. [current] is its section
/// id, '' when unfiled.
Future<void> chooseItemReferenceSection(
  BuildContext context,
  WidgetRef ref, {
  required String itemId,
  required String title,
  required Map<String, String> sections,
  required String current,
}) async {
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
    name = await showSectionNameDialog(
      context,
      title: l.referenceNewSection,
    );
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

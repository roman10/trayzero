import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import 'adaptive_sheet.dart';

/// The section (ADR 0015) an Item has inside its Project. Takes no space
/// until the Project has a section, so the editor stays short for the many
/// Projects without them. Sections are created on the Project screen.
class ProjectSectionField extends ConsumerWidget {
  const ProjectSectionField({
    required this.projectId,
    required this.sectionId,
    required this.onChanged,
    super.key,
  });

  final String projectId;
  final String? sectionId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sections =
        ref.watch(projectSectionListProvider(projectId)).valueOrNull ??
        const <Section>[];
    if (sections.isEmpty) return const SizedBox.shrink();
    // A section deleted meanwhile reads as none; the next save drops it.
    final current = sections.where((s) => s.id == sectionId).firstOrNull;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.segment),
      title: Text(l10n.itemProjectSection),
      subtitle: Text(current?.title ?? l10n.itemProjectSectionNone),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        final picked = await _pickSection(
          context,
          sections: sections,
          currentId: current?.id,
        );
        if (!context.mounted || picked == null) return;
        if (picked.id != current?.id) onChanged(picked.id);
      },
    );
  }
}

/// The record tells "No section" apart from closing the sheet.
Future<({String? id})?> _pickSection(
  BuildContext context, {
  required List<Section> sections,
  required String? currentId,
}) => showAdaptiveSheet<({String? id})>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) {
    final check = Icon(
      Icons.check,
      color: Theme.of(context).colorScheme.primary,
    );
    Widget option(String? id, String label) => ListTile(
      selected: currentId == id,
      title: Text(label),
      trailing: currentId == id ? check : null,
      onTap: () => Navigator.pop(context, (id: id)),
    );
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 8),
      children: [
        option(null, AppLocalizations.of(context).itemProjectSectionNone),
        for (final section in sections) option(section.id, section.title),
      ],
    );
  },
);

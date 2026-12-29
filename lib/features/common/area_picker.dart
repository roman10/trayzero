import 'package:material_ui/material_ui.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/id_generator.dart';
import '../../domain/entities/area.dart';
import '../../l10n/gen/app_localizations.dart';
import 'adaptive_sheet.dart';

/// The record distinguishes clearing a selection from closing the sheet.
/// With [allowCreate], a "New area" row asks for a name and returns it as
/// [newName] for the caller to create and assign.
Future<({String? id, bool unassigned, String? newName})?> pickArea(
  BuildContext context, {
  required List<Area> areas,
  required String? currentId,
  required String defaultLabel,
  String? unassignedLabel,
  bool unassignedSelected = false,
  bool allowCreate = false,
}) => showAdaptiveSheet<({String? id, bool unassigned, String? newName})>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) {
    final check = Icon(
      Icons.check,
      color: Theme.of(context).colorScheme.primary,
    );
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 8),
      children: [
        ListTile(
          selected: currentId == null && !unassignedSelected,
          title: Text(defaultLabel),
          trailing: currentId == null && !unassignedSelected ? check : null,
          onTap: () => Navigator.pop(context, (
            id: null,
            unassigned: false,
            newName: null,
          )),
        ),
        if (unassignedLabel != null)
          ListTile(
            selected: unassignedSelected,
            title: Text(unassignedLabel),
            trailing: unassignedSelected ? check : null,
            onTap: () => Navigator.pop(context, (
              id: null,
              unassigned: true,
              newName: null,
            )),
          ),
        for (final area in areas)
          ListTile(
            selected: currentId == area.id,
            title: Text(area.name),
            trailing: currentId == area.id ? check : null,
            onTap: () => Navigator.pop(context, (
              id: area.id,
              unassigned: false,
              newName: null,
            )),
          ),
        if (allowCreate)
          ListTile(
            leading: const Icon(Icons.add),
            title: Text(AppLocalizations.of(context).newArea),
            onTap: () async {
              final name = await _askAreaName(context);
              if (name == null || !context.mounted) return;
              Navigator.pop(context, (
                id: null,
                unassigned: false,
                newName: name,
              ));
            },
          ),
      ],
    );
  },
);

Future<String?> _askAreaName(BuildContext context) => showDialog<String>(
  context: context,
  builder: (_) => const _AreaNameDialog(),
);

class _AreaNameDialog extends StatefulWidget {
  const _AreaNameDialog();

  @override
  State<_AreaNameDialog> createState() => _AreaNameDialogState();
}

class _AreaNameDialogState extends State<_AreaNameDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    return AlertDialog(
      title: Text(l10n.newArea),
      content: TextField(
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: l10n.areaNameHint),
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) {
          if (name.isNotEmpty) Navigator.pop(context, name);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: name.isEmpty ? null : () => Navigator.pop(context, name),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// Task-level assignment, with a live preview of the selected project's Area.
class TaskAreaField extends ConsumerWidget {
  const TaskAreaField({
    required this.areaId,
    required this.projectId,
    required this.onChanged,
    super.key,
  });
  final String? areaId;
  final String? projectId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final label = taskAreaLabel(
      ref,
      l10n,
      areaId: areaId,
      projectId: projectId,
    );
    if (label == null) return const SizedBox.shrink();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.flag_outlined),
      title: Text(l10n.areaOfFocus),
      subtitle: Text(label),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => chooseTaskArea(
        context,
        ref,
        areaId: areaId,
        projectId: projectId,
        onChanged: onChanged,
      ),
    );
  }
}

/// How a task's Area reads (see [TaskAreaField]): its own, the project's,
/// or None. Null when there are no areas and none is set, so the field
/// takes no room. Watches the areas and projects, so call it from a build.
String? taskAreaLabel(
  WidgetRef ref,
  AppLocalizations l10n, {
  required String? areaId,
  required String? projectId,
}) {
  final areas = ref.watch(areasProvider).valueOrNull ?? const [];
  if (areas.isEmpty && areaId == null) return null;
  final projectAreaId = projectId == null
      ? null
      : ref
            .watch(projectsProvider)
            .valueOrNull
            ?.where((project) => project.id == projectId)
            .firstOrNull
            ?.areaId;
  final area = areas
      .where((area) => area.id == (areaId ?? projectAreaId))
      .firstOrNull;
  return area == null
      ? l10n.none
      : areaId == null
      ? l10n.projectAreaName(area.name)
      : area.name;
}

/// Asks for a task's Area (see [TaskAreaField]), creating one named in the
/// picker, and calls [onChanged] when the choice differs from [areaId].
Future<void> chooseTaskArea(
  BuildContext context,
  WidgetRef ref, {
  required String? areaId,
  required String? projectId,
  required ValueChanged<String?> onChanged,
}) async {
  final l10n = AppLocalizations.of(context);
  final areas = ref.read(areasProvider).valueOrNull ?? const [];
  final picked = await pickArea(
    context,
    areas: areas,
    currentId: areaId,
    defaultLabel: projectId == null ? l10n.none : l10n.useProjectArea,
    allowCreate: true,
  );
  if (!context.mounted || picked == null) return;
  final newName = picked.newName;
  if (newName == null) {
    if (picked.id != areaId) onChanged(picked.id);
    return;
  }
  // Typing an existing name selects it rather than making a duplicate.
  final existing = areas
      .where((a) => a.name.toLowerCase() == newName.toLowerCase())
      .firstOrNull;
  final id = existing?.id ?? ref.read(idGeneratorProvider).newId();
  if (existing == null) {
    await ref.read(areaRepositoryProvider).upsert(Area(id: id, name: newName));
  }
  if (id != areaId) onChanged(id);
}

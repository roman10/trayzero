import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/theme.dart';
import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/desktop_menu.dart';
import '../common/reference_section_picker.dart';
import '../common/section_name_dialog.dart';
import '../settings/settings_controller.dart' show sharedPreferencesProvider;

/// Someday / Maybe's sections (ADR 0025): the pieces the Someday list, the
/// Review bucket, the item editor and the desktop keys share.

const _collapsedKey = 'someday_collapsed_sections';

/// The Someday sections shown collapsed, by id. Each starts expanded.
class SomedayCollapsedSections extends StateNotifier<Set<String>> {
  SomedayCollapsedSections(this._prefs)
    : super({...?_prefs.getStringList(_collapsedKey)});
  final SharedPreferences _prefs;

  Future<void> toggle(String id) =>
      _save(state.contains(id) ? ({...state}..remove(id)) : {...state, id});

  Future<void> expand(String id) async {
    if (state.contains(id)) await _save({...state}..remove(id));
  }

  /// Keeps a collapsed section collapsed under its new id.
  Future<void> renamed(String from, String to) async {
    if (from != to && state.contains(from)) {
      await _save(
        {...state}
          ..remove(from)
          ..add(to),
      );
    }
  }

  Future<void> _save(Set<String> ids) async {
    state = ids;
    await _prefs.setStringList(_collapsedKey, ids.toList()..sort());
  }
}

final somedayCollapsedSectionsProvider =
    StateNotifierProvider<SomedayCollapsedSections, Set<String>>(
      (ref) => SomedayCollapsedSections(ref.watch(sharedPreferencesProvider)),
    );

/// How many of [items] are in each section of [sections], by id; '' counts
/// the items in none (a filing to a section since removed counts there too).
Map<String, int> somedaySectionCounts(
  List<Item> items,
  Map<String, String> sections,
  Map<String, String> filings,
) {
  final counts = {for (final id in sections.keys) id: 0};
  for (final item in items) {
    final section = filings[item.id];
    final key = sections.containsKey(section) ? section! : '';
    counts.update(key, (n) => n + 1, ifAbsent: () => 1);
  }
  return counts;
}

/// Asks for a name and creates a Someday section.
Future<void> createSomedaySection(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final sections = ref.read(somedaySectionsProvider).valueOrNull ?? const {};
  final name = await showSectionNameDialog(
    context,
    title: l.referenceNewSection,
    taken: sections.keys.toSet(),
  );
  if (name == null) return;
  try {
    await ref.read(somedaySectionRepositoryProvider).create(name);
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l.saveError)));
  }
}

/// Renames Someday section [id], keeping it collapsed if it was.
Future<void> renameSomedaySection(
  BuildContext context,
  WidgetRef ref,
  String id,
) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final sections = ref.read(somedaySectionsProvider).valueOrNull ?? const {};
  final current = sections[id];
  if (current == null) return;
  final name = await showSectionNameDialog(
    context,
    title: l.referenceRename,
    initial: current,
    taken: sections.keys.toSet()..remove(id),
  );
  if (name == null) return;
  try {
    final destination = await ref
        .read(somedaySectionRepositoryProvider)
        .rename(id, name);
    await ref
        .read(somedayCollapsedSectionsProvider.notifier)
        .renamed(id, destination);
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l.saveError)));
  }
}

/// Removes Someday section [id] once confirmed; its items are then in no
/// section, still on the list.
Future<void> removeSomedaySection(
  BuildContext context,
  WidgetRef ref,
  String id,
) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final name = ref.read(somedaySectionsProvider).valueOrNull?[id];
  if (name == null) return;
  final filings = ref.read(somedayFilingsProvider).valueOrNull ?? const {};
  final count = (ref.read(somedayProvider).valueOrNull ?? const <Item>[])
      .where((item) => filings[item.id] == id)
      .length;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(l.referenceRemoveTitle(name)),
      content: Text(l.somedayRemoveSectionBody(count)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(l.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(l.remove),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  try {
    await ref.read(somedaySectionRepositoryProvider).remove(id);
    await ref.read(somedayCollapsedSectionsProvider.notifier).expand(id);
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l.saveError)));
  }
}

/// Moves Someday items [ids] to a section the person picks: No section, one
/// of the sections, or a new one. [subtitle] names what moves (the item, or
/// how many); [current] marks the section a single item is in ('' for
/// none). With [undo] a snackbar offers Undo, as Reference's filing does;
/// [onMoved] runs once the move is saved.
Future<void> moveToSomedaySection(
  BuildContext context,
  WidgetRef ref,
  List<String> ids, {
  required String subtitle,
  String? current,
  bool undo = true,
  VoidCallback? onMoved,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final sections = ref.read(somedaySectionsProvider).valueOrNull;
  final filings = ref.read(somedayFilingsProvider).valueOrNull;
  if (sections == null || filings == null || ids.isEmpty) return;
  // Opened where nothing lists Someday (an inspector from Search), the
  // items may not have loaded: wait for them so no count reads 0.
  final someday = await ref.read(somedayProvider.future);
  if (!context.mounted) return;
  final choice = await showReferenceSectionPicker(
    context,
    sections: sections,
    subtitle: subtitle,
    includeUnfiled: true,
    current: current,
    title: l.somedayMoveToSection,
    unfiledLabel: l.somedayNoSection,
    counts: somedaySectionCounts(someday, sections, filings),
  );
  if (choice == null || !context.mounted) return;
  var name = choice.newName;
  if (choice.id == null && name == null) {
    name = await showSectionNameDialog(
      context,
      title: l.referenceNewSection,
      taken: sections.keys.toSet(),
    );
    if (name == null) return;
  }
  final repo = ref.read(somedaySectionRepositoryProvider);
  try {
    final move = await repo.moveWithUndo(
      ids,
      sectionId: choice.id == '' ? null : choice.id,
      newName: name,
    );
    onMoved?.call();
    if (!undo || move.previous.isEmpty || !messenger.mounted) return;
    final label = sections[move.destination] ?? name ?? l.somedayNoSection;
    messenger
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l.movedItemsSnackbar(move.previous.length, label)),
          persist: false,
          action: SnackBarAction(
            label: l.undo,
            onPressed: () async {
              try {
                await repo.undoMove(move);
              } catch (_) {
                if (messenger.mounted) {
                  messenger.showSnackBar(SnackBar(content: Text(l.saveError)));
                }
              }
            },
          ),
        ),
      );
  } catch (_) {
    if (messenger.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(l.saveError)));
    }
  }
}

enum _SectionAction { rename, remove }

/// A Someday section's heading in the list (ADR 0025): a chevron that
/// collapses or expands the section, its name in Someday's colour, how many
/// items it holds, and a menu to rename or remove it. [dense] is the desktop
/// list's size.
class SomedaySectionHeading extends ConsumerWidget {
  const SomedaySectionHeading({
    required this.id,
    required this.name,
    required this.count,
    required this.collapsed,
    this.dense = false,
    this.readOnly = false,
    super.key,
  });

  final String id;
  final String name;
  final int count;
  final bool collapsed;
  final bool dense;

  /// Beside an open item: the heading still collapses, but offers no menu.
  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final material = MaterialLocalizations.of(context);
    final l = AppLocalizations.of(context);
    final color = context.gtd.someday;
    final textStyle = dense
        ? const TextStyle(fontSize: 12)
        : theme.textTheme.titleSmall;
    final iconSize = dense ? 16.0 : 20.0;
    final label = Semantics(
      header: true,
      expanded: !collapsed,
      onTapHint: collapsed
          ? material.collapsedIconTapHint
          : material.expandedIconTapHint,
      child: InkWell(
        key: Key('someday-section-$id'),
        borderRadius: BorderRadius.circular(8),
        onTap: () =>
            ref.read(somedayCollapsedSectionsProvider.notifier).toggle(id),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: dense ? 4 : 8),
          child: Row(
            children: [
              AnimatedRotation(
                turns: collapsed ? -0.25 : 0,
                duration: const Duration(milliseconds: 150),
                child: Icon(
                  Icons.expand_more,
                  size: iconSize,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(width: dense ? 6 : 8),
              Text(
                '$count',
                style: textStyle?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: dense
          ? const EdgeInsetsDirectional.fromSTEB(4, 10, 4, 2)
          : const EdgeInsetsDirectional.fromSTEB(0, 10, 0, 2),
      child: Row(
        children: [
          Expanded(child: label),
          if (!readOnly)
            PopupMenuButton<_SectionAction>(
              key: Key('someday-section-menu-$id'),
              tooltip: '${material.showMenuTooltip} · $name',
              icon: Icon(Icons.more_horiz, size: iconSize),
              style: IconButton.styleFrom(
                minimumSize: Size.square(dense ? 28 : 40),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              padding: EdgeInsets.zero,
              onSelected: (action) => switch (action) {
                _SectionAction.rename => renameSomedaySection(context, ref, id),
                _SectionAction.remove => removeSomedaySection(context, ref, id),
              },
              itemBuilder: (_) => [
                AppMenuItem(
                  value: _SectionAction.rename,
                  child: Text(l.referenceRename),
                ),
                AppMenuItem(
                  value: _SectionAction.remove,
                  child: Text(l.referenceRemove),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// The name of the Someday section field: "Section", or "Someday section"
/// beside the section of the item's project (ADR 0015), when it has some.
String somedaySectionFieldLabel(
  WidgetRef ref,
  AppLocalizations l,
  String? projectId,
) {
  final projectSections = projectId == null
      ? null
      : ref.watch(projectSectionListProvider(projectId)).valueOrNull;
  return projectSections?.isNotEmpty ?? false
      ? l.somedaySectionLabel
      : l.referenceSectionLabel;
}

/// The Someday section of an Item, shown in the item editor while its status
/// is Someday, as Reference items show theirs. A change saves at once, to
/// the filing only; "No section" removes the filing.
class ItemSomedaySectionField extends ConsumerWidget {
  const ItemSomedaySectionField({
    required this.itemId,
    required this.title,
    this.projectId,
    super.key,
  });

  final String itemId;
  final String title;
  final String? projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final sections = ref.watch(somedaySectionsProvider).valueOrNull;
    final filings = ref.watch(somedayFilingsProvider).valueOrNull;
    final current = filings?[itemId] ?? '';
    final ready = sections != null && filings != null;
    return ListTile(
      key: const Key('someday-section-field'),
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.folder_outlined),
      title: Text(somedaySectionFieldLabel(ref, l, projectId)),
      subtitle: Text(sections?[current] ?? l.somedayNoSection),
      trailing: const Icon(Icons.chevron_right),
      enabled: ready,
      onTap: ready
          ? () => moveToSomedaySection(
              context,
              ref,
              [itemId],
              subtitle: title,
              current: current,
              undo: false,
            )
          : null,
    );
  }
}

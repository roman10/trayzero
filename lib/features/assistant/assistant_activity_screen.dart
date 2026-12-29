import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/assistant/assistant_controller.dart';
import '../../application/current_time.dart';
import '../../application/providers.dart';
import '../../domain/assistant/assistant_activity.dart';
import '../../domain/assistant/assistant_change.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/desktop_readable_width.dart';
import '../common/item_row_labels.dart';
import '../common/localized_dates.dart';
import '../common/localized_entity_labels.dart';
import '../settings/settings_tiles.dart';
import '../shell/desktop_toolbar.dart' show ShellAppBar;
import 'assistant_undo_entry.dart';

/// "Recent activity" in Settings › AI assistants (ADR 0023 §7).
class AssistantActivitySection extends ConsumerWidget {
  const AssistantActivitySection({super.key});

  static const _latest = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final entries = ref.watch(assistantActivityProvider(_latest)).valueOrNull;
    return SettingsGroup(
      label: l10n.assistantsActivity,
      children: [
        if (entries == null || entries.isEmpty)
          ListTile(
            title: Text(entries == null ? '' : l10n.assistantsActivityEmpty),
            subtitle: Text(l10n.assistantsActivityBody),
          )
        else ...[
          for (final entry in entries)
            AssistantActivityTile(key: ValueKey(entry.id), entry: entry),
          SettingsRow(
            icon: Icons.history,
            title: l10n.assistantsActivityAll,
            onTap: () => context.push('/settings/assistants/activity'),
          ),
        ],
      ],
    );
  }
}

/// Everything the activity log holds, newest first.
class AssistantActivityScreen extends ConsumerWidget {
  const AssistantActivityScreen({super.key});

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    final log = ref.read(assistantActivityLogProvider);
    final clear = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        final scheme = Theme.of(context).colorScheme;
        return AlertDialog(
          title: Text(l10n.assistantsActivityClearTitle),
          content: SizedBox(
            width: 400,
            child: Text(l10n.assistantsActivityClearBody),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.assistantsActivityClear),
            ),
          ],
        );
      },
    );
    if (clear ?? false) await log.clear();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final entries =
        ref.watch(assistantActivityProvider(null)).valueOrNull ?? const [];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.assistantsActivity),
        actions: [
          if (entries.isNotEmpty)
            IconButton(
              tooltip: l10n.assistantsActivityClear,
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () => _clear(context, ref),
            ),
        ],
      ).inShell(context),
      body: DesktopReadableWidth(
        child: ListView.builder(
          padding: const EdgeInsets.only(top: 4, bottom: 32),
          itemCount: entries.length + 1,
          itemBuilder: (context, i) => i == 0
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Text(
                    entries.isEmpty
                        ? '${l10n.assistantsActivityEmpty} '
                              '${l10n.assistantsActivityBody}'
                        : l10n.assistantsActivityBody,
                  ),
                )
              : AssistantActivityTile(
                  key: ValueKey(entries[i - 1].id),
                  entry: entries[i - 1],
                ),
        ),
      ),
    );
  }
}

/// One entry: what was done, by which app and when, how it ended, and Undo.
class AssistantActivityTile extends ConsumerStatefulWidget {
  const AssistantActivityTile({required this.entry, super.key});

  final AssistantActivity entry;

  @override
  ConsumerState<AssistantActivityTile> createState() =>
      _AssistantActivityTileState();
}

class _AssistantActivityTileState extends ConsumerState<AssistantActivityTile> {
  var _undoing = false;

  Future<void> _undo() async {
    setState(() => _undoing = true);
    await undoAssistantEntries(context, [widget.entry.id]);
    if (mounted) setState(() => _undoing = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final entry = widget.entry;
    final now = ref.watch(currentTimeProvider);
    final id = entry.detail.asked['id'];
    final what = assistantActivityText(
      entry,
      l10n,
      contexts: ref.watch(contextsProvider).valueOrNull ?? const [],
      areas: ref.watch(areasProvider).valueOrNull ?? const [],
      projects: ref.watch(projectsProvider).valueOrNull ?? const [],
      item: id == null || entry.tool != 'get_item'
          ? null
          : ref.watch(_itemTitleProvider(id)).valueOrNull,
    );
    final time = localizedTimeFormat(
      l10n,
      use24h: use24HourOf(context),
    ).format(entry.at);
    final day = itemRowDay(entry.at, now, l10n);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Icon(
        switch (entry.tool) {
          'capture' => Icons.inbox_outlined,
          'change_items' => Icons.edit_outlined,
          'plan_project' || 'create_project' => Icons.folder_outlined,
          'search' => Icons.search,
          _ => Icons.visibility_outlined,
        },
        size: 20,
        color: scheme.onSurfaceVariant,
      ),
      title: Text(what),
      subtitle: Text(
        [
          entry.key.displayName,
          day == l10n.itemRowToday ? time : '$day $time',
          if (entry.calls > 1 && !_countsDifferent(entry))
            l10n.assistantsActivityTimes(entry.calls),
          ...assistantActivityOutcome(entry, l10n),
          if (entry.detail.reason case final reason?) '“$reason”',
        ].join(' · '),
      ),
      trailing: entry.canUndo
          ? TextButton(
              onPressed: _undoing ? null : () => unawaited(_undo()),
              child: Text(
                l10n.undo,
                semanticsLabel: l10n.assistantsActivityUndoFor(what),
              ),
            )
          : null,
    );
  }
}

/// The title now of an Item an assistant read: the log keeps only its id.
final _itemTitleProvider = FutureProvider.autoDispose.family<String?, String>(
  (ref, id) async =>
      (await ref.watch(itemRepositoryProvider).getById(id))?.title,
);

/// Whether the calls of [entry] each looked at something else, so its text
/// gives their number rather than a name.
bool _countsDifferent(AssistantActivity entry) {
  final name = const {
    'get_item': 'id',
    'get_project': 'id',
    'search': 'query',
    'list_items': 'view',
  }[entry.tool];
  return name != null && !entry.detail.asked.containsKey(name);
}

/// What [entry] did, in words.
String assistantActivityText(
  AssistantActivity entry,
  AppLocalizations l10n, {
  List<GtdContext> contexts = const [],
  List<Area> areas = const [],
  List<Project> projects = const [],
  String? item,
}) {
  final AssistantActivity(:detail, :calls) = entry;
  final asked = detail.asked;
  final title = detail.titles.firstOrNull ?? '';
  String? project(String? ref) =>
      projects.where((p) => p.id == ref).firstOrNull?.title ?? ref;
  final one = detail.count == 1;
  final made = switch (entry.state) {
    AssistantActivityState.declined ||
    AssistantActivityState.timedOut ||
    AssistantActivityState.withdrawn ||
    AssistantActivityState.notApplied => false,
    _ => true,
  };
  switch (entry.tool) {
    case 'capture':
      return one
          ? l10n.assistantsActivityCaptured(title)
          : l10n.assistantsActivityCapturedMany(detail.count);
    case 'create_project':
      return made
          ? l10n.assistantsActivityProject(title)
          : l10n.assistantsActivityWantedProject(title);
    case 'get_capabilities':
      return l10n.assistantsAccessFor(entry.key.displayName);
    case 'plan_project':
    case 'change_items':
      final text = one
          ? made
                ? l10n.assistantsActivityChanged(title)
                : l10n.assistantsActivityWanted(title)
          : made
          ? l10n.assistantsActivityChangedMany(
              detail.applied == 0 ? detail.count : detail.applied,
            )
          : l10n.assistantsActivityWantedMany(detail.count);
      final field = _changedField(detail.kind, l10n);
      return field == null ? text : '$text · $field';
    case 'search':
      final query = asked['query'];
      return query == null
          ? l10n.assistantsActivitySearches(calls)
          : l10n.assistantsActivitySearch(query);
  }
  final different = _countsDifferent(entry) ? calls : 1;
  final list = switch (entry.tool) {
    'list_items' => switch (asked['view']) {
      'inbox' => l10n.inbox,
      'next' => l10n.doViewNextActions,
      'today' => l10n.doViewToday,
      'scheduled' => l10n.calendar,
      'waiting' => l10n.waitingFor,
      'someday' => l10n.someday,
      _ => l10n.assistantsActivityReadItems(calls),
    },
    'get_item' => item ?? l10n.assistantsActivityReadItems(different),
    'list_projects' => l10n.projects,
    'get_project' =>
      projects.where((p) => p.id == asked['id']).firstOrNull?.title ??
          l10n.assistantsActivityReadProjects(different),
    'list_contexts' => l10n.contextsTitle,
    'list_areas' => l10n.areasTitle,
    'list_tags' => l10n.tagsSection,
    'review_summary' => l10n.assistantsActivityReviewSummary,
    final tool => tool,
  };
  return l10n.assistantsActivityRead(
    [
      list,
      ?contexts.where((c) => c.id == asked['context']).firstOrNull?.name ??
          asked['context'],
      ?areas.where((a) => a.id == asked['area']).firstOrNull?.name ??
          asked['area'],
      ?project(asked['project']),
    ].join(', '),
  );
}

/// What a call with one kind of change was about, in the app's own words.
String? _changedField(
  String? kind,
  AppLocalizations l10n,
) => switch (AssistantChangeKind.values
    .where((k) => k.wireName == kind)
    .firstOrNull) {
  AssistantChangeKind.complete => ItemStatus.done.localizedLabel(l10n),
  AssistantChangeKind.moveToSomeday => ItemStatus.someday.localizedLabel(l10n),
  AssistantChangeKind.moveToNext => ItemStatus.nextAction.localizedLabel(l10n),
  AssistantChangeKind.setContext => l10n.contextSection,
  AssistantChangeKind.setProject => l10n.projectSection,
  AssistantChangeKind.setDates => l10n.dueLabel,
  AssistantChangeKind.rename => l10n.titleLabel,
  AssistantChangeKind.setNotes => l10n.notesLabel,
  AssistantChangeKind.addToToday => l10n.focusAddTooltip,
  AssistantChangeKind.removeFromToday => l10n.focusRemoveTooltip,
  null => null,
};

/// How [entry] ended, where that is not plain from its text.
List<String> assistantActivityOutcome(
  AssistantActivity entry,
  AppLocalizations l10n,
) {
  final AssistantActivity(:detail, :state) = entry;
  final partly = detail.applied > 0 && detail.applied < detail.count;
  return [
    if (partly) l10n.assistantsActivityApplied(detail.applied, detail.count),
    ?switch (state) {
      AssistantActivityState.read || AssistantActivityState.applied => null,
      AssistantActivityState.notApplied => l10n.assistantsActivityNotApplied,
      AssistantActivityState.declined => l10n.assistantsActivityDeclined,
      AssistantActivityState.timedOut => l10n.assistantsActivityTimedOut,
      AssistantActivityState.withdrawn => l10n.assistantsActivityWithdrawn,
      AssistantActivityState.undone => l10n.assistantsActivityUndone,
      AssistantActivityState.partlyUndone =>
        l10n.assistantsActivityPartlyUndone(detail.kept),
    },
  ];
}

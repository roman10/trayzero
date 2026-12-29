import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_fab.dart';
import '../common/empty_state.dart';
import '../common/error_view.dart';
import '../common/fab_clearance.dart';
import '../shell/desktop_toolbar.dart' show DesktopShellScope, ShellAppBar;
import 'loose_action_choices.dart';
import 'project_picker.dart';

/// Bulk "organize" pass: every next action that belongs to no project,
/// multi-selected and filed into one project in a single sweep. The inverse
/// of clarifying items one-by-one — useful after a burst of quick captures.
class OrganizeActionsScreen extends ConsumerStatefulWidget {
  const OrganizeActionsScreen({super.key});

  @override
  ConsumerState<OrganizeActionsScreen> createState() =>
      _OrganizeActionsScreenState();
}

class _OrganizeActionsScreenState extends ConsumerState<OrganizeActionsScreen> {
  final _selected = <String>{};

  Future<void> _assign(List<Item> loose) async {
    final picked = loose.where((i) => _selected.contains(i.id)).toList();
    if (picked.isEmpty) return;
    final pick = await showProjectPicker(
      context,
      newProjectAreaId: sharedAreaId(picked),
      allowNone: false,
    );
    if (pick == null) return;
    final projectId = switch (pick) {
      ProjectPickNone() => null,
      ProjectPickId(:final id) => id,
    };
    if (projectId == null) return;
    await ref.read(moveItemToProjectProvider).many(picked, projectId);
    if (!mounted) return;
    setState(_selected.clear);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context).filedItemsSnackbar(picked.length),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = ref.watch(looseActionChoicesProvider(l10n));
    final choices = result.valueOrNull ?? const <LooseActionChoice>[];
    final loose = [for (final choice in choices) choice.item];
    if (result.hasValue) {
      _selected.retainAll(loose.map((item) => item.id).toSet());
    }

    // Beside the desktop sidebar: dense rows, and filing is in the page's
    // bar rather than a button floating over the list.
    final desktop = isDesktop && DesktopShellScope.isActive(context);
    final canAssign = loose.isNotEmpty && _selected.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.organizeActionsTitle),
        actions: [
          if (desktop && canAssign)
            TextButton.icon(
              onPressed: () => _assign(loose),
              icon: const Icon(Icons.drive_file_move_outlined, size: 18),
              label: Text(l10n.assignToProject(_selected.length)),
            ),
          if (loose.isNotEmpty)
            TextButton(
              onPressed: () => setState(() {
                if (_selected.length == loose.length) {
                  _selected.clear();
                } else {
                  _selected
                    ..clear()
                    ..addAll(loose.map((i) => i.id));
                }
              }),
              child: Text(
                _selected.length == loose.length
                    ? l10n.selectNone
                    : l10n.selectAll,
              ),
            ),
        ],
      ).inShell(context),
      body: result.when(
        error: (error, stack) => ErrorView(
          error: error,
          stackTrace: stack,
          onRetry: () => retryLooseActionChoices(ref),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        data: (_) => loose.isEmpty
            ? EmptyState(
                icon: Icons.inbox_outlined,
                title: l10n.organizeEmptyTitle,
                message: l10n.organizeEmptyMessage,
              )
            : ListView.builder(
                padding: EdgeInsets.fromLTRB(8, 8, 8, fabClearance(context)),
                itemCount: loose.length,
                itemBuilder: (context, i) {
                  final a = loose[i];
                  final sel = _selected.contains(a.id);
                  return CheckboxListTile(
                    dense: desktop,
                    minTileHeight: desktop ? 34 : null,
                    controlAffinity: desktop
                        ? ListTileControlAffinity.leading
                        : ListTileControlAffinity.platform,
                    value: sel,
                    title: Text(
                      choices[i].label,
                      style: desktop ? const TextStyle(fontSize: 13) : null,
                    ),
                    subtitle: (a.notes != null && a.notes!.isNotEmpty)
                        ? Text(
                            a.notes!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : null,
                    onChanged: (v) => setState(() {
                      if (v ?? false) {
                        _selected.add(a.id);
                      } else {
                        _selected.remove(a.id);
                      }
                    }),
                  );
                },
              ),
      ),
      floatingActionButton: desktop || !canAssign
          ? null
          : AdaptiveExtendedFab(
              onPressed: () => _assign(loose),
              icon: const Icon(Icons.drive_file_move_outlined),
              label: l10n.assignToProject(_selected.length),
            ),
    );
  }
}

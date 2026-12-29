import '../../core/platform_capabilities.dart';
import '../../domain/share/share_link.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/text_share.dart';
import '../../domain/entities/entities.dart';
import '../../domain/export/taskpaper_writer.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_sheet.dart';

/// Sends a one-way copy of [project] as TaskPaper text through the system
/// share sheet, or copies it (ADR 0017). Another Trayzero recognizes the text
/// when it is shared in and offers to import it.
Future<void> showShareProjectSheet(
  BuildContext context, {
  required Project project,
}) => showAdaptiveSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => ShareProjectSheet(project: project),
);

class ShareProjectSheet extends ConsumerStatefulWidget {
  const ShareProjectSheet({required this.project, super.key});
  final Project project;

  @override
  ConsumerState<ShareProjectSheet> createState() => _ShareProjectSheetState();
}

class _ShareProjectSheetState extends ConsumerState<ShareProjectSheet> {
  bool _includeNotes = true;
  bool _includeCompleted = false;
  bool _busy = false;
  bool _failed = false;

  ProjectShare _share() {
    final id = widget.project.id;
    final tags = {
      for (final t in ref.read(tagsProvider).valueOrNull ?? const <Tag>[])
        t.id: t,
    };
    final itemTags = ref.read(itemTagIdsProvider).valueOrNull ?? const {};
    return ProjectShare.of(
      project: widget.project,
      sections:
          ref.read(projectSectionListProvider(id)).valueOrNull ?? const [],
      items: ref.read(projectItemsProvider(id)).valueOrNull ?? const [],
      completed:
          ref.read(completedProjectItemsProvider(id)).valueOrNull ?? const [],
      contextNames: {
        for (final c
            in ref.read(contextsProvider).valueOrNull ?? const <GtdContext>[])
          c.id: c.name,
      },
      tagsByItem: {
        for (final MapEntry(key: itemId, value: ids) in itemTags.entries)
          itemId: [for (final tagId in ids) ?tags[tagId]],
      },
      checklists: ref.read(checklistsProvider).valueOrNull ?? const {},
    );
  }

  String _text() => writeTaskPaperProject(
    _share(),
    includeNotes: _includeNotes,
    includeCompleted: _includeCompleted,
  );

  /// The text plus, when the list fits in a link, an "Open in Trayzero"
  /// line (ADR 0018). Another Trayzero reads the link first; anyone else
  /// still reads the text.
  String _message() {
    final text = _text();
    final link = buildShareLink(text);
    if (link == null) return text;
    final label = AppLocalizations.of(context).projectShareOpenLink('$link');
    return '$text\n$label\n';
  }

  Future<void> _sendTo(BuildContext buttonContext) async {
    if (_busy) return;
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box == null || !box.hasSize
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await ref
          .read(textShareProvider)
          .share(
            _message(),
            subject: widget.project.title,
            sharePositionOrigin: origin,
          );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copy() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final copied = AppLocalizations.of(context).projectShareCopied;
    await Clipboard.setData(ClipboardData(text: _message()));
    if (!mounted) return;
    Navigator.of(context).pop();
    messenger?.showSnackBar(SnackBar(content: Text(copied)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final id = widget.project.id;
    // Watched so the summary follows edits and the data is loaded by the
    // time a button is pressed.
    ref.watch(projectItemsProvider(id));
    ref.watch(projectSectionListProvider(id));
    ref.watch(completedProjectItemsProvider(id));
    ref.watch(contextsProvider);
    ref.watch(tagsProvider);
    ref.watch(itemTagIdsProvider);
    final share = _share();
    final summary = [
      widget.project.title,
      l10n.projectShareActionCount(share.openActionCount),
      if (share.sectionCount > 0)
        l10n.projectShareSectionCount(share.sectionCount),
    ].join(' · ');
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.projectShareTitle,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                summary,
                key: const Key('share-project-summary'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                key: const Key('share-project-notes'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.projectShareIncludeNotes),
                value: _includeNotes,
                onChanged: (v) => setState(() => _includeNotes = v),
              ),
              SwitchListTile(
                key: const Key('share-project-completed'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.projectShareIncludeCompleted),
                value: _includeCompleted,
                onChanged: (v) => setState(() => _includeCompleted = v),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      Icons.info_outline,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.projectShareCopyNote,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              if (_failed) ...[
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.projectShareFailed,
                    style: TextStyle(color: scheme.error),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Builder(
                builder: (buttonContext) => FilledButton.icon(
                  key: const Key('share-project-send'),
                  style: _buttonStyle,
                  onPressed: _busy ? null : () => _sendTo(buttonContext),
                  icon: Icon(Icons.adaptive.share),
                  label: Text(l10n.projectShareAction),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('share-project-copy'),
                style: _buttonStyle,
                onPressed: _busy ? null : _copy,
                icon: const Icon(Icons.copy),
                label: Text(l10n.projectShareCopy),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Meets the 48dp touch target at any text size; desktop keeps its own size.
ButtonStyle? get _buttonStyle => isDesktop
    ? null
    : const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(64, 48)));

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../domain/next_action_draft.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/item_list_tile.dart';
import '../common/localized_dates.dart';
import 'typed_context.dart';

/// What a step's badge says in the project outline.
enum ProjectBadgeKind { next, queued, waiting }

/// The state column of a step in the project outline (idea 11 of the desktop
/// workspace proposal): Next, Queued or "Waiting on X" as a small tinted pill.
class ProjectStepBadge extends StatelessWidget {
  const ProjectStepBadge({required this.kind, required this.label, super.key});

  final ProjectBadgeKind kind;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final gtd = (Theme.of(context).extension<GtdColors>() ?? GtdColors.light);
    final color = switch (kind) {
      ProjectBadgeKind.next => gtd.nextAction,
      ProjectBadgeKind.queued => scheme.onSurfaceVariant,
      ProjectBadgeKind.waiting => gtd.waiting,
    };
    final background = kind == ProjectBadgeKind.queued
        ? scheme.onSurface.withValues(alpha: .06)
        : color.withValues(alpha: .13);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    );
  }
}

/// A step row with its drag handle. The handle sits quietly at the end and
/// firms up while the pointer is over the row.
class ProjectStepRow extends StatefulWidget {
  const ProjectStepRow({required this.index, required this.child, super.key});

  /// The row's index in the enclosing `ProjectStepsSliver`.
  final int index;
  final Widget child;

  @override
  State<ProjectStepRow> createState() => _ProjectStepRowState();
}

class _ProjectStepRowState extends State<ProjectStepRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Row(
        children: [
          Expanded(child: widget.child),
          ReorderableDragStartListener(
            index: widget.index,
            child: MouseRegion(
              cursor: SystemMouseCursors.grab,
              child: Semantics(
                label: l10n.reorderHandle,
                child: SizedBox(
                  width: 24,
                  height: 28,
                  child: Icon(
                    Icons.drag_indicator,
                    size: 16,
                    color: scheme.onSurfaceVariant.withValues(
                      alpha: _hovered ? .9 : .3,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A group header in the outline with its count, and optional trailing
/// controls (a section's add button and menu).
class ProjectOutlineGroupHeader extends StatelessWidget {
  const ProjectOutlineGroupHeader({
    required this.label,
    required this.count,
    this.trailing = const [],
    super.key,
  });

  final String label;
  final int? count;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    if (trailing.isEmpty) return ItemListHeader(label: label, count: count);
    return Row(
      children: [
        Expanded(
          child: ItemListHeader(label: label, count: count),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(top: 11, end: 2),
          child: Row(mainAxisSize: MainAxisSize.min, children: trailing),
        ),
      ],
    );
  }
}

/// The header of a group of rows that collapses behind it: Scheduled,
/// Someday, Completed and the like. The count stays visible.
class ProjectOutlineGroupToggle extends StatelessWidget {
  const ProjectOutlineGroupToggle({
    required this.label,
    required this.count,
    required this.expanded,
    required this.onToggle,
    super.key,
  });

  final String label;
  final int count;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(7),
      child: Row(
        children: [
          Expanded(
            child: ItemListHeader(label: label, count: count),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 11, end: 8),
            child: Icon(
              expanded ? Icons.expand_less : Icons.expand_more,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// The project's reference as a compact row: a document icon, the title and
/// a short hint of what it holds (a note, a PDF with its size, photos).
class ProjectReferenceOutlineRow extends ConsumerWidget {
  const ProjectReferenceOutlineRow({
    required this.item,
    required this.onTap,
    this.highlighted = false,
    super.key,
  });

  final Item item;
  final VoidCallback? onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final attachments =
        ref.watch(attachmentsForItemProvider(item.id)).valueOrNull ??
        const <Attachment>[];
    final hint = referenceHint(attachments, l10n);
    final scale = math.max(
      1.0,
      MediaQuery.textScalerOf(context).scale(14) / 14,
    );
    const radius = BorderRadius.all(Radius.circular(7));
    return Material(
      color: highlighted ? scheme.secondaryContainer : Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 32 * scale),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(10, 3, 12, 3),
            child: Row(
              children: [
                Icon(
                  Icons.description_outlined,
                  size: 18,
                  color:
                      (Theme.of(context).extension<GtdColors>() ??
                              GtdColors.light)
                          .reference,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurface,
                      fontWeight: highlighted
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 220),
                  child: Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A short description of what a Reference item holds: "Note" when it has no
/// attachments, otherwise a file's type and size, and counts of photos and
/// voice memos.
String referenceHint(List<Attachment> attachments, AppLocalizations l10n) {
  if (attachments.isEmpty) return l10n.projectReferenceNote;
  final photos = attachments
      .where((a) => a.kind == AttachmentKind.image)
      .length;
  final audio = attachments.where((a) => a.kind == AttachmentKind.audio).length;
  final files = attachments
      .where((a) => a.kind == AttachmentKind.file)
      .toList();
  return [
    if (files.length == 1) _fileHint(files.single, l10n),
    if (files.length > 1) l10n.attachmentFileCount(files.length),
    if (photos > 0) l10n.attachmentPhotoCount(photos),
    if (audio > 0) l10n.attachmentAudioCount(audio),
  ].join(', ');
}

String _fileHint(Attachment file, AppLocalizations l10n) {
  final name = file.name ?? file.path;
  final dot = name.lastIndexOf('.');
  final type = dot >= 0 && dot < name.length - 1 && name.length - dot <= 6
      ? name.substring(dot + 1).toUpperCase()
      : l10n.attachmentFileCount(1);
  final size = file.sizeBytes;
  return size == null ? type : '$type, ${_fileSize(size, l10n.dateLocaleName)}';
}

String _fileSize(int bytes, String locale) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
  final mb = NumberFormat.decimalPatternDigits(
    locale: locale,
    decimalDigits: 1,
  ).format(bytes / (1024 * 1024));
  return '$mb MB';
}

/// The stalled project's prompt: what is missing, and a field to add it
/// without opening a dialog.
class ProjectNoNextAction extends ConsumerStatefulWidget {
  const ProjectNoNextAction({
    required this.onAdd,
    this.alarming = true,
    super.key,
  });

  final Future<void> Function(NextActionDraft draft) onAdd;

  /// Tinted as a warning (a stalled project) rather than neutral.
  final bool alarming;

  @override
  ConsumerState<ProjectNoNextAction> createState() =>
      _ProjectNoNextActionState();
}

class _ProjectNoNextActionState extends ConsumerState<ProjectNoNextAction>
    with AutomaticKeepAliveClientMixin {
  final _controller = TextEditingController();
  bool _busy = false;
  bool _failed = false;

  /// What was typed stays when the page scrolls past the field.
  @override
  bool get wantKeepAlive => _controller.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _controller.addListener(updateKeepAlive);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final draft = readNextActionDraft(ref, _controller.text);
    if (draft.title.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await widget.onAdd(draft);
      if (mounted) _controller.clear();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final background = widget.alarming
        ? scheme.errorContainer
        : scheme.surfaceContainerHigh;
    final foreground = widget.alarming
        ? scheme.onErrorContainer
        : scheme.onSurface;
    return Container(
      key: const Key('project-no-next-action'),
      margin: const EdgeInsets.fromLTRB(10, 14, 10, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                widget.alarming
                    ? Icons.warning_amber_rounded
                    : Icons.lightbulb_outline,
                size: 18,
                color: foreground,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.projectMissingNextAction,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.projectNextActionPrompt,
            style: TextStyle(fontSize: 12.5, color: foreground),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  key: const Key('project-first-action-field'),
                  controller: _controller,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: scheme.surface,
                    hintText: l10n.addNextActionHint,
                    errorText: _failed ? l10n.saveError : null,
                    errorMaxLines: 3,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: const Key('project-first-action-add'),
                onPressed: _busy ? null : _submit,
                child: Text(l10n.add),
              ),
            ],
          ),
          TypedContextLabel(
            controller: _controller,
            padding: const EdgeInsets.only(top: 6),
            color: foreground,
          ),
        ],
      ),
    );
  }
}

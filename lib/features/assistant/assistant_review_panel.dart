import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/assistant/assistant_changes.dart';
import '../../application/assistant/assistant_controller.dart';
import '../../application/assistant/assistant_reviews.dart';
import '../../application/assistant/project_plan.dart';
import '../../application/current_time.dart';
import '../../domain/assistant/assistant_change.dart';
import '../../domain/calendar_slot.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_workspace.dart';
import '../common/added_by_label.dart';
import '../common/localized_dates.dart';
import '../common/localized_entity_labels.dart';
import '../common/undo_snack_bar.dart';
import '../common/window_title_bar.dart';
import '../common/write_beside_editor.dart';
import 'press_guard.dart';

/// The review panel's width at 1x text, and the least it leaves the page.
const _panelWidth = 360.0;
const _pageMinWidth = 400.0;

/// The desktop window's page, with the changes an assistant wants to make
/// beside it while any wait (ADR 0023 §5). The page stays usable and keeps
/// focus, its scroll position and its state. In a window too small for both,
/// the panel shows alone until it is answered, as the batch panel does.
///
/// A page given less room may drop the field the person is typing in (the
/// toolbar's capture field becomes a button), and the next keys would then
/// act on the list. So while they type, the panel lies over the page's end
/// and the page keeps its size; it makes room once they leave the field.
class AssistantReviewPane extends ConsumerStatefulWidget {
  const AssistantReviewPane({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AssistantReviewPane> createState() =>
      _AssistantReviewPaneState();
}

class _AssistantReviewPaneState extends ConsumerState<AssistantReviewPane> {
  final _page = GlobalKey();
  bool _open = false;

  /// The person was typing in the page when the panel opened, and still is.
  bool _typing = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onFocusChange);
    super.dispose();
  }

  bool _isTypingInPage() {
    final field = FocusManager.instance.primaryFocus?.context;
    if (field == null || !field.mounted) return false;
    if (field.widget is! EditableText &&
        field.findAncestorStateOfType<EditableTextState>() == null) {
      return false;
    }
    var inPage = false;
    field.visitAncestorElements((e) => !(inPage = e.widget.key == _page));
    return inPage;
  }

  void _onFocusChange() {
    if (!_typing) return;
    // Focus can change while a frame is being built.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && _typing && !_isTypingInPage()) {
          setState(() => _typing = false);
        }
      })
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final review = ref.watch(assistantReviewProvider).valueOrNull;
    final open = review != null;
    if (open != _open) {
      _open = open;
      _typing = open && _isTypingInPage();
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math.max(
          1.0,
          MediaQuery.textScalerOf(context).scale(14) / 14,
        );
        final width = constraints.maxWidth;
        final beside = hasWorkspaceRoom(
          context,
          constraints,
          primaryWidth: _pageMinWidth,
          detailWidth: _panelWidth,
        );
        final panelWidth = beside ? _panelWidth * scale + 1 : width;
        final hidden = open && !beside && !_typing;
        return Stack(
          children: [
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: open && beside && !_typing ? width - panelWidth : width,
              child: Offstage(
                key: _page,
                offstage: hidden,
                child: ExcludeFocus(excluding: hidden, child: widget.child),
              ),
            ),
            if (review != null)
              PositionedDirectional(
                end: 0,
                top: 0,
                bottom: 0,
                width: panelWidth,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    border: BorderDirectional(
                      start: beside
                          ? BorderSide(
                              color: Theme.of(
                                context,
                              ).colorScheme.outlineVariant,
                            )
                          : BorderSide.none,
                    ),
                  ),
                  child: FocusTraversalGroup(
                    child: AssistantReviewPanel(
                      // Another app's review starts afresh.
                      key: ValueKey(review.key),
                      review: review,
                      alone: !beside,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// What one app wants to change: a checkbox for each change, why it asks, in
/// its own words, and Apply and Decline all. Nothing in it takes focus by
/// itself, and Apply waits a moment (see [PressGuard]), so a key or click
/// meant for the page cannot accept anything.
class AssistantReviewPanel extends ConsumerStatefulWidget {
  const AssistantReviewPanel({
    required this.review,
    this.alone = false,
    super.key,
  });

  final AssistantReview review;

  /// The page is hidden, so the panel has to show the messages itself: an
  /// Undo must stay in reach when another app's review follows.
  final bool alone;

  @override
  ConsumerState<AssistantReviewPanel> createState() =>
      _AssistantReviewPanelState();
}

class _AssistantReviewPanelState extends ConsumerState<AssistantReviewPanel> {
  final _unchecked = <AssistantProposal>{};

  /// Takes effect with Apply: declining says nothing about later changes.
  var _dontAskAgain = false;

  void _decline() =>
      ref.read(assistantReviewsProvider).decline(widget.review.calls);

  /// Applies the checked changes and offers one Undo for them all. The panel
  /// is gone by then, so everything used afterwards is resolved first.
  Future<void> _apply() async {
    final review = widget.review;
    final dontAsk = _dontAskAgain;
    final controller = ref.read(assistantControllerProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    Future<void> besideEditor(String id, Future<void> Function() write) =>
        writeBesideEditor(container, id, write);
    final applied = await ref
        .read(assistantReviewsProvider)
        .apply(
          review.calls,
          review.proposals.toSet().difference(_unchecked),
          besideEditor: besideEditor,
        );
    if (dontAsk) {
      try {
        await controller.setAsksFirst(false, key: review.key);
      } catch (e) {
        // It goes on asking.
        debugPrint('[assistant] setAsksFirst FAILED: $e');
      }
    }
    if (!messenger.mounted) return;
    final l10n = AppLocalizations.of(messenger.context);
    final done = applied.count(AssistantChangeResult.applied);
    final skipped = applied.count(AssistantChangeResult.skipped);
    if (done + skipped == 0) return;

    Future<void> undo() async {
      final kept = await applied.undo(besideEditor: besideEditor);
      if (kept == 0 || !messenger.mounted) return;
      messenger.showSnackBar(
        undoSnackBar(
          messenger.context,
          message: l10n.assistantsChangesKept(kept),
        ),
      );
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        undoSnackBar(
          messenger.context,
          message: [
            if (done > 0) l10n.assistantsChangesApplied(done),
            if (skipped > 0) l10n.assistantsChangesNotApplied(skipped),
          ].join(' '),
          onUndo: done == 0 ? null : () => unawaited(undo()),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final review = widget.review;
    final app = review.key.displayName;
    final proposals = review.proposals.toList();
    final chosen = proposals.where((p) => !_unchecked.contains(p)).length;

    final list = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Icon(addedByIcon, size: 20, color: scheme.primary),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  l10n.assistantsReviewTitle(app, proposals.length),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      for (final call in review.calls) ...[
        if (call.reason case final reason?)
          Container(
            margin: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.assistantsReviewSays(app),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '“$reason”',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        for (final proposal in call.proposals)
          _ProposalTile(
            key: ObjectKey(proposal),
            proposal: proposal,
            checked: !_unchecked.contains(proposal),
            onChanged: (checked) => setState(
              () => checked
                  ? _unchecked.remove(proposal)
                  : _unchecked.add(proposal),
            ),
          ),
      ],
      const SizedBox(height: 12),
    ];

    final footer = Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.assistantsReviewHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(l10n.assistantsDontAskAgain(app)),
            subtitle: _dontAskAgain
                ? Text(l10n.assistantsDontAskAgainBody)
                : null,
            value: _dontAskAgain,
            onChanged: (value) =>
                setState(() => _dontAskAgain = value ?? false),
          ),
          const SizedBox(height: 4),
          PressGuard(
            content: Object.hashAll([_dontAskAgain, ...proposals]),
            builder: (_, ready) => FilledButton(
              onPressed: ready && chosen > 0 ? _apply : null,
              child: Text(
                l10n.assistantsReviewApply(chosen),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _decline,
            child: Text(
              l10n.assistantsReviewDecline,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );

    final content = LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        // With little height the buttons scroll along with the changes.
        if (constraints.maxHeight < 420 * scale) {
          return ListView(children: [...list, footer]);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: ListView(children: list)),
            const Divider(height: 1),
            footer,
          ],
        );
      },
    );
    final color = scheme.surfaceContainerLow;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: widget.alone
          ? Scaffold(
              backgroundColor: color,
              body: TitleBarStrip(child: SafeArea(child: content)),
            )
          : Material(color: color, child: content),
    );
  }
}

class _ProposalTile extends ConsumerWidget {
  const _ProposalTile({
    required this.proposal,
    required this.checked,
    required this.onChanged,
    super.key,
  });

  final AssistantProposal proposal;
  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(currentTimeProvider);
    final (title, details) = switch (proposal) {
      final AssistantItemProposal p => (
        p.before.title,
        _itemDetails(p, l10n, now, use24HourOf(context)),
      ),
      AssistantPlanProposal(:final plan) => (
        plan.project.title,
        _planDetails(plan, l10n),
      ),
      final AssistantProjectProposal p => (p.title, _projectDetails(p, l10n)),
    };
    return CheckboxListTile(
      value: checked,
      onChanged: (value) => onChanged(value ?? false),
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      title: _LongText(title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: details,
      ),
    );
  }

  static List<Widget> _itemDetails(
    AssistantItemProposal p,
    AppLocalizations l10n,
    DateTime now,
    bool use24h,
  ) {
    final (before, after) = (p.before, p.after);
    String date(DateTime? at, {bool hasTime = false}) => at == null
        ? l10n.notSet
        : localizedDeferLabel(
            at,
            l10n,
            now: now,
            alwaysShowTime: hasTime,
            use24h: use24h,
          );
    String due(Item item) {
      final label = date(item.dueAt, hasTime: !item.dueIsDate);
      return isAllDayCalendarItem(item) ? l10n.itemRowAllDay(label) : label;
    }

    return switch (p.change.kind) {
      AssistantChangeKind.complete ||
      AssistantChangeKind.moveToSomeday ||
      AssistantChangeKind.moveToNext => [
        _FromTo(
          l10n.statusSection,
          before.status.localizedLabel(l10n),
          after.status.localizedLabel(l10n),
        ),
        if (after.status == ItemStatus.done && before.recurrence != null)
          Text(l10n.recurrenceExplanation),
      ],
      AssistantChangeKind.setContext => [
        _FromTo(
          l10n.contextSection,
          p.fromName ?? l10n.filterNoContext,
          p.toName ?? l10n.filterNoContext,
        ),
      ],
      AssistantChangeKind.setProject => [
        _FromTo(
          l10n.projectSection,
          p.fromName ?? l10n.noProject,
          p.toName ?? l10n.noProject,
        ),
      ],
      AssistantChangeKind.setDates => [
        if (p.change.due != null)
          _FromTo(
            switch (after.status) {
              ItemStatus.nextAction => l10n.dueByLabel,
              ItemStatus.calendar => l10n.scheduled,
              _ => l10n.dueLabel,
            },
            due(before),
            due(after),
          ),
        if (p.change.defer != null)
          _FromTo(
            l10n.deferUntilLabel,
            date(before.deferUntil),
            date(after.deferUntil),
          ),
      ],
      AssistantChangeKind.rename => [
        _FromTo(l10n.titleLabel, before.title, after.title),
      ],
      AssistantChangeKind.setNotes => [
        _FromTo(
          l10n.notesLabel,
          before.notes ?? l10n.notSet,
          after.notes ?? l10n.notSet,
        ),
      ],
      AssistantChangeKind.addToToday => [Text(l10n.focusAddTooltip)],
      AssistantChangeKind.removeFromToday => [Text(l10n.focusRemoveTooltip)],
    };
  }

  static List<Widget> _planDetails(ProjectPlan plan, AppLocalizations l10n) {
    String mode(ProjectMode value) => switch (value) {
      ProjectMode.parallel => l10n.projectModeParallel,
      ProjectMode.sequential => l10n.projectModeSequential,
      ProjectMode.phases => l10n.projectModePhases,
    };
    final before = {
      for (final section in plan.originalSections) section.id: section,
    };
    final existing = {for (final item in plan.originalItems) item.id: item};
    final grouped = <String?, List<Item>>{};
    for (final action in plan.actions) {
      (grouped[action.sectionId] ??= []).add(action);
    }
    final details = <Widget>[
      Text(
        plan.project.mode == plan.mode
            ? mode(plan.mode)
            : '${mode(plan.project.mode)} → ${mode(plan.mode)}',
      ),
      if (plan.activeBefore != null || plan.activeAfter != null)
        _FromTo(
          l10n.assistantsPlanPhase,
          plan.activeBefore?.title ?? '—',
          plan.activeAfter?.title ?? '—',
        ),
      if (plan.leavingNext.isNotEmpty) ...[
        _FieldLabel(l10n.assistantsPlanLeaving),
        for (final item in plan.leavingNext) _LongText('− ${item.title}'),
      ],
      if (plan.enteringNext.isNotEmpty) ...[
        _FieldLabel(l10n.assistantsPlanEntering),
        for (final item in plan.enteringNext) _LongText('+ ${item.title}'),
      ],
    ];
    void actions(String? sectionId) {
      for (final item in grouped[sectionId] ?? const <Item>[]) {
        final old = existing[item.id];
        if (old == null) {
          details.add(_LongText('+ ${item.title}'));
          if (item.notes case final notes?) details.add(_LongText(notes));
        } else {
          final from =
              before[old.sectionId]?.title ?? l10n.itemProjectSectionNone;
          details.add(
            _LongText('↳ ${item.title} ($from → ${l10n.assistantsPlanEnd})'),
          );
        }
      }
    }

    if (grouped.containsKey(null)) {
      details.add(_FieldLabel(l10n.itemProjectSectionNone));
      actions(null);
    }
    for (final (index, section) in plan.sections.indexed) {
      if (!plan.structural && !grouped.containsKey(section.id)) continue;
      final old = before[section.id];
      final title = old == null
          ? '+ ${section.title}'
          : old.title == section.title
          ? section.title
          : '${old.title} → ${section.title}';
      final policy = plan.mode == ProjectMode.phases
          ? ' · ${section.oneAtATime ? l10n.projectOneAtATime : l10n.projectAllAtOnce}'
          : '';
      details.add(
        _LongText(
          '${index + 1}. $title$policy',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      );
      actions(section.id);
    }
    return details;
  }

  static List<Widget> _projectDetails(
    AssistantProjectProposal p,
    AppLocalizations l10n,
  ) => [
    Text(l10n.newProject),
    if (p.outcome case final outcome?) ...[
      _FieldLabel(l10n.outcomeSection),
      _LongText(outcome),
    ],
    if (p.areaName case final area?) ...[
      _FieldLabel(l10n.areaOfFocus),
      Text(area),
    ],
    if (p.actions.isNotEmpty) ...[
      _FieldLabel(l10n.doViewNextActions),
      for (final action in p.actions) _LongText('• $action'),
    ],
  ];
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

/// One field of a change: what it is now and what it would become. Short
/// values share a line; longer ones go one above the other.
class _FromTo extends StatelessWidget {
  const _FromTo(this.field, this.from, this.to);

  final String field;
  final String from;
  final String to;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final old = TextStyle(color: scheme.onSurfaceVariant);
    final now = TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600);
    final short =
        from.length + to.length <= 48 &&
        !from.contains('\n') &&
        !to.contains('\n');
    if (short) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: _FieldLabel(field)),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: from, style: old),
                TextSpan(text: ' → ', style: old),
                TextSpan(text: to, style: now),
              ],
            ),
            semanticsLabel: AppLocalizations.of(
              context,
            ).assistantsReviewFromTo(field, from, to),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(field),
        _LongText(from, style: old),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('→ ', style: old),
            Expanded(child: _LongText(to, style: now)),
          ],
        ),
      ],
    );
  }
}

/// Text that may be long: the start of it, with a way to see the rest. The
/// person can always read all of what they accept.
class _LongText extends StatefulWidget {
  const _LongText(this.text, {this.style});

  final String text;
  final TextStyle? style;

  @override
  State<_LongText> createState() => _LongTextState();
}

class _LongTextState extends State<_LongText> {
  static const _lines = 6;
  static const _characters = 240;

  var _all = false;

  @override
  Widget build(BuildContext context) {
    final text = widget.text;
    final long =
        text.length > _characters || '\n'.allMatches(text).length >= _lines;
    if (!long) return Text(text, style: widget.style);
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: widget.style,
          maxLines: _all ? null : _lines,
          overflow: _all ? null : TextOverflow.ellipsis,
        ),
        TextButton(
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 32),
          ),
          onPressed: () => setState(() => _all = !_all),
          child: Text(
            _all ? l10n.assistantsReviewShowLess : l10n.assistantsReviewShowAll,
          ),
        ),
      ],
    );
  }
}

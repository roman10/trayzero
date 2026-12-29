import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../application/providers.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/complete_with_undo.dart';
import '../common/delete_with_undo.dart';
import '../common/focus_star.dart';
import '../common/gtd_workflow_diagram.dart';
import '../common/item_card.dart';
import '../common/item_selection.dart';
import '../common/item_selection_bars.dart';
import '../common/localized_entity_labels.dart';
import '../common/redecide_actions.dart';
import '../settings/settings_controller.dart';
import '../shell/desktop_toolbar.dart' show ShellAppBar;
import 'open_weekly_review.dart';
import 'review_list_screen.dart';
import 'someday_sections.dart';

const _referencePreviewLimit = 3;

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  /// The rows of one bucket, [_selectingIn], picked together on phones and
  /// tablets. Desktop selects on each list's own page.
  final _selection = ItemSelection();
  ReviewList? _selectingIn;

  @override
  void initState() {
    super.initState();
    _selection.addListener(_selectionChanged);
  }

  @override
  void dispose() {
    _selection
      ..removeListener(_selectionChanged)
      ..dispose();
    super.dispose();
  }

  void _selectionChanged() => setState(() {
    if (!_selection.active) _selectingIn = null;
  });

  @override
  Widget build(BuildContext context) {
    final pastDue = ref.watch(pastDueItemsProvider);
    final calendar = ref.watch(calendarItemsProvider);
    final waiting = ref.watch(waitingForProvider).valueOrNull ?? const [];
    final someday = ref.watch(somedayProvider).valueOrNull ?? const [];
    final somedaySections =
        ref.watch(somedaySectionsProvider).valueOrNull ?? const {};
    final reference = ref.watch(referenceProvider).valueOrNull ?? const [];
    final completed =
        ref.watch(completedThisWeekProvider).valueOrNull ?? const [];
    final agendas = ref.watch(agendasProvider);
    final gtd = context.gtd;
    final l = AppLocalizations.of(context);
    final selectable = switch (_selectingIn) {
      ReviewList.calendar => calendar,
      ReviewList.waiting => waiting,
      ReviewList.someday => someday,
      null => const <Item>[],
    };
    final selecting = _selectingIn != null;
    if (selecting) _selection.retain(selectable);
    _BucketSelection? selectionFor(ReviewList list) => isDesktop
        ? null
        : (
            selection: _selection,
            active: _selectingIn == list,
            start: ([String? first]) {
              _selectingIn = list;
              _selection.enter(first);
            },
          );
    // Only the bucket being picked from responds until picking ends.
    Widget beside(ReviewList? list, Widget child) => SelectionInactive(
      inactive: selecting && _selectingIn != list,
      child: child,
    );

    final scaffold = Scaffold(
      bottomNavigationBar: selecting
          ? ItemSelectionActionBar.of(_selection, selectable)
          : null,
      appBar: selecting
          ? itemSelectionAppBar(
              context,
              selection: _selection,
              items: selectable,
            )
          : AppBar(
              title: Text(l.reviewTitle),
              actions: [
                IconButton(
                  tooltip: l.howGtdWorks,
                  icon: const Icon(Icons.help_outline),
                  onPressed: () => showGtdWorkflowSheet(
                    context,
                    highlight: GtdStage.reflect,
                  ),
                ),
              ],
            ).inShell(context),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          beside(null, _WeeklyReviewCard()),
          const SizedBox(height: 20),
          if (pastDue.isNotEmpty)
            beside(null, _NeedsReDecisionBucket(items: pastDue)),
          beside(
            ReviewList.calendar,
            _Bucket(
              title: l.calendar,
              icon: Icons.event_outlined,
              color: gtd.calendar,
              count: calendar.length,
              items: calendar,
              emptyMsg: l.calendarEmpty,
              selection: selectionFor(ReviewList.calendar),
            ),
          ),
          beside(
            ReviewList.waiting,
            _Bucket(
              title: l.waitingFor,
              icon: Icons.hourglass_top_outlined,
              color: gtd.waiting,
              count: waiting.length,
              items: waiting,
              emptyMsg: l.waitingForEmpty,
              selection: selectionFor(ReviewList.waiting),
            ),
          ),
          // GTD reviews Agendas beside Waiting For (ADR 0010); the bucket
          // exists only while some tag is a person.
          if (agendas.isNotEmpty)
            beside(
              null,
              _Bucket(
                title: l.agendasTitle,
                icon: Icons.people_outline,
                color: gtd.waiting,
                count: agendas.length,
                subtitle: l.agendasPeopleCount(agendas.length),
                items: const [],
                emptyMsg: '',
                children: [
                  for (final a in agendas)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.person_outline),
                      title: Text(a.person.name),
                      trailing: Text(
                        '${a.count}',
                        semanticsLabel: l.tagOpenItems(a.count),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      onTap: () => context.push('/agenda/${a.person.id}'),
                    ),
                ],
              ),
            ),
          if (somedaySections.isEmpty)
            beside(
              ReviewList.someday,
              _Bucket(
                title: l.somedayMaybe,
                icon: Icons.cloud_outlined,
                color: gtd.someday,
                count: someday.length,
                items: someday,
                emptyMsg: l.somedayEmpty,
                selection: selectionFor(ReviewList.someday),
              ),
            )
          else
            beside(
              null,
              _SomedaySectionsBucket(items: someday, sections: somedaySections),
            ),
          beside(
            null,
            _Bucket(
              title: l.reference,
              icon: Icons.bookmark_outline,
              color: gtd.reference,
              count: reference.length,
              items: reference.take(_referencePreviewLimit).toList(),
              allowCompletion: false,
              footerAction: TextButton(
                onPressed: () => ref.read(referenceTabEnabledProvider)
                    // The library already lives in its tab; a second copy
                    // would be a dead-end full-screen page.
                    ? context.go('/reference')
                    : context.push('/review/reference'),
                child: Text(
                  reference.length > _referencePreviewLimit
                      ? l.referenceBrowseCount(reference.length)
                      : l.referenceBrowse,
                ),
              ),
              emptyMsg: l.referenceEmpty,
            ),
          ),
          beside(
            null,
            _Bucket(
              title: l.completedThisWeek,
              icon: Icons.task_alt,
              color: gtd.nextAction,
              count: completed.length,
              items: completed,
              emptyMsg: l.completedThisWeekEmpty,
              readOnly: true,
            ),
          ),
        ],
      ),
    );
    return PopScope(
      // Back leaves selection first, rather than Review.
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _selection.exit();
      },
      child: scaffold,
    );
  }
}

class _WeeklyReviewCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    final resumable = ref.watch(resumableWeeklyReviewProvider);
    Future<void> open() => openWeeklyReview(context, ref);

    return Material(
      color: scheme.primaryContainer,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: open,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                resumable == null ? 16 : 0,
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.refresh, color: scheme.onPrimary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          resumable == null
                              ? l.weeklyReviewCardTitle
                              : l.weeklyReviewResume,
                          style: TextStyle(
                            color: scheme.onPrimaryContainer,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l.weeklyReviewCardSubtitle,
                          style: TextStyle(
                            color: scheme.onPrimaryContainer.withValues(
                              alpha: 0.85,
                            ),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: scheme.onPrimaryContainer,
                  ),
                ],
              ),
            ),
            if (resumable != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: scheme.onPrimaryContainer,
                    ),
                    icon: const Icon(Icons.restart_alt),
                    label: Text(l.weeklyReviewStartOver),
                    onPressed: () => _startOver(context, ref, open),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Discarding a session loses its place, so it is confirmed first. Changes
  /// already made to items and projects are kept either way.
  Future<void> _startOver(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() open,
  ) async {
    final l = AppLocalizations.of(context);
    final confirmed = await confirmWeeklyReviewStartOver(context);
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(startWeeklyReviewProvider).call(startOver: true);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l.weeklyReviewActionError)));
      }
      return;
    }
    if (context.mounted) await open();
  }
}

/// Picking rows in one bucket: the screen's selection, whether this bucket is
/// the one picked from, and how to start picking here.
typedef _BucketSelection = ({
  ItemSelection selection,
  bool active,
  void Function([String? first]) start,
});

class _Bucket extends ConsumerWidget {
  const _Bucket({
    required this.title,
    required this.icon,
    required this.color,
    required this.count,
    required this.items,
    required this.emptyMsg,
    this.readOnly = false,
    this.allowCompletion = true,
    this.footerAction,
    this.subtitle,
    this.children,
    this.selection,
  });
  final String title;
  final IconData icon;
  final Color color;
  final int count;
  final List<Item> items;
  final String emptyMsg;

  /// Completed items are shown for reference only — no swipe-to-complete or
  /// delete affordances. Tapping still opens the item (where it can be
  /// reopened).
  final bool readOnly;
  final bool allowCompletion;
  final Widget? footerAction;

  /// Replaces the "N items" subtitle.
  final String? subtitle;

  /// Rows shown instead of [items], for buckets that list something else.
  final List<Widget>? children;

  /// Null where rows are not picked together.
  final _BucketSelection? selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    final qualifiers = taskAreaQualifiers(
      items,
      ref.watch(projectsProvider).valueOrNull,
      ref.watch(areasProvider).valueOrNull,
      l,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 6,
            ),
            childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            shape: const RoundedRectangleBorder(side: BorderSide.none),
            collapsedShape: const RoundedRectangleBorder(side: BorderSide.none),
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            subtitle: Text(subtitle ?? l.bucketCount(count)),
            children: [
              ...?children,
              if (children == null && items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    emptyMsg,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ),
              if (selection case final picking? when items.length > 1)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    icon: const Icon(Icons.checklist, size: 20),
                    label: Text(l.select),
                    onPressed: picking.active ? null : picking.start,
                  ),
                ),
              for (final item in items) ...[
                GestureDetector(
                  onLongPress: selection == null || selection!.active
                      ? null
                      : () => selection!.start(item.id),
                  child: ItemCard(
                    item: item,
                    selectionMode: selection?.active ?? false,
                    selected: selection?.selection.contains(item.id) ?? false,
                    onToggleSelected: () =>
                        selection?.selection.toggle(item.id),
                    areaQualifier: qualifiers[item.id],
                    onTap: () => context.push('/item/${item.id}'),
                    onComplete: readOnly || !allowCompletion
                        ? null
                        : () => completeWithUndo(context, ref, item.id),
                    onDelete: readOnly
                        ? null
                        : () => deleteWithUndo(context, ref, item.id),
                    onToggleFocus: readOnly
                        ? null
                        : () => toggleTodayFocus(context, ref, item),
                  ),
                ),
                const SizedBox(height: 6),
              ],
              if (footerAction != null)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: footerAction,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Someday / Maybe once it has sections (ADR 0025): one row per section, as
/// the Agendas bucket lists people, and a way to the whole list, where the
/// items are grouped under their sections.
class _SomedaySectionsBucket extends ConsumerWidget {
  const _SomedaySectionsBucket({required this.items, required this.sections});

  final List<Item> items;
  final Map<String, String> sections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final filings = ref.watch(somedayFilingsProvider).valueOrNull ?? const {};
    final counts = somedaySectionCounts(items, sections, filings);
    void open([String? section]) => isDesktop
        ? context.go(
            Uri(
              path: reviewListPath(ReviewList.someday),
              queryParameters: section == null ? null : {'section': section},
            ).toString(),
          )
        : context.push(somedayReviewPath(section: section));
    Widget row(
      IconData icon,
      String label,
      int count,
      VoidCallback onTap, {
      Key? key,
    }) => ListTile(
      key: key,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$count',
            semanticsLabel: l.bucketCount(count),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: onTap,
    );
    return _Bucket(
      title: l.somedayMaybe,
      icon: Icons.cloud_outlined,
      color: context.gtd.someday,
      count: items.length,
      subtitle:
          '${l.bucketCount(items.length)} · '
          '${l.somedaySectionCount(sections.length)}',
      items: const [],
      emptyMsg: '',
      footerAction: TextButton(
        key: const Key('someday-open-list'),
        onPressed: open,
        child: Text(l.somedayOpenList),
      ),
      children: [
        // The items in no section lead the list, so this opens its top.
        if ((counts[''] ?? 0) > 0)
          row(
            Icons.folder_off_outlined,
            l.somedayNoSection,
            counts['']!,
            open,
            key: const Key('someday-bucket-no-section'),
          ),
        for (final MapEntry(key: id, value: name) in sections.entries)
          row(
            Icons.folder_outlined,
            name,
            counts[id] ?? 0,
            () => open(id),
            key: Key('someday-bucket-section-$id'),
          ),
      ],
    );
  }
}

/// Past-due items: a missed hard-landscape date is a decision, not a passive
/// red badge. Reuses the [_Bucket] visual chrome but gives every item three
/// explicit GTD re-decide actions instead of swipe gestures.
class _NeedsReDecisionBucket extends ConsumerWidget {
  const _NeedsReDecisionBucket({required this.items});
  final List<Item> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    final qualifiers = taskAreaQualifiers(
      items,
      ref.watch(projectsProvider).valueOrNull,
      ref.watch(areasProvider).valueOrNull,
      l,
    );
    final count = items.length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: true,
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 6,
            ),
            childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            shape: const RoundedRectangleBorder(side: BorderSide.none),
            collapsedShape: const RoundedRectangleBorder(side: BorderSide.none),
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: scheme.error.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.event_busy, color: scheme.error, size: 20),
            ),
            title: Text(
              l.needsReDecision,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            subtitle: Text(l.pastDueCount(count)),
            children: [
              for (final item in items) ...[
                ItemCard(
                  item: item,
                  areaQualifier: qualifiers[item.id],
                  onTap: () => context.push('/item/${item.id}'),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: ReDecideActions(
                    item: item,
                    areaQualifier: qualifiers[item.id],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

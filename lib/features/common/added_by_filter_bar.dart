import 'package:material_ui/material_ui.dart';

import '../../core/platform_capabilities.dart';
import '../../l10n/gen/app_localizations.dart';
import 'adaptive_sheet.dart';
import 'added_by_filter.dart';
import 'added_by_label.dart';
import 'filter_bar_chip.dart';

/// The choices an "Added by" menu lists for [assistants].
List<AddedByFilter> _choices(List<String> assistants) => [
  AddedByFilter.anyone,
  AddedByFilter.me,
  AddedByFilter.assistants,
  for (final name in assistants) AddedByFilter.app(name),
];

String _choiceLabel(AppLocalizations l, AddedByFilter choice) {
  if (choice.app case final app?) return app;
  if (choice.isAnyone) return l.filterAddedByAnyone;
  return choice.isMe ? l.filterAddedByMe : l.filterAddedByAssistants;
}

/// Finds a choice in tests.
Key _choiceKey(AddedByFilter choice) => Key(
  'added-by-${choice.app ?? (choice.isAnyone
          ? 'anyone'
          : choice.isMe
          ? 'me'
          : 'assistants')}',
);

/// The "Added by" chip: whose rows a page shows. Show it only while the page
/// lists something from one of [assistants], so nobody without an AI
/// assistant ever meets it.
///
/// [compact] is the desktop filter bar's chip with a menu; otherwise it is
/// the chip of the phone filter strip, which opens a sheet.
class AddedByFilterChip extends StatelessWidget {
  const AddedByFilterChip({
    required this.filter,
    required this.assistants,
    required this.onPick,
    required this.compact,
    super.key,
  });

  final AddedByFilter filter;
  final List<String> assistants;
  final ValueChanged<AddedByFilter> onPick;
  final bool compact;

  static const chipKey = Key('added-by-filter');

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final active = !filter.isAnyone;
    if (compact) {
      return FilterBarChip<AddedByFilter>(
        key: chipKey,
        label: l.filterAddedBy,
        // Longer than the other chips' labels in some languages.
        maxLabelWidth: 140,
        value: _choiceLabel(l, filter),
        tooltip: l.filterAddedBy,
        active: active,
        entries: [
          for (final choice in _choices(assistants))
            (
              value: choice,
              text: _choiceLabel(l, choice),
              checked: choice == filter,
              key: _choiceKey(choice),
            ),
        ],
        onPick: onPick,
      );
    }
    return FilterChip(
      key: chipKey,
      selected: active,
      showCheckmark: false,
      avatar: const Icon(addedByIcon, size: 16),
      label: Text(
        active
            ? l.filterAddedByValue(_choiceLabel(l, filter))
            : l.filterAddedBy,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onSelected: (_) => _pick(context),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final picked = await showAdaptiveSheet<AddedByFilter>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final l = AppLocalizations.of(sheetContext);
        final theme = Theme.of(sheetContext);
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 8),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Semantics(
                header: true,
                child: Text(l.filterAddedBy, style: theme.textTheme.titleSmall),
              ),
            ),
            for (final choice in _choices(assistants))
              ListTile(
                key: _choiceKey(choice),
                leading: Icon(
                  choice.isAnyone
                      ? Icons.clear_all
                      : choice.isMe
                      ? Icons.person_outline
                      : addedByIcon,
                ),
                title: Text(_choiceLabel(l, choice)),
                selected: choice == filter,
                trailing: choice == filter
                    ? Icon(Icons.check, color: theme.colorScheme.primary)
                    : null,
                onTap: () => Navigator.pop(sheetContext, choice),
              ),
          ],
        );
      },
    );
    if (picked != null && context.mounted) onPick(picked);
  }
}

/// The "Added by" chip on a page with no filter bar of its own (Inbox and
/// Projects), with a way back to everything while it filters. Takes no room
/// while [assistants] is empty.
class AddedByFilterBar extends StatelessWidget {
  const AddedByFilterBar({
    required this.filter,
    required this.assistants,
    required this.onPick,
    this.counts,
    this.onSelectShown,
    this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 4),
    super.key,
  });

  final AddedByFilter filter;
  final List<String> assistants;
  final ValueChanged<AddedByFilter> onPick;

  /// How many rows show and how many there are, said while it filters.
  final ({int shown, int total})? counts;

  /// Selects the rows shown; offered while only assistants' rows show.
  final VoidCallback? onSelectShown;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    if (assistants.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final compact = isDesktop;
    Widget button(String key, String label, VoidCallback onPressed) => compact
        ? FilterBarTextButton(key: Key(key), label: label, onPressed: onPressed)
        : TextButton(key: Key(key), onPressed: onPressed, child: Text(label));
    return Padding(
      padding: padding,
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          AddedByFilterChip(
            filter: filter,
            assistants: assistants,
            onPick: onPick,
            compact: compact,
          ),
          if (!filter.isAnyone) ...[
            if (counts case (:final shown, :final total))
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  l.filterShownOfTotal(shown, total),
                  key: const Key('added-by-shown'),
                  style: TextStyle(
                    fontSize: compact ? 12 : 13,
                    color: scheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            button(
              'added-by-show-all',
              l.filterShowAll,
              () => onPick(AddedByFilter.anyone),
            ),
            if (onSelectShown case final select? when filter.isAssistants)
              button('added-by-select', l.inboxSelectThese, select),
          ],
        ],
      ),
    );
  }
}

/// What a page says when the "Added by" filter leaves nothing of it: never
/// that the list itself is empty.
class AddedByNoMatches extends StatelessWidget {
  const AddedByNoMatches({
    required this.filter,
    required this.total,
    required this.onShowAll,
    this.otherFilters = false,
    super.key,
  });

  final AddedByFilter filter;

  /// How many rows the page has.
  final int total;
  final VoidCallback onShowAll;

  /// Another filter is on too, so there may be rows the person added.
  final bool otherFilters;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      key: const Key('added-by-empty'),
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.filter_alt_off_outlined,
            size: 32,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 10),
          Text(
            filter.isMe && !otherFilters
                ? l.filterNothingAddedByYou
                : l.engageNoMatchTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            l.filterShownOfTotal(0, total),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(onPressed: onShowAll, child: Text(l.filterShowAll)),
        ],
      ),
    );
  }
}

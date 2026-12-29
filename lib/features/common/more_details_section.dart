import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';

/// One optional field of an item: shown above "More details" when it already
/// had a value as the screen opened, behind it otherwise.
class DetailField {
  const DetailField({
    required this.id,
    required this.label,
    required this.hasValue,
    required this.child,
  });

  /// Stable key, so a field keeps its place while the screen is open.
  final String id;

  /// Short name listed in the collapsed summary.
  final String label;
  final bool hasValue;
  final Widget child;
}

/// The less-used fields of an item, folded under one "More details" row.
///
/// A field that holds a value stays visible above the row, so nothing an
/// item holds is ever hidden. Values that load late (tags arrive from a
/// stream) still move their field up, until the person first opens the
/// section: from then on fields keep their place, so one set inside never
/// jumps away from the finger. Give the widget a new [key] for a new item
/// to decide again.
class MoreDetailsSection extends StatefulWidget {
  const MoreDetailsSection({required this.fields, super.key});

  final List<DetailField> fields;

  @override
  State<MoreDetailsSection> createState() => _MoreDetailsSectionState();
}

class _MoreDetailsSectionState extends State<MoreDetailsSection> {
  late final Set<String> _shown = {
    for (final f in widget.fields)
      if (f.hasValue) f.id,
  };
  bool _expanded = false;
  bool _opened = false;

  @override
  void didUpdateWidget(MoreDetailsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_opened) return;
    for (final f in widget.fields) {
      if (f.hasValue) _shown.add(f.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final shown = [
      for (final f in widget.fields)
        if (_shown.contains(f.id)) f,
    ];
    final folded = [
      for (final f in widget.fields)
        if (!_shown.contains(f.id)) f,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final f in shown)
          KeyedSubtree(key: ValueKey(f.id), child: f.child),
        if (folded.isNotEmpty) ...[
          Semantics(
            expanded: _expanded,
            child: ListTile(
              key: const Key('more-details-toggle'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.tune, color: scheme.onSurfaceVariant),
              title: Text(l10n.moreDetails),
              subtitle: _expanded
                  ? null
                  : Text(
                      folded.map((f) => f.label).join(', '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
              trailing: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
              onTap: () => setState(() {
                _expanded = !_expanded;
                _opened = true;
              }),
            ),
          ),
          if (_expanded)
            for (final f in folded)
              KeyedSubtree(key: ValueKey(f.id), child: f.child),
        ],
      ],
    );
  }
}

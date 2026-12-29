import 'package:material_ui/material_ui.dart';

import '../../core/search_text.dart';
import '../../l10n/gen/app_localizations.dart';
import 'adaptive_sheet.dart';

/// A null id requests creation. An empty id files the reference under Unfiled.
typedef ReferenceDestination = ({String? id, String? newName});

/// Picks a section of [sections] for what [subtitle] names, or a new one.
/// Reference's by default; Someday / Maybe's (ADR 0025) give their own
/// [title] and [unfiledLabel], and [counts] (items per section id, '' for
/// none) to show beside each choice.
Future<ReferenceDestination?> showReferenceSectionPicker(
  BuildContext context, {
  required Map<String, String> sections,
  required String subtitle,
  bool includeUnfiled = false,
  String? current,
  String? title,
  String? unfiledLabel,
  Map<String, int>? counts,
}) {
  FocusScope.of(context).unfocus();
  final l = AppLocalizations.of(context);
  final options = {
    if (includeUnfiled) '': unfiledLabel ?? l.referenceUnfiled,
    ...sections,
  };
  var query = '';
  return showAdaptiveSheet<ReferenceDestination>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    requestFocus: false,
    builder: (sheet) => LayoutBuilder(
      builder: (context, constraints) {
        final keyboard = MediaQuery.viewInsetsOf(context).bottom;
        final scale = MediaQuery.textScalerOf(context);
        final rowHeight =
            56.0 + (scale.scale(16) - 16).clamp(0, double.infinity);
        final available = constraints.maxHeight;
        final compactHeight = available * 0.56;
        final searchable =
            (options.length + 2) * rowHeight + 88 > compactHeight;
        return Padding(
          padding: EdgeInsets.only(bottom: keyboard),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: searchable
                  ? (available - keyboard).clamp(0.0, available * 0.8)
                  : compactHeight,
            ),
            child: StatefulBuilder(
              builder: (context, update) {
                final name = query.trim();
                final needle = normalizeForSearch(name);
                return SafeArea(
                  top: false,
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      ListTile(
                        title: Text(
                          title ?? l.referenceFile,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        subtitle: Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (searchable)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: TextField(
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.search),
                              hintText: l.referenceFindSection,
                            ),
                            onChanged: (value) => update(() => query = value),
                          ),
                        ),
                      for (final entry in options.entries)
                        if (normalizeForSearch(entry.value).contains(needle))
                          ListTile(
                            title: Text(entry.value),
                            trailing: entry.key == current
                                ? const Icon(Icons.check)
                                : counts == null
                                ? null
                                : Text(
                                    '${counts[entry.key] ?? 0}',
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                            onTap: () => Navigator.pop(sheet, (
                              id: entry.key,
                              newName: null,
                            )),
                          ),
                      if (counts != null) const Divider(height: 1),
                      if (name.isEmpty ||
                          !options.values.any(
                            (label) =>
                                label.toLowerCase() == name.toLowerCase(),
                          ))
                        ListTile(
                          leading: const Icon(Icons.create_new_folder_outlined),
                          title: Text(
                            name.isEmpty
                                ? l.referenceNewSection
                                : l.referenceCreateNamed(name),
                          ),
                          onTap: () => Navigator.pop(sheet, (
                            id: null,
                            newName: name.isEmpty ? null : name,
                          )),
                        ),
                      TextButton(
                        onPressed: () => Navigator.pop(sheet),
                        child: Text(l.cancel),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    ),
  );
}

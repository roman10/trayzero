import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gen/app_localizations.dart';
import '../common/desktop_menu.dart';
import 'project_preferences.dart';
import 'projects_controller.dart';

String projectSortLabel(AppLocalizations l10n, ProjectSortOrder order) =>
    switch (order) {
      ProjectSortOrder.name => l10n.projectsSortName,
      ProjectSortOrder.recentlyChanged => l10n.projectsSortRecent,
    };

/// How projects are ordered within their sections: by name or most
/// recently changed first (see [projectSortOrderProvider]). [compact] is
/// the desktop page bar's quiet "Sort: Name ▾" button; otherwise a sort
/// icon in the app bar.
class ProjectsSortMenu extends ConsumerWidget {
  const ProjectsSortMenu({this.compact = false, super.key});

  final bool compact;

  /// Most room the compact button takes in the desktop page bar, at 1x
  /// text: enough for "Sort: Recently changed"; a longer translation is
  /// cut.
  static const compactMaxWidth = 200.0;

  /// The compact button's padding and its ▾.
  static const _compactChrome = 8.0 + 4.0 + 18.0;

  static const _compactStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );

  static String _compactLabel(AppLocalizations l10n, ProjectSortOrder order) =>
      l10n.projectsSortButton(projectSortLabel(l10n, order));

  /// Room the compact button takes in the desktop page bar, for [order]:
  /// the bar counts it when deciding what else fits.
  static double compactWidth(BuildContext context, ProjectSortOrder order) {
    final painter = TextPainter(
      text: TextSpan(
        text: _compactLabel(AppLocalizations.of(context), order),
        style: DefaultTextStyle.of(context).style.merge(_compactStyle),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    final scale = MediaQuery.textScalerOf(context).scale(13) / 13;
    return math.min(
      width + _compactChrome * scale + 1,
      compactMaxWidth * scale,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final order = ref.watch(projectSortOrderProvider);
    final items = [
      for (final choice in ProjectSortOrder.values)
        appCheckedMenuItem(
          key: Key('projects-sort-${choice.name}'),
          value: choice,
          checked: choice == order,
          child: Text(projectSortLabel(l10n, choice)),
        ),
    ];
    void picked(ProjectSortOrder choice) =>
        ref.read(projectSortOrderProvider.notifier).set(choice);
    if (!compact) {
      return PopupMenuButton<ProjectSortOrder>(
        key: const Key('projects-sort'),
        tooltip: l10n.projectsSortTooltip,
        icon: const Icon(Icons.sort),
        position: PopupMenuPosition.under,
        itemBuilder: (_) => items,
        onSelected: picked,
      );
    }
    final style = _compactStyle.copyWith(color: scheme.onSurfaceVariant);
    final scale = MediaQuery.textScalerOf(context).scale(13) / 13;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: compactMaxWidth * scale),
      child: PopupMenuButton<ProjectSortOrder>(
        key: const Key('projects-sort'),
        tooltip: l10n.projectsSortTooltip,
        position: PopupMenuPosition.under,
        itemBuilder: (_) => items,
        onSelected: picked,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(8, 5, 4, 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  _compactLabel(l10n, order),
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.arrow_drop_down, size: 18, color: style.color),
            ],
          ),
        ),
      ),
    );
  }
}

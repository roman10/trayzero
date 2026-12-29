import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/localized_entity_labels.dart';

/// Use the same widths for fitting and rendering. Stop measuring as soon as
/// a third run is needed, even for a workspace with hundreds of projects.
class AdaptiveProjectField extends ConsumerWidget {
  const AdaptiveProjectField({
    required this.projects,
    required this.selectedId,
    required this.onProject,
    required this.onPick,
    required this.inlineSection,
    this.onCreate,
    super.key,
  });

  final List<Project> projects;
  final String? selectedId;
  final ValueChanged<String?> onProject;
  final VoidCallback? onCreate;
  final Widget Function(Widget chips) inlineSection;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final labels = projectChoiceLabels(
      projects,
      ref.watch(areasProvider).valueOrNull ?? const [],
      l,
    );
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge!.merge(theme.chipTheme.labelStyle);
    final measuredStyle = MediaQuery.boldTextOf(context)
        ? style.copyWith(fontWeight: FontWeight.bold)
        : style;
    const padding = EdgeInsets.symmetric(horizontal: 10, vertical: 4);
    const labelPadding = EdgeInsets.symmetric(horizontal: 8);
    const iconWidth = 20.0;
    const iconBox = BoxConstraints.tightFor(width: iconWidth);
    const spacing = 8.0;
    // The chip's ink pads its content by the border width on each side.
    final border = 2 * (theme.chipTheme.side?.width ?? 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final chips = <Widget>[];
        var rows = 1;
        var used = 0.0;
        final painter = TextPainter(
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          locale: Localizations.localeOf(context),
          maxLines: 1,
        );
        try {
          final count = projects.length + (onCreate == null ? 1 : 2);
          for (var i = 0; i < count; i++) {
            final create = i == projects.length + 1;
            final project = i == 0 || create ? null : projects[i - 1];
            final selected = !create && selectedId == project?.id;
            final label = create ? l.newProject : labels[project?.id] ?? l.none;
            painter.text = TextSpan(text: label, style: measuredStyle);
            painter.layout();
            // A selected chip without an avatar draws its checkmark in a
            // square as tall as the content: 24 for a 32-high chip, more
            // when large text makes the label taller.
            final checkmark = math.max(
              32 - padding.vertical + labelPadding.vertical,
              painter.height + labelPadding.vertical,
            );
            final width =
                painter.width.ceilToDouble() +
                padding.horizontal +
                labelPadding.horizontal +
                border +
                (create
                    ? iconWidth
                    : selected
                    ? checkmark.ceilToDouble()
                    : 0);
            if (used > 0 && used + spacing + width > constraints.maxWidth) {
              rows++;
              used = 0;
            }
            if (rows > 2 || width > constraints.maxWidth) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.folder_outlined),
                title: Text(l.projectSection),
                subtitle: Text(labels[selectedId] ?? l.noProject),
                trailing: const Icon(Icons.chevron_right),
                onTap: onPick,
              );
            }
            used += (used == 0 ? 0 : spacing) + width;
            final text = Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            );
            chips.add(
              SizedBox(
                width: width,
                child: create
                    ? ActionChip(
                        label: text,
                        labelStyle: style,
                        padding: padding,
                        labelPadding: labelPadding,
                        avatarBoxConstraints: iconBox,
                        avatar: const Icon(Icons.add, size: 18),
                        onPressed: onCreate,
                      )
                    : ChoiceChip(
                        label: text,
                        labelStyle: style,
                        padding: padding,
                        labelPadding: labelPadding,
                        selected: selected,
                        onSelected: (value) =>
                            onProject(value ? project?.id : null),
                      ),
              ),
            );
          }
        } finally {
          painter.dispose();
        }
        return inlineSection(
          Wrap(spacing: spacing, runSpacing: 4, children: chips),
        );
      },
    );
  }
}

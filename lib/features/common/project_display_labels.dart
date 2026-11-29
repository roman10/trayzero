import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../l10n/gen/app_localizations.dart';
import 'localized_entity_labels.dart';

final projectDisplayLabelsProvider = Provider.autoDispose
    .family<Map<String, ({String text, bool qualified})>, AppLocalizations>((
      ref,
      l10n,
    ) {
      final projects = ref.watch(projectsProvider).valueOrNull ?? const [];
      final areas = ref.watch(areasProvider).valueOrNull ?? const [];
      final labels = projectChoiceLabels(
        projects,
        areas,
        l10n,
        includeStatus: false,
      );
      return {
        for (final project in projects)
          project.id: (
            text: labels[project.id]!,
            qualified: labels[project.id] != project.title,
          ),
      };
    });

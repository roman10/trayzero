import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';

typedef LooseActionChoice = ({Item item, String label});

final looseActionChoicesProvider = Provider.autoDispose
    .family<AsyncValue<List<LooseActionChoice>>, AppLocalizations>((ref, l10n) {
      return ref
          .watch(nextActionsProvider)
          .when(
            loading: () => const AsyncLoading(),
            error: AsyncError.new,
            data: (actions) {
              final loose = actions
                  .where((item) => item.projectId == null)
                  .toList();
              final seen = <String>{};
              final repeated = <String>{
                for (final item in loose)
                  if (!seen.add(item.title)) item.title,
              };
              if (repeated.isEmpty) {
                return AsyncData([
                  for (final item in loose) (item: item, label: item.title),
                ]);
              }
              return ref.watch(areasProvider).whenData((areas) {
                final names = {for (final area in areas) area.id: area.name};
                return [
                  for (final item in loose)
                    (
                      item: item,
                      label: [
                        item.title,
                        if (repeated.contains(item.title))
                          names[item.areaId] ?? l10n.filterNoArea,
                      ].join(' · '),
                    ),
                ];
              });
            },
          );
    });

void retryLooseActionChoices(WidgetRef ref) {
  ref.invalidate(nextActionsSourceProvider);
  ref.invalidate(areasProvider);
}

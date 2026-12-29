import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gen/app_localizations.dart';
import '../common/error_view.dart';
import 'loose_action_choices.dart';

class AddExistingActionsSheet extends ConsumerStatefulWidget {
  const AddExistingActionsSheet({super.key});

  @override
  ConsumerState<AddExistingActionsSheet> createState() =>
      _AddExistingActionsSheetState();
}

class _AddExistingActionsSheetState
    extends ConsumerState<AddExistingActionsSheet> {
  final _selected = <String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = ref.watch(looseActionChoicesProvider(l10n));
    final choices = result.valueOrNull ?? const <LooseActionChoice>[];
    if (result.hasValue) {
      _selected.retainAll(choices.map((choice) => choice.item.id).toSet());
    }
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The title scrolls with the list so that, at large text sizes, only
          // the button row stays pinned and the list keeps the remaining height.
          Flexible(
            child: CustomScrollView(
              shrinkWrap: true,
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.addExistingActions,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                ),
                ...result.when(
                  loading: () => [
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    ),
                  ],
                  error: (error, stack) => [
                    SliverToBoxAdapter(
                      child: ErrorView(
                        error: error,
                        stackTrace: stack,
                        onRetry: () => retryLooseActionChoices(ref),
                      ),
                    ),
                  ],
                  data: (choices) => choices.isEmpty
                      ? [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(l10n.noUnassignedActionsMessage),
                            ),
                          ),
                        ]
                      : [
                          SliverList.builder(
                            itemCount: choices.length,
                            itemBuilder: (context, index) {
                              final choice = choices[index];
                              return CheckboxListTile(
                                title: Text(choice.label),
                                value: _selected.contains(choice.item.id),
                                onChanged: (checked) => setState(() {
                                  if (checked == true) {
                                    _selected.add(choice.item.id);
                                  } else {
                                    _selected.remove(choice.item.id);
                                  }
                                }),
                              );
                            },
                          ),
                        ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            // Wraps instead of overflowing when large text makes the two
            // buttons wider than the sheet.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 8,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
                FilledButton.icon(
                  icon: const Icon(Icons.check),
                  label: Text(l10n.addCount(_selected.length)),
                  onPressed: _selected.isEmpty || !result.hasValue
                      ? null
                      : () => Navigator.pop(context, [
                          for (final choice in choices)
                            if (_selected.contains(choice.item.id)) choice.item,
                        ]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

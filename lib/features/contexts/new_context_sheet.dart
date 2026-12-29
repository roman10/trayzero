import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/id_generator.dart';
import '../../domain/context_names.dart';
import '../../domain/entities/entities.dart';
import '../../domain/import/import_plan.dart' show normalizeContextName;
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_sheet.dart';
import 'contexts_screen.dart' show contextColorChoices;

/// Names a context without leaving the screen (issue #14): while clarifying
/// or editing an Item, the context it needs may not exist yet. Only the name
/// is asked for; the icon and colour can be changed later in Settings →
/// Contexts. A name that matches an existing context returns that context
/// instead of making a duplicate. Null when dismissed.
Future<GtdContext?> showNewContextSheet(
  BuildContext context,
  WidgetRef ref,
) async {
  final name = await showAdaptiveSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _NewContextSheet(),
  );
  if (name == null) return null;
  return obtainContext(ref, name);
}

/// The context named [name]: an existing one when the name matches
/// ([findContextByName]), else a new one listed last, with the default icon
/// and the next colour in turn.
Future<GtdContext> obtainContext(WidgetRef ref, String name) async {
  final repo = ref.read(contextRepositoryProvider);
  final all = await repo.all();
  final existing = findContextByName(name, all);
  if (existing != null) return existing;
  final created = GtdContext(
    id: ref.read(idGeneratorProvider).newId(),
    name: name.trim(),
    icon: 'label',
    color: contextColorChoices[all.length % contextColorChoices.length],
    sortOrder: all.fold(-1, (top, c) => math.max(top, c.sortOrder)) + 1,
  );
  await repo.upsert(created);
  return created;
}

/// Owns its controller so it is disposed after the route unmounts, not when
/// the sheet's future resolves mid-animation (see the new-project sheet).
class _NewContextSheet extends StatefulWidget {
  const _NewContextSheet();

  @override
  State<_NewContextSheet> createState() => _NewContextSheetState();
}

class _NewContextSheetState extends State<_NewContextSheet> {
  final _name = TextEditingController(text: '@');

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid => normalizeContextName(_name.text).isNotEmpty;

  void _submit() {
    if (_valid) Navigator.pop(context, _name.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: ListenableBuilder(
          listenable: _name,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.newContext,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _name,
                autofocus: true,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(labelText: l10n.nameLabel),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 20),
              OverflowBar(
                alignment: MainAxisAlignment.end,
                overflowAlignment: OverflowBarAlignment.end,
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.cancel),
                  ),
                  FilledButton(
                    onPressed: _valid ? _submit : null,
                    child: Text(l10n.add),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

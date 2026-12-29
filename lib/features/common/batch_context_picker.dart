import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../l10n/gen/app_localizations.dart';

/// Asks for the context to set on several items at once. A null id in the
/// result means "No context"; a null result means the dialog was dismissed.
Future<({String? id})?> pickBatchContext(BuildContext context) =>
    showDialog<({String? id})>(
      context: context,
      // Watched rather than read: no list on screen may have loaded the
      // contexts yet (an Inbox whose items have none).
      builder: (_) => Consumer(
        builder: (context, ref, _) {
          final l = AppLocalizations.of(context);
          final contexts = ref.watch(contextsProvider).valueOrNull ?? const [];
          return SimpleDialog(
            title: Text(l.batchSetContext),
            children: [
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, (id: null)),
                child: Text(l.filterNoContext),
              ),
              for (final c in contexts)
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, (id: c.id)),
                  child: Text(c.name),
                ),
            ],
          );
        },
      ),
    );

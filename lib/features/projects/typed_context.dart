import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/clock.dart';
import '../../domain/next_action_draft.dart';
import 'project_next_action_editor.dart' show atContext;
import 'project_table_controller.dart' show contextNamesProvider;

/// Reads [text] as a next action: its title, and the context a typed
/// `@context` names. The title is empty only when [text] is blank; a context
/// on its own stays the title.
NextActionDraft readNextActionDraft(WidgetRef ref, String text) =>
    parseNextActionDraft(
      text,
      now: ref.read(clockProvider).now(),
      contexts: ref.read(contextsProvider).valueOrNull ?? const [],
    );

/// The context recognized in [controller]'s text, shown near a field for a
/// next action. Takes no room while there is none.
class TypedContextLabel extends ConsumerWidget {
  const TypedContextLabel({
    required this.controller,
    this.padding = EdgeInsets.zero,
    this.color,
    super.key,
  });

  final TextEditingController controller;
  final EdgeInsetsGeometry padding;

  /// The primary colour by default.
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(contextsProvider);
    final names = ref.watch(contextNamesProvider);
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final name = names[readNextActionDraft(ref, value.text).contextId];
        if (name == null) return const SizedBox.shrink();
        return Padding(
          padding: padding,
          child: Text(
            atContext(name),
            key: const Key('typed-context'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: color ?? Theme.of(context).colorScheme.primary,
            ),
          ),
        );
      },
    );
  }
}

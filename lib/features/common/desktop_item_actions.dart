import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'keyboard_shortcut_actions.dart';

/// A desktop menu entry with its keyboard shortcut trailing the label.
class ItemMenuLabel extends StatelessWidget {
  const ItemMenuLabel(this.label, {required this.shortcut, super.key});

  final String label;
  final SingleActivator shortcut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 24),
        Text(
          shortcutLabel(shortcut),
          textDirection: TextDirection.ltr,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// The pointer and keyboard ways into an Item's desktop menu, shared by the
/// card and the dense row: a secondary click opens [menuItems] at the
/// pointer, the context-menu key (or Shift+F10) at the item's corner, and
/// ⌘↩ / ⌘⌫ run [onComplete] / [onDelete] while the item, or a control inside
/// it, has focus.
class DesktopItemActions extends StatelessWidget {
  const DesktopItemActions({
    required this.menuItems,
    required this.onComplete,
    required this.onDelete,
    required this.child,
    super.key,
  });

  final List<PopupMenuEntry<VoidCallback>> Function() menuItems;
  final VoidCallback? onComplete;
  final VoidCallback? onDelete;
  final Widget child;

  Future<void> _open(BuildContext context, Offset? pointer) async {
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final card = context.findRenderObject()! as RenderBox;
    final target = pointer == null
        ? card.localToGlobal(card.size.topRight(Offset.zero), ancestor: overlay)
        : overlay.globalToLocal(pointer);
    final action = await showMenu<VoidCallback>(
      context: context,
      requestFocus: true,
      position: RelativeRect.fromSize(target & Size.zero, overlay.size),
      items: menuItems(),
    );
    if (context.mounted) action?.call();
  }

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    final complete = onComplete;
    final delete = onDelete;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.contextMenu): () =>
            _open(context, null),
        const SingleActivator(LogicalKeyboardKey.f10, shift: true): () =>
            _open(context, null),
        completeItemShortcut(platform): ?complete,
        if (delete != null)
          for (final shortcut in trashItemShortcuts(platform)) shortcut: delete,
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onSecondaryTapUp: (event) => _open(context, event.globalPosition),
        child: child,
      ),
    );
  }
}

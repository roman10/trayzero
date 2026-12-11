import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../item_edit/item_edit_controller.dart';

/// Runs [write], a change to item [itemId] that starts outside any list or
/// editor. With an editor open on the item it goes through
/// [ItemEditController.writeBeside]: the draft is saved first and the editor
/// then shows the change, so neither overwrites the other. Throws, without
/// running [write], when the draft cannot be saved.
Future<void> writeBesideEditor(
  ProviderContainer container,
  String itemId,
  Future<void> Function() write,
) async {
  final provider = itemEditControllerProvider(itemId);
  if (!container.exists(provider)) return write();
  final ItemEditController controller;
  try {
    await container.read(provider.future);
    controller = container.read(provider.notifier);
  } on StateError {
    // The editor found no such item: it holds no draft.
    return write();
  }
  return controller.writeBeside((_) => write());
}

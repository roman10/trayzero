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

/// [writeBesideEditor] for one [write] that changes all of [itemIds]. Every
/// open editor among them is held while it runs, so none of their drafts can
/// save over it.
Future<void> writeBesideEditors(
  ProviderContainer container,
  Iterable<String> itemIds,
  Future<void> Function() write,
) {
  var run = write;
  for (final id in itemIds) {
    if (!container.exists(itemEditControllerProvider(id))) continue;
    final inner = run;
    run = () => writeBesideEditor(container, id, inner);
  }
  return run();
}

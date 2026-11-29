import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import 'undo_snack_bar.dart';

/// Saves each of [items] as [change] returns it and shows one "Undo" snackbar
/// with [message] (given the batch size) that reverses the whole batch.
///
/// Undo saves each item back as it was before the change, so fields that the
/// change cleared through the persistence invariants (a next action's due
/// date, a Today focus) come back too.
Future<void> changeManyWithUndo(
  BuildContext context,
  WidgetRef ref,
  List<Item> items, {
  required Item Function(Item item) change,
  required String Function(int count) message,
}) async {
  if (items.isEmpty) return;
  final messenger = ScaffoldMessenger.of(context);
  // Resolved up front so Undo still works if this screen is gone by then.
  final save = ref.read(saveItemProvider);
  final saved = <Item>[];
  final snackBar = undoSnackBar(
    context,
    message: message(items.length),
    onUndo: () async {
      for (final original in saved) {
        await save(original);
      }
    },
  );
  for (final original in items) {
    await save(change(original));
    saved.add(original);
  }
  if (!messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(snackBar);
}

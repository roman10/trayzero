import '../data/db/database.dart';
import '../data/repositories/checklist_repository.dart';
import '../data/repositories/item_repository.dart';
import '../domain/checklist_text.dart';
import 'save_item.dart';

/// What [ChecklistFromNotes.undo] needs.
typedef NotesConversion = ({
  String itemId,
  String notesBefore,
  String? notesAfter,
  List<String> lineIds,
});

/// Moves the `[ ]` and `[x]` lines of an Item's notes into its checklist
/// (ADR 0037). Only ever on request: notes are the person's own text.
final class ChecklistFromNotes {
  const ChecklistFromNotes({
    required AppDatabase database,
    required ItemRepository items,
    required ChecklistRepository checklists,
    required SaveItem saveItem,
  }) : _database = database,
       _items = items,
       _checklists = checklists,
       _saveItem = saveItem;

  final AppDatabase _database;
  final ItemRepository _items;
  final ChecklistRepository _checklists;
  final SaveItem _saveItem;

  /// Null when the notes no longer have such lines.
  Future<NotesConversion?> call(String itemId) =>
      _database.transaction(() async {
        final item = await _items.getById(itemId);
        final split = splitChecklistNotes(item?.notes);
        if (item == null || split.lines.isEmpty) return null;
        await _saveItem.write(
          item.copyWith(notes: split.rest, clearNotes: split.rest == null),
        );
        final added = await _checklists.add(itemId, split.lines);
        return (
          itemId: itemId,
          notesBefore: item.notes!,
          notesAfter: split.rest,
          lineIds: [for (final line in added) line.id],
        );
      });

  /// Puts the notes back and takes the added lines out again. Notes edited
  /// since keep the edit; the lines then stay in the checklist.
  Future<void> undo(NotesConversion conversion) =>
      _database.transaction(() async {
        final item = await _items.getById(conversion.itemId);
        if (item == null || item.notes != conversion.notesAfter) return;
        await _saveItem.write(item.copyWith(notes: conversion.notesBefore));
        await _checklists.remove(conversion.lineIds);
      });
}

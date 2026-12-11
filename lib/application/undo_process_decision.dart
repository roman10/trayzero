import '../data/repositories/list_section_repository.dart';
import '../domain/entities/entities.dart';
import '../domain/sectioned_list.dart';
import 'complete_item.dart';
import 'process_inbox_decision.dart';
import 'restore_trashed_item.dart';
import 'save_item.dart';

/// Reverses one [ProcessingDecision], putting [original] (the inbox item as
/// it was before deciding) back in the inbox.
///
/// Covers every decision with `isUndoable`; Convert-to-Project creates a
/// Project row and is deliberately not reversed here.
final class UndoProcessDecision {
  UndoProcessDecision({
    required SaveItem saveItem,
    required RestoreTrashedItem restoreTrashedItem,
    required UndoComplete undoComplete,
    required ReferenceSectionRepository referenceSections,
    required SomedaySectionRepository somedaySections,
  })  : _saveItem = saveItem,
        _restoreTrashedItem = restoreTrashedItem,
        _undoComplete = undoComplete,
        _referenceSections = referenceSections,
        _somedaySections = somedaySections;

  final SaveItem _saveItem;
  final RestoreTrashedItem _restoreTrashedItem;
  final UndoComplete _undoComplete;
  final ReferenceSectionRepository _referenceSections;
  final SomedaySectionRepository _somedaySections;

  /// [spawnedRecurrenceId] comes from the [ProcessingResult] returned for
  /// [DoItNowDecision].
  Future<void> call(
    Item original,
    ProcessingDecision decision, {
    String? spawnedRecurrenceId,
  }) async {
    switch (decision) {
      case TrashDecision():
        await _restoreTrashedItem(original);
      case DoItNowDecision():
        // Reopen first (also removes the spawned recurrence), then rewrite
        // the original so the `isTwoMin` flag set by the decision is undone.
        await _undoComplete(
          original.id,
          spawnedRecurrenceId: spawnedRecurrenceId,
        );
        await _saveItem(original);
      case ToProjectDecision():
        break;
      case ReferenceDecision(:final newSection):
        await _saveItem.saveSectionFiling(
          original,
          SectionedList.reference,
          null,
        );
        // Clarify may have created the section just for this item; take it
        // back unless something else has been filed there since.
        if (newSection != null) {
          await _referenceSections.removeIfEmpty(newSection);
        }
      case SomedayDecision(:final newSection):
        // Back in the Inbox, the item leaves its Someday section.
        await _saveItem(original);
        if (newSection != null) {
          await _somedaySections.removeIfEmpty(newSection);
        }
      case WaitingDecision() ||
          ToCalendarDecision() ||
          ToNextActionDecision():
        await _saveItem(original);
    }
  }
}

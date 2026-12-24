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

  /// [write], then [reconcileReminders].
  ///
  /// [spawnedRecurrenceId] comes from the [ProcessingResult] returned for
  /// [DoItNowDecision].
  Future<void> call(
    Item original,
    ProcessingDecision decision, {
    String? spawnedRecurrenceId,
  }) async {
    await write(
      original,
      decision,
      spawnedRecurrenceId: spawnedRecurrenceId,
    );
    await reconcileReminders(
      original,
      spawnedRecurrenceId: spawnedRecurrenceId,
    );
  }

  /// Makes the reminders match what [write] left in the database: the
  /// restored item's are set again, a removed occurrence's cancelled.
  Future<void> reconcileReminders(
    Item original, {
    String? spawnedRecurrenceId,
  }) => _saveItem.reconcileStored([original.id, ?spawnedRecurrenceId]);

  /// Reverses the decision without touching reminders. Call
  /// [reconcileReminders] afterwards.
  Future<void> write(
    Item original,
    ProcessingDecision decision, {
    String? spawnedRecurrenceId,
  }) async {
    switch (decision) {
      case TrashDecision():
        await _restoreTrashedItem.writeMany([original]);
      case DoItNowDecision():
        // Reopen first (also removes the spawned recurrence), then rewrite
        // the original so the `isTwoMin` flag set by the decision is undone.
        await _undoComplete.writeMany({original.id: spawnedRecurrenceId});
        await _saveItem.write(original);
      case ToProjectDecision():
        break;
      case ReferenceDecision(:final newSection):
        await _saveItem.writeSectionFiling(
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
        await _saveItem.write(original);
        if (newSection != null) {
          await _somedaySections.removeIfEmpty(newSection);
        }
      case WaitingDecision() ||
          ToCalendarDecision() ||
          ToNextActionDecision():
        await _saveItem.write(original);
    }
  }
}

import '../domain/entities/entities.dart';
import '../domain/sectioned_list.dart';
import 'complete_item.dart';
import 'convert_to_project.dart';
import 'save_item.dart';
import 'trash_item.dart';

/// Closed set of clarify-step outcomes from the Process Inbox flow. One
/// variant per terminal branch of GTD's decision tree.
sealed class ProcessingDecision {
  const ProcessingDecision();

  /// Whether `UndoProcessDecision` can reverse this decision. Turning an item
  /// into a Project also creates a Project row, which Undo does not unwind.
  bool get isUndoable => this is! ToProjectDecision;
}

class TrashDecision extends ProcessingDecision {
  const TrashDecision();
}

class ReferenceDecision extends ProcessingDecision {
  const ReferenceDecision({this.sectionId, this.newSection});
  final String? sectionId;
  final String? newSection;
}

/// Someday / Maybe, in Someday section [sectionId] or in a new section
/// named [newSection] (ADR 0025); neither files it in no section.
class SomedayDecision extends ProcessingDecision {
  const SomedayDecision({this.sectionId, this.newSection});
  final String? sectionId;
  final String? newSection;
}

class DoItNowDecision extends ProcessingDecision {
  const DoItNowDecision();
}

class WaitingDecision extends ProcessingDecision {
  const WaitingDecision(this.waitingOn);
  final String? waitingOn;
}

class ToProjectDecision extends ProcessingDecision {
  const ToProjectDecision({this.draft});

  /// The name and due date chosen in the New project dialog; null keeps the
  /// capture's title and date.
  final ProjectDraft? draft;
}

class ToCalendarDecision extends ProcessingDecision {
  const ToCalendarDecision({
    this.dueAt,
    this.recurrence,
    this.details,
    this.isAppointment = false,
    this.keepsCapturedSchedule = false,
    this.isAllDay = false,
  });

  /// An explicit date starts a new schedule. Null uses the captured due date.
  final DateTime? dueAt;

  /// [dueAt] only adjusts the captured date's time of day (All day on or off,
  /// ADR 0019), so the captured recurrence stays.
  final bool keepsCapturedSchedule;

  /// For a day, not a time (ADR 0019): [dueAt] is local midnight.
  final bool isAllDay;

  /// A manually scheduled date uses this cadence or becomes a one-off.
  /// A captured date keeps its existing recurrence when this is null.
  final Recurrence? recurrence;
  final InboxActionDetails? details;

  /// Attendance only: completes itself once over (ADR 0016).
  final bool isAppointment;
}

class ToNextActionDecision extends ProcessingDecision {
  const ToNextActionDecision({
    this.details = const InboxActionDetails(),
    this.deferUntil,
    this.deferDateOnly,
    this.dueAt,
    this.dueDateOnly,
    this.clearDueAt = false,
    this.recurrence,
    this.replaceRecurrence = false,
  });
  final InboxActionDetails details;
  final DateTime? deferUntil;

  /// Whether [deferUntil] is a day without a time (see [Item.deferDateOnly]).
  final bool? deferDateOnly;

  final DateTime? dueAt;

  /// Whether [dueAt] is a day without a time (see [Item.dueDateOnly]).
  final bool? dueDateOnly;
  final bool clearDueAt;

  /// Quick-pick cadence chosen in triage.
  final Recurrence? recurrence;

  /// A manual quick pick replaces any captured repeat rule, including when
  /// the user selects “Doesn’t repeat.”
  final bool replaceRecurrence;
}

/// Optional metadata shared by the Calendar and Next Action destinations.
class InboxActionDetails {
  const InboxActionDetails({
    this.contextId,
    this.priority,
    this.energy,
    this.timeEstimateMinutes,
    this.projectId,
    this.areaId,
    this.clearArea = false,
  });

  final String? contextId;
  final ActionPriority? priority;
  final Energy? energy;
  final int? timeEstimateMinutes;
  final String? projectId;
  final String? areaId;
  final bool clearArea;

  Item _applyTo(Item item) => item.copyWith(
    contextId: contextId,
    clearContext: contextId == null,
    energy: energy,
    clearEnergy: energy == null,
    priority: priority,
    clearPriority: priority == null,
    timeEstimateMinutes: timeEstimateMinutes,
    clearTimeEstimate: timeEstimateMinutes == null,
    projectId: projectId,
    clearProject: projectId == null,
    areaId: areaId,
    clearArea: clearArea,
  );
}

/// Identifies any row created by a processing decision for follow-up.
typedef ProcessingResult = ({String? spawnedRecurrenceId, String? projectId});

/// Single entry point that takes the current inbox item plus a decision
/// and dispatches to the right downstream use case.
final class ProcessInboxDecisionUseCase {
  ProcessInboxDecisionUseCase({
    required SaveItem saveItem,
    required TrashItem trashItem,
    required CompleteItem completeItem,
    required ConvertToProject convertToProject,
  })  : _saveItem = saveItem,
        _trashItem = trashItem,
        _completeItem = completeItem,
        _convertToProject = convertToProject;

  final SaveItem _saveItem;
  final TrashItem _trashItem;
  final CompleteItem _completeItem;
  final ConvertToProject _convertToProject;

  /// [write], then [reconcileReminders].
  Future<ProcessingResult> call(
    Item current,
    ProcessingDecision decision,
  ) async {
    final result = await write(current, decision);
    await reconcileReminders(current, result);
    return result;
  }

  /// Makes the reminders of a decision that [write] saved match the database:
  /// the clarified item's, and those of the next occurrence it created.
  Future<void> reconcileReminders(Item current, ProcessingResult result) =>
      _saveItem.reconcileStored([current.id, ?result.spawnedRecurrenceId]);

  /// Saves the decision without touching reminders. Call
  /// [reconcileReminders] with the result afterwards.
  Future<ProcessingResult> write(
    Item current,
    ProcessingDecision decision,
  ) async {
    switch (decision) {
      case TrashDecision():
        // Soft delete: the Process screen offers Undo; PurgeTrash finishes it.
        await _trashItem.writeMany([current.id]);
      case ReferenceDecision():
        await _saveItem.writeSectionFiling(
          current.copyWith(status: ItemStatus.reference),
          SectionedList.reference,
          decision.sectionId,
          newSection: decision.newSection,
        );
      case SomedayDecision(sectionId: null, newSection: null):
        await _saveItem.write(current.copyWith(status: ItemStatus.someday));
      case SomedayDecision(:final sectionId, :final newSection):
        await _saveItem.writeSectionFiling(
          current.copyWith(status: ItemStatus.someday),
          SectionedList.someday,
          sectionId,
          newSection: newSection,
        );
      case DoItNowDecision():
        // Mark done via CompleteItem so recurrence rollover + reminder
        // cancellation are honoured even for two-min items.
        await _saveItem.write(current.copyWith(isTwoMin: true));
        final completion = await _completeItem.write(current.id);
        return (
          spawnedRecurrenceId: completion?.successor?.id,
          projectId: null,
        );
      case WaitingDecision(:final waitingOn):
        await _saveItem.write(current.copyWith(
          status: ItemStatus.waiting,
          waitingOn: waitingOn,
          clearWaitingOn: waitingOn == null,
        ));
      case ToProjectDecision(:final draft):
        final project = await _convertToProject.write(current.id, draft: draft);
        return (spawnedRecurrenceId: null, projectId: project.id);
      case ToCalendarDecision(
        :final dueAt,
        :final recurrence,
        :final details,
        :final isAppointment,
        :final keepsCapturedSchedule,
        :final isAllDay,
      ):
        // Calendar dates anchor due reminders and recurrence.
        final effectiveDue = dueAt ?? current.dueAt;
        var updated = details?._applyTo(current) ?? current;
        if ((dueAt != null && !keepsCapturedSchedule) ||
            effectiveDue == null) {
          // A manual schedule replaces any captured recurrence qualifiers.
          updated = updated.copyWith(
            clearRecurrence: true,
            recurrenceInterval: 1,
          );
        }
        await _saveItem.write(
          updated.copyWith(
            status: ItemStatus.calendar,
            dueAt: effectiveDue,
            isAppointment: isAppointment,
            isAllDay: isAllDay,
            clearDeferUntil: true,
            recurrence: effectiveDue == null ? null : recurrence,
          ),
        );
      case ToNextActionDecision(
        :final details,
        :final deferUntil,
        :final deferDateOnly,
        :final dueAt,
        :final dueDateOnly,
        :final clearDueAt,
        :final recurrence,
        :final replaceRecurrence,
      ):
        final deadline = clearDueAt ? null : dueAt ?? current.dueAt;
        final hasDate = deferUntil != null || deadline != null;
        final detailsApplied = details._applyTo(current);
        final updated = replaceRecurrence || recurrence != null || !hasDate
            ? detailsApplied.copyWith(
                clearRecurrence: true,
                recurrenceInterval: 1,
              )
            : detailsApplied;
        await _saveItem.write(
          updated.copyWith(
            status: ItemStatus.nextAction,
            deferUntil: deferUntil,
            deferDateOnly: deferDateOnly,
            clearDeferUntil: deferUntil == null,
            dueAt: deadline,
            dueDateOnly: dueAt == null ? current.dueDateOnly : dueDateOnly,
            clearDueAt: deadline == null,
            recurrence: hasDate ? recurrence : null,
          ),
        );
    }
    return (spawnedRecurrenceId: null, projectId: null);
  }
}

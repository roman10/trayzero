import 'package:uuid/uuid.dart';

/// The id of the occurrence that completing [completedId] creates.
///
/// Derived, not random (ADR 0020): an Item has at most one successor, so
/// every device that completes the same occurrence, including two devices
/// completing it offline, creates the same row, and sync merges them instead
/// of keeping two copies. Completing again after a reopen finds the existing
/// successor rather than adding a sibling.
String recurrenceSuccessorId(String completedId) => const Uuid().v5(
  Namespace.url.value,
  'https://trayzero.app/recurrence/successor/'
  '${Uri.encodeComponent(completedId)}',
);

/// The id a checklist line gets in the next occurrence [successorId], derived
/// from the line it repeats for the same reason: two devices that complete
/// one occurrence offline must not leave its checklist doubled (ADR 0037).
String checklistSuccessorId(String successorId, String checklistItemId) =>
    const Uuid().v5(
      Namespace.url.value,
      'https://trayzero.app/recurrence/checklist/'
      '${Uri.encodeComponent(successorId)}/'
      '${Uri.encodeComponent(checklistItemId)}',
    );

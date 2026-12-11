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

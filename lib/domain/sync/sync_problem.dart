/// Why sync could not go on (ADR 0020). Each is something the person can act
/// on, so the Sync settings can say what happened and offer a repair.
sealed class SyncProblem implements Exception {
  const SyncProblem();
}

/// The chosen location holds no sync space.
final class NotASyncSpace extends SyncProblem {
  const NotASyncSpace();

  @override
  String toString() => 'No sync space here';
}

/// A space already exists where a new one was to be created.
final class SyncSpaceExists extends SyncProblem {
  const SyncSpaceExists();

  @override
  String toString() => 'A sync space already exists here';
}

/// The sync key does not open this space.
final class WrongSyncKey extends SyncProblem {
  const WrongSyncKey();

  @override
  String toString() => 'The sync key does not open this space';
}

/// This device has no sync key for its space (the keystore lost it).
final class MissingSyncKey extends SyncProblem {
  const MissingSyncKey();

  @override
  String toString() => 'This device has no key for its sync space';
}

/// The location holds a different space than the one this device joined.
final class DifferentSyncSpace extends SyncProblem {
  const DifferentSyncSpace();

  @override
  String toString() => 'This location holds another sync space';
}

/// Another device wrote a newer format than this app reads; update the app.
final class NewerSyncFormat extends SyncProblem {
  const NewerSyncFormat(this.format);
  final int format;

  @override
  String toString() => 'Sync format $format is newer than this app reads';
}

/// A file in the space is damaged or was altered.
final class DamagedSyncFile extends SyncProblem {
  const DamagedSyncFile(this.path);
  final String path;

  @override
  String toString() => 'Damaged sync file: $path';
}

/// Replacing this device's data was asked for, but the space holds no data
/// to replace it with (nothing has been synced to it yet). Nothing changed.
final class NothingToReplaceWith extends SyncProblem {
  const NothingToReplaceWith();

  @override
  String toString() => 'The sync space holds no data yet';
}

/// The space's data cannot be read whole yet: other devices have removed
/// segments and have not written the snapshot that stands for them, or a
/// device's record cannot be read. Nothing changed; try again later.
final class SpaceNotReadyYet extends SyncProblem {
  const SpaceNotReadyYet();

  @override
  String toString() => 'The sync space cannot be read whole yet';
}

/// Something on this device changed after its backup was made, so replacing
/// the data would lose the change (ADR 0020 §9).
final class LocalDataChanged extends SyncProblem {
  const LocalDataChanged();

  @override
  String toString() => 'This device changed after its backup was made';
}

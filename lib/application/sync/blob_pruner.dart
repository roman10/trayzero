import '../../core/clock.dart';
import '../../data/sync/attachment_sync_store.dart';
import '../../data/sync/sync_space.dart';

/// Removes attachment blobs nothing refers to any more (ADR 0020 §13).
///
/// A blob is removed only when all of these hold:
/// - no attachment row names its content, and no change waits in
///   `sync_parked` (one could name it);
/// - this device has read everything every device in the space has
///   published, so a row naming it that exists anywhere is already here;
/// - it has been seen unreferenced, at runs that could judge, for the
///   [grace] period, and no run has seen it named in between (a run that
///   cannot judge still looks at what is named, and starts the period over
///   for what it finds named). That covers a device that uploaded the blob but has not
///   published the row that names it yet.
///
/// Losing a blob that is wanted after all costs nothing lasting: the device
/// that holds the file uploads it again, and one without the file asks for
/// it at its next sync like any file not there yet.
final class BlobPruner {
  BlobPruner({
    required AttachmentSyncStore store,
    required Clock clock,
    this.grace = defaultGrace,
  }) : _store = store,
       _clock = clock;

  static const defaultGrace = Duration(days: 14);

  final AttachmentSyncStore _store;
  final Clock _clock;
  final Duration grace;

  /// [readEverything] is whether this device has applied every segment
  /// published by every device in the space. Returns how many blobs it
  /// removed.
  Future<int> call(SyncSpace space, {required bool readEverything}) async {
    final wanted = {
      for (final hash in await _store.contentHashes()) space.blobName(hash),
    };
    final now = _clock.now();
    final before = await _store.blobCandidates();
    // A blob seen named at any run starts its grace period over.
    final candidates = {
      for (final MapEntry(:key, :value) in before.entries)
        if (!wanted.contains(key)) key: value,
    };
    if (!readEverything || await _store.hasParkedChanges()) {
      // Cannot judge: nothing is removed and nothing new is noted, but what
      // was noted stays, with its time, so a space where this device is
      // often behind still gets there.
      await _store.setBlobCandidates(candidates);
      return 0;
    }
    final kept = <String, DateTime>{};
    var removed = 0;
    for (final name in await space.blobNames()) {
      if (wanted.contains(name)) continue;
      final since = candidates[name] ?? now;
      if (now.difference(since) >= grace) {
        await space.removeBlobNamed(name);
        removed++;
      } else {
        kept[name] = since;
      }
    }
    await _store.setBlobCandidates(kept);
    return removed;
  }
}

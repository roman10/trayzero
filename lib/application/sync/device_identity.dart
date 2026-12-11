import 'dart:math';

import '../../core/id_generator.dart';
import '../../data/sync/sync_store.dart';
import '../../domain/sync/sync_problem.dart';
import '../../domain/sync/sync_segment.dart';
import 'joined_space.dart';

/// What [DeviceIdentity.check] found.
enum IdentityCheck {
  /// The space holds this device's log as this device wrote it.
  intact,

  /// Some of this device's published segments were missing from the space
  /// and will be published again.
  republishing,

  /// Another copy of this device's database wrote under its id, or this
  /// copy is an older one restored from a backup. The device took a new id.
  reidentified,
}

/// Makes sure no two copies of one database write as the same device
/// (ADR 0020 §6). A device restored from a backup, or a phone cloned to a
/// new one, carries the old device id; if both copies wrote under it, they
/// would replace each other's segments and other devices would miss changes.
///
/// Checked at the start of every sync, cheaply: the space must hold nothing
/// past this device's last logged segment, and its last published segment
/// as logged. When it does not, the device takes a new id
/// ([SyncStore.reidentify]).
final class DeviceIdentity {
  const DeviceIdentity({required SyncStore store, required IdGenerator ids})
    : _store = store,
      _ids = ids;

  final SyncStore _store;
  final IdGenerator _ids;

  Future<IdentityCheck> check(JoinedSpace joined) async {
    final positions = await _store.logPositions();
    final present = await joined.space.segmentSeqs(joined.deviceId);
    if (present.any((seq) => seq > positions.logged)) {
      return _reidentify(joined);
    }

    // The newest published segment, and any logged but not yet marked
    // published that the space already holds (a sync cut short after
    // writing it, or another copy's): each must be this device's own.
    final toCompare = [
      if (positions.published > 0) positions.published,
      for (var seq = positions.published + 1; seq <= positions.logged; seq++)
        if (present.contains(seq)) seq,
    ];
    final published = <int>[];
    final repair = <int>[];
    for (final seq in toCompare) {
      final logged = (await _store.logged(seq))!;
      switch (await _readOwn(joined, seq)) {
        case _Found(:final segment) when _same(segment, logged):
          if (seq > positions.published) published.add(seq);
        case _Found():
          return _reidentify(joined);
        case _Missing() || _Damaged():
          // Gone or damaged, not replaced: write it again under this id.
          repair.add(seq);
      }
    }
    await _store.markPublished(published);

    // Every published segment must be there, or readers stop at the gap.
    // Those before the first still logged were removed on purpose (§12).
    final missing = [
      for (var seq = max(positions.first, 1); seq <= positions.published; seq++)
        if (!present.contains(seq)) seq,
      ...repair,
    ];
    if (missing.isEmpty) return IdentityCheck.intact;
    await _store.republish(missing);
    return IdentityCheck.republishing;
  }

  /// Keeps the old id's segments this device wrote as they are, and moves
  /// the rest to a new id.
  ///
  /// Readers stop at a gap, so the old id's log must stay unbroken: its own
  /// segments that are missing or damaged are written back first (the same
  /// content any reader may already have applied). From the first one
  /// another copy replaced, everything moves.
  Future<IdentityCheck> _reidentify(JoinedSpace joined) async {
    final intact = <int>{};
    for (final segment in await _store.loggedSegments()) {
      switch (await _readOwn(joined, segment.seq)) {
        case _Found(segment: final remote) when _same(remote, segment):
          intact.add(segment.seq);
        case _Missing() || _Damaged():
          await joined.space.publish(segment);
          intact.add(segment.seq);
        case _Found():
          break;
      }
      if (!intact.contains(segment.seq)) break;
    }
    await _store.reidentify(deviceId: _ids.newId(), intact: intact);
    return IdentityCheck.reidentified;
  }

  Future<_Own> _readOwn(JoinedSpace joined, int seq) async {
    try {
      final segment = await joined.space.segment(joined.deviceId, seq);
      return segment == null ? const _Missing() : _Found(segment);
    } on DamagedSyncFile {
      return const _Damaged();
    }
  }

  static bool _same(SyncSegment a, SyncSegment b) => a.encode() == b.encode();
}

sealed class _Own {
  const _Own();
}

final class _Missing extends _Own {
  const _Missing();
}

final class _Found extends _Own {
  const _Found(this.segment);
  final SyncSegment segment;
}

final class _Damaged extends _Own {
  const _Damaged();
}

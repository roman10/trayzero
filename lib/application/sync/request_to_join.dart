import 'dart:math';

import '../../core/clock.dart';
import '../../core/id_generator.dart';
import '../../core/sync_location.dart';
import '../../data/sync/space_pairing.dart';
import '../../data/sync/sync_space.dart';
import '../../data/sync/sync_store.dart';
import '../../domain/sync/sync_key.dart';
import 'join_sync_space.dart';

/// How far a request to join has come.
sealed class JoinProgress {
  const JoinProgress();
}

/// Waiting for a device already in the space to answer.
final class WaitingForMember extends JoinProgress {
  const WaitingForMember();
}

/// Show [code]; the person approves on the other device if it shows the
/// same.
final class ConfirmCodeOnMember extends JoinProgress {
  const ConfirmCodeOnMember(this.code);
  final String code;
}

/// Approved: this device is in the space and syncs from now on.
final class JoinedSpaceNow extends JoinProgress {
  const JoinedSpaceNow();
}

/// The other device declined.
final class JoinDeclined extends JoinProgress {
  const JoinDeclined();
}

/// Joins the sync space at a location by asking a device already in it
/// (ADR 0020 §7): no key to carry over. The caller polls [JoinRequest] while
/// the screen is open.
///
/// Throws `NotASyncSpace` or `NewerSyncFormat` when the location cannot be
/// joined, and [StateError] when sync is already on.
final class RequestToJoin {
  RequestToJoin({
    required SyncStore store,
    required SyncLocations locations,
    required JoinSyncSpace join,
    required IdGenerator ids,
    required Clock clock,
    required String platform,
    Random? random,
  }) : _store = store,
       _locations = locations,
       _join = join,
       _ids = ids,
       _clock = clock,
       _platform = platform,
       _random = random;

  final SyncStore _store;
  final SyncLocations _locations;
  final JoinSyncSpace _join;
  final IdGenerator _ids;
  final Clock _clock;
  final String _platform;
  final Random? _random;

  /// [mode] says what to do with the data this device holds once its key
  /// arrives (see [JoinMode]), the backup included; it is not touched
  /// before then.
  Future<JoinRequest> call(
    SyncLocation location, {
    required String deviceName,
    required JoinMode mode,
  }) async {
    if (await _store.state() != null) throw StateError('Sync is already on');
    final storage = _locations.open(location);
    final manifest = await SyncSpace.manifest(storage);
    final pairing = SpacePairing(
      storage,
      spaceId: manifest.spaceId,
      random: _random,
    );
    final requester = await pairing.request(
      requestId: _ids.newId(),
      deviceName: deviceName,
      platform: _platform,
      now: _clock.now(),
    );
    return JoinRequest._(
      requester,
      (key) => _join(location, key, deviceName: deviceName, mode: mode),
    );
  }
}

/// One request to join, from this device. Poll it every few seconds while
/// the screen is open; [cancel] when the person gives up.
final class JoinRequest {
  JoinRequest._(this._requester, this._joinWith);

  final PairingRequester _requester;
  final Future<void> Function(SyncKey key) _joinWith;
  JoinProgress? _settled;
  Future<JoinProgress>? _polling;
  bool _cancelled = false;

  /// A call while one runs gets that one's result, so the device joins
  /// once. Throws `DamagedSyncFile` when the exchange was altered, and what
  /// [JoinSyncSpace] throws once the key arrives.
  Future<JoinProgress> poll() =>
      _polling ??= _poll().whenComplete(() => _polling = null);

  Future<JoinProgress> _poll() async {
    if (_settled case final settled?) return settled;
    if (_cancelled) return const WaitingForMember();
    switch (await _requester.poll()) {
      case AwaitingAnswer():
        return const WaitingForMember();
      case ShowPairingCode(:final code):
        return ConfirmCodeOnMember(code);
      case PairingDeclined():
        _settled = const JoinDeclined();
      case PairingGranted(:final key):
        // Withdrawn while this poll was on its way: the person left.
        if (_cancelled) return const WaitingForMember();
        await _joinWith(key);
        _settled = const JoinedSpaceNow();
    }
    await _cleanUp();
    return _settled!;
  }

  /// Best effort: a member removes what is left once the request is gone.
  Future<void> _cleanUp() async {
    try {
      await _requester.finish();
    } on Exception {
      // Left for members to sweep.
    }
  }

  /// Withdraws the request; members stop offering it, and a key that
  /// arrives now is not used. True when this device joined anyway: a poll
  /// already joining when the person left finishes.
  Future<bool> cancel() async {
    _cancelled = true;
    try {
      await _polling;
    } on Exception {
      // Its failure is the poll's caller's to report.
    }
    if (_settled is JoinedSpaceNow) return true;
    if (_settled == null) await _cleanUp();
    return false;
  }
}

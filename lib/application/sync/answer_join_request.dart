import 'dart:math';

import '../../data/sync/space_pairing.dart';
import '../../domain/sync/pairing.dart';
import 'joined_space.dart';

/// How far answering a request to join has come.
sealed class ApprovalProgress {
  const ApprovalProgress();
}

/// Waiting for the asking device to take this answer.
final class WaitingForCode extends ApprovalProgress {
  const WaitingForCode();
}

/// Show [code]; approve when the asking device shows the same.
final class ConfirmCode extends ApprovalProgress {
  const ConfirmCode(this.code);
  final String code;
}

/// The asking device went with another device's answer.
final class HandledElsewhere extends ApprovalProgress {
  const HandledElsewhere();
}

/// The asking device gave up, or the request was settled.
final class JoinRequestWithdrawn extends ApprovalProgress {
  const JoinRequestWithdrawn();
}

/// Answers a device asking to join (ADR 0020 §7). Poll the returned
/// [JoinApproval] until it shows a code; approve only when the person says
/// the asking device shows the same.
///
/// Throws [StateError] when sync is off.
final class AnswerJoinRequest {
  const AnswerJoinRequest({required JoinedSpaces spaces, Random? random})
    : _spaces = spaces,
      _random = random;

  final JoinedSpaces _spaces;
  final Random? _random;

  Future<JoinApproval> call(PairingRequest request) async {
    final joined = await _spaces.open();
    if (joined == null) throw StateError('Sync is off');
    final pairing = SpacePairing(
      joined.storage,
      spaceId: joined.spaceId,
      random: _random,
    );
    final responder = await pairing.respond(request, deviceId: joined.deviceId);
    return JoinApproval._(responder, joined);
  }
}

/// This device's answer to one request to join.
final class JoinApproval {
  JoinApproval._(this._responder, this._joined);

  final PairingResponder _responder;
  final JoinedSpace _joined;

  PairingRequest get request => _responder.request;

  ApprovalProgress? _ended;
  Future<ApprovalProgress>? _polling;

  /// A call while one runs gets that one's result. Once the request was
  /// answered elsewhere or withdrawn, that stays the answer. Throws
  /// `DamagedSyncFile` when the exchange was altered: do not approve.
  Future<ApprovalProgress> poll() =>
      _polling ??= _poll().whenComplete(() => _polling = null);

  Future<ApprovalProgress> _poll() async {
    if (_ended case final ended?) return ended;
    final progress = switch (await _responder.poll()) {
      AwaitingReveal() => const WaitingForCode(),
      ConfirmPairingCode(:final code) => ConfirmCode(code),
      AnsweredElsewhere() => const HandledElsewhere(),
      RequestWithdrawn() => const JoinRequestWithdrawn(),
    };
    if (progress is HandledElsewhere || progress is JoinRequestWithdrawn) {
      _ended = progress;
    }
    return progress;
  }

  /// Hands over the space's key, once the person confirmed the new device
  /// shows [code]. False when the exchange no longer shows it (answered
  /// elsewhere or withdrawn meanwhile): nothing was handed over.
  Future<bool> approve(String code) =>
      _responder.approve(_joined.key, code: code);

  Future<void> decline() => _responder.decline();
}

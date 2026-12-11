import 'dart:async';

import '../../domain/assistant/assistant_client.dart';

/// An assistant app waiting for the person to allow it (ADR 0023 §3).
final class AssistantApprovalRequest {
  AssistantApprovalRequest._(this.key);

  final AssistantClientKey key;
  final _answer = Completer<AssistantAccess?>();

  /// The access granted, or null when denied or left unanswered.
  Future<AssistantAccess?> get answer => _answer.future;
  bool get isAnswered => _answer.isCompleted;
}

/// The approval requests the app is showing, one per client key. The UI
/// answers them; an unanswered request is denied after [timeout].
final class AssistantApprovals {
  AssistantApprovals({this.timeout = const Duration(minutes: 2)});

  final Duration timeout;
  final _pending = <AssistantClientKey, AssistantApprovalRequest>{};
  final _changes = StreamController<List<AssistantApprovalRequest>>.broadcast();

  /// Waiting requests, oldest first.
  List<AssistantApprovalRequest> get pending =>
      List.unmodifiable(_pending.values);

  /// Emits [pending] whenever it changes.
  Stream<List<AssistantApprovalRequest>> get changes => _changes.stream;

  /// Asks the person about [key]. Concurrent asks for the same app share one
  /// request.
  Future<AssistantAccess?> request(AssistantClientKey key) {
    final existing = _pending[key];
    if (existing != null) return existing.answer;
    final request = AssistantApprovalRequest._(key);
    _pending[key] = request;
    final timer = Timer(timeout, () => answer(request, null));
    request.answer.whenComplete(timer.cancel);
    _emit();
    return request.answer;
  }

  /// Answers [request]: [access] to allow, null to deny. Later answers are
  /// ignored.
  void answer(AssistantApprovalRequest request, AssistantAccess? access) {
    if (request.isAnswered) return;
    request._answer.complete(access);
    if (identical(_pending[request.key], request)) {
      _pending.remove(request.key);
      _emit();
    }
  }

  void _emit() {
    if (!_changes.isClosed) _changes.add(pending);
  }

  /// Denies everything waiting, as when the connector turns off.
  void denyAll() {
    for (final request in _pending.values.toList()) {
      answer(request, null);
    }
  }
}

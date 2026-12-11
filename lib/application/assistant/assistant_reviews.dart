import 'dart:async';

import '../../domain/assistant/assistant_activity.dart';
import '../../domain/assistant/assistant_client.dart';
import 'assistant_changes.dart';
import 'assistant_tools.dart' show AssistantToolException;

/// One change call waiting for the person (ADR 0023 §5).
final class AssistantReviewCall {
  AssistantReviewCall({
    required this.key,
    required this.session,
    required this.proposals,
    this.reason,
  });

  final AssistantClientKey key;

  /// The connection that asked. Its end cancels the call.
  final Object session;

  final List<AssistantProposal> proposals;

  /// Why, in the assistant's own words.
  final String? reason;

  final _outcomes = Completer<AssistantOutcomes>();
  Timer? _timer;
}

/// The calls the review panel shows together: all from one app.
final class AssistantReview {
  const AssistantReview(this.key, this.calls);

  final AssistantClientKey key;
  final List<AssistantReviewCall> calls;

  Iterable<AssistantProposal> get proposals =>
      calls.expand((call) => call.proposals);
}

/// Applies what the person accepted of the calls they answered.
typedef AssistantApply =
    Future<AssistantApplied> Function(
      List<AssistantReviewCall> calls,
      Set<AssistantProposal> accepted,
      BesideEditor besideEditor,
    );

/// Told of a call that ended with nothing accepted, and how.
typedef AssistantReviewClosed =
    void Function(AssistantReviewCall call, AssistantActivityState state);

/// The changes waiting for the person's answer. One app is reviewed at a
/// time: its further calls join the open review, other apps wait their turn.
/// A call left unanswered for [timeout] is declined. The time starts when the
/// call is first on show, so an app does not lose its turn in the queue.
final class AssistantReviews {
  AssistantReviews({
    required AssistantApply apply,
    AssistantReviewClosed? closed,
    this.timeout = const Duration(minutes: 2),
  }) : _apply = apply,
       _closed = closed;

  final AssistantApply _apply;
  final AssistantReviewClosed? _closed;
  final Duration timeout;

  /// Changes one app can have waiting: a review must stay readable.
  static const maxWaiting = 100;

  /// Every waiting call, oldest first.
  final _waiting = <AssistantReviewCall>[];
  final _changes = StreamController<AssistantReview?>.broadcast();

  /// The app being reviewed. Kept while it has calls waiting.
  AssistantClientKey? _open;

  /// What the panel shows now.
  AssistantReview? get current {
    final key = _open;
    if (key == null) return null;
    return AssistantReview(key, _callsOf(key));
  }

  /// Emits [current] whenever it changes.
  Stream<AssistantReview?> get changes => _changes.stream;

  /// Whether [key]'s changes are on show or in the queue.
  bool isWaiting(AssistantClientKey key) => _waiting.any((c) => c.key == key);

  List<AssistantReviewCall> _callsOf(AssistantClientKey key) => [
    for (final c in _waiting)
      if (c.key == key) c,
  ];

  /// Puts [call] before the person. Completes with an outcome for each of its
  /// proposals.
  Future<AssistantOutcomes> request(AssistantReviewCall call) {
    final waiting = _callsOf(
      call.key,
    ).fold<int>(0, (n, c) => n + c.proposals.length);
    if (waiting + call.proposals.length > maxWaiting) {
      throw const AssistantToolException(
        'Too many changes are already waiting for the person. Wait for their '
        'answer first.',
      );
    }
    _waiting.add(call);
    _update();
    return call._outcomes.future;
  }

  /// Applies [accepted] from [calls] and declines the rest of them. [calls]
  /// are the ones the person saw: a call that joined since stays open.
  ///
  /// The calls leave the review at once, so nothing can answer, cancel or
  /// time them out while the changes are being saved.
  Future<AssistantApplied> apply(
    List<AssistantReviewCall> calls,
    Set<AssistantProposal> accepted, {
    required BesideEditor besideEditor,
  }) async {
    final taken = _take(calls.contains);
    AssistantApplied? applied;
    try {
      return applied = await _apply(taken, accepted, besideEditor);
    } finally {
      for (final call in taken) {
        call._outcomes.complete({
          for (final p in call.proposals)
            p:
                applied?.outcomes[p] ??
                (accepted.contains(p)
                    ? const AssistantChangeOutcome(
                        AssistantChangeResult.skipped,
                        'Trayzero could not save this change.',
                      )
                    : const AssistantChangeOutcome.declined(_byPerson)),
        });
      }
    }
  }

  static const _byPerson = 'The person declined this change.';

  void decline(List<AssistantReviewCall> calls) =>
      _decline(calls.contains, _byPerson, AssistantActivityState.declined);

  /// Takes back the calls that match [test], as when their app disconnects or
  /// may no longer change items. [reason] goes to the assistant, if it is
  /// still there to read it.
  void cancel(bool Function(AssistantReviewCall call) test, String reason) =>
      _decline(test, reason, AssistantActivityState.withdrawn);

  void cancelAll() => cancel((_) => true, 'AI assistants were turned off.');

  void _decline(
    bool Function(AssistantReviewCall call) test,
    String reason,
    AssistantActivityState state,
  ) {
    for (final call in _take(test)) {
      _closed?.call(call, state);
      call._outcomes.complete({
        for (final p in call.proposals)
          p: AssistantChangeOutcome.declined(reason),
      });
    }
  }

  List<AssistantReviewCall> _take(
    bool Function(AssistantReviewCall call) test,
  ) {
    final taken = _waiting.where(test).toList();
    if (taken.isEmpty) return taken;
    _waiting.removeWhere(taken.contains);
    for (final call in taken) {
      call._timer?.cancel();
    }
    _update();
    return taken;
  }

  /// Moves on to the next app once the open one has nothing waiting, and
  /// starts the time limit of the calls now on show.
  void _update() {
    final open = _open;
    if (open == null || !isWaiting(open)) _open = _waiting.firstOrNull?.key;
    final review = current;
    for (final call in review?.calls ?? const <AssistantReviewCall>[]) {
      call._timer ??= Timer(
        timeout,
        () => _decline(
          (c) => identical(c, call),
          'The person did not answer in time.',
          AssistantActivityState.timedOut,
        ),
      );
    }
    if (!_changes.isClosed) _changes.add(review);
  }
}

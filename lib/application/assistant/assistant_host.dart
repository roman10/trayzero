import 'dart:async';

import 'package:dart_mcp/stdio.dart';

import '../../core/assistant_platform.dart';
import '../../core/clock.dart';
import '../../data/repositories/assistant_client_repository.dart';
import '../../domain/assistant/assistant_client.dart';
import 'assistant_activity_log.dart';
import 'assistant_approvals.dart';
import 'assistant_changes.dart';
import 'assistant_reviews.dart';
import 'assistant_session.dart';
import 'assistant_tools.dart';
import 'assistant_writes.dart';
import 'helper_hello.dart';

/// A live connection, for Settings and the menu bar item.
final class AssistantConnectionInfo {
  const AssistantConnectionInfo({this.key, this.access});

  /// Null until the app sent `initialize`.
  final AssistantClientKey? key;

  /// Null while waiting for approval.
  final AssistantAccess? access;
}

/// Serves MCP sessions on the local endpoint the helper connects to
/// (ADR 0023 §1–3), one per connection, any number at once.
final class AssistantHost implements AssistantSessionHost {
  AssistantHost({
    required AssistantTransport transport,
    required this.tools,
    required AssistantChanges Function() changes,
    required AssistantReviews reviews,
    required AssistantWrites writes,
    required AssistantActivityLog log,
    BesideEditor besideEditor = noEditor,
    required AssistantClientRepository clients,
    required AssistantApprovals approvals,
    required Clock clock,
    required bool Function() isReady,
    Future<void> Function()? showWindow,
    String version = '1.0.0',
  }) : _transport = transport,
       _clients = clients,
       _approvals = approvals,
       _clock = clock,
       _isReady = isReady,
       _showWindow = showWindow,
       _changesNow = changes,
       _reviews = reviews,
       _writes = writes,
       _log = log,
       _besideEditor = besideEditor,
       _version = version;

  final AssistantTransport _transport;
  @override
  final AssistantTools tools;
  final AssistantClientRepository _clients;
  final AssistantApprovals _approvals;
  final Clock _clock;
  final bool Function() _isReady;

  /// Brings the app forward before it asks the person something.
  final Future<void> Function()? _showWindow;

  /// Read for each call, so a write follows the current reminder settings and
  /// language.
  final AssistantChanges Function() _changesNow;
  final AssistantReviews _reviews;
  final AssistantWrites _writes;
  final AssistantActivityLog _log;

  /// For changes made without asking: the Item may be open in an editor.
  final BesideEditor _besideEditor;
  final String _version;

  /// Last-used stamps are written at most this often per app.
  static const usedResolution = Duration(minutes: 1);

  AssistantEndpoint? _endpoint;
  String? _address;
  final _sessions = <AssistantSession>{};
  // Match the receipt scope across connections. Hold through Apply, including
  // the interval after the panel closes but before the receipt commits.
  final _pendingPlans = <(AssistantClientKey, String, String)>{};
  final _lastTouched = <AssistantClientKey, DateTime>{};
  final _connectionChanges =
      StreamController<List<AssistantConnectionInfo>>.broadcast();

  /// The address being served, or null.
  String? get address => _address;

  /// The live connections.
  List<AssistantConnectionInfo> get connections => [
    for (final s in _sessions)
      AssistantConnectionInfo(key: s.key, access: s.access),
  ];

  /// Emits [connections] whenever one opens, closes or is identified.
  Stream<List<AssistantConnectionInfo>> get connectionChanges =>
      _connectionChanges.stream;

  /// Listens on [address]; a different address replaces the current one.
  Future<void> start(String address) async {
    if (_address == address && _endpoint != null) return;
    await stop();
    final endpoint = await _transport.bind(address);
    _endpoint = endpoint;
    _address = address;
    endpoint.connections.listen((c) => _accept(endpoint, c));
  }

  /// Stops listening and closes every session.
  Future<void> stop() async {
    // At once: no change may be accepted or asked for while closing.
    for (final s in _sessions) {
      s.setAccess(null);
    }
    _reviews.cancelAll();
    unawaited(_log.flush());
    final endpoint = _endpoint;
    _endpoint = null;
    _address = null;
    await endpoint?.close();
    final sessions = _sessions.toList();
    _sessions.clear();
    // Silent when nothing was connected: after a background launch, native
    // reads "no connections" as the last assistant leaving.
    if (sessions.isNotEmpty) _emit();
    await Future.wait([for (final s in sessions) s.shutdown()]);
  }

  Future<void> _accept(
    AssistantEndpoint endpoint,
    AssistantConnection connection,
  ) async {
    final (hello, input) = await readHelperHello(connection.input);
    if (!identical(endpoint, _endpoint)) {
      // Turned off while the hello was on its way.
      unawaited(input.listen(null).cancel());
      unawaited(connection.output.close());
      return;
    }
    final session = AssistantSession(
      stdioChannel(input: input, output: connection.output).transformStream(
        StreamTransformer.fromHandlers(
          handleData: (message, sink) => sink.add(withRequestId(message)),
        ),
      ),
      host: this,
      parentPath: hello?.parentPath,
      version: _version,
    );
    _sessions.add(session);
    _emit();
    unawaited(
      session.done.whenComplete(() {
        _reviews.cancel(
          (call) => identical(call.session, session),
          'The app disconnected.',
        );
        if (_sessions.remove(session)) _emit();
      }),
    );
  }

  /// Applies a changed access level to the live sessions of [key].
  void accessChanged(AssistantClientKey key, AssistantAccess access) {
    for (final s in _sessions) {
      if (s.key == key) s.setAccess(access);
    }
    _emit();
  }

  /// Closes the live sessions of [key], after its grant was removed.
  Future<void> disconnect(AssistantClientKey key) async {
    final ended = [
      for (final s in _sessions)
        if (s.key == key) s,
    ];
    for (final s in ended) {
      s.setAccess(null);
    }
    await Future.wait([for (final s in ended) s.shutdown()]);
  }

  // ---------- AssistantSessionHost ----------

  @override
  bool get ready => _isReady();

  @override
  Future<AssistantClient?> grantFor(AssistantClientKey key) =>
      _clients.get(key);

  @override
  Future<AssistantAccess?> approve(AssistantClientKey key) async {
    await _bringForward();
    final access = await _approvals.request(key);
    if (access != null) {
      final now = _clock.now();
      _lastTouched.remove(key);
      await _clients.save(
        AssistantClient(key: key, access: access, approvedAt: now),
      );
      // Other sessions of the same app waited on the same answer.
      accessChanged(key, access);
    }
    return access;
  }

  /// Best effort: the question waits in the app either way.
  Future<void> _bringForward() async {
    try {
      await _showWindow?.call();
    } catch (_) {}
  }

  @override
  AssistantChanges get changes => _changesNow();

  @override
  Future<AssistantOutcomes> review(
    AssistantReviewCall call, {
    required bool Function() stillWanted,
  }) async {
    final proposal = call.proposals
        .whereType<AssistantPlanProposal>()
        .firstOrNull;
    if (proposal != null) {
      final plan = proposal.plan;
      final key = (call.key, plan.project.id, plan.requestId);
      if (!_pendingPlans.add(key)) {
        throw const AssistantToolException(
          'A plan with this requestId is already in progress. Wait for its result.',
        );
      }
      try {
        return await _applyOrAsk(call, stillWanted);
      } finally {
        _pendingPlans.remove(key);
      }
    }
    return _applyOrAsk(call, stillWanted);
  }

  Future<AssistantOutcomes> _applyOrAsk(
    AssistantReviewCall call,
    bool Function() stillWanted,
  ) async {
    if (await _unattended(call.key)) {
      return _writes.applyUnattended(
        call,
        besideEditor: _besideEditor,
        proceed: stillWanted,
      );
    }
    return _ask(call, stillWanted);
  }

  Future<AssistantOutcomes> _ask(
    AssistantReviewCall call,
    bool Function() stillWanted,
  ) async {
    // A call that joins an open review does not take the person away from
    // what they are doing again.
    if (!_reviews.isWaiting(call.key)) await _bringForward();
    if (!stillWanted()) {
      return {
        for (final p in call.proposals) p: AssistantChanges.noLongerWanted,
      };
    }
    return _reviews.request(call);
  }

  /// Read for every call, so Settings and the review panel take effect at
  /// once. Asks when in doubt.
  Future<bool> _unattended(AssistantClientKey key) async {
    try {
      return (await _clients.get(key))?.changesUnattended ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Map<String, Object?>> capture(
    AssistantClientKey key,
    List<AssistantCapture> entries,
  ) => _writes.capture(key, tools, entries);

  @override
  void didRead(
    AssistantClientKey key,
    String tool,
    Map<String, Object?> args,
  ) => _log.read(key, tool, args);

  @override
  void cancelReviews(
    bool Function(AssistantReviewCall call) test,
    String reason,
  ) => _reviews.cancel(test, reason);

  @override
  void used(AssistantClientKey key) {
    final now = _clock.now();
    final last = _lastTouched[key];
    if (last != null && now.difference(last) < usedResolution) return;
    _lastTouched[key] = now;
    unawaited(_clients.touch(key, now).catchError((Object _) {}));
  }

  @override
  void identified(AssistantSession session) => _emit();

  void _emit() {
    if (!_connectionChanges.isClosed) _connectionChanges.add(connections);
  }

  Future<void> dispose() async {
    await stop();
    await _connectionChanges.close();
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synchronized/synchronized.dart';

import '../../core/assistant_platform.dart';
import '../../core/clock.dart';
import '../../domain/assistant/assistant_activity.dart';
import '../../domain/assistant/assistant_client.dart';
import '../../domain/assistant/assistant_limits.dart';
// The established home of app preferences (see application/providers.dart).
import '../../features/settings/settings_controller.dart'
    show
        deferSurfaceMinutesProvider,
        onboardingCompleteProvider,
        todayEnabledProvider;
import '../current_time.dart';
import '../providers.dart';
import 'assistant_activity_log.dart';
import 'assistant_approvals.dart';
import 'assistant_changes.dart';
import 'assistant_host.dart';
import 'assistant_library.dart';
import 'assistant_reviews.dart';
import 'assistant_tools.dart';
import 'assistant_writes.dart';

/// The AI assistant connector as Settings sees it (ADR 0023).
@immutable
final class AssistantStatus {
  const AssistantStatus({
    this.supported = false,
    this.loaded = false,
    this.platform,
    this.listening = false,
    this.startError,
    this.connections = const [],
  });

  /// This platform has a connector at all.
  final bool supported;

  /// [platform] has been read once.
  final bool loaded;
  final AssistantPlatformState? platform;

  /// The app is accepting helper connections.
  final bool listening;

  /// Why listening failed, for diagnostics.
  final Object? startError;
  final List<AssistantConnectionInfo> connections;

  bool get enabled => platform?.enabled ?? false;
  bool get available => platform?.available ?? false;
  String? get helperPath => platform?.helperPath;

  AssistantStatus copyWith({
    bool? loaded,
    AssistantPlatformState? platform,
    bool? listening,
    Object? startError,
    bool clearStartError = false,
    List<AssistantConnectionInfo>? connections,
  }) => AssistantStatus(
    supported: supported,
    loaded: loaded ?? this.loaded,
    platform: platform ?? this.platform,
    listening: listening ?? this.listening,
    startError: clearStartError ? null : (startError ?? this.startError),
    connections: connections ?? this.connections,
  );
}

final assistantApprovalsProvider = Provider<AssistantApprovals>((ref) {
  final approvals = AssistantApprovals();
  ref.onDispose(approvals.denyAll);
  return approvals;
});

/// Approval requests waiting for the person, oldest first.
final assistantApprovalRequestsProvider =
    StreamProvider<List<AssistantApprovalRequest>>((ref) {
      final approvals = ref.watch(assistantApprovalsProvider);
      // Subscribes before anything else can be asked, so no request is missed.
      return Stream.multi((controller) {
        final changes = approvals.changes.listen(controller.add);
        controller
          ..onCancel = changes.cancel
          ..add(approvals.pending);
      });
    });

/// What the person lets assistants see. Every tool reads through it.
final assistantLibraryProvider = Provider<AssistantLibrary>(
  (ref) => AssistantLibrary(
    database: ref.watch(databaseProvider),
    items: ref.watch(itemRepositoryProvider),
    projects: ref.watch(projectRepositoryProvider),
    contexts: ref.watch(contextRepositoryProvider),
    areas: ref.watch(areaRepositoryProvider),
    tags: ref.watch(tagRepositoryProvider),
    sections: ref.watch(projectSectionRepositoryProvider),
    attachments: ref.watch(attachmentRepositoryProvider),
    reviews: ref.watch(reviewRepositoryProvider),
    limits: ref.watch(assistantLimitsRepositoryProvider),
  ),
);

final assistantToolsProvider = Provider<AssistantTools>(
  (ref) => AssistantTools(
    library: ref.watch(assistantLibraryProvider),
    captureItem: ref.watch(captureItemProvider),
    clock: ref.watch(clockProvider),
    todayEnabled: () => ref.read(todayEnabledProvider),
  ),
);

final assistantChangesProvider = Provider<AssistantChanges>(
  (ref) => AssistantChanges(
    database: ref.watch(databaseProvider),
    items: ref.watch(itemRepositoryProvider),
    projects: ref.watch(projectRepositoryProvider),
    sections: ref.watch(projectSectionRepositoryProvider),
    contexts: ref.watch(contextRepositoryProvider),
    areas: ref.watch(areaRepositoryProvider),
    saveItem: ref.watch(saveItemProvider),
    completeItem: ref.watch(completeItemProvider),
    undoComplete: ref.watch(undoCompleteProvider),
    setTodayFocus: ref.watch(setTodayFocusProvider),
    createProject: ref.watch(createProjectProvider),
    deleteItem: ref.watch(deleteItemProvider),
    trashItem: ref.watch(trashItemProvider),
    library: ref.watch(assistantLibraryProvider),
    clock: ref.watch(clockProvider),
    todayEnabled: () => ref.read(todayEnabledProvider),
    dueMinutesOfDay: ref.watch(deferSurfaceMinutesProvider),
  ),
);

final assistantActivityLogProvider = Provider<AssistantActivityLog>((ref) {
  final log = AssistantActivityLog(
    activity: ref.watch(assistantActivityRepositoryProvider),
    clock: ref.watch(clockProvider),
  );
  ref.onDispose(log.dispose);
  return log;
});

final assistantWritesProvider = Provider<AssistantWrites>((ref) {
  final writes = AssistantWrites(
    database: ref.watch(databaseProvider),
    activity: ref.watch(assistantActivityRepositoryProvider),
    log: ref.watch(assistantActivityLogProvider),
    changes: () => ref.read(assistantChangesProvider),
    clock: ref.watch(clockProvider),
  );
  ref.onDispose(writes.dispose);
  return writes;
});

/// How a change made without asking meets an Item open in an editor. The app
/// supplies it, since features hold the editors.
final assistantBesideEditorProvider = Provider<BesideEditor>((_) => noEditor);

/// Areas hidden from assistants, those that no longer exist included.
final assistantHiddenAreasProvider = StreamProvider<List<HiddenArea>>(
  (ref) => ref.watch(assistantLimitsRepositoryProvider).watchHiddenAreas(),
);

final assistantIncludeNotesProvider = StreamProvider<bool>(
  (ref) => ref.watch(assistantLimitsRepositoryProvider).watchIncludeNotes(),
);

/// The newest entries of the activity log, at most the given number; null for
/// all it keeps.
final assistantActivityProvider = StreamProvider.autoDispose
    .family<List<AssistantActivity>, int?>(
      (ref, limit) => ref
          .watch(assistantActivityRepositoryProvider)
          .watch(
            since: ref
                .watch(currentTimeProvider)
                .subtract(AssistantActivityLog.keep),
            limit: limit,
          ),
    );

final assistantReviewsProvider = Provider<AssistantReviews>((ref) {
  final writes = ref.watch(assistantWritesProvider);
  final reviews = AssistantReviews(
    apply: writes.applyReviewed,
    closed: (call, state) => unawaited(writes.closed(call, state)),
  );
  ref.onDispose(reviews.cancelAll);
  return reviews;
});

/// The changes the review panel shows, or null when none wait.
final assistantReviewProvider = StreamProvider<AssistantReview?>((ref) {
  final reviews = ref.watch(assistantReviewsProvider);
  return Stream.multi((controller) {
    final changes = reviews.changes.listen(controller.add);
    controller
      ..onCancel = changes.cancel
      ..add(reviews.current);
  });
});

/// Approved assistant apps, most recently used first.
final assistantClientsProvider = StreamProvider<List<AssistantClient>>(
  (ref) => ref.watch(assistantClientRepositoryProvider).watchAll(),
);

/// Owns the connector's lifecycle: reads the platform state, listens while
/// AI assistants are on, and reports connections to the menu bar item.
final assistantControllerProvider =
    NotifierProvider<AssistantController, AssistantStatus>(
      AssistantController.new,
    );

class AssistantController extends Notifier<AssistantStatus> {
  AssistantHost? _host;

  /// Quick off-and-on toggles start and stop listening in order.
  final _applying = Lock();
  StreamSubscription<List<AssistantConnectionInfo>>? _hostChanges;

  AssistantPlatform get _platform => ref.read(assistantPlatformProvider);

  @override
  AssistantStatus build() {
    final supported = ref.watch(assistantPlatformProvider).supported;
    ref.onDispose(() {
      unawaited(_hostChanges?.cancel());
      unawaited(_host?.dispose());
      _host = null;
    });
    if (supported) {
      unawaited(ref.read(assistantActivityLogProvider).purge());
      Future.microtask(refresh);
    }
    return AssistantStatus(supported: supported, loaded: !supported);
  }

  /// Re-reads the platform state and starts or stops listening to match.
  Future<void> refresh() async {
    if (!state.supported) return;
    await _applying.synchronized(
      () async => _apply(await _guard(_platform.getState)),
    );
  }

  /// Turns AI assistants on or off. Native stores the setting.
  Future<void> setEnabled(bool enabled) async {
    if (!state.supported) return;
    await _applying.synchronized(
      () async => _apply(await _guard(() => _platform.setEnabled(enabled))),
    );
    if (!enabled) ref.read(assistantApprovalsProvider).denyAll();
  }

  /// Stops listening and closes the connections because the app is quitting.
  /// The setting stays as it is.
  Future<void> shutdown() async {
    try {
      // The database still has to close in the time a quit may take.
      await _host?.stop().timeout(const Duration(seconds: 1));
    } catch (e) {
      debugPrint('[assistant] shutdown FAILED: $e');
    }
  }

  /// Changes what an approved app may do, live sessions included.
  Future<void> setAccess(AssistantClientKey key, AssistantAccess access) async {
    await ref.read(assistantClientRepositoryProvider).setAccess(key, access);
    _host?.accessChanged(key, access);
  }

  /// Forgets an approved app and closes its connections; it asks again the
  /// next time it connects.
  Future<void> disconnect(AssistantClientKey key) async {
    await ref.read(assistantClientRepositoryProvider).delete(key);
    await _host?.disconnect(key);
  }

  /// Sets whether the person reviews the changes of [key], or of every app
  /// that can change items now. An app approved later always asks.
  Future<void> setAsksFirst(bool asks, {AssistantClientKey? key}) =>
      ref.read(assistantClientRepositoryProvider).setAsksFirst(asks, key: key);

  /// Gives native the menu bar text in the app's language.
  Future<void> setStatusLabels({
    required String inUse,
    required String open,
    required String quit,
  }) async {
    if (!state.supported) return;
    try {
      await _platform.setStatusLabels(inUse: inUse, open: open, quit: quit);
    } catch (e) {
      debugPrint('[assistant] setStatusLabels FAILED: $e');
    }
  }

  Future<AssistantPlatformState?> _guard(
    Future<AssistantPlatformState> Function() call,
  ) async {
    try {
      return await call();
    } catch (e, s) {
      debugPrint('[assistant] platform call FAILED: $e\n$s');
      return null;
    }
  }

  Future<void> _apply(AssistantPlatformState? platform) async {
    if (platform == null) {
      state = state.copyWith(loaded: true);
      return;
    }
    state = state.copyWith(loaded: true, platform: platform);
    final address = platform.socketPath;
    if (platform.shouldListen && address != null) {
      try {
        await (_host ??= _createHost()).start(address);
        state = state.copyWith(listening: true, clearStartError: true);
      } catch (e, s) {
        debugPrint('[assistant] listen FAILED: $e\n$s');
        state = state.copyWith(listening: false, startError: e);
      }
    } else {
      await _host?.stop();
      state = state.copyWith(listening: false, clearStartError: true);
    }
  }

  AssistantHost _createHost() {
    final host = AssistantHost(
      transport: ref.read(assistantTransportProvider),
      tools: ref.read(assistantToolsProvider),
      changes: () => ref.read(assistantChangesProvider),
      reviews: ref.read(assistantReviewsProvider),
      writes: ref.read(assistantWritesProvider),
      log: ref.read(assistantActivityLogProvider),
      besideEditor: ref.read(assistantBesideEditorProvider),
      clients: ref.read(assistantClientRepositoryProvider),
      approvals: ref.read(assistantApprovalsProvider),
      clock: ref.read(clockProvider),
      isReady: () => ref.read(onboardingCompleteProvider),
      showWindow: _platform.showWindow,
    );
    _hostChanges = host.connectionChanges.listen(_connectionsChanged);
    return host;
  }

  void _connectionsChanged(List<AssistantConnectionInfo> connections) {
    state = state.copyWith(connections: connections);
    final names = <String>{
      for (final c in connections) ?c.key?.displayName,
    }.toList();
    unawaited(
      _platform.setConnections(connections.length, names).catchError((
        Object e,
      ) {
        debugPrint('[assistant] setConnections FAILED: $e');
      }),
    );
  }
}

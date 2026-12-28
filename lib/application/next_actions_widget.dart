import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/clock.dart';
import '../core/home_widget_bridge.dart';
import '../data/repositories/item_repository.dart';
import '../data/repositories/project_repository.dart';
import '../data/repositories/project_section_repository.dart';
import '../domain/entities/entities.dart';
import '../domain/project_availability.dart';
import '../domain/project_sequence.dart';

/// Rows the snapshot carries: what a large Mac widget can show. Smaller
/// widgets fold the rest into "+N more".
const nextActionsWidgetMaxRows = 10;

/// Keeps the Mac's Next actions widget in step with the database (ADR 0036).
///
/// It reads the repositories instead of `nextActionsProvider`: a derived
/// provider waits for a frame, and a hidden Mac window draws none, while
/// sync, an AI assistant or the widget itself can still change the list.
final class NextActionsWidget {
  NextActionsWidget({
    required HomeWidgetBridge bridge,
    required ItemRepository items,
    required ProjectRepository projects,
    required ProjectSectionRepository sections,
    required Clock clock,
    required bool Function() todayEnabled,
    required bool Function() priorityFirst,
  }) : _bridge = bridge,
       _items = items,
       _projects = projects,
       _sections = sections,
       _clock = clock,
       _todayEnabled = todayEnabled,
       _priorityFirst = priorityFirst;

  final HomeWidgetBridge _bridge;
  final ItemRepository _items;
  final ProjectRepository _projects;
  final ProjectSectionRepository _sections;
  final Clock _clock;

  /// The two settings that change the list, read at each publish.
  final bool Function() _todayEnabled;
  final bool Function() _priorityFirst;

  final _changes = <StreamSubscription<Object?>>[];
  void Function()? _cancelNextStart;
  Future<void>? _running;
  bool _again = false;
  bool _disposed = false;

  /// Publishes now and after every change to what the list is made of.
  void start() {
    if (_changes.isNotEmpty) return;
    for (final stream in <Stream<Object?>>[
      _items.watchByStatus(ItemStatus.nextAction),
      _items.watchSequentialProjectSteps(),
      _projects.watchAll(),
      _sections.watchPhases(),
    ]) {
      _changes.add(stream.listen((_) => refresh(), onError: _failed));
    }
  }

  /// [publish] that logs a failure instead of throwing it.
  void refresh() => unawaited(publish().catchError(_failed));

  /// Publishes what the database holds now. Requests made meanwhile coalesce
  /// into one more run, and complete with it.
  Future<void> publish() {
    if (_disposed) return Future.value();
    final running = _running;
    if (running != null) {
      _again = true;
      return running;
    }
    return _running = _loop().whenComplete(() => _running = null);
  }

  Future<void> _loop() async {
    do {
      _again = false;
      await _publishOnce();
    } while (_again && !_disposed);
  }

  Future<void> _publishOnce() async {
    final (all, steps, projects, phases) = await (
      _items.watchByStatus(ItemStatus.nextAction).first,
      _items.watchSequentialProjectSteps().first,
      _projects.watchAll().first,
      _sections.watchPhases().first,
    ).wait;
    if (_disposed) return;
    final now = _clock.now();
    final reachable = withoutQueuedSteps(
      withoutInactiveProjectItems(all, inactiveProjectIds(projects)),
      queuedStepIds(steps, phases: phases),
      todayEnabled: _todayEnabled(),
    );
    _publishAgainAtNextStart(reachable, now);
    await _bridge.publishNextActions(
      buildNextActionsWidgetSnapshot(
        reachable,
        now,
        priorityFirst: _priorityFirst(),
      ),
    );
  }

  /// Timers stand still while the Mac sleeps, so a far-off start is checked
  /// again this often instead of waited for in one go.
  static const _longestWait = Duration(minutes: 15);

  /// A deferred action joins the list when it starts, without a write.
  void _publishAgainAtNextStart(List<Item> actions, DateTime now) {
    _cancelNextStart?.call();
    _cancelNextStart = null;
    DateTime? next;
    for (final item in actions) {
      final start = item.deferUntil;
      if (start == null || !start.isAfter(now)) continue;
      if (next == null || start.isBefore(next)) next = start;
    }
    if (next == null) return;
    final latest = now.add(_longestWait);
    _cancelNextStart = _clock.scheduleAt(
      next.isBefore(latest) ? next : latest,
      refresh,
    );
  }

  void _failed(Object error, [StackTrace? stack]) => debugPrint(
    '[widget] Next actions publish FAILED: $error\n${stack ?? ''}',
  );

  void dispose() {
    _disposed = true;
    _cancelNextStart?.call();
    for (final change in _changes) {
      unawaited(change.cancel());
    }
  }
}

/// Pure: the [actions] that have started, in the order Do lists them.
NextActionsWidgetSnapshot buildNextActionsWidgetSnapshot(
  List<Item> actions,
  DateTime now, {
  bool priorityFirst = false,
}) {
  final started = [
    for (final item in actions)
      if (item.deferUntil == null || !item.deferUntil!.isAfter(now)) item,
  ];
  final ordered = priorityFirst ? highestPriorityFirst(started) : started;
  return NextActionsWidgetSnapshot(
    count: started.length,
    items: [
      for (final item in ordered.take(nextActionsWidgetMaxRows))
        (id: item.id, title: item.title),
    ],
  );
}

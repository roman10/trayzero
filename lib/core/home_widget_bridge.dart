import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Platform port for home-screen widgets and other system entry points
/// (ADR 0009). The Android widget providers, tile, and shortcuts live under
/// android/app/src/main; the iOS WidgetKit extension and App Intents under
/// ios/; the Mac widgets (ADR 0036) under macos/TrayzeroWidgets. This bridge is the only thing Dart code ever talks to.
abstract class HomeWidgetBridge {
  Future<void> init();
  Future<void> publishInbox(InboxWidgetSnapshot snapshot);

  /// Publishes Today's focused Items for the Today widget. Implementations
  /// skip the write when the snapshot is unchanged.
  Future<void> publishToday(TodayWidgetSnapshot snapshot);

  /// Publishes the available next actions for the Mac widget (ADR 0036).
  /// Implementations skip the write when the snapshot is unchanged.
  Future<void> publishNextActions(NextActionsWidgetSnapshot snapshot);

  /// Shares the Appearance › Widget text choice with every home-screen
  /// widget and refreshes them. Implementations skip the write and refresh
  /// when native storage already holds [size].
  Future<void> publishWidgetTextSize(WidgetTextSize size);

  /// Shares the clock toggle with the Android home-screen widgets.
  Future<void> publishWidgetClock(bool enabled);

  /// Publishes the shared Android widget palette and opacity as one value.
  Future<void> publishWidgetColors(String json);

  /// Emits `cleartray://` links from widget taps, the Quick Settings tile,
  /// launcher shortcuts, and App Intents (e.g. `cleartray://capture`,
  /// `cleartray://today`). Cold-launch and warm-launch links both come
  /// through this single stream.
  Stream<Uri> get widgetTaps;

  /// Fires when native code queued work while the app is alive, so the
  /// queue can be drained without waiting for the next resume.
  Stream<void> get queueChanged;

  /// Asks native code for a launch link an App Intent left while Dart was
  /// not listening. Delivered through [widgetTaps]. Called on resume.
  Future<void> checkPendingLaunch();

  /// Reads pending actions without removing them. Receipts are stable across
  /// retries and unique to the queued action.
  Future<ExternalQueue> readQueue();

  /// Removes only the acknowledged entries. Native writers may append while
  /// the app is applying an earlier batch. Native feedback for [rejectedTokens]
  /// is retired immediately when the item is no longer eligible.
  Future<void> acknowledgeQueue({
    List<String> completionReceipts = const [],
    List<String> captureReceipts = const [],
    List<String> inboxActionReceipts = const [],
    List<String> todayActionReceipts = const [],
    List<String> rejectedTokens = const [],
  });
}

/// Text size for all home-screen widgets. [standard] keeps the original
/// layouts. [compact] uses smaller text and shorter rows so more tasks fit.
/// Both still follow the system text size. [id] is the stored value native
/// widgets read.
enum WidgetTextSize {
  standard('standard'),
  compact('compact');

  const WidgetTextSize(this.id);
  final String id;

  static WidgetTextSize fromId(String? id) =>
      values.firstWhere((size) => size.id == id, orElse: () => standard);
}

/// A widget checkbox tap: complete Item [id], tapped at [at].
typedef QueuedCompletion = ({String receipt, String id, DateTime at});

enum InboxWidgetAction { complete, undo }

typedef QueuedInboxAction = ({
  String receipt,
  String id,
  String token,
  DateTime at,
  InboxWidgetAction action,
});

/// Text captured outside the main app by the Android widget or iOS Shortcuts.
typedef QueuedCapture = ({String receipt, String text, DateTime at});

/// Work queued outside the app, drained through the normal use cases.
class ExternalQueue {
  const ExternalQueue({
    this.completions = const [],
    this.captures = const [],
    this.inboxActions = const [],
    this.todayActions = const [],
  });

  final List<QueuedCompletion> completions;
  final List<QueuedCapture> captures;

  final List<QueuedInboxAction> inboxActions;
  final List<QueuedInboxAction> todayActions;

  bool get isEmpty =>
      completions.isEmpty &&
      captures.isEmpty &&
      inboxActions.isEmpty &&
      todayActions.isEmpty;
}

class InboxWidgetSnapshot {
  const InboxWidgetSnapshot({
    required this.count,
    required this.items,
    this.appliedCaptureReceipts = const [],
  });

  /// Receipts already reflected in this database read, even if their rows
  /// are outside the visible page or have since left the Inbox.
  final List<String> appliedCaptureReceipts;
  static const maxRows = 8;
  final int count;
  final List<({String id, String title})> items;

  Map<String, Object> toJson() => {
    'v': 1,
    'count': count,
    'items': [
      for (final i in items) {'id': i.id, 'title': i.title},
    ],
  };
}

/// What the Mac's Next actions widget renders (ADR 0036).
class NextActionsWidgetSnapshot {
  const NextActionsWidgetSnapshot({required this.count, required this.items});

  /// All available next actions, including those not listed in [items].
  final int count;
  final List<({String id, String title})> items;

  Map<String, Object> toJson() => {
    'v': 1,
    'count': count,
    'items': [
      for (final i in items) {'id': i.id, 'title': i.title},
    ],
  };
}

/// One row of the Today widget.
typedef TodayWidgetRow = ({String id, String title});

/// What the Today widget renders (ADR 0009). [day] is the local date the
/// snapshot was built for; native code treats a snapshot from an earlier
/// day as empty, because its Items are now carry-over.
class TodayWidgetSnapshot {
  const TodayWidgetSnapshot({
    required this.day,
    required this.items,
    required this.more,
    required this.done,
    this.priorityFirst = false,
    this.emptyPlan = false,
    this.off = false,
  });

  /// The snapshot for a device where Today is turned off in settings: no
  /// rows, and native code shows how to turn it on instead of a plan button.
  TodayWidgetSnapshot.off(this.day)
    : items = const [],
      more = 0,
      done = 0,
      priorityFirst = false,
      emptyPlan = false,
      off = true;

  static const version = 1;

  final DateTime day;
  final List<TodayWidgetRow> items;

  /// Focused Items not listed in [items].
  final int more;

  /// Focused Items completed today.
  final int done;

  /// All planning sources are known and no candidates remain once the current
  /// focused items are completed.
  final bool emptyPlan;

  /// Android uses the same ordering when fetching rows beyond this snapshot.
  final bool priorityFirst;

  /// Today is turned off in settings. Native code checks this before the
  /// [day], so a widget left alone for days keeps showing the off state.
  final bool off;

  Map<String, Object> toJson() => {
    'v': version,
    'day': _isoDay(day),
    'items': [
      for (final i in items) {'id': i.id, 'title': i.title},
    ],
    'more': more,
    'done': done,
    if (priorityFirst) 'priorityFirst': true,
    if (emptyPlan) 'emptyPlan': true,
    'off': off,
  };

  static String _isoDay(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

final homeWidgetBridgeProvider = Provider<HomeWidgetBridge>((ref) {
  throw UnimplementedError('homeWidgetBridgeProvider must be overridden');
});

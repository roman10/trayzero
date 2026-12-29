import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/home_widget_bridge.dart';
import '../core/platform_capabilities.dart';

/// Widget storage, launch links, and the external work queue (ADR 0009),
/// backed by the `home_widget` plugin plus the `app.cleartray/launch_link`
/// channel.
///
/// Android launches arrive through home_widget's launch intent. iOS links
/// (widget URLs, App Intents) arrive through the launch-link channel,
/// because home_widget only claims URLs carrying a `homeWidget` query.
///
/// home_widget has no Mac implementation: there the channel does it all
/// (`macos/Runner/WidgetHost.swift`, ADR 0036).
class HomeWidgetBridgeImpl implements HomeWidgetBridge {
  HomeWidgetBridgeImpl({
    MethodChannel launchChannel = const MethodChannel(
      'app.cleartray/launch_link',
    ),
    @visibleForTesting bool? hasWidgets,
  }) : _launchChannel = launchChannel,
       _hasWidgets = hasWidgets ?? (Platform.isAndroid || Platform.isIOS);

  static const _iOSInboxWidget = 'CleartrayInboxWidget';
  static const _androidTodayProvider = 'app.cleartray.TodayWidgetProvider';
  static const _iOSTodayWidget = 'TrayzeroTodayWidget';
  static const _androidInboxListProvider =
      'app.cleartray.InboxListWidgetProvider';
  static const _androidInboxProvider =
      'app.cleartray.CleartrayInboxWidgetProvider';
  static const _iOSInboxListWidget = 'TrayzeroInboxListWidget';

  static const inboxSnapshotKey = 'inbox_snapshot';
  static const inboxActionsKey = 'inbox_actions';
  static const todayActionsKey = 'today_actions';
  static const todaySnapshotKey = 'today_snapshot';
  static const todayCompletionsKey = 'today_completions';
  static const inboxCapturesKey = 'inbox_captures';

  /// Read by every Android widget provider and by `TrayzeroShared` on iOS.
  static const widgetTextKey = 'widget_text';

  final MethodChannel _launchChannel;
  final bool _hasWidgets;
  Future<void>? _init;
  String? _lastTodayJson;
  bool? _lastTodayOff;
  String? _lastInboxJson;
  String? _lastNextActionsJson;
  Future<void> _inboxWrite = Future.value();
  Future<void> _todayWrite = Future.value();
  Future<void> _nextActionsWrite = Future.value();
  final _pendingLinks = <Uri>[];
  late final StreamController<Uri> _widgetTapController =
      StreamController<Uri>.broadcast(
        onListen: () {
          final links = List.of(_pendingLinks);
          _pendingLinks.clear();
          links.forEach(_widgetTapController.add);
        },
      );
  final _queueChangedController = StreamController<void>.broadcast();

  @override
  Stream<Uri> get widgetTaps => _widgetTapController.stream;

  @override
  Stream<void> get queueChanged => _queueChangedController.stream;

  /// Startup initializes the bridge before attaching the router listener.
  /// Retain launch links until that first listener is ready.
  void _emitLink(Uri uri) {
    if (_widgetTapController.hasListener) {
      _widgetTapController.add(uri);
    } else {
      _pendingLinks.add(uri);
    }
  }

  /// Memoized so concurrent callers (publish, drain) all wait for the App
  /// Group to be set before touching widget storage.
  @override
  Future<void> init() => _init ??= _initOnce();

  Future<void> _initOnce() async {
    _launchChannel.setMethodCallHandler(_onNativeCall);
    try {
      // Dev and QA builds have their own App Group (ios/Flutter/Identity.xcconfig).
      final app = await PackageInfo.fromPlatform();
      await HomeWidget.setAppGroupId('group.${app.packageName}');

      final initialUri = await HomeWidget.initiallyLaunchedFromHomeWidget();
      if (initialUri != null) _emitLink(initialUri);

      HomeWidget.widgetClicked.listen((uri) {
        if (uri != null) _emitLink(uri);
      });
    } on Object catch (e) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('HomeWidget init skipped: $e');
      }
    }
    await checkPendingLaunch();
  }

  Future<Object?> _onNativeCall(MethodCall call) async {
    switch (call.method) {
      case 'open':
        final uri = Uri.tryParse(call.arguments as String? ?? '');
        if (uri != null) _emitLink(uri);
      case 'queueChanged':
        _queueChangedController.add(null);
    }
    return null;
  }

  @override
  Future<void> checkPendingLaunch() async {
    try {
      final link = await _launchChannel.invokeMethod<String>('takePending');
      final uri = link == null ? null : Uri.tryParse(link);
      if (uri != null) _emitLink(uri);
    } on MissingPluginException {
      // Host without the channel (tests, unsupported platforms).
    } on PlatformException catch (e) {
      debugPrint('[widget] pending launch read FAILED: $e');
    }
  }

  @override
  Future<void> publishInbox(InboxWidgetSnapshot snapshot) {
    // Both the reactive listener and queue drain can publish. Keep storage and
    // the count-only widget in order when a slow write overlaps the next one.
    final write = _inboxWrite.then((_) => _writeInbox(snapshot));
    _inboxWrite = write.catchError((Object _) {});
    return write;
  }

  Future<void> _writeInbox(InboxWidgetSnapshot snapshot) async {
    await init();
    if (hasMacWidgets) {
      final json = jsonEncode(snapshot.toJson());
      if (json == _lastInboxJson) return;
      if (await _publishMacWidget('inbox', json)) _lastInboxJson = json;
      return;
    }
    if (!Platform.isAndroid && !Platform.isIOS) return;
    final json = jsonEncode({
      ...snapshot.toJson(),
      if (Platform.isAndroid && snapshot.appliedCaptureReceipts.isNotEmpty)
        'appliedCaptureReceipts': snapshot.appliedCaptureReceipts,
    });
    if (json == _lastInboxJson) return;
    if (Platform.isAndroid) {
      final published = await _launchChannel.invokeMethod<bool>(
        'publishInboxSnapshot',
        json,
      );
      if (published == true) _lastInboxJson = json;
      return;
    }
    final saved = await HomeWidget.saveWidgetData<String>(
      inboxSnapshotKey,
      json,
    );
    final countSaved = await HomeWidget.saveWidgetData<int>(
      'inbox_count',
      snapshot.count,
    );
    if (saved != true || countSaved != true) {
      throw StateError('Could not save the Inbox widget snapshot');
    }
    await Future.wait([
      HomeWidget.updateWidget(iOSName: _iOSInboxWidget),
      HomeWidget.updateWidget(iOSName: _iOSInboxListWidget),
    ]);
    _lastInboxJson = json;
  }

  @override
  Future<void> publishNextActions(NextActionsWidgetSnapshot snapshot) {
    final write = _nextActionsWrite.then((_) async {
      await init();
      if (!hasMacWidgets) return;
      final json = jsonEncode(snapshot.toJson());
      if (json == _lastNextActionsJson) return;
      if (await _publishMacWidget('next_actions', json)) {
        _lastNextActionsJson = json;
      }
    });
    _nextActionsWrite = write.catchError((Object _) {});
    return write;
  }

  /// False when this copy of the app has no widgets to publish to.
  Future<bool> _publishMacWidget(String widget, String json) async {
    try {
      return await _launchChannel.invokeMethod<bool>('publishWidget', {
            'widget': widget,
            'json': json,
          }) ??
          false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<void> publishToday(TodayWidgetSnapshot snapshot) {
    final write = _todayWrite.then((_) => _writeToday(snapshot));
    _todayWrite = write.catchError((Object _) {});
    return write;
  }

  Future<void> _writeToday(TodayWidgetSnapshot snapshot) async {
    await init();
    if (!Platform.isAndroid && !Platform.isIOS) return;
    final json = jsonEncode(snapshot.toJson());
    if (json != _lastTodayJson) {
      final saved = await HomeWidget.saveWidgetData<String>(
        todaySnapshotKey,
        json,
      );
      if (saved != true) {
        throw StateError('Could not save the Today widget snapshot');
      }
      await _refreshToday();
      _lastTodayJson = json;
    }
    // Keep a failed shortcut publication pending even if the widget snapshot
    // has already been saved and the next snapshot is identical.
    if (Platform.isAndroid && snapshot.off != _lastTodayOff) {
      final published = await _launchChannel.invokeMethod<bool>(
        'refreshShortcuts',
      );
      if (published == true) _lastTodayOff = snapshot.off;
    }
  }

  Future<void> _refreshToday() => HomeWidget.updateWidget(
    qualifiedAndroidName: _androidTodayProvider,
    iOSName: _iOSTodayWidget,
  );

  @override
  Future<void> publishWidgetTextSize(WidgetTextSize size) async {
    await init();
    if (!_hasWidgets) return;
    // Republished at every launch: skip redrawing widgets when nothing changed.
    // Native code treats a missing value as standard.
    final stored = await HomeWidget.getWidgetData<String>(widgetTextKey);
    if (stored == size.id ||
        (stored == null && size == WidgetTextSize.standard)) {
      return;
    }
    final saved = await HomeWidget.saveWidgetData<String>(
      widgetTextKey,
      size.id,
    );
    if (saved != true) {
      throw StateError('Could not save the widget text size');
    }
    await Future.wait([
      HomeWidget.updateWidget(
        qualifiedAndroidName: _androidTodayProvider,
        iOSName: _iOSTodayWidget,
      ),
      HomeWidget.updateWidget(
        qualifiedAndroidName: _androidInboxListProvider,
        iOSName: _iOSInboxListWidget,
      ),
      HomeWidget.updateWidget(
        qualifiedAndroidName: _androidInboxProvider,
        iOSName: _iOSInboxWidget,
      ),
    ]);
  }

  @override
  Future<void> publishWidgetClock(bool enabled) async {
    if (!Platform.isAndroid) return;
    await _launchChannel.invokeMethod<void>('setWidgetClock', enabled);
  }

  @override
  Future<void> publishWidgetColors(String json) async {
    if (!Platform.isAndroid) return;
    await _launchChannel.invokeMethod<void>('setWidgetColors', json);
  }

  @override
  Future<ExternalQueue> readQueue() async {
    await init();
    return ExternalQueue(
      completions: await _read(todayCompletionsKey, completionFrom),
      captures: await _read(inboxCapturesKey, captureFrom),
      inboxActions: await _read(inboxActionsKey, inboxActionFrom),
      todayActions: Platform.isIOS
          ? const []
          : await _read(todayActionsKey, inboxActionFrom),
    );
  }

  Future<List<T>> _read<T>(
    String key,
    T? Function(Map<String, Object?>) parse,
  ) async {
    String? raw;
    try {
      raw = await _launchChannel.invokeMethod<String>('readExternalQueue', key);
    } on MissingPluginException {
      return [];
    } on PlatformException catch (e) {
      // Each native queue is stored independently. Retry this one on the
      // next drain while still applying work from the others.
      debugPrint('[widget] Could not read $key: ${e.code}');
      return [];
    }
    final entries = <T>[];
    final malformedReceipts = <String>[];
    for (final data in decodeQueue(raw)) {
      final entry = parse(data);
      if (entry != null) {
        entries.add(entry);
      } else if (data['receipt'] case final String receipt
          when receipt.isNotEmpty) {
        malformedReceipts.add(receipt);
      }
    }
    try {
      await _acknowledge(key, malformedReceipts);
    } on PlatformException catch (e) {
      debugPrint(
        '[widget] Could not acknowledge malformed $key entries: ${e.code}',
      );
    }
    return entries;
  }

  @override
  Future<void> acknowledgeQueue({
    List<String> completionReceipts = const [],
    List<String> captureReceipts = const [],
    List<String> inboxActionReceipts = const [],
    List<String> todayActionReceipts = const [],
    List<String> rejectedTokens = const [],
  }) async {
    await init();
    await _acknowledge(todayCompletionsKey, completionReceipts);
    await _acknowledge(inboxCapturesKey, captureReceipts);
    await _acknowledge(
      inboxActionsKey,
      inboxActionReceipts,
      rejectedTokens: rejectedTokens,
    );
    await _acknowledge(
      todayActionsKey,
      todayActionReceipts,
      rejectedTokens: rejectedTokens,
    );
    // The Mac redraws its widgets as it acknowledges.
    if (completionReceipts.isNotEmpty && !hasMacWidgets) {
      // Skipped entries can leave the snapshot unchanged, so they also need
      // a refresh to clear the widget's pending overlay.
      try {
        await _refreshToday();
      } on Object catch (e) {
        debugPrint('[widget] queue refresh FAILED: $e');
      }
    }
  }

  Future<void> _acknowledge(
    String key,
    List<String> receipts, {
    List<String> rejectedTokens = const [],
  }) async {
    if (receipts.isEmpty) return;
    await _launchChannel.invokeMethod<void>('acknowledgeExternalQueue', {
      'key': key,
      'receipts': receipts,
      if (rejectedTokens.isNotEmpty) 'rejectedTokens': rejectedTokens,
    });
  }

  /// Decodes a JSON-array queue. A corrupt value decodes as empty and is
  /// dropped by the next write, like the notification journal.
  @visibleForTesting
  static List<Map<String, Object?>> decodeQueue(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return [
        for (final e in decoded)
          if (e is Map) e.cast<String, Object?>(),
      ];
    } on FormatException {
      return [];
    }
  }

  static DateTime? _time(Object? ms) {
    if (ms is! num || !ms.isFinite || ms.abs() > 8640000000000000) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms.toInt());
  }

  @visibleForTesting
  static QueuedCompletion? completionFrom(Map<String, Object?> e) {
    final receipt = e['receipt'];
    final id = e['id'];
    final at = _time(e['at']);
    if (receipt is! String ||
        receipt.isEmpty ||
        id is! String ||
        id.isEmpty ||
        at == null) {
      return null;
    }
    return (receipt: receipt, id: id, at: at);
  }

  @visibleForTesting
  static QueuedInboxAction? inboxActionFrom(Map<String, Object?> e) {
    final tap = completionFrom(e);
    final token = e['token'];
    final action = switch (e['action']) {
      'complete' => InboxWidgetAction.complete,
      'undo' => InboxWidgetAction.undo,
      _ => null,
    };
    if (tap == null || token is! String || token.isEmpty || action == null) {
      return null;
    }
    return (
      receipt: tap.receipt,
      id: tap.id,
      at: tap.at,
      token: token,
      action: action,
    );
  }

  @visibleForTesting
  static QueuedCapture? captureFrom(Map<String, Object?> e) {
    final receipt = e['receipt'];
    final text = e['text'];
    final at = _time(e['at']);
    if (receipt is! String ||
        receipt.isEmpty ||
        text is! String ||
        at == null) {
      return null;
    }
    return (receipt: receipt, text: text, at: at);
  }
}

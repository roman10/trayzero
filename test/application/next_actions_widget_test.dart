import 'dart:convert';

import 'package:cleartray/application/next_actions_widget.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/core/home_widget_bridge.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:cleartray/infrastructure/home_widget_bridge_impl.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../support/harness.dart';

/// The Mac's widgets (ADR 0036), from the database to the native channel.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PackageInfo.setMockInitialValues(
    appName: 'Trayzero Dev',
    packageName: 'app.cleartray.dev',
    version: '1.0.0',
    buildNumber: '1',
    buildSignature: '',
  );
  const channel = MethodChannel('app.cleartray/launch_link');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final now = DateTime(2026, 12, 27, 9);

  late TestEnv env;
  late ProviderContainer container;
  late HomeWidgetBridgeImpl bridge;

  /// Channel calls in order, and what each widget last received.
  late List<String> calls;
  late Map<String, Map<String, Object?>> shown;
  late List<Map<String, Object?>> ticks;

  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    calls = [];
    shown = {};
    ticks = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      switch (call.method) {
        case 'publishWidget':
          final args = (call.arguments as Map).cast<String, String>();
          shown[args['widget']!] =
              jsonDecode(args['json']!) as Map<String, Object?>;
          return true;
        case 'readExternalQueue':
          return jsonEncode(
            call.arguments == 'today_completions' ? ticks : const <Object>[],
          );
        case 'acknowledgeExternalQueue':
          final receipts = (call.arguments as Map)['receipts'] as List;
          ticks.removeWhere((tick) => receipts.contains(tick['receipt']));
      }
      return null;
    });
    env = await TestEnv.create(now: now);
    bridge = HomeWidgetBridgeImpl();
    container = env.container([
      homeWidgetBridgeProvider.overrideWithValue(bridge),
    ]);
  });
  tearDown(() async {
    messenger.setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
    await env.dispose();
  });

  Future<void> add(Item item) =>
      container.read(itemRepositoryProvider).upsert(item);

  Item action(String id, {String? projectId, DateTime? deferUntil}) => anItem(
    id: id,
    title: id,
    status: ItemStatus.nextAction,
    projectId: projectId,
    deferUntil: deferUntil,
  );

  List<Object?> titles() => [
    for (final row in shown['next_actions']!['items']! as List)
      (row as Map)['title'],
  ];

  /// Waits for what [start] publishes by itself. How long the database takes
  /// to answer depends on the computer.
  Future<void> until(bool Function() reached) async {
    final waited = Stopwatch()..start();
    while (!reached() && waited.elapsed < const Duration(seconds: 20)) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  Future<void> publish() => container.read(nextActionsWidgetProvider).publish();

  test('lists what Do offers now', () async {
    final projects = container.read(projectRepositoryProvider);
    for (final (id, status, sequential) in [
      ('steps', ProjectStatus.active, true),
      ('paused', ProjectStatus.someday, false),
    ]) {
      await projects.upsert(
        Project(
          id: id,
          title: id,
          status: status,
          sequential: sequential,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    await add(action('Call Ada'));
    await add(anItem(id: 'inbox', title: 'Not clarified'));
    await add(action('Later', deferUntil: now.add(const Duration(hours: 1))));
    await add(action('On hold', projectId: 'paused'));
    await add(
      action('Step 1', projectId: 'steps').copyWith(projectSortOrder: 1),
    );
    await add(
      action('Step 2', projectId: 'steps').copyWith(projectSortOrder: 2),
    );

    await publish();
    expect(titles(), unorderedEquals(['Call Ada', 'Step 1']));
    expect(shown['next_actions']!['count'], 2);

    // Nothing changed, so the widget is left alone.
    calls.clear();
    await publish();
    expect(calls, isNot(contains('publishWidget')));
  });

  test('sends a large list as its first rows and a count', () {
    final snapshot = buildNextActionsWidgetSnapshot(
      [
        for (var i = 0; i < 30; i++) action('$i'),
        action('urgent').copyWith(priority: ActionPriority.high),
      ],
      now,
      priorityFirst: true,
    );
    expect(snapshot.count, 31);
    expect(snapshot.items, hasLength(nextActionsWidgetMaxRows));
    expect(snapshot.items.first.title, 'urgent');
  });

  test('follows writes, and an action whose start time comes', () async {
    await add(action('Later', deferUntil: now.add(const Duration(hours: 1))));
    container.read(nextActionsWidgetProvider).start();
    await until(() => shown.containsKey('next_actions'));
    expect(titles(), isEmpty);

    await add(action('Call Ada'));
    await until(() => titles().isNotEmpty);
    expect(titles(), ['Call Ada']);

    // Four checks of 15 minutes, each set by the one before.
    for (var i = 0; i < 4; i++) {
      await until(() => env.clock.hasAlarm);
      expect(env.clock.hasAlarm, isTrue);
      env.clock.advance(const Duration(minutes: 15));
    }
    await until(() => titles().length == 2);
    expect(titles(), unorderedEquals(['Call Ada', 'Later']));
  });

  test('a tick completes the action before the widget lets go of it', () async {
    await add(action('Call Ada'));
    await publish();
    expect(titles(), ['Call Ada']);
    ticks.add({
      'receipt': 'r1',
      'id': 'Call Ada',
      'at': now.millisecondsSinceEpoch,
    });
    calls.clear();

    await container.read(drainExternalQueueProvider).call();

    final item = await container
        .read(itemRepositoryProvider)
        .getById('Call Ada');
    expect(item!.status, ItemStatus.done);
    expect(titles(), isEmpty);
    expect(ticks, isEmpty);
    expect(calls.where((c) => c != 'readExternalQueue' && c != 'takePending'), [
      'publishWidget',
      'acknowledgeExternalQueue',
    ]);
  });

  test('publishes the Inbox count', () async {
    await bridge.publishInbox(
      const InboxWidgetSnapshot(count: 3, items: [(id: 'a', title: 'A')]),
    );
    expect(shown['inbox']!['count'], 3);
  });

  test(
    'a copy without widgets is asked again, not assumed published',
    () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return call.method == 'publishWidget' ? false : null;
      });
      await publish();
      await publish();
      expect(calls.where((c) => c == 'publishWidget'), hasLength(2));
    },
  );

  test('the priority setting orders the list', () async {
    await add(action('Plain'));
    await add(action('Top').copyWith(priority: ActionPriority.high));
    await container
        .read(actionPriorityModeProvider.notifier)
        .set(ActionPriorityMode.highestFirst);
    await publish();
    expect(titles(), ['Top', 'Plain']);
  });
}

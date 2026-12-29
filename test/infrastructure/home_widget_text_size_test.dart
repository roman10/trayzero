import 'package:cleartray/core/home_widget_bridge.dart';
import 'package:cleartray/infrastructure/home_widget_bridge_impl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PackageInfo.setMockInitialValues(
    appName: 'Trayzero Dev',
    packageName: 'app.cleartray.dev',
    version: '1.0.0',
    buildNumber: '1',
    buildSignature: '',
  );
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Map<String, Object?> stored;
  late List<MethodCall> calls;
  bool saveResult = true;

  setUp(() {
    stored = {};
    calls = [];
    saveResult = true;
    messenger.setMockMethodCallHandler(const MethodChannel('home_widget'), (
      call,
    ) async {
      calls.add(call);
      final args = call.arguments;
      switch (call.method) {
        case 'getWidgetData':
          return stored[(args as Map)['id']];
        case 'saveWidgetData':
          if (saveResult) stored[(args as Map)['id'] as String] = args['data'];
          return saveResult;
        case 'initiallyLaunchedFromHomeWidget':
          return null;
      }
      return true;
    });
    messenger.setMockMethodCallHandler(
      const MethodChannel('home_widget/updates'),
      (_) async => null,
    );
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(
      const MethodChannel('home_widget'),
      null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('home_widget/updates'),
      null,
    );
  });

  List<MethodCall> named(String method) =>
      calls.where((c) => c.method == method).toList();

  test(
    'saves the choice under the native key and refreshes every widget',
    () async {
      final bridge = HomeWidgetBridgeImpl(hasWidgets: true);
      await bridge.publishWidgetTextSize(WidgetTextSize.compact);

      expect(stored[HomeWidgetBridgeImpl.widgetTextKey], 'compact');
      expect(HomeWidgetBridgeImpl.widgetTextKey, 'widget_text');
      final updates = named('updateWidget').map((c) => c.arguments as Map);
      expect(
        updates.map((a) => a['qualifiedAndroidName']),
        unorderedEquals([
          'app.cleartray.TodayWidgetProvider',
          'app.cleartray.InboxListWidgetProvider',
          'app.cleartray.CleartrayInboxWidgetProvider',
        ]),
      );
      expect(
        updates.map((a) => a['ios']),
        unorderedEquals([
          'TrayzeroTodayWidget',
          'TrayzeroInboxListWidget',
          'CleartrayInboxWidget',
        ]),
      );

      await bridge.publishWidgetTextSize(WidgetTextSize.standard);
      expect(stored[HomeWidgetBridgeImpl.widgetTextKey], 'standard');
      expect(named('updateWidget'), hasLength(6));
    },
  );

  test('an unchanged value skips the write and the refresh', () async {
    final bridge = HomeWidgetBridgeImpl(hasWidgets: true);
    // Nothing stored yet: native widgets already default to Standard.
    await bridge.publishWidgetTextSize(WidgetTextSize.standard);
    stored[HomeWidgetBridgeImpl.widgetTextKey] = 'compact';
    await bridge.publishWidgetTextSize(WidgetTextSize.compact);
    expect(named('saveWidgetData'), isEmpty);
    expect(named('updateWidget'), isEmpty);
  });

  test('a failed save is reported so the next launch retries', () async {
    saveResult = false;
    final bridge = HomeWidgetBridgeImpl(hasWidgets: true);
    await expectLater(
      bridge.publishWidgetTextSize(WidgetTextSize.compact),
      throwsStateError,
    );
    expect(named('updateWidget'), isEmpty);
  });

  test('platforms without widgets write nothing', () async {
    final bridge = HomeWidgetBridgeImpl(hasWidgets: false);
    await bridge.publishWidgetTextSize(WidgetTextSize.compact);
    expect(named('saveWidgetData'), isEmpty);
    expect(named('getWidgetData'), isEmpty);
  });
}

import 'dart:async';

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

  Object? appGroup;
  setUp(() {
    messenger.setMockMethodCallHandler(const MethodChannel('home_widget'), (
      call,
    ) async {
      if (call.method == 'setAppGroupId') appGroup = call.arguments;
      if (call.method == 'initiallyLaunchedFromHomeWidget') {
        return 'cleartray://capture';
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

  test('uses the App Group of the installed app', () async {
    await HomeWidgetBridgeImpl().init();
    expect(appGroup, {'groupId': 'group.app.cleartray.dev'});
  });

  for (final subscribeBeforeInit in [false, true]) {
    test(
      'cold launch delivered once with early listener=$subscribeBeforeInit',
      () async {
        final bridge = HomeWidgetBridgeImpl();
        final taps = <Uri>[];
        StreamSubscription<Uri>? subscription;
        if (subscribeBeforeInit) {
          subscription = bridge.widgetTaps.listen(taps.add);
        }
        await bridge.init();
        await Future<void>.delayed(Duration.zero);
        subscription ??= bridge.widgetTaps.listen(taps.add);
        await Future<void>.delayed(Duration.zero);
        expect(taps, [Uri.parse('cleartray://capture')]);
        await subscription.cancel();
        final second = bridge.widgetTaps.listen(taps.add);
        await bridge.init();
        await Future<void>.delayed(Duration.zero);
        expect(taps, [Uri.parse('cleartray://capture')]);
        await second.cancel();
      },
    );
  }
}

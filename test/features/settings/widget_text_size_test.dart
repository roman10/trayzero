import 'package:cleartray/application/widget_text_size_sync.dart';
import 'package:cleartray/core/home_widget_bridge.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPreferences extends Mock implements SharedPreferences {}

class _RecordingBridge implements HomeWidgetBridge {
  final published = <WidgetTextSize>[];

  @override
  Future<void> publishWidgetTextSize(WidgetTextSize size) async =>
      published.add(size);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<ProviderContainer> _container(Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('widget text defaults to Standard', () async {
    final container = await _container({});
    expect(container.read(widgetTextSizeProvider), WidgetTextSize.standard);
  });

  test(
    'stored choice is restored; unknown or mistyped values fall back',
    () async {
      expect(
        (await _container({
          'widget_text_size': 'compact',
        })).read(widgetTextSizeProvider),
        WidgetTextSize.compact,
      );
      for (final value in <Object>['huge', 3]) {
        expect(
          (await _container({
            'widget_text_size': value,
          })).read(widgetTextSizeProvider),
          WidgetTextSize.standard,
        );
      }
    },
  );

  test('a choice is persisted for the next launch', () async {
    final container = await _container({});
    final saved = await container
        .read(widgetTextSizeProvider.notifier)
        .set(WidgetTextSize.compact);
    expect(saved, isTrue);
    expect(container.read(widgetTextSizeProvider), WidgetTextSize.compact);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('widget_text_size'), 'compact');
  });

  for (final failure in ['returns false', 'throws']) {
    test('a failed save restores the previous choice ($failure)', () async {
      final prefs = _MockPreferences();
      when(() => prefs.get(any())).thenReturn(null);
      if (failure == 'throws') {
        when(() => prefs.setString(any(), any())).thenThrow(StateError('disk'));
      } else {
        when(
          () => prefs.setString(any(), any()),
        ).thenAnswer((_) async => false);
      }
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      final saved = await container
          .read(widgetTextSizeProvider.notifier)
          .set(WidgetTextSize.compact);
      expect(saved, isFalse);
      expect(container.read(widgetTextSizeProvider), WidgetTextSize.standard);
    });
  }

  test(
    'the value is pushed to widgets at startup and on every change',
    () async {
      final container = await _container({'widget_text_size': 'compact'});
      final bridge = _RecordingBridge();
      final sub = syncWidgetTextSize(container, bridge);
      addTearDown(sub.close);
      expect(bridge.published, [WidgetTextSize.compact]);

      await container
          .read(widgetTextSizeProvider.notifier)
          .set(WidgetTextSize.standard);
      await container
          .read(widgetTextSizeProvider.notifier)
          .set(WidgetTextSize.standard);
      expect(bridge.published, [
        WidgetTextSize.compact,
        WidgetTextSize.standard,
      ]);
    },
  );
}

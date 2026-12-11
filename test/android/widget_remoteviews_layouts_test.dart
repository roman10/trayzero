// Guards against RemoteViews-incompatible elements in Android widget layouts.
//
// GitHub issue #5: a `<Space>` in the Inbox widget layout made every launcher
// show "Can't load widget". RemoteViews only inflates a fixed allow-list of
// classes, and nothing at build time checks it.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _androidDir = 'android';
const _mainDir = 'android/app/src/main';

/// Allowed on every API level (plus include/merge/requestFocus).
const _baseAllowed = {
  'FrameLayout', 'LinearLayout', 'RelativeLayout', 'GridLayout',
  'AnalogClock', 'Button', 'Chronometer', 'ImageButton', 'ImageView',
  'ProgressBar', 'TextView', 'ViewFlipper', 'ListView', 'GridView',
  'StackView', 'AdapterViewFlipper', 'ViewStub',
  'include', 'merge', 'requestFocus', //
};

/// Allowed only from an API level: element -> first API level.
const _levelAllowed = {
  'TextClock': 17,
  'CheckBox': 31, 'RadioButton': 31, 'RadioGroup': 31, 'Switch': 31, //
};

int _minSdk() {
  final gradle = File('$_androidDir/app/build.gradle.kts').readAsStringSync();
  final m = RegExp(r'minSdk(?:Version)?\s*=\s*(\d+)').firstMatch(gradle);
  if (m != null) return int.parse(m.group(1)!);
  // `flutter.minSdkVersion`: read the SDK's value, else assume the lowest.
  final props = File('$_androidDir/local.properties');
  if (props.existsSync()) {
    final sdk = RegExp(
      r'^flutter\.sdk=(.+)$',
      multiLine: true,
    ).firstMatch(props.readAsStringSync())?.group(1)?.trim();
    if (sdk != null) {
      final ext = File(
        '$sdk/packages/flutter_tools/gradle/src/main/kotlin/FlutterExtension.kt',
      );
      if (ext.existsSync()) {
        final v = RegExp(
          r'val minSdkVersion: Int = (\d+)',
        ).firstMatch(ext.readAsStringSync());
        if (v != null) return int.parse(v.group(1)!);
      }
    }
  }
  return 21;
}

/// Every `res/layout*/<name>.xml` variant of [name].
List<File> _variants(String name) {
  final res = Directory('$_mainDir/res');
  return [
    for (final d in res.listSync().whereType<Directory>())
      if (RegExp(r'[/\\]layout(-[^/\\]*)?$').hasMatch(d.path))
        if (File('${d.path}/$name.xml').existsSync())
          File('${d.path}/$name.xml'),
  ];
}

/// Smallest API level a layout folder qualifier requires (`-v31` -> 31).
int _folderApi(File f) {
  final folder = f.parent.path.split(RegExp(r'[/\\]')).last;
  final m = RegExp(r'-v(\d+)').firstMatch(folder);
  return m == null ? 0 : int.parse(m.group(1)!);
}

/// Layout names RemoteViews are built from, with where they came from.
Map<String, String> _roots() {
  final roots = <String, String>{};
  final attrs = RegExp(
    r'android:(?:initialLayout|initialKeyguardLayout|previewLayout)\s*=\s*"@layout/(\w+)"',
  );
  for (final f in Directory('$_mainDir/res/xml').listSync().whereType<File>()) {
    final text = f.readAsStringSync();
    if (!text.contains('appwidget-provider')) continue;
    for (final m in attrs.allMatches(text)) {
      roots.putIfAbsent(m.group(1)!, () => f.path);
    }
  }
  final ctor = RegExp(r'RemoteViews\(\s*[\w.()]+\s*,\s*R\.layout\.(\w+)\s*\)');
  for (final f in Directory(
    _mainDir,
  ).listSync(recursive: true).whereType<File>()) {
    if (!f.path.endsWith('.kt') && !f.path.endsWith('.java')) continue;
    for (final m in ctor.allMatches(f.readAsStringSync())) {
      roots.putIfAbsent(m.group(1)!, () => f.path);
    }
  }
  return roots;
}

void main() {
  final minSdk = _minSdk();

  /// All layouts reachable from the roots via `<include>`: name -> referrer.
  final all = <String, String>{};
  final queue = [..._roots().entries];
  final includeRe = RegExp(r'<include\b[^>]*?layout\s*=\s*"@layout/(\w+)"');
  while (queue.isNotEmpty) {
    final e = queue.removeLast();
    if (all.containsKey(e.key)) continue;
    all[e.key] = e.value;
    for (final f in _variants(e.key)) {
      for (final m in includeRe.allMatches(f.readAsStringSync())) {
        queue.add(MapEntry(m.group(1)!, f.path));
      }
    }
  }

  test('finds the app widget layouts', () {
    expect(
      all.keys,
      containsAll([
        'cleartray_inbox_widget',
        'trayzero_inbox_list_widget',
        'trayzero_today_widget',
        'trayzero_today_widget_header',
        // Rows for Appearance › Widget text: Compact.
        'trayzero_today_widget_row_compact',
        'trayzero_inbox_list_row_compact',
      ]),
    );
    for (final name in all.keys) {
      expect(
        _variants(name),
        isNotEmpty,
        reason: 'Layout @layout/$name (from ${all[name]}) has no XML file.',
      );
    }
  });

  test('widget layouts only use RemoteViews-allowed elements', () {
    final problems = <String>[];
    final tag = RegExp(r'<\s*([A-Za-z][\w.]*)');
    final allowedList = _baseAllowed
        .where((e) => e[0] == e[0].toUpperCase())
        .join(', ');
    for (final name in all.keys) {
      for (final f in _variants(name)) {
        final api = _folderApi(f) > minSdk ? _folderApi(f) : minSdk;
        final xml = f
            .readAsStringSync()
            .replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '')
            .replaceAll(RegExp(r'<\?.*?\?>', dotAll: true), '');
        for (final m in tag.allMatches(xml)) {
          final el = m.group(1)!;
          if (_baseAllowed.contains(el)) continue;
          if (_levelAllowed[el] case final level?) {
            if (api >= level) continue;
            problems.add(
              '${f.path}: <$el> is only allowed in RemoteViews on '
              'API $level+ (minSdk is $minSdk). Move this layout to a '
              'layout-v$level folder with a fallback, or replace <$el> with a '
              'Button/ImageView.',
            );
            continue;
          }
          problems.add(
            '${f.path}: <$el> is not allowed in RemoteViews and '
            'makes the widget show "Can\'t load widget" (GitHub issue #5). '
            'Remove it (use margins/padding instead of <Space>) or use an '
            'allowed view: $allowedList.',
          );
        }
      }
    }
    expect(problems, isEmpty, reason: '\n${problems.join('\n')}\n');
  });
}

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Stands in for AppKit's menu plugin: records the menus a `PlatformMenuBar`
/// sends over `flutter/menu`, and selects items as a click (or their key
/// equivalent) would.
class MenuBarRecorder {
  MenuBarRecorder(this.tester) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.menu,
      (call) async {
        if (call.method == 'Menu.setMenus') {
          final windows = call.arguments as Map<Object?, Object?>;
          _menus = [
            for (final menu in windows['0']! as List<Object?>)
              menu! as Map<Object?, Object?>,
          ];
          sends++;
        }
        return null;
      },
    );
  }

  final WidgetTester tester;

  /// `shortcutModifiers` bits, as the menu channel encodes them.
  static const meta = 1 << 0;
  static const shift = 1 << 1;

  /// How many times the menus were sent.
  int sends = 0;

  List<Map<Object?, Object?>> _menus = const [];

  /// The top-level menus, in order.
  List<Map<Object?, Object?>> get menus => _menus;

  /// The items of the top-level menu titled [label].
  List<Map<Object?, Object?>> menu(String label) => _children(
    _menus.singleWhere(
      (menu) => menu['label'] == label,
      orElse: () => throw StateError('No menu "$label"'),
    ),
  );

  /// The one item labelled [label], anywhere in the menus.
  Map<Object?, Object?> item(String label) {
    final found = <Map<Object?, Object?>>[];
    void visit(Map<Object?, Object?> node) {
      if (node['label'] == label) found.add(node);
      _children(node).forEach(visit);
    }

    _menus.forEach(visit);
    if (found.length != 1) {
      throw StateError('${found.length} menu items labelled "$label"');
    }
    return found.single;
  }

  bool enabled(String label) => item(label)['enabled'] == true;

  /// Selects [label] as AppKit does when it is clicked.
  Future<void> select(String label) async {
    final id = item(label)['id'];
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.menu.name,
      SystemChannels.menu.codec.encodeMethodCall(
        MethodCall('Menu.selectedCallback', id),
      ),
      (_) {},
    );
  }

  static List<Map<Object?, Object?>> _children(Map<Object?, Object?> node) => [
    for (final child in (node['children'] as List<Object?>?) ?? const [])
      child! as Map<Object?, Object?>,
  ];
}

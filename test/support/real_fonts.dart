import 'dart:io';

import 'package:flutter/services.dart';

/// Loads Roboto (Latin and Cyrillic, from the Flutter SDK) in place of
/// flutter_test's square Ahem glyphs, so a test can judge real text widths.
/// Call it from `setUpAll` in a test file of its own: the fonts stay loaded
/// for the whole test process. False when the SDK's fonts are not found; the
/// test should then skip what depends on them.
Future<bool> loadRealFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return false;
  final dir = '$root/bin/cache/artifacts/material_fonts';
  Future<ByteData?> read(String name) async {
    final file = File('$dir/$name');
    if (!file.existsSync()) return null;
    return ByteData.sublistView(Uint8List.fromList(await file.readAsBytes()));
  }

  final fonts = [
    await read('Roboto-Regular.ttf'),
    await read('Roboto-Medium.ttf'),
    await read('Roboto-Bold.ttf'),
  ];
  if (fonts.contains(null)) return false;
  for (final family in const [
    'Roboto',
    '.AppleSystemUIFont',
    '.SF UI Text',
    '.SF Pro Text',
    '.SF Pro Display',
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
    // Windows' Material typography; Roboto is close enough in width.
    'Segoe UI',
  ]) {
    final loader = FontLoader(family);
    for (final font in fonts) {
      loader.addFont(Future.value(font));
    }
    await loader.load();
  }
  final icons = await read('MaterialIcons-Regular.otf');
  if (icons != null) {
    await (FontLoader('MaterialIcons')..addFont(Future.value(icons))).load();
  }
  return true;
}

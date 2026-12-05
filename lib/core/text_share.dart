import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hands text to the system share sheet (ADR 0017). [sharePositionOrigin]
/// anchors the popover on iPad and Mac.
abstract class TextShare {
  Future<void> share(String text, {String? subject, Rect? sharePositionOrigin});
}

final textShareProvider = Provider<TextShare>((ref) {
  throw UnimplementedError('textShareProvider must be overridden');
});

import 'dart:ui' show Rect;

import 'package:share_plus/share_plus.dart';

import '../core/text_share.dart';

/// [TextShare] over share_plus, the plugin backups already use.
class SharePlusTextShare implements TextShare {
  const SharePlusTextShare();

  @override
  Future<void> share(
    String text, {
    String? subject,
    Rect? sharePositionOrigin,
  }) => Share.share(
    text,
    subject: subject,
    sharePositionOrigin: sharePositionOrigin,
  ).then((_) {});
}

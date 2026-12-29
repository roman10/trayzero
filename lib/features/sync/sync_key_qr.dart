import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

import '../../domain/sync/sync_key.dart';
import '../../l10n/gen/app_localizations.dart';

/// The sync key as a QR code (ADR 0020 §7): the key's text form, nothing
/// else, so a joining device scans what could be typed.
///
/// Always dark modules on a light plate with a quiet zone, whatever the
/// theme: scanners need that contrast. The key itself stays out of the
/// semantics tree; the code is announced as an image.
class SyncKeyQr extends StatelessWidget {
  const SyncKeyQr(this.syncKey, {super.key, this.size = 220});

  final SyncKey syncKey;
  final double size;

  @override
  Widget build(BuildContext context) => SyncQr(
    syncKey.text,
    label: AppLocalizations.of(context).syncKeyQrLabel,
    size: size,
  );
}

/// Draws a scannable QR code without exposing the payload to accessibility
/// tools. [label] describes what scanning it does.
class SyncQr extends StatelessWidget {
  SyncQr(String payload, {super.key, required this.label, this.size = 220})
    : _image = QrImage(
        QrCode(
          payload: QrPayload.fromString(payload),
          errorCorrectLevel: QrErrorCorrectLevel.medium,
        ),
      );

  final String label;
  final QrImage _image;
  final double size;

  /// Light modules around the code that scanners need to find its edges.
  static const _quietModules = 4;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    excludeSemantics: true,
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _QrPainter(_image)),
    ),
  );
}

class _QrPainter extends CustomPainter {
  _QrPainter(this._image);
  final QrImage _image;

  @override
  void paint(Canvas canvas, Size size) {
    final count = _image.moduleCount;
    final module = size.width / (count + 2 * SyncQr._quietModules);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final dark = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    for (var row = 0; row < count; row++) {
      for (var col = 0; col < count; col++) {
        if (!_image.isDark(row, col)) continue;
        canvas.drawRect(
          Rect.fromLTWH(
            (col + SyncQr._quietModules) * module,
            (row + SyncQr._quietModules) * module,
            module,
            module,
          ),
          dark,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => !identical(old._image, _image);
}

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_code_dart_scan/qr_code_dart_scan.dart';

import '../../domain/sync/sync_key.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/window_title_bar.dart';

/// Reads a sync key from a QR code with the camera; null when the person
/// goes back to typing it.
typedef SyncKeyScanner = Future<SyncKey?> Function(BuildContext context);

/// Whether this device can scan with its camera: phones and tablets. The
/// desktop apps have no camera plugin, so joining there is by code or by
/// typing the key.
bool get cameraScanningAvailable =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// The scanner the join screens offer, or null where the camera cannot be
/// used. Tests replace it.
final syncKeyScannerProvider = Provider<SyncKeyScanner?>(
  (ref) => cameraScanningAvailable
      ? (context) => Navigator.of(context).push<SyncKey>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => const SyncKeyScanScreen(),
          ),
        )
      : null,
);

/// Builds the live camera view; calls [onText] for each code read and
/// [onError] with the camera's error code when it cannot run.
typedef ScanViewBuilder =
    Widget Function(
      BuildContext context,
      Size size,
      ValueChanged<String> onText,
      ValueChanged<String> onError,
    );

/// Scans the QR code of a sync key (ADR 0020 §7) and pops the [SyncKey].
/// The camera reads on this device only; nothing is stored or sent. What is
/// scanned must parse as a key: anything else is reported and scanning goes
/// on.
///
/// The decoder is pure Dart (ZXing) over the Flutter `camera` plugin, so the
/// F-Droid build carries no Google ML Kit or Play Services.
class SyncKeyScanScreen extends StatelessWidget {
  const SyncKeyScanScreen({super.key, this.viewBuilder = _cameraView});

  /// The camera view; replaced in tests.
  final ScanViewBuilder viewBuilder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SyncQrScanScreen<SyncKey>(
      parse: SyncKey.parse,
      title: l10n.syncScanTitle,
      hint: l10n.syncScanHint,
      invalidCode: l10n.syncScanNotKey,
      cameraDenied: l10n.syncScanDenied,
      cameraUnavailable: l10n.syncScanUnavailable,
      closeLabel: l10n.syncScanType,
      viewBuilder: viewBuilder,
    );
  }
}

/// Scans a code on this device and returns only values accepted by [parse].
class SyncQrScanScreen<T extends Object> extends StatefulWidget {
  const SyncQrScanScreen({
    super.key,
    required this.parse,
    required this.title,
    required this.hint,
    required this.invalidCode,
    required this.cameraDenied,
    required this.cameraUnavailable,
    required this.closeLabel,
    this.viewBuilder,
    this.openCameraSettings,
    this.settingsLabel,
    this.retryLabel,
  });

  final Future<bool> Function()? openCameraSettings;
  final String? settingsLabel;
  final String? retryLabel;
  final T Function(String) parse;
  final String title;
  final String hint;
  final String invalidCode;
  final String cameraDenied;
  final String cameraUnavailable;
  final String closeLabel;
  final ScanViewBuilder? viewBuilder;

  @override
  State<SyncQrScanScreen<T>> createState() => _SyncQrScanScreenState<T>();
}

enum _Problem { invalid, denied, unavailable }

class _SyncQrScanScreenState<T extends Object>
    extends State<SyncQrScanScreen<T>> {
  _Problem? _problem;
  bool _done = false;

  void _onText(String text) {
    // The camera can deliver one more frame during the route's exit
    // animation. Popping at that point would close the previous screen.
    if (_done || !mounted || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final T parsed;
    try {
      parsed = widget.parse(text);
    } on FormatException {
      if (_problem != _Problem.invalid) {
        setState(() => _problem = _Problem.invalid);
      }
      return;
    }
    _done = true;
    Navigator.pop(context, parsed);
  }

  void _onError(String code) {
    if (!mounted) return;
    setState(
      () => _problem = code.startsWith('CameraAccess')
          ? _Problem.denied
          : _Problem.unavailable,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final problem = _problem;
    final cameraFailed =
        problem == _Problem.denied || problem == _Problem.unavailable;
    final message = switch (problem) {
      null => widget.hint,
      _Problem.invalid => widget.invalidCode,
      _Problem.denied => widget.cameraDenied,
      _Problem.unavailable => widget.cameraUnavailable,
    };
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)).inTitleBar(context),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, page) => Column(
            children: [
              Expanded(
                child: cameraFailed
                    ? const Center(child: Icon(Icons.no_photography_outlined))
                    : LayoutBuilder(
                        builder: (context, box) => Stack(
                          alignment: Alignment.center,
                          children: [
                            (widget.viewBuilder ?? _cameraView)(
                              context,
                              box.biggest,
                              _onText,
                              _onError,
                            ),
                            IgnorePointer(
                              child: _Viewfinder(
                                side: box.biggest.shortestSide * 0.7,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              // Large text scrolls here instead of squeezing the camera away.
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: page.maxHeight * 0.45),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        message,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: problem == null
                              ? null
                              : theme.colorScheme.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      if (problem == _Problem.denied &&
                          widget.openCameraSettings != null)
                        FilledButton(
                          onPressed: () async {
                            try {
                              await widget.openCameraSettings!();
                            } on Exception {
                              // The instructions include the manual route.
                            }
                          },
                          child: Text(widget.settingsLabel!),
                        ),
                      if (cameraFailed && widget.retryLabel != null)
                        TextButton(
                          onPressed: () => setState(() => _problem = null),
                          child: Text(widget.retryLabel!),
                        ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(widget.closeLabel),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _cameraView(
  BuildContext context,
  Size size,
  ValueChanged<String> onText,
  ValueChanged<String> onError,
) => QRCodeDartScanView(
  formats: const [BarcodeFormat.qrCode],
  widthPreview: size.width,
  heightPreview: size.height,
  onCapture: (result) => onText(result.text),
  onCameraError: onError,
);

/// The square the code should fill.
class _Viewfinder extends StatelessWidget {
  const _Viewfinder({required this.side});
  final double side;

  @override
  Widget build(BuildContext context) => Container(
    width: side,
    height: side,
    decoration: BoxDecoration(
      border: Border.all(color: Colors.white, width: 3),
      borderRadius: BorderRadius.circular(16),
    ),
  );
}

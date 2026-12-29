import 'dart:math';
import 'dart:ui' as ui;

import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/features/sync/sync_key_qr.dart';
import 'package:cleartray/features/sync/sync_key_scan_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_code_dart_scan/qr_code_dart_scan.dart';

import '../support/harness.dart';

/// The sync key as a QR code, and scanning it (ADR 0020 §7).
void main() {
  late TestEnv env;
  final key = SyncKey.generate(Random(7));

  setUp(() async => env = await TestEnv.create());
  tearDown(() => env.dispose());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('the QR code carries exactly the key text and nothing else', (
    tester,
  ) async {
    final boundary = GlobalKey();
    await pumpApp(
      tester,
      Scaffold(
        body: Center(
          child: RepaintBoundary(key: boundary, child: SyncKeyQr(key)),
        ),
      ),
      env: env,
    );
    final png = await tester.runAsync(() async {
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await render.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    });
    final scanned = await tester.runAsync(
      () => QRCodeDartScanDecoder(
        formats: [BarcodeFormat.qrCode],
      ).decodeFile(XFile.fromData(png!)),
    );
    expect(scanned?.text, key.text);
    expect(SyncKey.parse(scanned!.text).bytes, key.bytes);
  });

  testWidgets('the QR code is announced as an image without the key', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, Scaffold(body: SyncKeyQr(key)), env: env);
    expect(find.bySemanticsLabel('QR code of your sync key'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('TZ1')), findsNothing);
    handle.dispose();
  });

  group('scanning', () {
    late void Function(String text) read;
    late void Function(String code) fail;

    Widget view(
      BuildContext context,
      Size size,
      ValueChanged<String> onText,
      ValueChanged<String> onError,
    ) {
      read = onText;
      fail = onError;
      return const ColoredBox(color: Colors.black);
    }

    /// Opens the scanner from a button and records what it pops.
    Future<List<SyncKey?>> open(WidgetTester tester) async {
      final popped = <SyncKey?>[];
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => popped.add(
              await Navigator.of(context).push<SyncKey>(
                MaterialPageRoute(
                  builder: (_) => SyncKeyScanScreen(viewBuilder: view),
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
        env: env,
      );
      await tester.tap(find.text('Open'));
      await settle(tester);
      return popped;
    }

    testWidgets('a code that holds a key is the key', (tester) async {
      final popped = await open(tester);
      expect(find.text('Scan your sync key'), findsOneWidget);
      read(key.text);
      await settle(tester);
      expect(popped.single?.bytes, key.bytes);
    });

    testWidgets('another code is reported and scanning goes on', (
      tester,
    ) async {
      final popped = await open(tester);
      read('https://example.com');
      await settle(tester);
      expect(find.text("That QR code isn't a Trayzero sync key."), findsOne);
      expect(popped, isEmpty);

      read(key.text.toLowerCase());
      await settle(tester);
      expect(popped.single?.bytes, key.bytes);
    });

    testWidgets('a key with a typo is not accepted', (tester) async {
      final popped = await open(tester);
      final typo = key.text.replaceFirst(RegExp('[2-9]'), '1');
      read(typo == key.text ? '${key.text}X' : typo);
      await settle(tester);
      expect(popped, isEmpty);
      expect(find.textContaining("isn't a Trayzero sync key"), findsOneWidget);
    });

    testWidgets('a camera that cannot be used says why and offers typing', (
      tester,
    ) async {
      final popped = await open(tester);
      fail('CameraAccessDenied');
      await settle(tester);
      expect(find.textContaining('needs camera access'), findsOneWidget);
      await tester.tap(find.text('Type the key instead'));
      await settle(tester);
      expect(popped, [null]);
    });

    testWidgets('fits a small phone at twice the text size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await open(tester);
      fail('CameraAccessDenied');
      await settle(tester);
      expect(find.text('Type the key instead'), findsOneWidget);
      // Overflows fail the test on their own.
    });
  });
}

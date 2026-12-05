import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cleartray/features/common/pick_attachment_photo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  void answer(Object? Function(MethodCall call) reply) {
    messenger.setMockMethodCallHandler(macImageDownscaleChannel, (call) async {
      calls.add(call);
      return reply(call);
    });
  }

  setUp(calls.clear);
  tearDown(() {
    messenger.setMockMethodCallHandler(macImageDownscaleChannel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('macOS uses the resized copy from ImageIO', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    answer((_) => '/tmp/attachment-1/photo.jpg');

    final result = await downscalePickedPhoto(XFile('/picked/photo.heic'));

    expect(result.path, '/tmp/attachment-1/photo.jpg');
    expect(calls.single.method, 'downscale');
    expect(calls.single.arguments, {
      'path': '/picked/photo.heic',
      'maxPixel': attachmentPhotoMaxPixel,
    });
  });

  test('macOS keeps the original when no resize is needed', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    answer((_) => null);

    final result = await downscalePickedPhoto(XFile('/picked/small.png'));

    expect(result.path, '/picked/small.png');
  });

  test('macOS keeps the original when ImageIO fails', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    answer((_) => throw PlatformException(code: 'failed'));

    final result = await downscalePickedPhoto(XFile('/picked/broken.raw'));

    expect(result.path, '/picked/broken.raw');
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    test('${platform.name} returns the picked file untouched', () async {
      debugDefaultTargetPlatformOverride = platform;
      answer((_) => '/should/not/be/used.jpg');

      final result = await downscalePickedPhoto(XFile('/picked/photo.jpg'));

      expect(result.path, '/picked/photo.jpg');
      expect(calls, isEmpty);
    });
  }
}

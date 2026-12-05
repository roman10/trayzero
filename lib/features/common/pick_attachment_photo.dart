import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

/// Longest edge, in pixels, of a photo stored as an attachment.
const attachmentPhotoMaxPixel = 2400;

@visibleForTesting
const macImageDownscaleChannel = MethodChannel('app.trayzero/image_downscale');

Future<XFile?> pickAttachmentPhoto(ImageSource source) async {
  final file = await ImagePicker().pickImage(
    source: source,
    maxWidth: attachmentPhotoMaxPixel.toDouble(),
    maxHeight: attachmentPhotoMaxPixel.toDouble(),
  );
  if (file == null) return null;
  return downscalePickedPhoto(file);
}

/// image_picker_macos ignores maxWidth/maxHeight and copies any image file,
/// including HEIC and RAW that Flutter cannot display. On macOS, resize and
/// re-encode through ImageIO; elsewhere the picker already resized it.
@visibleForTesting
Future<XFile> downscalePickedPhoto(XFile file) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.macOS) return file;
  try {
    final path = await macImageDownscaleChannel.invokeMethod<String>(
      'downscale',
      {'path': file.path, 'maxPixel': attachmentPhotoMaxPixel},
    );
    return path == null ? file : XFile(path);
  } on Object catch (error) {
    // Keep the original rather than lose the photo.
    debugPrint('[attachment] Photo downscale failed: $error');
    return file;
  }
}

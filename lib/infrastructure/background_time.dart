import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Asks iOS to keep the app running until [work] is done (about half a minute
/// at most) although it left the screen. Elsewhere the app is not suspended
/// this soon, and [work] simply goes on.
Future<void> finishInBackground(
  Future<void> work, {
  MethodChannel channel = const MethodChannel('app.cleartray/background_time'),
}) async {
  if (defaultTargetPlatform != TargetPlatform.iOS) return work;
  int? task;
  try {
    task = await channel.invokeMethod<int>('begin');
  } on Exception catch (error) {
    debugPrint('No background time: $error');
  }
  try {
    await work;
  } finally {
    if (task != null) await channel.invokeMethod<void>('end', task);
  }
}

import 'package:flutter/services.dart';

import '../../core/app_updates.dart';

/// Sparkle 2 in the macOS runner (ADR 0026, macos/Runner/Updater.swift):
/// `getAutomaticChecks` → bool, `setAutomaticChecks(bool)`, `checkNow`.
class MethodChannelNativeUpdater implements NativeUpdater {
  const MethodChannelNativeUpdater([this._channel = channel]);

  static const channel = MethodChannel('app.trayzero/updates');

  final MethodChannel _channel;

  @override
  Future<bool> getAutomaticChecks() async =>
      await _channel.invokeMethod<bool>('getAutomaticChecks') ?? true;

  @override
  Future<void> setAutomaticChecks(bool enabled) =>
      _channel.invokeMethod<void>('setAutomaticChecks', enabled);

  @override
  Future<void> checkNow() => _channel.invokeMethod<void>('checkNow');
}

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:paired_store/paired_store.dart';

enum LanBluetoothState { unsupported, permission, off, ready }

final class LanBluetoothPermission implements LanRelayProblem {
  const LanBluetoothPermission();
}

final class LanBluetoothOff implements LanRelayProblem {
  const LanBluetoothOff();
}

/// Platform channels relay the existing HTTPS protocol as a byte stream.
/// Discovery identifies candidates only. TLS authenticates the Mac.
class LanBluetooth {
  const LanBluetooth();

  static bool get _supportsClient => Platform.isAndroid || Platform.isIOS;

  static const _channel = MethodChannel('app.trayzero/bluetooth_sync');

  static String serviceId(String hostId) {
    final hex = sha256.convert(utf8.encode('trayzero-sync:$hostId')).toString();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '5${hex.substring(13, 16)}-a${hex.substring(17, 20)}-'
        '${hex.substring(20, 32)}';
  }

  Future<bool> host(String hostId, int port) async {
    if (!Platform.isMacOS) return false;
    try {
      return await _channel.invokeMethod<bool>('host', {
            'service': serviceId(hostId),
            'port': port,
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> stopHost() => _close(Platform.isMacOS, 'stopHost');

  Future<LanBluetoothState> state({bool request = false}) async {
    if (!_supportsClient) return LanBluetoothState.unsupported;
    try {
      final value = await _channel.invokeMethod<String>(
        request ? 'allow' : 'permission',
      );
      return _state(value);
    } on PlatformException {
      return LanBluetoothState.unsupported;
    } on MissingPluginException {
      return LanBluetoothState.unsupported;
    }
  }

  Future<Uri> connect(String hostId) async {
    if (!_supportsClient) throw const LanHostUnavailable();
    try {
      final port = await _channel.invokeMethod<int>('connect', {
        'service': serviceId(hostId),
      });
      if (port != null && port > 0 && port <= 65535) {
        return Uri(scheme: 'https', host: '127.0.0.1', port: port);
      }
    } on PlatformException catch (error) {
      if (error.code == 'permission') throw const LanBluetoothPermission();
      if (error.code == 'off') throw const LanBluetoothOff();
    } on MissingPluginException {
      // Wi-Fi remains available on builds without a Bluetooth channel.
    }
    throw const LanHostUnavailable();
  }

  Future<void> disconnect() => _close(_supportsClient, 'disconnect');

  static Future<void> _close(bool supported, String method) async {
    if (!supported) return;
    try {
      await _channel.invokeMethod<void>(method);
    } on PlatformException {
      // The platform may have closed the link already.
    } on MissingPluginException {
      // BLE is an optional transport.
    }
  }

  static LanBluetoothState _state(String? value) => switch (value) {
    'ready' => LanBluetoothState.ready,
    'permission' => LanBluetoothState.permission,
    'off' => LanBluetoothState.off,
    _ => LanBluetoothState.unsupported,
  };
}

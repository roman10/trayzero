import 'package:flutter/services.dart';

/// Advertises and locates Trayzero's private Wi-Fi sync service. The caller
/// authenticates any discovered endpoint with the fingerprint saved at pairing.
final class LanDiscovery {
  const LanDiscovery();

  static const _channel = MethodChannel('app.cleartray/lan_discovery');

  /// Publishes the running listener via DNS-SD.
  Future<void> advertise(String hostId, int port) => _channel
      .invokeMethod<void>('advertise', {'hostId': hostId, 'port': port});

  /// Withdraws the listener's advertisement.
  Future<void> stop() => _channel.invokeMethod<void>('stop');

  /// The host’s preferred local IPv4 address for the pairing QR.
  Future<String?> localAddress() =>
      _channel.invokeMethod<String>('localAddress');

  /// Android uses a runtime permission when the app targets API 37 or later.
  Future<bool> requestLocalNetwork() async =>
      await _channel.invokeMethod<bool>('requestLocalNetwork') ?? false;

  /// Finds the selected host over DNS-SD.
  Future<({String host, int port})?> resolve(String hostId) async {
    final endpoint = await _channel.invokeMapMethod<String, Object?>(
      'resolve',
      {'hostId': hostId},
    );
    if (endpoint case {'host': final String host, 'port': final int port}) {
      return (host: host, port: port);
    }
    return null;
  }
}

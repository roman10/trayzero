import 'package:synchronized/synchronized.dart';

import 'lan_sync_client.dart';
import 'lan_sync_protocol.dart';

/// Prefer direct sync. A paired device can use the Bluetooth relay to ask for
/// the Mac's current Wi-Fi address before sending any sync data over BLE.
final class LanRoutes {
  LanRoutes({
    required this.wifi,
    this.pairedWifi,
    required this.rediscover,
    this.bluetooth,
    this.wifiOverBluetooth,
    required String fingerprint,
    this.onBluetooth,
    this.onWifi,
    this.disconnectBluetooth,
  }) : _bluetoothSession = LanHttpSession(fingerprint);

  final Future<Uri?> Function() wifi;
  final Uri? pairedWifi;
  final Future<Uri?> Function() rediscover;
  final Future<Uri> Function()? bluetooth;
  final Future<Uri?> Function(Uri, LanHttpSession)? wifiOverBluetooth;
  final void Function()? onBluetooth;
  final void Function(Uri)? onWifi;
  final Future<void> Function()? disconnectBluetooth;
  final LanHttpSession _bluetoothSession;
  final _requests = Lock();
  Uri? _selectedWifi;
  Uri? _selectedBluetooth;

  Future<T> request<T>(
    Future<T> Function(Uri endpoint, LanHttpSession? session) send,
  ) => _requests.synchronized(() async {
    if (_selectedBluetooth == null) {
      final preferred = _selectedWifi ?? await wifi();
      LanIdentityMismatch? identityFailure;
      final rejected = <Uri>{};
      final tried = <Uri>{};
      Future<(T,)?> tryWifi(Uri? endpoint) async {
        if (endpoint == null || rejected.contains(endpoint)) return null;
        tried.add(endpoint);
        try {
          final value = await send(endpoint, null);
          _selectedWifi = endpoint;
          onWifi?.call(endpoint);
          return (value,);
        } on LanHostUnavailable {
          return null;
        } on LanIdentityMismatch catch (error) {
          // DHCP may have reassigned an old address. Each independent route
          // still has to pass the same TLS pin.
          rejected.add(endpoint);
          identityFailure = error;
          return null;
        }
      }

      if (await tryWifi(preferred) case (final value,)) return value;
      if (await tryWifi(pairedWifi == preferred ? null : pairedWifi) case (
        final value,
      )) {
        return value;
      }
      // Discovery may finish after the user grants local network access, so
      // retry even when the host still advertises the same address.
      if (await tryWifi(await rediscover()) case (final value,)) return value;
      if (identityFailure != null && wifiOverBluetooth == null) {
        throw identityFailure!;
      }
      final discovered = await _openBluetooth();
      try {
        if (await tryWifi(
              tried.contains(discovered.wifi) ? null : discovered.wifi,
            )
            case (final value,)) {
          return value;
        }
        _selectedBluetooth = discovered.relay;
      } finally {
        // Close this route's L2CAP stream. Other readers may still be using
        // the platform's shared Bluetooth relay.
        if (_selectedBluetooth == null) _bluetoothSession.close();
      }
    }

    onBluetooth?.call();
    try {
      return await send(_selectedBluetooth!, _bluetoothSession);
    } on Exception catch (error) {
      if (error is LanHostUnavailable ||
          error is LanIdentityMismatch ||
          error is LanAccessRevoked) {
        _bluetoothSession.close();
        _selectedBluetooth = null;
        if (error is LanHostUnavailable) await disconnectBluetooth?.call();
      }
      rethrow;
    }
  });

  Future<({Uri relay, Uri? wifi})> _openBluetooth() async {
    final connect = bluetooth;
    if (connect == null) throw const LanHostUnavailable();
    final relay = await connect();
    try {
      return (
        relay: relay,
        wifi: await wifiOverBluetooth?.call(relay, _bluetoothSession),
      );
    } on Exception catch (error) {
      if (error is LanHostUnavailable ||
          error is LanProtocolError ||
          error is FormatException ||
          error is LanBodyTooLarge) {
        // Older hosts and Macs without a LAN address can still sync over BLE.
        return (relay: relay, wifi: null);
      }
      _bluetoothSession.close();
      rethrow;
    }
  }

  void close() => _bluetoothSession.close();
}

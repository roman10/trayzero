import 'dart:async';

import 'package:synchronized/synchronized.dart';

import 'lan_bluetooth.dart';
import 'lan_sync_client.dart';
import 'lan_sync_protocol.dart';

/// How long known addresses may take before discovery joins the search, so an
/// ordinary sync doesn't start one.
const lanDiscoveryDelay = Duration(milliseconds: 300);

/// Completes when the paired host proves its identity at the address. Must
/// send it nothing else, and stop when `canceled` completes.
typedef LanProbe = Future<void> Function(Uri endpoint, Future<void> canceled);

/// [endpoints] with the first one to pass [probe] moved to the front, for a
/// request that must go to one address at a time (a one-use invitation).
/// Returns once one passes or all have failed, so an address on a network
/// this device isn't on costs no more than the quickest answer. When none
/// passes the order is kept: the request itself may still get through, as
/// while iOS asks for local network access.
Future<List<Uri>> answeringFirst(List<Uri> endpoints, LanProbe probe) async {
  if (endpoints.length < 2) return endpoints;
  final winner = Completer<Uri?>();
  final canceled = Completer<void>();
  var pending = endpoints.length;
  for (final endpoint in endpoints) {
    unawaited(
      probe(endpoint, canceled.future).then(
        (_) {
          if (!winner.isCompleted) winner.complete(endpoint);
        },
        onError: (Object _) {
          if (--pending == 0 && !winner.isCompleted) winner.complete(null);
        },
      ),
    );
  }
  final first = await winner.future;
  canceled.complete();
  return first == null
      ? endpoints
      : [first, ...endpoints.where((it) => it != first)];
}

/// Prefer direct sync. A paired device can use the Bluetooth relay to ask for
/// the Mac's current Wi-Fi address before sending any sync data over BLE.
final class LanRoutes {
  LanRoutes({
    required this.wifi,
    required this.rediscover,
    this.probe,
    this.bluetooth,
    this.wifiOverBluetooth,
    this.wifiProblem,
    required String fingerprint,
    this.onBluetooth,
    this.onWifi,
    this.disconnectBluetooth,
  }) : _bluetoothSession = LanHttpSession(fingerprint);

  /// The addresses the host may have, the most likely one first.
  final Future<Iterable<Uri>> Function() wifi;
  final Future<Uri?> Function() rediscover;

  /// Tries all addresses at once. The request itself only ever goes to one at
  /// a time. Null skips the check and sends it to each address in turn.
  final LanProbe? probe;
  final Future<Uri> Function()? bluetooth;
  final Future<Uri?> Function(Uri, LanHttpSession)? wifiOverBluetooth;

  /// What keeps this device off Wi-Fi. Asked before dialing, so a known cause
  /// replaces connection timeouts, and again (with `dialed`) when nothing
  /// answered.
  final Future<LanWifiProblem?> Function({required bool dialed})? wifiProblem;
  final void Function()? onBluetooth;
  final void Function(Uri)? onWifi;
  final Future<void> Function()? disconnectBluetooth;
  final LanHttpSession _bluetoothSession;
  final _requests = Lock();
  Uri? _selectedWifi;
  Uri? _selectedBluetooth;

  /// Why Bluetooth was chosen, if Wi-Fi couldn't be tried at all.
  LanWifiProblem? _problem;

  Future<T> request<T>(
    Future<T> Function(Uri endpoint, LanHttpSession? session) send,
  ) => _requests.synchronized(() async {
    if (_selectedBluetooth == null) {
      final selected = _selectedWifi;
      final problem = _problem = selected == null
          ? await wifiProblem?.call(dialed: false)
          : null;
      final search = _WifiSearch(probe, rediscover);
      Future<(T,)?> tryWifi(Uri endpoint) async {
        search.tried.add(endpoint);
        try {
          final value = await send(endpoint, null);
          _selectedWifi = endpoint;
          onWifi?.call(endpoint);
          return (value,);
        } on LanHostUnavailable {
          // Another address may still work.
        } on LanIdentityMismatch {
          search.rejected.add(endpoint);
        }
        _selectedWifi = null;
        return null;
      }

      if (problem == null) {
        if (selected != null) {
          if (await tryWifi(selected) case (final value,)) return value;
        }
        search.untried
          ..addAll(await wifi())
          ..remove(selected);
        var endpoint = await search.next();
        while (endpoint != null) {
          if (await tryWifi(endpoint) case (final value,)) return value;
          endpoint = await search.next();
        }
        if (search.rejected.isNotEmpty && wifiOverBluetooth == null) {
          throw const LanIdentityMismatch();
        }
      }
      final ({Uri relay, Uri? wifi}) discovered;
      try {
        discovered = await _openBluetooth(askForWifi: problem == null);
      } on Exception catch (error) {
        if (error is! LanHostUnavailable &&
            error is! LanBluetoothPermission &&
            error is! LanBluetoothOff) {
          rethrow;
        }
        // Wi-Fi is the way in; Bluetooth only stands in for it.
        final cause = problem ?? await wifiProblem?.call(dialed: true);
        if (cause != null) throw cause;
        rethrow;
      }
      try {
        final address = discovered.wifi;
        if (address != null && !search.tried.contains(address)) {
          if (await tryWifi(address) case (final value,)) return value;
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
        if (error is LanHostUnavailable) {
          await disconnectBluetooth?.call();
          if (_problem case final problem?) throw problem;
        }
      }
      rethrow;
    }
  });

  Future<({Uri relay, Uri? wifi})> _openBluetooth({
    required bool askForWifi,
  }) async {
    final connect = bluetooth;
    if (connect == null) throw const LanHostUnavailable();
    final relay = await connect();
    try {
      return (
        relay: relay,
        wifi: askForWifi
            ? await wifiOverBluetooth?.call(relay, _bluetoothSession)
            : null,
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

/// The search for a working Wi-Fi address during one request.
final class _WifiSearch {
  _WifiSearch(this._probe, this._rediscover);

  final LanProbe? _probe;
  final Future<Uri?> Function() _rediscover;

  /// Addresses that haven't failed or been returned by [next].
  final untried = <Uri>{};
  final tried = <Uri>{};

  /// Addresses where another device answered. DHCP may have reassigned them.
  /// Each independent address still has to pass the same TLS pin.
  final rejected = <Uri>{};

  Future<Uri?>? _discovery;
  bool _discovered = false;

  /// The first address to pass the probe, or null when there is none left.
  /// Discovery adds at most one address per search, so this ends.
  Future<Uri?> next() async {
    final winner = Completer<Uri?>();
    final canceled = Completer<void>();
    final probing = <Uri>{};
    var discovering = false;
    late final void Function() settle;

    void start(Uri endpoint) {
      if (rejected.contains(endpoint) || !probing.add(endpoint)) return;
      untried.add(endpoint);
      tried.add(endpoint);
      (_probe?.call(endpoint, canceled.future) ?? Future.value()).then(
        (_) {
          if (!winner.isCompleted) winner.complete(endpoint);
        },
        onError: (Object error) {
          // A canceled probe says nothing about its address.
          if (winner.isCompleted) return;
          if (error is LanIdentityMismatch) rejected.add(endpoint);
          untried.remove(endpoint);
          probing.remove(endpoint);
          settle();
        },
      );
    }

    void discover() {
      if (discovering || _discovered) return;
      discovering = true;
      void finish(Uri? endpoint) {
        if (winner.isCompleted) return;
        _discovered = true;
        // Discovery may finish after the user grants local network access, so
        // probe even an address that just failed.
        if (endpoint != null) start(endpoint);
        settle();
      }

      (_discovery ??= _rediscover()).then(
        finish,
        onError: (Object _) => finish(null),
      );
    }

    settle = () {
      if (probing.isNotEmpty) return;
      _discovered ? winner.complete(null) : discover();
    };

    final headStart = Timer(lanDiscoveryDelay, discover);
    untried.toList().forEach(start);
    // A discovery from before the last address failed is still of use.
    if (_discovery != null) discover();
    settle();
    final endpoint = await winner.future;
    headStart.cancel();
    canceled.complete();
    untried.remove(endpoint);
    return endpoint;
  }
}

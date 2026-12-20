import 'dart:io';
import 'dart:math';

import 'package:cleartray/application/sync/blob_pruner.dart';
import 'package:cleartray/application/sync/device_identity.dart';
import 'package:cleartray/application/sync/housekeeping.dart';
import 'package:cleartray/application/sync/run_sync.dart';
import 'package:cleartray/application/sync/sync_attachments.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/core/secret_store.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/sync/attachment_sync_store.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/sync/lan_pairing_code.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/infrastructure/sync/lan_probe.dart';
import 'package:cleartray/infrastructure/sync/lan_routes.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_locations.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_transport.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/sync_sim.dart';

/// Wi-Fi requests of one sync share kept-alive connections. A TCP proxy in
/// front of the host counts the connections the client opens.
void main() {
  // For the platform channel mock; the sockets stay real.
  TestWidgetsFlutterBinding.ensureInitialized();
  final mockHttp = HttpOverrides.current;
  setUp(() => HttpOverrides.global = _RealHttpOverrides());
  tearDown(() => HttpOverrides.global = mockHttp);
  final ip = InternetAddress.loopbackIPv4;
  final key = SyncKey.generate(Random(1));
  late MemorySyncStorage files;
  late _CountingStorage local;
  late int completions;
  late LanSyncHost host;
  late int port;
  late _CountingProxy proxy;
  late LanPairingCode invitation;
  late LanPairingResult paired;

  LanSyncHost newHost({SecretStore? secrets}) => LanSyncHost(
    storage: local,
    secrets: secrets ?? _hostSecrets,
    hostId: 'phone-test',
    syncKey: () async => key,
    onPeersChanged: () => completions++,
  );

  setUp(() async {
    _hostSecrets = MemorySecretStore();
    files = MemorySyncStorage();
    local = _CountingStorage(files);
    completions = 0;
    host = newHost();
    port = await host.start(address: ip);
    proxy = await _CountingProxy.start(port);
    invitation = await host.invite(
      Uri(scheme: 'https', host: ip.address, port: port),
    );
    paired = await LanSyncClient.pair(invitation, deviceName: 'Phone');
    await local.write('blobs/a', Uint8List.fromList([1]));
    local.requests.clear();
  });

  tearDown(() async {
    await proxy.close();
    await host.close();
  });

  /// Sends every request to the proxy, as the routes do once they have
  /// chosen its address.
  LanSyncStorage throughProxy() {
    final storage = LanSyncStorage(
      route: <T>(send) => send(proxy.endpoint, null),
      fingerprint: invitation.fingerprint,
      credential: () async => paired.credential,
    );
    addTearDown(storage.close);
    return storage;
  }

  test('a sync’s requests share one connection', () async {
    final storage = throughProxy();
    for (var i = 0; i < 5; i++) {
      expect(await storage.list('blobs'), ['a']);
    }
    expect(await storage.read('blobs/a'), [1]);
    await storage.write('blobs/b', Uint8List.fromList([2]));
    await storage.delete('blobs/b');
    await storage.reportSyncCompletion('Phone');
    expect(local.requests, hasLength(8));
    expect(proxy.connections, 1);
  });

  test('reads the credential once', () async {
    var reads = 0;
    final storage = LanSyncStorage(
      route: <T>(send) => send(proxy.endpoint, null),
      fingerprint: invitation.fingerprint,
      credential: () async {
        reads++;
        return paired.credential;
      },
    );
    addTearDown(storage.close);
    await storage.list('blobs');
    await storage.read('blobs/a');
    await storage.list('blobs');
    expect(reads, 1);
  });

  test('a credential replaced during the sync is read again once', () async {
    var current = paired.credential;
    var reads = 0;
    final storage = LanSyncStorage(
      route: <T>(send) => send(proxy.endpoint, null),
      fingerprint: invitation.fingerprint,
      credential: () async {
        reads++;
        return current;
      },
    );
    addTearDown(storage.close);
    expect(await storage.list('blobs'), ['a']);
    // Pairing again replaces the peer the host knows.
    final again = await LanSyncClient.pair(
      await host.invite(Uri(scheme: 'https', host: ip.address, port: port)),
      deviceName: 'Phone',
      replaces: paired.credential,
    );
    current = again.credential;
    expect(await storage.list('blobs'), ['a']);
    expect(reads, 2);

    // With nothing new to read, a refusal stands.
    await host.revoke(again.peerId);
    await expectLater(storage.list('blobs'), throwsA(isA<LanAccessRevoked>()));
    expect(reads, 3);
  });

  test(
    'a device removed meanwhile is refused on the same connection',
    () async {
      final storage = throughProxy();
      expect(await storage.list('blobs'), ['a']);
      await host.revoke(paired.peerId);
      await expectLater(
        storage.list('blobs'),
        throwsA(isA<LanAccessRevoked>()),
      );
      expect(proxy.connections, 1);
      expect(local.requests, ['list blobs']);
    },
  );

  test('a request the host cut short on a kept connection is sent again '
      'on a new one', () async {
    final storage = throughProxy();
    expect(await storage.list('blobs'), ['a']);
    // As if the host closed the idle connection just as the request left.
    proxy.cutOpenConnections();
    await storage.write('blobs/b', Uint8List.fromList([2]));
    expect(await local.read('blobs/b'), [2]);
    expect(proxy.connections, 2);
  });

  test('a host that stopped and started again is reached on a new '
      'connection', () async {
    final storage = throughProxy();
    expect(await storage.list('blobs'), ['a']);
    await host.close();
    host = newHost();
    expect(await host.start(address: ip, port: port), port);
    expect(await storage.list('blobs'), ['a']);
    expect(proxy.connections, 2);
  });

  test('a host that went away falls back as before', () async {
    Uri? discovered;
    final routes = LanRoutes(
      wifi: () async => [proxy.endpoint],
      rediscover: () async => discovered,
      probe: (endpoint, canceled) =>
          probeLanHost(endpoint, invitation.fingerprint, canceled: canceled),
      fingerprint: invitation.fingerprint,
    );
    addTearDown(routes.close);
    final storage = LanSyncStorage(
      route: routes.request,
      fingerprint: invitation.fingerprint,
      credential: () async => paired.credential,
    );
    addTearDown(storage.close);
    expect(await storage.list('blobs'), ['a']);

    // The host moves to another port; its old listener closes.
    final moved = newHost();
    addTearDown(moved.close);
    final newPort = await moved.start(address: ip);
    await host.close();
    await expectLater(
      storage.list('blobs'),
      throwsA(isA<LanHostUnavailable>()),
    );
    discovered = Uri(scheme: 'https', host: ip.address, port: newPort);
    expect(await storage.list('blobs'), ['a']);
  });

  test('a new connection to another certificate is refused before the '
      'credential is sent', () async {
    final storage = throughProxy();
    expect(await storage.list('blobs'), ['a']);
    await host.close();
    final impostorStorage = _CountingStorage(MemorySyncStorage());
    host = LanSyncHost(
      storage: impostorStorage,
      secrets: MemorySecretStore(),
      hostId: 'phone-test',
      syncKey: () async => key,
    );
    expect(await host.start(address: ip, port: port), port);
    await expectLater(
      storage.list('blobs'),
      throwsA(isA<LanIdentityMismatch>()),
    );
    expect(impostorStorage.requests, isEmpty);
    expect(proxy.connections, 2);
  });

  group('a sync that brings no changes', () {
    const channel = MethodChannel('app.cleartray/lan_discovery');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    late SimDevice mac, phone;

    setUp(() async {
      // No Bonjour: the paired address is the proxy's.
      messenger.setMockMethodCallHandler(channel, (_) async => null);
      mac = SimDevice('mac', files);
      final spaceKey = await mac.enable();
      await _addItem(mac, 'from-mac');
      await mac.sync();

      final phoneSecrets = MemorySecretStore();
      final folder = await Directory.systemTemp.createTemp('lan_session');
      final locations = LanSyncLocations(
        folders: MemorySyncLocations({}),
        secrets: phoneSecrets,
        appDirectory: () async => folder,
        preferredPort: 0,
      );
      final location = LanClientLocation(
        hostId: 'phone-test',
        peerId: paired.peerId,
        fingerprint: invitation.fingerprint,
        endpoint: proxy.endpoint,
      );
      await locations.rememberPeer(location, paired.credential);
      phone = SimDevice('phone', MemorySyncStorage(), syncLocations: locations);
      await phone.joinSyncSpace(
        location,
        spaceKey,
        deviceName: 'phone',
        mode: simMerge,
      );
      await _addItem(phone, 'from-phone');
      await _runSync(phone)();
      await mac.sync();
      await _runSync(phone)();
      local.requests.clear();
      proxy.connections = 0;
      completions = 0;
    });

    tearDown(() async {
      messenger.setMockMethodCallHandler(channel, null);
      await phone.close();
      await mac.close();
    });

    test('makes few requests, on one connection besides the probe', () async {
      final run = _runSync(phone);
      // The first sync after launch also keeps house.
      await run();
      final everySync = [
        'read space.json', // Opening the space checks the key.
        'list devices/phone', // No other copy of this device writes here:
        'read devices/phone/log-0000000001.tzlog', // its last segment.
        'list devices', // The others,
        'read devices/mac/device.tzdev', // their records,
        'read devices/phone/device.tzdev', // and this device's own.
        'list devices/mac', // New segments of the others: none.
        // Nothing to upload, so no `list blobs`; the record is unchanged.
      ];
      expect(local.requests, [
        ...everySync,
        'list devices/phone', // Housekeeping: this device's snapshots,
        'list blobs', // blobs nothing names any more,
        'list devices/phone', // and its segments to remove.
      ]);
      expect(completions, 1); // The host is told it finished.
      // The probe's bare TLS handshake, then one connection for it all.
      expect(proxy.connections, 2);

      local.requests.clear();
      proxy.connections = 0;
      await run();
      expect(local.requests, everySync);
      expect(completions, 2);
      expect(proxy.connections, 2);
    });
  });
}

Future<void> _addItem(SimDevice device, String id) =>
    ItemRepository(device.db, device.clock).upsert(
      Item(
        id: id,
        title: id,
        status: ItemStatus.nextAction,
        createdAt: device.clock.now(),
        updatedAt: device.clock.now(),
      ),
    );

/// The app's sync for [device]: housekeeping at its first run, then hourly.
RunSync _runSync(SimDevice device) => RunSync(
  store: device.store,
  spaces: device.spaces,
  identity: DeviceIdentity(store: device.store, ids: FixedIdGenerator([])),
  effects: device.effects,
  attachments: SyncAttachments(
    store: AttachmentSyncStore(device.db),
    files: device.attachmentFiles,
  ),
  starter: device.starter,
  housekeeping: SyncHousekeeping(
    store: device.store,
    clock: device.clock,
    blobs: BlobPruner(
      store: AttachmentSyncStore(device.db),
      clock: device.clock,
    ),
  ),
  clock: device.clock,
  platform: 'test',
);

late MemorySecretStore _hostSecrets;

final class _RealHttpOverrides extends HttpOverrides {}

/// The host's storage, recording each request that reached it.
final class _CountingStorage implements SyncStorage {
  _CountingStorage(this._files);

  final MemorySyncStorage _files;
  final requests = <String>[];

  @override
  Future<List<String>> list(String folder) {
    requests.add('list $folder');
    return _files.list(folder);
  }

  @override
  Future<Uint8List?> read(String path) {
    requests.add('read $path');
    return _files.read(path);
  }

  @override
  Future<void> write(String path, Uint8List bytes) {
    requests.add('write $path');
    return _files.write(path, bytes);
  }

  @override
  Future<void> delete(String path) {
    requests.add('delete $path');
    return _files.delete(path);
  }
}

/// Forwards TCP connections to the host and counts them.
final class _CountingProxy {
  _CountingProxy._(this._server, this._target) {
    _server.listen(_forward);
  }

  static Future<_CountingProxy> start(int target) async => _CountingProxy._(
    await ServerSocket.bind(InternetAddress.loopbackIPv4, 0),
    target,
  );

  final ServerSocket _server;
  final int _target;
  final _open = <Socket>{};
  var _cut = <Socket>{};
  int connections = 0;

  Uri get endpoint => Uri(
    scheme: 'https',
    host: InternetAddress.loopbackIPv4.address,
    port: _server.port,
  );

  /// The connections open now are closed when the client next sends on
  /// them, before the host sees what it sent.
  void cutOpenConnections() => _cut = {..._open};

  Future<void> _forward(Socket client) async {
    connections++;
    _open.add(client);
    final Socket upstream;
    try {
      upstream = await Socket.connect(InternetAddress.loopbackIPv4, _target);
    } on SocketException {
      client.destroy();
      return;
    }
    void end() {
      _open.remove(client);
      client.destroy();
      upstream.destroy();
    }

    client.listen(
      (data) {
        if (_cut.remove(client)) return end();
        upstream.add(data);
      },
      onDone: end,
      onError: (Object _) => end(),
    );
    upstream.listen(client.add, onDone: end, onError: (Object _) => end());
  }

  Future<void> close() async {
    for (final socket in _open.toList()) {
      socket.destroy();
    }
    await _server.close();
  }
}

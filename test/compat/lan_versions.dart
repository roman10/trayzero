import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cleartray/core/secret_store.dart';
import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/domain/sync/lan_pairing_code.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_transport.dart';
import 'package:flutter_test/flutter_test.dart';

/// One side of a Wi-Fi sync between two versions of Trayzero.
///
/// `tool/test_lan_sync_versions.sh` runs this file in a released version's
/// source and in the current one at the same time. The two meet over real
/// TLS on loopback and pass each other codes through files in LAN_DIR. It
/// may only use what both versions have. Not named `_test.dart`, so the
/// normal suite leaves it alone.
final _me = Platform.environment['LAN_VERSION']!;
final _root = Directory(Platform.environment['LAN_DIR']!);

/// More than one upload chunk (64 KiB), with every byte value.
final _large = Uint8List.fromList(List.generate(200000, (i) => i % 256));
final _key = SyncKey(Uint8List.fromList(List.generate(32, (i) => 255 - i)));

typedef _Saved = ({Map<String, String> secrets, String credential});

void main() {
  const limit = Timeout(Duration(minutes: 4));

  for (final (host, client) in [('old', 'new'), ('new', 'old')]) {
    final meeting = _Meeting('pair-$host-host-$client-client');
    if (_me == host) {
      test('$host host pairs and syncs $client client', () async {
        await _serve(meeting, MemorySecretStore());
      }, timeout: limit);
    }
    if (_me == client) {
      test('$client client pairs and syncs with $host host', () async {
        await _visit(meeting);
      }, timeout: limit);
    }
  }

  // A device that was paired on one version and carries on with another.
  test('$_me version saves a pairing', () async {
    final secrets = MemorySecretStore();
    final host = _host(MemorySyncStorage(), secrets);
    final code = await _invite(host);
    final paired = await LanSyncClient.pair(code, deviceName: 'Saved phone');
    await host.close();
    await _Meeting(
      'saved',
    ).write(_me, {'secrets': secrets.values, 'credential': paired.credential});
  }, timeout: limit);

  for (final (saver, host, client) in [
    ('old', 'new', 'old'),
    ('old', 'new', 'new'),
    ('old', 'old', 'new'),
    ('new', 'old', 'old'),
  ]) {
    final meeting = _Meeting('saved-by-$saver-$host-host-$client-client');
    test('a pairing saved by $saver works with $host host, $client client '
        '($_me side)', () async {
      if (_me != host && _me != client) return;
      final json = await _Meeting('saved').read(saver);
      final _Saved saved = (
        secrets: (json['secrets']! as Map).cast<String, String>(),
        credential: json['credential']! as String,
      );
      await Future.wait([
        if (_me == host)
          _serve(meeting, MemorySecretStore()..values.addAll(saved.secrets)),
        if (_me == client) _visit(meeting, credential: saved.credential),
      ]);
    }, timeout: limit);
  }
}

LanSyncHost _host(SyncStorage storage, SecretStore secrets) => LanSyncHost(
  storage: storage,
  secrets: secrets,
  hostId: 'versions-mac',
  syncKey: () async => _key,
  hostName: () async => 'Versions Mac',
);

Future<LanPairingCode> _invite(LanSyncHost host) async {
  final ip = InternetAddress.loopbackIPv4;
  final port = await host.start(address: ip);
  return host.invite(Uri(scheme: 'https', host: ip.address, port: port));
}

Future<void> _serve(_Meeting meeting, SecretStore secrets) async {
  final files = MemorySyncStorage();
  await files.write('space.json', Uint8List.fromList([1, 2, 3]));
  await files.write('blobs/large', _large);
  await files.write('blobs/old', Uint8List.fromList([9]));
  final host = _host(files, secrets);
  try {
    final code = await _invite(host);
    await meeting.write('invited', {'code': code.encode()});
    await meeting.read('synced');
    expect(await files.read('devices/phone/log-1.tzlog'), _large);
    expect(await files.read('blobs/old'), isNull);
    final peer = (await host.peers()).single;
    expect(peer.name, 'Phone after sync');
    expect(peer.lastCompletedAt, isNotNull);
    await meeting.write('checked', {});
    await meeting.read('left');
    expect(await host.peers(), isEmpty);
  } finally {
    await host.close();
  }
}

Future<void> _visit(_Meeting meeting, {String? credential}) async {
  final invited = await meeting.read('invited');
  final code = LanPairingCode.fromQr(invited['code']! as String);
  if (credential == null) {
    // Newer versions send the credential they had before. 1.0.12 has no
    // such parameter, and its host must ignore the field.
    const pair = LanSyncClient.pair as Function;
    final paired =
        await (Function.apply(
              pair,
              [code],
              {
                #deviceName: 'Phone',
                if (_me == 'new') #replaces: '${'A' * 22}.${'B' * 43}',
              },
            )
            as Future<LanPairingResult>);
    expect(paired.syncKey, _key);
    expect(paired.hostName, 'Versions Mac');
    credential = paired.credential;
  }
  final storage = LanSyncStorage(
    fingerprint: code.fingerprint,
    credential: () async => credential,
    route: <T>(send) => send(code.endpoint!, null),
  );
  expect(await storage.read('space.json'), [1, 2, 3]);
  expect(await storage.list('blobs'), unorderedEquals(['large', 'old']));
  expect(await storage.read('blobs/large'), _large);
  expect(await storage.read('blobs/missing'), isNull);
  await storage.write('devices/phone/log-1.tzlog', _large);
  await storage.delete('blobs/old');
  await storage.delete('blobs/old');
  await storage.reportSyncCompletion('Phone after sync');
  await meeting.write('synced', {});
  await meeting.read('checked');
  await LanSyncClient.revokeSelf(
    endpoint: code.endpoint!,
    fingerprint: code.fingerprint,
    credential: credential,
  );
  await expectLater(storage.list('blobs'), throwsA(isA<LanAccessRevoked>()));
  await meeting.write('left', {});
}

/// Messages between the two processes, one file each.
final class _Meeting {
  _Meeting(this.name);

  final String name;

  File _file(String step) => File('${_root.path}/$name.$step.json');

  Future<void> write(String step, Map<String, Object?> message) async {
    final suffix = Random().nextInt(1 << 32);
    final pending = File('${_file(step).path}.$suffix');
    await pending.writeAsString(jsonEncode(message), flush: true);
    await pending.rename(_file(step).path);
  }

  Future<Map<String, Object?>> read(String step) async {
    final file = _file(step);
    final waited = Stopwatch()..start();
    while (!await file.exists()) {
      if (waited.elapsed > const Duration(minutes: 3)) {
        throw StateError('$name: the other version never reached "$step"');
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    return jsonDecode(await file.readAsString()) as Map<String, Object?>;
  }
}

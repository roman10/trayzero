import 'dart:io';

import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/infrastructure/sync/channel_sync_storage.dart';
import 'package:cleartray/infrastructure/sync/io_sync_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('IoSyncStorage', () {
    late Directory root;
    late IoSyncStorage storage;
    setUp(() {
      root = Directory.systemTemp.createTempSync('sync-storage');
      storage = IoSyncStorage(() async => root);
    });
    tearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });

    test('writes, replaces, reads, lists and deletes', () async {
      expect(await storage.list(''), isEmpty);
      expect(await storage.read('devices/a/device.tzdev'), isNull);

      await storage.write('devices/a/device.tzdev', Uint8List.fromList([1]));
      await storage.write('devices/a/device.tzdev', Uint8List.fromList([2]));
      await storage.write('space.json', Uint8List.fromList([3]));

      expect(await storage.read('devices/a/device.tzdev'), [2]);
      expect(await storage.list(''), ['devices', 'space.json']);
      expect(await storage.list('devices/a'), ['device.tzdev']);
      expect(await storage.list('devices/b'), isEmpty);
      // No temporary file is left behind.
      expect(
        Directory('${root.path}/devices/a').listSync().map((e) => e.path),
        hasLength(1),
      );

      await storage.delete('space.json');
      await storage.delete('space.json');
      expect(await storage.read('space.json'), isNull);
    });

    test('hides other tools\' hidden files', () async {
      File('${root.path}/.syncthing.space.json.tmp').writeAsStringSync('x');
      await storage.write('space.json', Uint8List(1));
      expect(await storage.list(''), ['space.json']);
    });

    test('never leaves the chosen folder', () async {
      for (final bad in ['../x', '/etc/passwd', 'a//b', '.hidden', 'a/./b']) {
        await expectLater(storage.read(bad), throwsArgumentError, reason: bad);
      }
    });

    test('a missing folder is unavailable, and found again later', () async {
      root.deleteSync(recursive: true);
      await expectLater(
        storage.list(''),
        throwsA(isA<SyncLocationUnavailable>()),
      );
      root.createSync();
      expect(await storage.list(''), isEmpty);
    });
  });

  group('ChannelSyncStorage', () {
    const channel = MethodChannel('test/sync_folder');
    final calls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    tearDown(() {
      calls.clear();
      messenger.setMockMethodCallHandler(channel, null);
    });

    test('passes the grant handle and sorts listings', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return call.method == 'list' ? ['b', 'a'] : null;
      });
      final storage = ChannelSyncStorage('grant', channel: channel);
      expect(await storage.list('devices'), ['a', 'b']);
      expect(await storage.read('space.json'), isNull);
      expect(calls.map((c) => c.arguments), [
        {'handle': 'grant', 'folder': 'devices'},
        {'handle': 'grant', 'path': 'space.json'},
      ]);
    });

    test('lost access becomes SyncLocationUnavailable', () async {
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => throw PlatformException(code: 'unavailable'),
      );
      await expectLater(
        ChannelSyncStorage('grant', channel: channel).read('space.json'),
        throwsA(isA<SyncLocationUnavailable>()),
      );
    });
  });

  test('a location round-trips through its stored form', () {
    const location = FolderLocation(handle: 'content://tree/x', label: 'Sync');
    final read = SyncLocation.decode(location.encode());
    expect(read, isA<FolderLocation>());
    expect((read as FolderLocation).handle, location.handle);
    expect(read.label, 'Sync');
    expect(() => SyncLocation.decode('{"kind":"ftp"}'), throwsFormatException);
  });
}

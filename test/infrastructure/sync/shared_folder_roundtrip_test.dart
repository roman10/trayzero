import 'dart:convert';
import 'dart:io';

import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/infrastructure/sync/io_sync_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/sync_sim.dart';

void main() {
  test('two devices exchange encrypted items through a real folder', () async {
    final root = await Directory.systemTemp.createTemp('trayzero-folder-');
    addTearDown(() => root.delete(recursive: true));

    SimDevice device(String name) {
      final locations = MemorySyncLocations({
        SimDevice.location.handle: IoSyncStorage(() async => root),
      });
      final device = SimDevice(
        name,
        MemorySyncStorage(),
        syncLocations: locations,
      );
      addTearDown(device.close);
      return device;
    }

    final desktop = device('desktop');
    final phone = device('phone');
    final key = await desktop.enable();
    final a = ItemRepository(desktop.db, desktop.clock);
    final b = ItemRepository(phone.db, phone.clock);
    final now = DateTime.utc(2026, 12, 14);
    Item create(String id) => Item(
      id: id,
      title: 'Roundtrip private task $id',
      status: ItemStatus.inbox,
      createdAt: now,
      updatedAt: now,
    );
    await a.upsert(create('one'));
    await desktop.sync();
    await phone.enable(key: key);
    await phone.sync();
    expect((await b.getById('one'))?.title, create('one').title);
    await b.upsert(create('two'));
    await phone.sync();
    await desktop.sync();
    expect((await a.getById('two'))?.title, create('two').title);
    expect(await desktop.syncedContent(), await phone.syncedContent());
    await for (final file
        in root.list(recursive: true).where((e) => e is File)) {
      final contents = latin1.decode(await (file as File).readAsBytes());
      expect(contents, isNot(contains('Roundtrip private task')));
      expect(file.path, isNot(endsWith('.partial')));
    }
  });
}

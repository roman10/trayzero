import 'dart:convert';
import 'dart:typed_data';

import 'package:cleartray/application/sync/blob_pruner.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/sync/attachment_sync_store.dart';
import 'package:cleartray/data/sync/sync_space.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cleartray/core/clock.dart';
import '../support/sync_sim.dart';

void main() {
  late SimSpace sim;
  late SyncSpace space;
  late AppDatabase db;
  late FakeClock clock;
  late BlobPruner pruner;

  final bytes = Uint8List.fromList(utf8.encode('a photo'));
  final hash = sha256.convert(bytes).toString();

  setUp(() async {
    sim = SimSpace();
    await sim.device('a'); // Makes the space, and its key.
    space = await SyncSpace.open(sim.storage, sim.key!);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = FakeClock(DateTime.utc(2026, 12, 6, 9));
    pruner = BlobPruner(store: AttachmentSyncStore(db), clock: clock);
    await db.customStatement(
      'INSERT INTO items (id, title, status, created_at, updated_at) '
      "VALUES ('i1', 'Plan', 'inbox', 0, 0)",
    );
    await space.putBlob(hash, bytes);
  });
  tearDown(() async {
    await db.close();
    await sim.close();
  });

  Future<void> reference() => db.customStatement(
    'INSERT INTO attachments (id, item_id, kind, path, created_at, '
    "content_hash) VALUES ('x1', 'i1', 'image', '', 0, '$hash')",
  );
  Future<void> unreference() =>
      db.customStatement("DELETE FROM attachments WHERE id = 'x1'");
  Future<int> blobs() async => (await space.blobNames()).length;
  Future<int> run({bool readEverything = true}) =>
      pruner(space, readEverything: readEverything);

  test('foreign files in blobs/ are neither listed nor removed', () async {
    sim.storage.files['blobs/photo (1).bin'] = Uint8List.fromList([1]);
    sim.storage.files['blobs/${space.blobName(hash)}.sync-conflict-1-AB'] =
        Uint8List.fromList([2]);
    await run();
    clock.advance(BlobPruner.defaultGrace);
    expect(await run(), 1, reason: 'only our own unused blob');
    expect(sim.storage.files.keys, contains('blobs/photo (1).bin'));
    expect(
      sim.storage.files.keys,
      contains('blobs/${space.blobName(hash)}.sync-conflict-1-AB'),
    );
  });

  test('a blob nothing names goes only after the grace period', () async {
    expect(await run(), 0);
    expect(await blobs(), 1, reason: 'first seen unused');
    clock.advance(BlobPruner.defaultGrace - const Duration(minutes: 1));
    expect(await run(), 0);
    expect(await blobs(), 1);
    clock.advance(const Duration(minutes: 1));
    expect(await run(), 1);
    expect(await blobs(), 0);
  });

  test('the first sighting persists across runs of a new pruner', () async {
    await run();
    clock.advance(BlobPruner.defaultGrace);
    final later = BlobPruner(store: AttachmentSyncStore(db), clock: clock);
    expect(await later(space, readEverything: true), 1);
  });

  test('a blob an attachment names stays however long it waits', () async {
    await reference();
    for (var i = 0; i < 3; i++) {
      clock.advance(BlobPruner.defaultGrace);
      expect(await run(), 0);
    }
    expect(await blobs(), 1);
  });

  test('nothing goes unless everything was read, whatever the time', () async {
    await run();
    clock.advance(BlobPruner.defaultGrace * 2);
    expect(await run(readEverything: false), 0);
    expect(await blobs(), 1);
    // Judged again: it has been unused for the whole period.
    expect(await run(), 1);
  });

  test('the grace period finishes though some runs could not judge', () async {
    await run(); // Day 0: first seen unused.
    for (var day = 1; day < 14; day++) {
      clock.advance(const Duration(days: 1));
      expect(await run(readEverything: day.isEven), 0);
    }
    expect(await blobs(), 1);
    clock.advance(const Duration(days: 1));
    expect(await run(), 1);
  });

  test('a blob named at a run that could not judge starts over', () async {
    await run();
    clock.advance(const Duration(days: 13));
    await reference();
    expect(await run(readEverything: false), 0); // Seen named on day 13.
    await unreference();
    clock.advance(const Duration(days: 1));
    expect(await run(), 0, reason: 'seen unused again only now');
    expect(await blobs(), 1);
    clock.advance(BlobPruner.defaultGrace);
    expect(await run(), 1);
  });

  test('a blob named again, then unused again, gets the whole grace', () async {
    await run();
    clock.advance(BlobPruner.defaultGrace - const Duration(days: 1));
    await reference();
    expect(await run(), 0);
    await unreference();
    clock.advance(const Duration(days: 2));
    expect(await run(readEverything: false), 0);
    expect(await run(), 0, reason: 'seen unused again only now');
    expect(await blobs(), 1);
    clock.advance(BlobPruner.defaultGrace);
    expect(await run(), 1);
  });

  test('a change this version cannot apply yet keeps every blob', () async {
    await db.customStatement("INSERT INTO sync_parked (payload) VALUES ('{}')");
    await run();
    clock.advance(BlobPruner.defaultGrace * 2);
    expect(await run(), 0);
    expect(await blobs(), 1);
  });
}

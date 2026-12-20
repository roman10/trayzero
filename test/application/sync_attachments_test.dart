import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cleartray/application/sync/sync_attachments.dart';
import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/sync/attachment_sync_store.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_protocol.dart';
import 'package:cleartray/data/sync/sync_space.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../support/sync_sim.dart';

void main() {
  late SimSpace space;
  setUp(() => space = SimSpace());
  tearDown(() => space.close());

  final day = DateTime.utc(2026, 12, 6, 9);
  final photo = Uint8List.fromList(utf8.encode('a photo of the whiteboard'));

  Future<void> addItem(SimDevice d, String id) =>
      ItemRepository(d.db, d.clock).upsert(
        Item(
          id: id,
          title: 'Plan',
          status: ItemStatus.nextAction,
          createdAt: day,
          updatedAt: day,
        ),
      );

  /// Attaches [bytes] the way the app does: the file, then the row.
  Future<void> attach(
    SimDevice d,
    String id,
    String itemId,
    Uint8List bytes, {
    String ext = '.jpg',
  }) async {
    final path = p.join('attachments', itemId, '$id$ext');
    final file = File(p.join(d.dataDir.path, path));
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes);
    await d.db.customStatement(
      'INSERT INTO attachments (id, item_id, kind, path, created_at) '
      "VALUES ('$id', '$itemId', 'image', '$path', 0)",
    );
  }

  Future<String> pathOf(SimDevice d, String id) async =>
      (await d.db
              .customSelect(
                'SELECT path FROM attachments WHERE id = ?',
                variables: [Variable.withString(id)],
              )
              .getSingle())
          .read<String>('path');

  Future<Uint8List?> fileOf(SimDevice d, String id) async {
    final path = await pathOf(d, id);
    if (path.isEmpty) return null;
    final file = File(p.join(d.dataDir.path, path));
    return file.existsSync() ? file.readAsBytes() : null;
  }

  Iterable<String> blobs() =>
      space.storage.files.keys.where((k) => k.startsWith('blobs/'));

  test('lists the blobs only when it holds a file to upload', () async {
    final a = await space.device('a');
    final storage = _ListingRecorder(space.storage);
    final opened = await SyncSpace.open(storage, space.key!);
    final attachments = SyncAttachments(
      store: AttachmentSyncStore(a.db),
      files: a.attachmentFiles,
    );
    expect(await attachments.upload(opened), 0);
    expect(storage.listed, isEmpty);

    await addItem(a, 'i1');
    await attach(a, 'x1', 'i1', photo);
    await attachments.hashNew();
    expect(await attachments.upload(opened), 1);
    expect(storage.listed, ['blobs']);
  });

  test('a file attached on one device reaches the others', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    await addItem(a, 'i1');
    await attach(a, 'x1', 'i1', photo);
    await space.settle();

    expect(await fileOf(b, 'x1'), photo);
    final hash = sha256.convert(photo).toString();
    expect(await pathOf(b, 'x1'), p.join('attachments', 'synced', '$hash.jpg'));
    // The folder shows neither the content nor its plain hash.
    expect(blobs().single, isNot(contains(hash)));
    expect(
      utf8.decode(space.storage.files[blobs().single]!, allowMalformed: true),
      isNot(contains('whiteboard')),
    );
  });

  test('equal files are stored once', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    await addItem(a, 'i1');
    await attach(a, 'x1', 'i1', photo);
    await attach(a, 'x2', 'i1', photo, ext: '.png');
    await space.settle();
    expect(blobs(), hasLength(1));
    expect(await fileOf(b, 'x1'), photo);
    expect(await fileOf(b, 'x2'), photo);
  });

  test('a file still on its way is fetched at a later sync', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    await addItem(a, 'i1');
    await attach(a, 'x1', 'i1', photo);
    await a.sync();
    final blob = blobs().single;
    final bytes = space.storage.files.remove(blob)!;

    final result = (await b.sync())!;
    expect(result.filesMissing, 1);
    expect(await fileOf(b, 'x1'), isNull);

    space.storage.files[blob] = bytes;
    expect((await b.sync())!.filesMissing, 0);
    expect(await fileOf(b, 'x1'), photo);
  });

  test('a blob that does not open is not stored', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    await addItem(a, 'i1');
    await attach(a, 'x1', 'i1', photo);
    await a.sync();
    space.storage.files[blobs().single]![40] ^= 1;
    final result = (await b.sync())!;
    expect(result.filesMissing, 1);
    expect(await fileOf(b, 'x1'), isNull);
  });

  test('files go when another device removes them', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    await addItem(a, 'i1');
    await addItem(a, 'i2');
    await attach(a, 'x1', 'i1', photo);
    await attach(a, 'x2', 'i2', Uint8List.fromList([1, 2, 3]));
    await space.settle();
    final first = p.join(b.dataDir.path, await pathOf(b, 'x1'));
    final second = p.join(b.dataDir.path, await pathOf(b, 'x2'));
    expect(File(first).existsSync(), isTrue);

    await a.db.customStatement("DELETE FROM attachments WHERE id = 'x1'");
    await a.db.customStatement("DELETE FROM items WHERE id = 'i2'");
    await space.settle();
    expect(File(first).existsSync(), isFalse);
    expect(File(second).existsSync(), isFalse); // Its item went.
    expect(
      await b.db.customSelect('SELECT * FROM attachment_file_removals').get(),
      isEmpty,
    );
  });

  test('a file another attachment still uses stays', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    await addItem(a, 'i1');
    await attach(a, 'x1', 'i1', photo);
    await attach(a, 'x2', 'i1', photo);
    await space.settle();
    await a.db.customStatement("DELETE FROM attachments WHERE id = 'x1'");
    await space.settle();
    expect(await fileOf(b, 'x2'), photo);
  });

  test(
    'a damaged blob is written again by a device that has the file',
    () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await addItem(a, 'i1');
      await attach(a, 'x1', 'i1', photo);
      await a.sync();
      space.storage.files[blobs().single]![40] ^= 1;
      expect((await b.sync())!.filesMissing, 1);
      expect(blobs(), isEmpty); // Removed, so it is written again.

      await a.sync();
      expect((await b.sync())!.filesMissing, 0);
      expect(await fileOf(b, 'x1'), photo);
    },
  );

  test('new content under the same attachment replaces the old file', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    await addItem(a, 'i1');
    await attach(a, 'x1', 'i1', photo);
    await space.settle();
    final oldPath = p.join(b.dataDir.path, await pathOf(b, 'x1'));

    // A restore on a writes a new file for the same attachment.
    final other = Uint8List.fromList(utf8.encode('the other whiteboard'));
    final path = await pathOf(a, 'x1');
    await File(p.join(a.dataDir.path, path)).writeAsBytes(other);
    await a.db.customStatement(
      'UPDATE attachments SET content_hash = NULL, local_hash = NULL '
      "WHERE id = 'x1'",
    );
    await space.settle();

    expect(await fileOf(b, 'x1'), other);
    expect(File(oldPath).existsSync(), isFalse);
  });

  test('the path a device stores a file at is not sent to others', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    await addItem(a, 'i1');
    await attach(a, 'x1', 'i1', photo);
    await space.settle();
    expect(await b.store.hasLocalChanges(), isFalse);
    expect(await pathOf(a, 'x1'), p.join('attachments', 'i1', 'x1.jpg'));
  });

  group('unused blobs', () {
    Future<void> settleAfter(Duration wait) async {
      for (final d in space.devices) {
        d.clock.advance(wait);
      }
      await space.settle();
    }

    test('go once nothing names them and a grace period has passed', () async {
      final a = await space.device('a');
      await space.device('b');
      await addItem(a, 'i1');
      await attach(a, 'x1', 'i1', photo);
      await space.settle();
      expect(blobs(), hasLength(1));

      await a.db.customStatement("DELETE FROM attachments WHERE id = 'x1'");
      await space.settle();
      expect(blobs(), hasLength(1), reason: 'seen unused only just now');
      await settleAfter(const Duration(days: 7));
      expect(blobs(), hasLength(1), reason: 'inside the grace period');
      await settleAfter(const Duration(days: 8));
      expect(blobs(), isEmpty);
    });

    test('stay while any attachment still names them', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await addItem(a, 'i1');
      await attach(a, 'x1', 'i1', photo);
      await attach(a, 'x2', 'i1', photo, ext: '.png'); // Same content.
      await space.settle();
      expect(blobs(), hasLength(1));

      await a.db.customStatement("DELETE FROM attachments WHERE id = 'x1'");
      await settleAfter(const Duration(days: 30));
      await settleAfter(const Duration(days: 30));
      expect(blobs(), hasLength(1));
      expect(await fileOf(b, 'x2'), photo);
    });

    test('stay until a device that has not read the change has', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await addItem(a, 'i1');
      await attach(a, 'x1', 'i1', photo);
      await space.settle();
      // b attaches the same file; its row has not reached a yet.
      await attach(b, 'x2', 'i1', photo);

      await a.db.customStatement("DELETE FROM attachments WHERE id = 'x1'");
      await a.sync();
      await settleAfter(const Duration(days: 30));
      // b's row, once it reaches a, keeps the blob.
      await space.settle();
      expect(blobs(), hasLength(1));
    });
  });

  group('a failing file', () {
    final other = Uint8List.fromList(utf8.encode('a second photo'));
    String hashOf(Uint8List b) => sha256.convert(b).toString();

    late _FlakyStorage flaky;
    setUp(() {
      flaky = _FlakyStorage();
      space = SimSpace(storage: flaky);
    });

    Future<String> blobFor(SimDevice a, Uint8List bytes) async {
      final opened = await SyncSpace.open(flaky, space.key!);
      return 'blobs/${opened.blobName(hashOf(bytes))}';
    }

    test('does not stop the other uploads, and goes up next sync', () async {
      final a = await space.device('a');
      await addItem(a, 'i1');
      await attach(a, 'x1', 'i1', photo);
      await attach(a, 'x2', 'i1', other);
      flaky.failing = {await blobFor(a, photo)};

      final first = (await a.sync())!;
      expect(first.filesFailed, isTrue);
      expect(blobs(), [await blobFor(a, other)]);

      flaky.failing = {};
      expect((await a.sync())!.filesFailed, isFalse);
      expect(blobs(), hasLength(2));
    });

    test('does not stop the other downloads, and arrives next sync', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await addItem(a, 'i1');
      await attach(a, 'x1', 'i1', photo);
      await attach(a, 'x2', 'i1', other);
      await a.sync();
      flaky.failingReads = {await blobFor(a, photo)};

      expect((await b.sync())!.filesFailed, isTrue);
      expect(await fileOf(b, 'x2'), other);
      expect(await fileOf(b, 'x1'), isNull);

      flaky.failingReads = {};
      expect((await b.sync())!.filesFailed, isFalse);
      expect(await fileOf(b, 'x1'), photo);
    });

    test('is not retried when the whole location is gone', () async {
      final a = await space.device('a');
      await addItem(a, 'i1');
      await attach(a, 'x1', 'i1', photo);
      await attach(a, 'x2', 'i1', other);
      flaky.goneOnBlobWrite = true;

      final result = (await a.sync())!;
      expect(result.filesFailed, isTrue);
      expect(flaky.blobWrites, 1, reason: 'stopped at the first file');
    });
  });
}

/// Memory storage with chosen files that fail, or a location that goes away.
class _FlakyStorage extends MemorySyncStorage {
  Set<String> failing = {};
  Set<String> failingReads = {};
  bool goneOnBlobWrite = false;
  int blobWrites = 0;

  @override
  Future<void> write(String path, Uint8List bytes) {
    if (path.startsWith('blobs/')) {
      blobWrites++;
      if (goneOnBlobWrite) throw const LanHostUnavailable();
    }
    if (failing.contains(path)) throw StateError('disk full');
    return super.write(path, bytes);
  }

  @override
  Future<Uint8List?> read(String path) {
    if (failingReads.contains(path)) throw StateError('read failed');
    return super.read(path);
  }
}

/// [storage], noting each folder listed.
final class _ListingRecorder implements SyncStorage {
  _ListingRecorder(this._storage);

  final SyncStorage _storage;
  final listed = <String>[];

  @override
  Future<List<String>> list(String folder) {
    listed.add(folder);
    return _storage.list(folder);
  }

  @override
  Future<Uint8List?> read(String path) => _storage.read(path);

  @override
  Future<void> write(String path, Uint8List bytes) =>
      _storage.write(path, bytes);

  @override
  Future<void> delete(String path) => _storage.delete(path);
}

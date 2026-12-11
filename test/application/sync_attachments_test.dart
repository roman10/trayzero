import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cleartray/data/repositories/item_repository.dart';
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
}

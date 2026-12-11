import 'package:cleartray/domain/sync/hlc.dart';
import 'package:cleartray/domain/sync/sync_device.dart';
import 'package:cleartray/domain/sync/sync_op.dart';
import 'package:cleartray/domain/sync/sync_problem.dart';
import 'package:cleartray/domain/sync/sync_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SyncSnapshot snapshot() => SyncSnapshot(
    device: 'a',
    n: 2,
    covers: {'a': 5, 'b': 3},
    clocks: {'b': const Hlc(10, 1, 'b')},
    ops: [
      SyncOp(
        table: 'items',
        rowId: 'i1',
        hlc: const Hlc(4, 0, 'b'),
        kind: SyncOpKind.insert,
        fields: {'id': 'i1', 'title': 'x'},
      ),
      SyncOp(
        table: 'items',
        rowId: 'i2',
        hlc: const Hlc(5, 0, 'a'),
        kind: SyncOpKind.delete,
      ),
    ],
  );

  test('round-trips through its encoding, ops from every device included', () {
    final decoded = SyncSnapshot.decode(snapshot().encode());
    expect(decoded.encode(), snapshot().encode());
    expect(decoded.covers, {'a': 5, 'b': 3});
    expect(decoded.clocks['b'], const Hlc(10, 1, 'b'));
    expect(decoded.info.n, 2);
  });

  test('refuses a newer format and anything malformed', () {
    expect(
      () => SyncSnapshot.decode(
        '{"format":2,"device":"a","n":1,"covers":{},"clocks":{},"ops":[]}',
      ),
      throwsA(isA<NewerSyncFormat>()),
    );
    for (final bad in [
      '[]',
      '{"format":1,"device":"a","n":0,"covers":{},"clocks":{},"ops":[]}',
      '{"format":1,"device":"a","n":1,"covers":{"b":"x"},"clocks":{},"ops":[]}',
      '{"format":1,"device":"a","n":1,"covers":{},"clocks":{"b":"x"},"ops":[]}',
      '{"format":1,"device":"a","n":1,"covers":{},"clocks":{},"ops":[1]}',
    ]) {
      expect(
        () => SyncSnapshot.decode(bad),
        throwsFormatException,
        reason: bad,
      );
    }
  });

  test('a device record carries its removals and newest snapshot', () {
    final record = SyncDeviceRecord(
      id: 'a',
      name: 'A',
      platform: 'ios',
      lastSeen: DateTime.utc(2026, 12, 6),
      applied: const {},
      pruned: 4,
      forgotten: {'b': const Hlc(9, 1, 'b')},
      snapshot: SnapshotInfo(n: 2, covers: {'a': 5}),
    );
    final read = SyncDeviceRecord.fromJson(record.toJson());
    expect(read.pruned, 4);
    expect(read.forgotten, {'b': const Hlc(9, 1, 'b')});
    expect(read.snapshot!.n, 2);
    expect(read.snapshot!.covers, {'a': 5});
    expect(read.sameProgressAs(record), isTrue);
  });
}

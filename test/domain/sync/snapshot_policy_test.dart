import 'package:cleartray/domain/sync/peer_progress.dart';
import 'package:cleartray/domain/sync/snapshot_policy.dart';
import 'package:cleartray/domain/sync/sync_device.dart';
import 'package:cleartray/domain/sync/sync_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 6);

  SyncDeviceRecord record(
    String id, {
    Duration seenAgo = Duration.zero,
    Map<String, int> applied = const {},
    int pruned = 0,
    SnapshotInfo? snapshot,
  }) => SyncDeviceRecord(
    id: id,
    name: id,
    platform: 'test',
    lastSeen: now.subtract(seenAgo),
    applied: applied,
    pruned: pruned,
    snapshot: snapshot,
  );

  SnapshotInfo snap(int n, Map<String, int> covers) =>
      SnapshotInfo(n: n, covers: covers);

  SnapshotPolicy policy(
    List<SyncDeviceRecord> peers, {
    Set<String> unknown = const {},
    int ownPruned = 0,
    SnapshotInfo? own,
    int every = 10,
  }) => SnapshotPolicy(
    self: 'a',
    peers: PeerProgress(
      records: peers,
      unknown: unknown,
      now: now,
    ),
    ownPruned: ownPruned,
    ownSnapshot: own,
    every: every,
  );

  group('a device that must start over', () {
    test('has read less than another device removed', () {
      final p = policy([record('b', pruned: 5)]);
      expect(p.isStale({'b': 4}), isTrue);
      expect(p.isStale({'b': 5}), isFalse);
      expect(p.isStale({}), isTrue);
    });

    test('is not stale when nothing was removed', () {
      expect(policy([record('b')]).isStale({}), isFalse);
    });
  });

  group('starting points', () {
    test('are the snapshots that cover every removed segment', () {
      final p = policy([
        record('b', pruned: 5, snapshot: snap(1, {'a': 3, 'b': 4})),
        record('c', pruned: 2, snapshot: snap(2, {'a': 3, 'b': 6, 'c': 2})),
      ]);
      expect(p.startingPoints().map((s) => s.device), ['c']);
    });

    test('include this device\'s own removals', () {
      final p = policy([
        record('b', snapshot: snap(1, {'a': 3, 'b': 4})),
        record('c', snapshot: snap(1, {'a': 9, 'b': 4})),
      ], ownPruned: 5);
      expect(p.startingPoints().map((s) => s.device), ['c']);
    });

    test('come most complete first', () {
      final p = policy([
        record('b', snapshot: snap(1, {'b': 2})),
        record('c', snapshot: snap(1, {'b': 9})),
      ]);
      expect(p.startingPoints().map((s) => s.device), ['c', 'b']);
    });

    test('are worth it when they save about as many segments as it takes', () {
      final p = policy([]);
      final s = snap(1, {'b': 12, 'c': 3, 'a': 40});
      expect(p.worthStartingFrom(s, {'b': 2, 'c': 3}), isTrue); // 10 ahead
      expect(p.worthStartingFrom(s, {'b': 3, 'c': 3}), isFalse); // 9 ahead
    });
  });

  group('writing a snapshot', () {
    test('when none exists, after enough segments', () {
      final p = policy([record('b')]);
      expect(p.shouldWrite({'a': 4, 'b': 5}), isFalse);
      expect(p.shouldWrite({'a': 5, 'b': 5}), isTrue);
    });

    test('at once when segments were removed and none covers them', () {
      expect(policy([record('b', pruned: 3)]).shouldWrite({'a': 1}), isTrue);
    });

    test('after enough segments beyond the newest snapshot', () {
      final p = policy([
        record('b', snapshot: snap(1, {'a': 10, 'b': 10})),
      ]);
      expect(p.shouldWrite({'a': 15, 'b': 14}), isFalse);
      expect(p.shouldWrite({'a': 15, 'b': 15}), isTrue);
    });

    test('not while another device is further ahead', () {
      final p = policy([
        record('b', snapshot: snap(1, {'a': 10, 'b': 30})),
      ]);
      expect(p.shouldWrite({'a': 40, 'b': 29}), isFalse);
    });

    test('a snapshot that is not in the space does not count', () {
      final p = SnapshotPolicy(
        self: 'a',
        peers: PeerProgress(
          records: [
            record('b', snapshot: snap(1, {'a': 10, 'b': 10})),
          ],
          unknown: const {},
              now: now,
        ),
        ownPruned: 0,
        ownSnapshot: null,
        present: const {},
        every: 10,
      );
      expect(p.shouldWrite({'a': 10, 'b': 0}), isTrue);
    });
  });

  group('removing this device\'s own segments', () {
    SnapshotPolicy removing(
      List<SyncDeviceRecord> peers, {
      Set<String> unknown = const {},
      SnapshotInfo? own,
    }) => policy(peers, unknown: unknown, own: own);

    test(
      'only up to what every live device has read and a snapshot covers',
      () {
        final p = removing([
          record('b', applied: {'a': 8}, snapshot: snap(1, {'a': 6})),
          record('c', applied: {'a': 7}),
        ], own: snap(1, {'a': 9}));
        expect(p.removableThrough(published: 12, logged: 12), 6);
      },
    );

    test('never past what is published, and keeps the newest', () {
      final p = removing([
        record('b', applied: {'a': 20}),
      ], own: snap(1, {'a': 20}));
      expect(p.removableThrough(published: 15, logged: 20), 15);
      expect(p.removableThrough(published: 20, logged: 20), 19);
    });

    test('nothing without a snapshot', () {
      final p = removing([
        record('b', applied: {'a': 8}),
      ]);
      expect(p.removableThrough(published: 8, logged: 8), 0);
    });

    test('nothing while a device\'s progress is unknown', () {
      final p = removing(
        [
          record('b', applied: {'a': 8}),
        ],
        unknown: {'ghost'},
        own: snap(1, {'a': 8}),
      );
      expect(p.removableThrough(published: 8, logged: 9), 0);
    });

    test('a device silent for 90 days holds nothing back', () {
      final p = removing([
        record('b', applied: {'a': 8}),
        record('c', seenAgo: const Duration(days: 91), applied: {'a': 1}),
      ], own: snap(1, {'a': 8}));
      expect(p.removableThrough(published: 8, logged: 9), 8);
    });

    test('a snapshot of a silent device does not count', () {
      final p = removing([
        record('b', applied: {'a': 8}),
        record(
          'c',
          seenAgo: const Duration(days: 91),
          snapshot: snap(1, {'a': 1}),
        ),
      ], own: snap(1, {'a': 8}));
      expect(p.removableThrough(published: 8, logged: 9), 8);
    });
  });
}

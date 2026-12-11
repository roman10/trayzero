import 'package:cleartray/domain/sync/hlc.dart';
import 'package:cleartray/domain/sync/peer_progress.dart';
import 'package:cleartray/domain/sync/sync_device.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 6);

  SyncDeviceRecord record(
    String id, {
    Duration seenAgo = Duration.zero,
    int published = 0,
    Map<String, Hlc> clocks = const {},
  }) => SyncDeviceRecord(
    id: id,
    name: id,
    platform: 'test',
    lastSeen: now.subtract(seenAgo),
    applied: const {},
    appliedClocks: clocks,
    published: published,
  );

  PeerProgress progress(
    List<SyncDeviceRecord> records, {
    Set<String> unknown = const {},
  }) => PeerProgress(
    records: records,
    unknown: unknown,
    now: now,
  );

  Hlc at(int millis, String node) => Hlc(millis, 0, node);

  group('settles', () {
    test('a delete every live device has read, and all it logged, settles', () {
      final p = progress([
        record('b', published: 3, clocks: {'a': at(100, 'a')}),
      ]);
      expect(p.settles(at(100, 'a'), {'b': 3}), isTrue);
    });

    test('not while a device has not read the delete', () {
      final p = progress([
        record('b', clocks: {'a': at(99, 'a')}),
      ]);
      expect(p.settles(at(100, 'a'), {}), isFalse);
    });

    test('not for a device whose clocks say nothing of the writer', () {
      expect(progress([record('b')]).settles(at(100, 'a'), {}), isFalse);
    });

    test('not until this device has applied what a device had logged', () {
      final p = progress([
        record('b', published: 4, clocks: {'a': at(100, 'a')}),
      ]);
      expect(p.settles(at(100, 'a'), {'b': 3}), isFalse);
      expect(p.settles(at(100, 'a'), {'b': 4}), isTrue);
    });

    test('the writer of the delete needs no check of its own', () {
      final p = progress([record('a', published: 9)]);
      expect(p.settles(at(100, 'a'), {}), isTrue);
    });

    test('a device silent for 90 days holds nothing back', () {
      final p = progress([
        record('b', seenAgo: const Duration(days: 91)),
        record('c', clocks: {'a': at(100, 'a')}),
      ]);
      expect(p.settles(at(100, 'a'), {}), isTrue);
    });

    test('not before reading what a device given up on had published', () {
      final records = [
        record('b', seenAgo: const Duration(days: 91), published: 2),
        record('c', clocks: {'a': at(100, 'a')}),
      ];
      expect(progress(records).settles(at(100, 'a'), {'b': 1}), isFalse);
      expect(progress(records).settles(at(100, 'a'), {'b': 2}), isTrue);
    });

    test('a device without a readable record holds everything back', () {
      final p = progress([], unknown: {'b'});
      expect(p.blocked, isTrue);
      expect(p.settles(at(100, 'a'), {}), isFalse);
    });

    test('alone with the writer, a delete settles at once', () {
      expect(progress([]).settles(at(100, 'a'), {}), isTrue);
    });
  });

  group('forgottenBeyond', () {
    SyncDeviceRecord forgetter(Map<String, Hlc> forgotten) => SyncDeviceRecord(
      id: 'p',
      name: 'p',
      platform: 'test',
      lastSeen: now,
      applied: const {},
      forgotten: forgotten,
    );

    test('names what a reader has not read of a forgotten delete', () {
      final p = progress([
        forgetter({'a': at(100, 'a'), 'b': at(50, 'b')}),
      ]);
      expect(p.forgottenBeyond({'a': at(100, 'a'), 'b': at(40, 'b')}, 'z'), {
        'b': at(50, 'b'),
      });
      expect(
        p.forgottenBeyond({'a': at(100, 'a'), 'b': at(50, 'b')}, 'z'),
        isEmpty,
      );
    });

    test('has no opinion about a device\'s own stamps or a reader with no data',
        () {
      final p = progress([
        forgetter({'a': at(100, 'a')}),
      ]);
      expect(p.forgottenBeyond({'b': at(1, 'b')}, 'a'), isEmpty);
      expect(p.forgottenBeyond({}, 'z'), isEmpty);
    });

    test('is the newest stamp when several devices forgot one', () {
      final p = progress([
        forgetter({'a': at(100, 'a')}),
        SyncDeviceRecord(
          id: 'q',
          name: 'q',
          platform: 'test',
          lastSeen: now,
          applied: const {},
          forgotten: {'a': at(200, 'a')},
        ),
      ]);
      expect(p.forgottenBeyond({'a': at(10, 'a')}, 'z'), {'a': at(200, 'a')});
    });
  });
}

import 'package:cleartray/domain/sync/hlc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('text form round-trips and sorts like compareTo', () {
    final stamps = [
      const Hlc(5, 0, 'b'),
      const Hlc(5, 0, 'a'),
      const Hlc(4, 9, 'z'),
      const Hlc(5, 1, 'a'),
      const Hlc(1700000000000, 0xFFFF, 'device-with-dashes'),
    ];
    for (final s in stamps) {
      expect(Hlc.parse(s.toString()), s);
    }
    final byValue = [...stamps]..sort();
    final byText = [...stamps]
      ..sort((x, y) => x.toString().compareTo(y.toString()));
    expect(byText, byValue);
  });

  test('rejects text that is not a stamp', () {
    for (final bad in [
      '',
      'abc',
      '000000000000005-00000-a',
      '5-000000-a',
      '000000000000005-000000-',
    ]) {
      expect(() => Hlc.parse(bad), throwsFormatException, reason: bad);
    }
  });

  test('send moves with the wall clock and counts within a millisecond', () {
    const start = Hlc(100, 3, 'a');
    expect(Hlc.send(start, 200), const Hlc(200, 0, 'a'));
    expect(Hlc.send(start, 100), const Hlc(100, 4, 'a'));
    expect(
      Hlc.send(start, 50),
      const Hlc(100, 4, 'a'),
      reason: 'never goes back when the wall clock does',
    );
  });

  test('receive stays ahead of everything seen', () {
    const local = Hlc(100, 2, 'a');
    const remote = Hlc(300, 7, 'b');
    final after = Hlc.receive(local, remote, 150);
    expect(after, const Hlc(300, 8, 'a'));
    expect(after > remote, isTrue);
    expect(Hlc.send(after, 150) > remote, isTrue);
    expect(
      Hlc.receive(local, const Hlc(100, 9, 'b'), 100),
      const Hlc(100, 10, 'a'),
    );
    expect(Hlc.receive(local, remote, 400), const Hlc(400, 0, 'a'));
  });

  test('rows held before sync are stamped before any sync, earlier the '
      'later sync is turned on', () {
    final syncReleased = DateTime.utc(2026, 12).millisecondsSinceEpoch;
    final created = DateTime.utc(2026, 12, 20).millisecondsSinceEpoch;
    final joined = DateTime.utc(2027, 3, 1).millisecondsSinceEpoch;
    final first = Hlc.heldBeforeSyncMillis(created);
    final later = Hlc.heldBeforeSyncMillis(joined);
    expect(first, lessThan(syncReleased));
    expect(later, lessThan(first));
    expect(
      Hlc.heldBeforeSyncMillis(0),
      DateTime.utc(2026).millisecondsSinceEpoch,
    );
    expect(
      Hlc.heldBeforeSyncMillis(DateTime.utc(2100).millisecondsSinceEpoch),
      0,
    );
    // A device's clock starts at zero, so such rows keep that time.
    expect(Hlc.send(const Hlc.zero('d'), later), Hlc(later, 0, 'd'));
  });
}

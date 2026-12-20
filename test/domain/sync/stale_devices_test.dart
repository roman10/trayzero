import 'package:cleartray/domain/sync/stale_devices.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 19, 9);

  DeviceContact device(String id, DateTime lastSynced, {String? name}) =>
      (id: id, name: name ?? id, lastSynced: lastSynced);
  List<String> stale(List<DeviceContact> contacts, {DateTime? at}) => [
    for (final d in staleDevices(contacts, at ?? now)) d.id,
  ];

  test('a device is stale from the third calendar day', () {
    expect(stale([device('phone', DateTime(2026, 12, 17))]), isEmpty);
    expect(stale([device('phone', DateTime(2026, 12, 16, 23, 59))]), ['phone']);
    final late = device('phone', DateTime(2026, 12, 16, 23, 59));
    expect(stale([late], at: DateTime(2026, 12, 18, 23, 59)), isEmpty);
    expect(stale([late], at: DateTime(2026, 12, 19)), ['phone']);
  });

  test('after thirty days it no longer is', () {
    expect(stale([device('phone', DateTime(2026, 11, 19))]), ['phone']);
    expect(stale([device('phone', DateTime(2026, 11, 18, 23))]), isEmpty);
  });

  test('a device paired again under its name replaces the old one', () {
    final old = device('old', DateTime(2026, 12, 10), name: 'Android phone');
    expect(stale([old, device('new', now, name: ' android phone')]), isEmpty);
    // Whichever is listed first, and when the new one goes silent too.
    final silent = device('new', DateTime(2026, 12, 12), name: 'Android phone');
    expect(stale([silent, old]), ['new']);
    expect(stale([old, silent]), ['new']);
  });

  test('a time in the future is not stale', () {
    expect(
      stale([
        device('tomorrow', DateTime(2026, 12, 20)),
        device('next year', DateTime(2027, 12, 9)),
      ]),
      isEmpty,
    );
  });

  test('several are listed, the most recent first', () {
    expect(
      stale([
        device('tablet', DateTime(2026, 12, 5)),
        device('fresh', now),
        device('phone', DateTime(2026, 12, 9)),
        device('gone', DateTime(2026, 6)),
      ]),
      ['phone', 'tablet'],
    );
  });

  test('UTC times count by the local day', () {
    final synced = DateTime(2026, 12, 16, 12);
    expect(stale([device('phone', synced.toUtc())], at: now.toUtc()), [
      'phone',
    ]);
  });
}

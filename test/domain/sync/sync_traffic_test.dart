import 'package:cleartray/domain/sync/sync_traffic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('counts list updates each way and attachment files', () {
    var now = DateTime.utc(2026);
    final meter = SyncTrafficMeter(now: () => now);
    meter.record('devices/a/log-0000000001.tzlog', incoming: true);
    meter.record('devices/a/snapshot-0000000001.tzsnap', incoming: true);
    meter.record('devices/b/log-0000000001.tzlog', incoming: false);
    meter.record('blobs/abc', incoming: true);
    meter.record('blobs/def', incoming: false);
    now = now.add(const Duration(seconds: 3));
    meter.record('devices/b/device.tzdev', incoming: false);
    final v = meter.value;
    expect((v.received, v.sent, v.files), (2, 1, 2));
    expect(v.lastAt, now);

    meter.reset();
    expect((meter.value.received, meter.value.sent), (0, 0));
    expect(meter.value.startedAt, now);
    expect(meter.value.lastAt, isNull);
  });

  test('stalls after 20 quiet seconds, 45 once Bluetooth is used', () {
    var now = DateTime.utc(2026);
    final meter = SyncTrafficMeter(now: () => now);
    expect(meter.value.stalled(now.add(const Duration(seconds: 19))), isFalse);
    expect(meter.value.stalled(now.add(const Duration(seconds: 20))), isTrue);

    now = now.add(const Duration(seconds: 10));
    meter.touch(bluetooth: true);
    final quiet = now.add(const Duration(seconds: 30));
    expect(meter.value.stalled(quiet), isFalse);
    expect(meter.value.stalled(now.add(const Duration(seconds: 45))), isTrue);
  });
}

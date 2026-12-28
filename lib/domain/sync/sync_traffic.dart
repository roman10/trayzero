import 'package:paired_store/paired_store.dart' show LanTraffic;

/// What one nearby sync has moved so far, seen from one device: the device
/// that runs the sync (it reads and writes) or the device that hosts the
/// files (it serves them). Counts files, not rows: a list update is one
/// segment or snapshot file, however many items it changes.
///
/// Neither side knows the totals in advance, so progress shows as counts
/// that grow, not as a percentage.
final class SyncTraffic {
  const SyncTraffic({
    required this.startedAt,
    this.sent = 0,
    this.received = 0,
    this.files = 0,
    this.lastAt,
    this.bluetooth = false,
  });

  final DateTime startedAt;

  /// List updates this device gave the other one.
  final int sent;

  /// List updates this device got from the other one.
  final int received;

  /// Attachment files moved either way.
  final int files;

  /// When the other device was last heard from: any request, counted or not.
  final DateTime? lastAt;

  /// Whether any of it went over Bluetooth, which is far slower than Wi-Fi.
  final bool bluetooth;

  /// How long a quiet spell may last before the person is told to check the
  /// other device.
  Duration get stallAfter =>
      bluetooth ? const Duration(seconds: 45) : const Duration(seconds: 20);

  bool stalled(DateTime now) =>
      now.difference(lastAt ?? startedAt) >= stallAfter;

  int count(SyncTrafficKind kind) => switch (kind) {
    SyncTrafficKind.sent => sent,
    SyncTrafficKind.received => received,
    SyncTrafficKind.files => files,
  };
}

enum SyncTrafficKind { sent, received, files }

/// Counts one nearby sync's traffic as it happens.
final class SyncTrafficMeter implements LanTraffic {
  SyncTrafficMeter({DateTime Function()? now}) : _now = now ?? DateTime.now {
    _value = SyncTraffic(startedAt: _now());
  }

  final DateTime Function() _now;
  late SyncTraffic _value;

  SyncTraffic get value => _value;

  /// Starts counting again, for a new pairing.
  void reset() => _value = SyncTraffic(startedAt: _now());

  @override
  void heard({required bool relayed}) => touch(bluetooth: relayed);

  @override
  void moved(String path, {required bool incoming, required bool relayed}) =>
      record(path, incoming: incoming, bluetooth: relayed);

  /// The other device was heard from.
  void touch({bool bluetooth = false}) => _update(bluetooth: bluetooth);

  /// A file at [path] moved: into this device when [incoming], else out.
  /// Only list updates and attachment files count; device records, folder
  /// listings and the like only show the other device is still there.
  void record(String path, {required bool incoming, bool bluetooth = false}) {
    final kind = kindOf(path, incoming: incoming);
    _update(
      bluetooth: bluetooth,
      sent: kind == SyncTrafficKind.sent ? 1 : 0,
      received: kind == SyncTrafficKind.received ? 1 : 0,
      files: kind == SyncTrafficKind.files ? 1 : 0,
    );
  }

  static SyncTrafficKind? kindOf(String path, {required bool incoming}) {
    if (path.startsWith('blobs/')) return SyncTrafficKind.files;
    if (path.endsWith('.tzlog') || path.endsWith('.tzsnap')) {
      return incoming ? SyncTrafficKind.received : SyncTrafficKind.sent;
    }
    return null;
  }

  void _update({
    required bool bluetooth,
    int sent = 0,
    int received = 0,
    int files = 0,
  }) {
    final v = _value;
    _value = SyncTraffic(
      startedAt: v.startedAt,
      sent: v.sent + sent,
      received: v.received + received,
      files: v.files + files,
      lastAt: _now(),
      bluetooth: v.bluetooth || bluetooth,
    );
  }
}

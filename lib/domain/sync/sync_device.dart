import 'hlc.dart';
import 'sync_snapshot.dart';

/// What a device says about itself in the sync space (ADR 0020), so other
/// devices can list it and know how far it has read their logs.
final class SyncDeviceRecord {
  SyncDeviceRecord({
    required this.id,
    required this.name,
    required this.platform,
    required this.lastSeen,
    required Map<String, int> applied,
    Map<String, Hlc> appliedClocks = const {},
    this.published = 0,
    this.pruned = 0,
    this.snapshot,
    Map<String, Hlc> forgotten = const {},
  }) : applied = Map.unmodifiable(applied),
       appliedClocks = Map.unmodifiable(appliedClocks),
       forgotten = Map.unmodifiable(forgotten);

  final String id;

  /// The name the person gave the device, e.g. "Luca's iPhone".
  final String name;

  /// `ios`, `android`, `macos`, `windows` or `linux`.
  final String platform;

  /// When the device last synced.
  final DateTime lastSeen;

  /// The last segment of each other device it has applied: what it no
  /// longer needs from them.
  final Map<String, int> applied;

  /// The stamp of the last change in each segment of [applied]: how far,
  /// in the clock's terms, the device has read of every other device.
  final Map<String, Hlc> appliedClocks;

  /// The last of its own segments the device has published. Everything it
  /// had logged before it last read the others is at or before this.
  final int published;

  /// The segments of its own, up to this one, that the device has removed
  /// from the space (they are in a snapshot): a device that has read less
  /// of them starts from a snapshot instead.
  final int pruned;

  /// The newest snapshot the device has published, if any.
  final SnapshotInfo? snapshot;

  /// For each device, the newest stamp among the deleted rows this device
  /// has forgotten. A device that has read less of that device must start
  /// from a snapshot: nothing but a snapshot still says what was deleted.
  final Map<String, Hlc> forgotten;

  /// Whether [other] says the same about the device's progress, so a rewrite
  /// would tell the others nothing new.
  bool sameProgressAs(SyncDeviceRecord other) =>
      published == other.published &&
      pruned == other.pruned &&
      snapshot?.n == other.snapshot?.n &&
      _same(applied, other.applied) &&
      _same(appliedClocks, other.appliedClocks) &&
      _same(forgotten, other.forgotten);

  static bool _same<V>(Map<String, V> a, Map<String, V> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'platform': platform,
    'lastSeen': lastSeen.toUtc().millisecondsSinceEpoch,
    'applied': applied,
    'appliedClocks': {
      for (final MapEntry(:key, :value) in appliedClocks.entries)
        key: value.toString(),
    },
    'published': published,
    'pruned': pruned,
    if (snapshot != null) 'snapshot': snapshot!.toJson(),
    if (forgotten.isNotEmpty)
      'forgotten': {
        for (final MapEntry(:key, :value) in forgotten.entries)
          key: value.toString(),
      },
  };

  /// Reads [toJson]'s form; throws [FormatException] when malformed.
  static SyncDeviceRecord fromJson(Object? json) {
    if (json is! Map<String, Object?>) throw _bad;
    final id = json['id'];
    final name = json['name'];
    final platform = json['platform'];
    final lastSeen = json['lastSeen'];
    final applied = json['applied'];
    final clocks = json['appliedClocks'] ?? const <String, Object?>{};
    final published = json['published'] ?? 0;
    final pruned = json['pruned'] ?? 0;
    final forgotten = json['forgotten'] ?? const <String, Object?>{};
    if (clocks is! Map<String, Object?> ||
        forgotten is! Map<String, Object?> ||
        published is! int ||
        pruned is! int) {
      throw _bad;
    }
    if (id is! String ||
        name is! String ||
        platform is! String ||
        lastSeen is! int ||
        applied is! Map<String, Object?>) {
      throw _bad;
    }
    return SyncDeviceRecord(
      id: id,
      name: name,
      platform: platform,
      lastSeen: DateTime.fromMillisecondsSinceEpoch(lastSeen, isUtc: true),
      applied: {
        for (final MapEntry(:key, :value) in applied.entries)
          key: value is int ? value : throw _bad,
      },
      appliedClocks: {
        for (final MapEntry(:key, :value) in clocks.entries)
          key: value is String ? Hlc.parse(value) : throw _bad,
      },
      published: published,
      pruned: pruned,
      forgotten: {
        for (final MapEntry(:key, :value) in forgotten.entries)
          key: value is String ? Hlc.parse(value) : throw _bad,
      },
      snapshot: json['snapshot'] == null
          ? null
          : SnapshotInfo.fromJson(json['snapshot']),
    );
  }

  static const _bad = FormatException('Malformed sync device record');
}

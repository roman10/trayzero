import 'dart:convert';
import 'dart:typed_data';

import '../../core/sync_storage.dart';
import '../../domain/sync/sync_device.dart';
import '../../domain/sync/sync_key.dart';
import '../../domain/sync/sync_problem.dart';
import '../../domain/sync/sync_segment.dart';
import '../../domain/sync/sync_snapshot.dart';
import 'space_cipher.dart';

/// The shared location of a sync space (ADR 0020):
///
/// ```
/// space.json                         format, space id, key check (plain)
/// devices/<deviceId>/device.tzdev    the device's record (encrypted)
/// devices/<deviceId>/log-<seq>.tzlog its segments, immutable (encrypted)
/// devices/<deviceId>/snapshot-<n>.tzsnap its snapshots (encrypted)
/// blobs/<name>                       attachment files (encrypted)
/// ```
///
/// Each device writes only its own folder, so no two devices write the same
/// file and folder sync tools never make conflict copies. Every file but
/// `space.json` is sealed with the space's key ([SpaceCipher]).
final class SyncSpace {
  SyncSpace._(this._storage, this._cipher);

  /// The space layout this build writes and the newest it reads.
  static const formatVersion = 1;

  static const _spaceFile = 'space.json';
  static const _devices = 'devices';
  static const _blobs = 'blobs';
  static const _deviceFile = 'device.tzdev';
  static final _segmentName = RegExp(r'^log-(\d{10})\.tzlog$');
  static final _snapshotName = RegExp(r'^snapshot-(\d{10})\.tzsnap$');
  static final _blobFile = RegExp(r'^[0-9a-f]{64}$');
  static final _keyCheck = utf8.encode('trayzero sync key check');

  final SyncStorage _storage;
  final SpaceCipher _cipher;

  String get id => _cipher.spaceId;

  Future<void> reportSyncCompletion(String deviceName) async {
    if (_storage case final SyncCompletionReporter reporter) {
      await reporter.reportSyncCompletion(deviceName);
    }
  }

  /// Creates space [spaceId] at [storage], sealed with [key]. Throws
  /// [SyncSpaceExists] when the location already holds a space.
  static Future<SyncSpace> create(
    SyncStorage storage,
    SyncKey key, {
    required String spaceId,
  }) async {
    if (await storage.read(_spaceFile) != null) throw const SyncSpaceExists();
    final cipher = SpaceCipher(key, spaceId: spaceId);
    final check = await cipher.seal(Uint8List.fromList(_keyCheck), _spaceFile);
    await storage.write(
      _spaceFile,
      utf8.encode(
        jsonEncode({
          'trayzero_sync': formatVersion,
          'space': spaceId,
          'check': base64.encode(check),
        }),
      ),
    );
    return SyncSpace._(storage, cipher);
  }

  /// The plain facts of the space at [storage], readable without its key:
  /// enough for a device to ask to join. Throws [NotASyncSpace],
  /// [NewerSyncFormat] or [DamagedSyncFile].
  static Future<SpaceManifest> manifest(SyncStorage storage) async {
    final bytes = await storage.read(_spaceFile);
    if (bytes == null) throw const NotASyncSpace();
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      throw const DamagedSyncFile(_spaceFile);
    }
    if (json case {
      'trayzero_sync': final int format,
      'space': final String spaceId,
      'check': final String check,
    }) {
      if (format > formatVersion) throw NewerSyncFormat(format);
      try {
        return SpaceManifest._(spaceId, base64.decode(check));
      } on FormatException {
        throw const DamagedSyncFile(_spaceFile);
      }
    }
    throw const DamagedSyncFile(_spaceFile);
  }

  /// Opens the space at [storage] with [key]. Throws what [manifest] throws,
  /// [WrongSyncKey], and [DifferentSyncSpace] when it is not space
  /// [expectedId].
  static Future<SyncSpace> open(
    SyncStorage storage,
    SyncKey key, {
    String? expectedId,
  }) async {
    final manifest = await SyncSpace.manifest(storage);
    if (expectedId != null && manifest.spaceId != expectedId) {
      throw const DifferentSyncSpace();
    }
    final cipher = SpaceCipher(key, spaceId: manifest.spaceId);
    try {
      await cipher.open(manifest._keyCheck, _spaceFile);
    } on DamagedSyncFile {
      throw const WrongSyncKey();
    }
    return SyncSpace._(storage, cipher);
  }

  /// Removes `space.json`, so the location no longer holds a space. Only for
  /// undoing a [create] that failed before any device used it.
  Future<void> remove() => _storage.delete(_spaceFile);

  static String segmentPath(String device, int seq) =>
      '$_devices/$device/log-${seq.toString().padLeft(10, '0')}.tzlog';

  static String snapshotPath(String device, int n) =>
      '$_devices/$device/snapshot-${n.toString().padLeft(10, '0')}.tzsnap';

  static String devicePath(String device) => '$_devices/$device/$_deviceFile';

  Future<void> publish(SyncSegment segment) {
    final path = segmentPath(segment.device, segment.seq);
    return _write(path, utf8.encode(segment.encode()));
  }

  /// Every device that has published to the space.
  Future<List<String>> devices() => _storage.listSyncNames(_devices);

  /// [device]'s segments after [afterSeq], in order, up to the first one
  /// missing (still on its way through a folder sync tool).
  ///
  /// Throws [DamagedSyncFile] for a segment that does not open or is not what
  /// its name says, and [NewerSyncFormat]; never skips a segment, because
  /// later ones may depend on it.
  Future<List<SyncSegment>> segmentsAfter(String device, int afterSeq) async {
    final available = await segmentSeqs(device);
    final segments = <SyncSegment>[];
    for (var seq = afterSeq + 1; available.contains(seq); seq++) {
      final segment = await this.segment(device, seq);
      if (segment == null) break;
      segments.add(segment);
    }
    return segments;
  }

  /// The segments of every device but [self] after the positions in
  /// [readFrom] (none read where a device is missing), each device's in
  /// order and up to its first missing one; see [segmentsAfter]. [listed]
  /// is the devices as a sync already listed them ([PeerRecords.listed]),
  /// to save listing them again: a device that appeared since is read at
  /// the next sync, as if it had appeared a moment later.
  Future<List<SyncSegment>> segmentsOfOthers(
    String self,
    Map<String, int> readFrom, {
    Iterable<String>? listed,
  }) async {
    final segments = <SyncSegment>[];
    for (final device in listed ?? await devices()) {
      if (device == self) continue;
      segments.addAll(await segmentsAfter(device, readFrom[device] ?? 0));
    }
    return segments;
  }

  /// The numbers of [device]'s segments present in the space.
  Future<Set<int>> segmentSeqs(String device) async => {
    for (final name in await _storage.listSyncNames('$_devices/$device'))
      if (_segmentName.firstMatch(name) case final match?)
        int.parse(match.group(1)!),
  };

  /// [device]'s segment [seq], or null when it is not there. Throws
  /// [DamagedSyncFile] when it does not open or is not what its name says.
  Future<SyncSegment?> segment(String device, int seq) async {
    final path = segmentPath(device, seq);
    final plain = await _read(path);
    if (plain == null) return null;
    final SyncSegment segment;
    try {
      segment = SyncSegment.decode(utf8.decode(plain));
    } on FormatException {
      throw DamagedSyncFile(path);
    }
    if (segment.device != device || segment.seq != seq) {
      throw DamagedSyncFile(path);
    }
    return segment;
  }

  Future<void> publishSnapshot(SyncSnapshot snapshot) => _write(
    snapshotPath(snapshot.device, snapshot.n),
    utf8.encode(snapshot.encode()),
  );

  /// The numbers of [device]'s snapshots present in the space.
  Future<Set<int>> snapshotNumbers(String device) async =>
      (await deviceFiles(device)).snapshots;

  /// The numbers of [device]'s segments and snapshots present in the space,
  /// from one listing.
  Future<({Set<int> segments, Set<int> snapshots})> deviceFiles(
    String device,
  ) async {
    final names = await _storage.listSyncNames('$_devices/$device');
    Set<int> numbers(RegExp pattern) => {
      for (final name in names)
        if (pattern.firstMatch(name) case final match?)
          int.parse(match.group(1)!),
    };
    return (segments: numbers(_segmentName), snapshots: numbers(_snapshotName));
  }

  /// [device]'s snapshot [n], or null when it is not there. Throws
  /// [DamagedSyncFile] when it does not open or is not what its name says,
  /// and [NewerSyncFormat].
  Future<SyncSnapshot?> snapshot(String device, int n) async {
    final path = snapshotPath(device, n);
    final plain = await _read(path);
    if (plain == null) return null;
    final SyncSnapshot snapshot;
    try {
      snapshot = SyncSnapshot.decode(utf8.decode(plain));
    } on FormatException {
      throw DamagedSyncFile(path);
    }
    if (snapshot.device != device || snapshot.n != n) {
      throw DamagedSyncFile(path);
    }
    return snapshot;
  }

  /// Removes one of [device]'s own snapshots. Only a device removes its own
  /// files, so no two devices ever write or remove the same file.
  Future<void> removeSnapshot(String device, int n) =>
      _storage.delete(snapshotPath(device, n));

  /// Removes [device]'s own segments [seqs], once a snapshot covers them
  /// and every live device has read them.
  Future<void> removeSegments(String device, Iterable<int> seqs) async {
    for (final seq in seqs) {
      await _storage.delete(segmentPath(device, seq));
    }
  }

  /// Names of the attachment files in the space.
  /// Only names this space could have given a blob (a keyed SHA-256 in hex):
  /// other files, such as a folder tool's conflict copies, are not ours.
  Future<Set<String>> blobNames() async => {
    for (final name in await _storage.listSyncNames(_blobs))
      if (_blobFile.hasMatch(name)) name,
  };

  /// The name of the blob for content with SHA-256 [contentHash].
  String blobName(String contentHash) => _cipher.blobName(contentHash);

  /// Stores [bytes] when their SHA-256 is [contentHash] and returns true;
  /// false, writing nothing, when it is not (the file changed since it was
  /// hashed). Any device may write a blob; the same content always gives
  /// the same file.
  Future<bool> putBlob(String contentHash, Uint8List bytes) async {
    final path = '$_blobs/${blobName(contentHash)}';
    final sealed = await _cipher.sealContent(bytes, path, contentHash);
    if (sealed == null) return false;
    await _storage.write(path, sealed);
    return true;
  }

  /// The content with SHA-256 [contentHash], or null while its blob is not
  /// here (still on its way through a folder sync tool). Throws
  /// [DamagedSyncFile] when it does not open or is not that content.
  Future<Uint8List?> blob(String contentHash) async {
    final path = '$_blobs/${blobName(contentHash)}';
    final sealed = await _storage.read(path);
    if (sealed == null) return null;
    return _cipher.openContent(sealed, path, contentHash);
  }

  /// Removes the blob for [contentHash], once it was found damaged: a
  /// device holding the file writes it again.
  Future<void> removeBlob(String contentHash) =>
      _storage.delete('$_blobs/${blobName(contentHash)}');

  /// Removes the blob called [name], once nothing refers to it.
  Future<void> removeBlobNamed(String name) => _storage.delete('$_blobs/$name');

  Future<void> writeDevice(SyncDeviceRecord record) =>
      _write(devicePath(record.id), utf8.encode(jsonEncode(record.toJson())));

  /// [device]'s record, or null before it has written one.
  Future<SyncDeviceRecord?> readDevice(String device) async {
    final path = devicePath(device);
    final plain = await _read(path);
    if (plain == null) return null;
    try {
      final record = SyncDeviceRecord.fromJson(jsonDecode(utf8.decode(plain)));
      if (record.id != device) throw DamagedSyncFile(path);
      return record;
    } on FormatException {
      throw DamagedSyncFile(path);
    }
  }

  /// The records of every device that has written one.
  Future<List<SyncDeviceRecord>> readDevices() async {
    final records = <SyncDeviceRecord>[];
    for (final device in await devices()) {
      try {
        if (await readDevice(device) case final record?) records.add(record);
      } on DamagedSyncFile {
        // Not a record: the list shows the devices that wrote a good one.
      }
    }
    return records;
  }

  /// The records of every device but [except], and the devices whose
  /// record is not there (yet) or does not open: what housekeeping can
  /// know of the others' progress.
  Future<PeerRecords> peerRecords({required String except}) async {
    final records = <SyncDeviceRecord>[];
    final unknown = <String>{};
    final listed = await devices();
    for (final device in listed) {
      if (device == except) continue;
      try {
        final record = await readDevice(device);
        record == null ? unknown.add(device) : records.add(record);
      } on DamagedSyncFile {
        unknown.add(device);
      }
    }
    return PeerRecords(records: records, unknown: unknown, listed: listed);
  }

  Future<void> _write(String path, List<int> plain) async =>
      _storage.write(path, await _cipher.seal(Uint8List.fromList(plain), path));

  Future<Uint8List?> _read(String path) async {
    final sealed = await _storage.read(path);
    return sealed == null ? null : _cipher.open(sealed, path);
  }
}

/// The other devices' records, and the devices that have none to read.
final class PeerRecords {
  const PeerRecords({
    required this.records,
    required this.unknown,
    this.listed,
  });

  final List<SyncDeviceRecord> records;
  final Set<String> unknown;

  /// Every device in the space when these were read, this one included.
  final List<String>? listed;
}

/// What `space.json` says, before the key is known.
final class SpaceManifest {
  SpaceManifest._(this.spaceId, this._keyCheck);

  final String spaceId;
  final Uint8List _keyCheck;
}

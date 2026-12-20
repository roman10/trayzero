import '../../core/sync_storage.dart';

/// The relative paths a sync space uses (ADR 0020 §5): `/`-separated plain
/// names, so no storage can be led outside the chosen folder. Native
/// adapters check the same rule.
bool isSyncPath(String path, {bool allowRoot = false}) {
  if (path.isEmpty) return allowRoot;
  return path.split('/').every(_segment.hasMatch);
}

final _segment = syncPathSegment;

/// Throws [ArgumentError] unless [path] is a sync path.
void checkSyncPath(String path, {bool allowRoot = false}) {
  if (!isSyncPath(path, allowRoot: allowRoot)) {
    throw ArgumentError.value(path, 'path', 'Not a sync path');
  }
}

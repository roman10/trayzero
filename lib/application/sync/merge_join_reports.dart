import '../../data/db/database.dart';
import '../../data/sync/sync_store.dart';

export '../../data/sync/sync_store.dart' show JoinCounts;

/// Hands what the first sync after joining with Merge did here (ADR 0020
/// §9) to the screen that joined: `JoinSyncSpace` says a Merge join
/// happened, `RunSync` asks for a tally for its next exchange and hands the
/// counts back, and the join screen [take]s them once that sync is done.
///
/// In memory: an app closed before its first sync after joining has no
/// counts to show, and the next launch has no join screen to show them on.
final class MergeJoinReports {
  MergeJoinReports(this._db);

  final AppDatabase _db;
  bool _pending = false;
  JoinCounts? _counts;

  /// This device just joined with Merge: its next exchange is counted.
  void joined() {
    _pending = true;
    _counts = null;
  }

  /// A tally for this exchange, when it is the first after a Merge join.
  JoinTally? tally() => _pending ? JoinTally(_db) : null;

  /// The exchange [tally] went into was committed.
  void counted(JoinTally tally) {
    final counts = tally.counts;
    if (counts == null) return;
    _pending = false;
    _counts = counts;
  }

  /// The counts of the first sync after the last Merge join, once; null
  /// before that sync is done, and after they were taken.
  JoinCounts? take() {
    final counts = _counts;
    _counts = null;
    return counts;
  }
}

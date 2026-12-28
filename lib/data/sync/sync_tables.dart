import 'package:drift/drift.dart';

/// Sync engine bookkeeping (ADR 0020, schema v26). Device-local except
/// [IdAliases], which syncs like user data. None of it is in backups.

/// This device's sync settings and clock: one row, id 1, once sync has been
/// turned on.
@DataClassName('SyncStateRow')
class SyncState extends Table {
  IntColumn get id => integer()();

  /// This device's id in the sync space and in every clock stamp it issues.
  TextColumn get deviceId => text()();

  /// The space this device joined; its key is in the keystore under this id.
  TextColumn get spaceId => text()();

  /// The name other devices see, e.g. "Luca's iPhone".
  TextColumn get deviceName => text()();

  /// How this device reaches the space: an encoded `SyncLocation`.
  TextColumn get location => text()();

  /// Whether changes are being recorded for sync.
  BoolColumn get enabled => boolean()();

  /// Set while remote changes are written, so the capture triggers do not
  /// record them as this device's own. Only ever set inside the
  /// transaction that clears it again.
  BoolColumn get applying => boolean().withDefault(const Constant(false))();

  /// The last clock stamp this device issued or received.
  TextColumn get hlc => text()();

  /// JSON map of device id to the newest stamp from that device among the
  /// deleted rows this device has forgotten (ADR 0020 §11). Told to the
  /// others in the device record: a device that has not read that far starts
  /// from a snapshot.
  TextColumn get forgotten => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Local changes not yet stamped and logged, filled by the capture triggers
/// (see `capture_triggers.dart`).
@DataClassName('SyncOutboxRow')
class SyncOutbox extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get entity => text().named('table_name')();
  TextColumn get rowId => text()();

  /// A `SyncOpKind` name.
  TextColumn get kind => text()();

  /// For an update, the changed columns, comma-separated.
  TextColumn get changedColumns => text().nullable()();

  /// When the change was made, in Unix milliseconds: what stamps it, not
  /// when it is sent (schema v36). Null for a change recorded by an older
  /// schema's triggers; it counts as made when it is sent.
  IntColumn get changedAt => integer().nullable()();
}

/// The space this device left and when (schema v38, ADR 0020 §9): one row,
/// id 1, while it is out of that space. While it is here, and sync is off,
/// the capture triggers keep recording into [SyncOutbox], so joining the
/// same space again with Merge sends the changes made since leaving, at the
/// time they were made. Device-local.
@DataClassName('SyncAwayRow')
class SyncAway extends Table {
  IntColumn get id => integer()();
  TextColumn get spaceId => text()();

  /// When this device left, in Unix milliseconds by the capture clock.
  IntColumn get leftAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Merge state of every synced row this device has seen: when it was
/// created (or deleted) and when each field last changed.
@DataClassName('SyncRowRow')
class SyncRows extends Table {
  TextColumn get entity => text().named('table_name')();
  TextColumn get rowId => text()();

  /// The stamp of the row's insert or delete, whichever was last. A field
  /// missing from [fieldClocks] last changed with it.
  TextColumn get hlc => text()();
  BoolColumn get deleted => boolean()();

  /// JSON object of column name to stamp, for fields changed since [hlc].
  TextColumn get fieldClocks => text().withDefault(const Constant('{}'))();

  /// JSON object of column name to merged value, for what the row's own
  /// table does not show as merged (ADR 0020 §3, `RowState.withheld`): a
  /// reference to a row that is gone, a whole row whose parent is gone, an
  /// edit made after the row's delete. Null when nothing is withheld.
  TextColumn get withheld => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {entity, rowId};
}

/// This device's own log segments, kept until they are published.
@DataClassName('SyncLogRow')
class SyncLog extends Table {
  IntColumn get seq => integer()();

  /// The encoded `SyncSegment`.
  TextColumn get payload => text()();
  BoolColumn get published => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {seq};
}

/// How far each other device's log has been applied here.
@DataClassName('SyncPeerRow')
class SyncPeers extends Table {
  TextColumn get deviceId => text()();
  IntColumn get appliedSeq => integer()();

  /// The stamp of the last change in the last segment applied: what the
  /// device's own stamps say it has read of that peer. Null before the first
  /// segment (and for ones applied by an older build).
  TextColumn get appliedHlc => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {deviceId};
}

/// Attachment blobs in the space that no attachment refers to, and since
/// when this device has seen them unreferenced (ADR 0020 §13). Device-local.
@DataClassName('SyncBlobCandidateRow')
class SyncBlobCandidates extends Table {
  TextColumn get blobName => text()();
  DateTimeColumn get since => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {blobName};
}

/// Remote changes this app version cannot apply yet: a table, column or
/// value it does not know, or an update to a row it has not received.
/// Retried on every sync, so an app update applies them.
@DataClassName('SyncParkedRow')
class SyncParked extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// The `SyncOp` as JSON.
  TextColumn get payload => text()();
}

/// Forwarding addresses left when sync merges two rows that mean the same
/// thing (two `@home` contexts created offline on two devices). A reference
/// to [fromId] is read as [toId]. Synced, so every device resolves the same
/// way, including one that never saw the merged-away row.
@DataClassName('IdAliasRow')
class IdAliases extends Table {
  TextColumn get entity => text().named('table_name')();
  TextColumn get fromId => text()();
  TextColumn get toId => text()();

  @override
  Set<Column<Object>> get primaryKey => {entity, fromId};
}

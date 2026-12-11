import 'hlc.dart';

/// What a [SyncOp] does to its row.
enum SyncOpKind {
  /// Creates the row, or brings it back after a delete. Carries every synced
  /// column.
  insert,

  /// Changes the listed columns of a row the receiver already holds.
  update,

  /// Removes the row. Later updates to it are ignored; only a later insert
  /// brings it back.
  delete,
}

/// One change to one row of a synced table (ADR 0020).
///
/// [table] and the [fields] keys are SQL names, and the field values are the
/// SQLite storage values (`null`, [int], [double] or [String]): the format
/// follows the database, not the domain entities, so a device can carry
/// columns and tables it does not know yet. [rowId] is the row's primary key;
/// a composite key joins its values with [rowIdSeparator].
final class SyncOp {
  SyncOp({
    required this.table,
    required this.rowId,
    required this.hlc,
    required this.kind,
    Map<String, Object?> fields = const {},
  }) : fields = Map.unmodifiable(fields) {
    if (table.isEmpty || rowId.isEmpty) {
      throw ArgumentError('A sync change needs a table and a row id');
    }
    if (kind == SyncOpKind.delete && fields.isNotEmpty) {
      throw ArgumentError('A delete carries no fields');
    }
    if (kind == SyncOpKind.update && fields.isEmpty) {
      throw ArgumentError('An update carries at least one field');
    }
    for (final value in fields.values) {
      if (!isSyncValue(value)) {
        throw ArgumentError.value(value, 'fields', 'Not a SQLite value');
      }
    }
  }

  /// Joins the values of a composite primary key (ASCII unit separator,
  /// which no id contains).
  static const rowIdSeparator = '\u001f';

  final String table;
  final String rowId;
  final Hlc hlc;
  final SyncOpKind kind;
  final Map<String, Object?> fields;

  /// The same change limited to [columns]; null when none of them remain.
  SyncOp? only(Iterable<String> columns) {
    final kept = {
      for (final c in columns)
        if (fields.containsKey(c)) c: fields[c],
    };
    if (kept.isEmpty) return null;
    return SyncOp(
      table: table,
      rowId: rowId,
      hlc: hlc,
      kind: SyncOpKind.update,
      fields: kept,
    );
  }

  Map<String, Object?> toJson() => {
    't': table,
    'r': rowId,
    'h': hlc.toString(),
    'k': kind.name,
    if (fields.isNotEmpty) 'f': fields,
  };

  /// Reads [toJson]'s form; throws [FormatException] when malformed.
  static SyncOp fromJson(Object? json) {
    if (json is! Map<String, Object?>) throw _bad('op');
    final table = json['t'];
    final row = json['r'];
    final hlc = json['h'];
    final kind = json['k'];
    final fields = json['f'] ?? const <String, Object?>{};
    if (table is! String || row is! String || hlc is! String) {
      throw _bad('op header');
    }
    if (fields is! Map<String, Object?>) throw _bad('op fields');
    final opKind = SyncOpKind.values.where((k) => k.name == kind).firstOrNull;
    if (opKind == null) throw _bad('op kind');
    try {
      return SyncOp(
        table: table,
        rowId: row,
        hlc: Hlc.parse(hlc),
        kind: opKind,
        fields: fields,
      );
    } on ArgumentError catch (e) {
      throw _bad('${e.message}');
    }
  }

  static FormatException _bad(String what) =>
      FormatException('Malformed sync change: $what');

  @override
  String toString() => 'SyncOp($kind $table/$rowId @ $hlc $fields)';
}

/// Whether [value] is a SQLite storage value a [SyncOp] can carry.
bool isSyncValue(Object? value) =>
    value == null || value is int || value is double || value is String;

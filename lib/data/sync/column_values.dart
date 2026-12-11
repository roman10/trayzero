import 'package:drift/drift.dart';

/// Whether [value], received from another device, can be stored in
/// [column] and read back as the same value by this app version.
///
/// Rejects a wrong storage type, a null in a required column, and a value
/// the column's converter does not know (an enum value added by a newer
/// app, which the converter would otherwise read as its fallback). A
/// rejected field is parked until an app update can read it (ADR 0020).
bool canStore(
  GeneratedColumn<Object> column,
  Object? value, {
  required bool dateTimesAsText,
}) {
  if (value == null) return column.$nullable;
  final typed = switch (column.type) {
    DriftSqlType.string => value is String,
    DriftSqlType.int ||
    DriftSqlType.bigInt ||
    DriftSqlType.bool => value is int,
    DriftSqlType.dateTime => dateTimesAsText ? value is String : value is int,
    DriftSqlType.double => value is num,
    _ => false,
  };
  if (!typed) return false;
  if (column.type == DriftSqlType.bool && value != 0 && value != 1) {
    return false;
  }
  if (column is GeneratedColumnWithTypeConverter) {
    final TypeConverter<Object?, Object?> converter = column.converter;
    try {
      return converter.toSql(converter.fromSql(value)) == value;
    } catch (_) {
      return false;
    }
  }
  return true;
}

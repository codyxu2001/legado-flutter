/// Legacy Room v89 column metadata.
///
/// Represents a single column definition in the original Android Room v89
/// database schema. Used by [LegacyRoomTable] to build field-level mapping
/// metadata for the LegacyDbImporter (C9).
///
/// This file does NOT read any real database file and does NOT modify the
/// Flutter drift schema. It is pure metadata for C8 schema diff and C9 import.
library;

/// SQLite storage type of a legacy column.
enum LegacyColumnType { text, integer, real, blob }

/// Whether a legacy column maps to the Flutter drift schema.
enum LegacyColumnMappingKind {
  /// Column has a direct counterpart in a Flutter drift table column.
  mapsToFlutterColumn,

  /// Column belongs to an out-of-scope feature (TTS/RSS/dict/ruleSub/manga
  /// audio/video/lyrics/danmaku) and is intentionally dropped.
  ignoredBecauseOutOfScope,

  /// Column was deprecated/removed in earlier Room migrations and has no
  /// current meaning; safe to ignore.
  ignoredBecauseDeprecated,

  /// Column is in-scope but its mapping is deferred to a later batch
  /// (e.g. C8 schema diff or C9 importer extension).
  deferredToLaterBatch,
}

/// A single legacy Room v89 column.
class LegacyRoomColumn {
  const LegacyRoomColumn({
    required this.name,
    required this.type,
    this.primaryKey = false,
    this.notNull = false,
    this.defaultValue,
    this.indexed = false,
    this.unique = false,
    this.flutterColumn,
    this.mappingKind = LegacyColumnMappingKind.mapsToFlutterColumn,
    this.note,
  });

  /// Column name as defined in the legacy SQLite schema.
  final String name;

  /// SQLite storage type.
  final LegacyColumnType type;

  /// Whether this column is part of the table's primary key.
  final bool primaryKey;

  /// Whether the column has a NOT NULL constraint.
  final bool notNull;

  /// Default value expression as stored in the schema (e.g. "0", "''").
  final String? defaultValue;

  /// Whether the column is indexed (single-column index).
  final bool indexed;

  /// Whether the column has a UNIQUE constraint.
  final bool unique;

  /// Name of the corresponding Flutter drift column, if any.
  ///
  /// `null` when [mappingKind] is not [LegacyColumnMappingKind.mapsToFlutterColumn].
  final String? flutterColumn;

  /// How this column is treated during legacy import.
  final LegacyColumnMappingKind mappingKind;

  /// Optional human-readable note (e.g. why a column is ignored).
  final String? note;

  /// Whether this column is mapped to a Flutter drift column.
  bool get isMapped =>
      mappingKind == LegacyColumnMappingKind.mapsToFlutterColumn &&
      flutterColumn != null;
}

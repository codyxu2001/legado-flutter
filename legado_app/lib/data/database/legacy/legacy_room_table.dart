/// Legacy Room v89 table metadata.
///
/// Represents a single table (or view) in the original Android Room v89
/// database. Each table carries its columns and a scope classification so
/// that the LegacyDbImporter (C9) knows whether to import, skip or defer it.
///
/// This file does NOT read any real database file and does NOT modify the
/// Flutter drift schema.
library;

import 'legacy_room_column.dart';

/// How a legacy table is treated during the v89 -> Flutter drift import.
enum LegacyTableScope {
  /// Table is in the current MVP scope (找书/管理书/文本阅读) and has a
  /// corresponding Flutter drift table.
  inScope,

  /// Table is out of scope (TTS/RSS/dict/ruleSub/manga/audio/video/lyrics/
  /// danmaku) and is intentionally dropped from the Flutter schema.
  outOfScope,

  /// Table is in-scope but its import is deferred to a later batch.
  deferred,

  /// Table is ignored because it is a legacy compatibility table that has no
  /// counterpart and no data worth importing.
  ignored,
}

/// Kind of the legacy relation.
enum LegacyRelationKind { table, view }

/// A single legacy Room v89 table (or database view).
class LegacyRoomTable {
  const LegacyRoomTable({
    required this.name,
    required this.kind,
    required this.scope,
    required this.columns,
    this.flutterTable,
    this.viewSql,
    this.note,
  });

  /// SQLite table name as used by Room v89.
  final String name;

  /// Whether this is a table or a database view.
  final LegacyRelationKind kind;

  /// Import scope classification.
  final LegacyTableScope scope;

  /// Column metadata for this table.
  final List<LegacyRoomColumn> columns;

  /// Name of the corresponding Flutter drift table, if any.
  ///
  /// `null` when [scope] is not [LegacyTableScope.inScope] or when the table
  /// is [LegacyTableScope.deferred] without a current counterpart.
  final String? flutterTable;

  /// For views: the SQL `SELECT` statement that defines the view.
  final String? viewSql;

  /// Optional human-readable note.
  final String? note;

  /// Whether this table has a Flutter counterpart.
  bool get hasFlutterCounterpart =>
      scope == LegacyTableScope.inScope && flutterTable != null;

  /// Columns that are mapped to a Flutter drift column.
  List<LegacyRoomColumn> get mappedColumns =>
      columns.where((LegacyRoomColumn c) => c.isMapped).toList(growable: false);

  /// Columns that are ignored or deferred.
  List<LegacyRoomColumn> get unmappedColumns => columns
      .where((LegacyRoomColumn c) => !c.isMapped)
      .toList(growable: false);

  /// Lookup a column by its legacy name.
  LegacyRoomColumn? column(String name) {
    for (final LegacyRoomColumn c in columns) {
      if (c.name == name) return c;
    }
    return null;
  }
}

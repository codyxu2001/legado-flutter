/// Legacy Room v89 -> Flutter drift mapping helpers.
///
/// Provides query helpers on top of [legacyRoomSchema] for the C8 schema diff
/// and C9 LegacyDbImporter. This file does NOT read any real database file
/// and does NOT modify the Flutter drift schema.
library;

import 'legacy_room_column.dart';
import 'legacy_room_schema.dart';
import 'legacy_room_table.dart';

/// Result of looking up the Flutter target for a legacy column.
class LegacyColumnMapping {
  const LegacyColumnMapping({
    required this.legacyTable,
    required this.flutterTable,
    required this.legacyColumn,
    required this.flutterColumn,
  });

  final String legacyTable;
  final String flutterTable;
  final String legacyColumn;
  final String flutterColumn;
}

/// All legacy tables that have a Flutter counterpart.
Iterable<LegacyRoomTable> tablesWithFlutterCounterpart() {
  return legacyRoomSchema.where((LegacyRoomTable t) => t.hasFlutterCounterpart);
}

/// All column-level mappings from legacy -> Flutter.
///
/// Only columns with [LegacyColumnMappingKind.mapsToFlutterColumn] and a
/// non-null [LegacyRoomColumn.flutterColumn] are included.
Iterable<LegacyColumnMapping> columnMappings() {
  final List<LegacyColumnMapping> out = <LegacyColumnMapping>[];
  for (final LegacyRoomTable table in tablesWithFlutterCounterpart()) {
    for (final LegacyRoomColumn column in table.mappedColumns) {
      out.add(
        LegacyColumnMapping(
          legacyTable: table.name,
          flutterTable: table.flutterTable!,
          legacyColumn: column.name,
          flutterColumn: column.flutterColumn!,
        ),
      );
    }
  }
  return out;
}

/// Look up the Flutter table name for a legacy table name.
///
/// Returns `null` when the legacy table has no Flutter counterpart
/// (out-of-scope, deferred, or ignored).
String? flutterTableFor(String legacyTableName) {
  final LegacyRoomTable? t = legacyTable(legacyTableName);
  if (t == null || !t.hasFlutterCounterpart) return null;
  return t.flutterTable;
}

/// Look up the Flutter column name for a legacy column.
///
/// Returns `null` when the column is ignored/deferred or has no mapping.
String? flutterColumnFor(String legacyTableName, String legacyColumnName) {
  final LegacyRoomTable? t = legacyTable(legacyTableName);
  if (t == null) return null;
  final LegacyRoomColumn? c = t.column(legacyColumnName);
  if (c == null || !c.isMapped) return null;
  return c.flutterColumn;
}

/// All legacy table names that are out-of-scope and must NOT be imported.
Iterable<String> outOfScopeTableNames() {
  return outOfScopeLegacyTables.map((LegacyRoomTable t) => t.name);
}

/// All legacy table names that are deferred to later batches.
Iterable<String> deferredTableNames() {
  return deferredLegacyTables.map((LegacyRoomTable t) => t.name);
}

/// All Flutter target table names referenced by the mapping.
///
/// Used by C8 schema diff to validate that every mapping target exists in
/// the current Flutter drift schema.
Iterable<String> flutterTargetTableNames() {
  final Set<String> names = <String>{};
  for (final LegacyRoomTable t in tablesWithFlutterCounterpart()) {
    names.add(t.flutterTable!);
  }
  return names;
}

/// All known Flutter target table names (including future/deferred).
///
/// This is the superset used to validate that the mapping does not reference
/// unknown Flutter tables.
const Set<String> knownFlutterTables = <String>{
  'books',
  'book_groups',
  'book_group_members',
  'book_sources',
  'book_chapters',
  'book_chapter_contents',
  'bookmarks',
  'reading_progress',
  'search_history',
  'replace_rules',
  'cookies',
  'cache_entries',
  'txtTocRules',
  'searchBooks',
  'readRecord',
  'app_metadata',
};

/// Whether a Flutter table name is known (exists in the drift schema or is a
/// planned future table).
bool isKnownFlutterTable(String name) => knownFlutterTables.contains(name);

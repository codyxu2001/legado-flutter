/// Legacy Room v89 -> Flutter drift schema diff model (C8).
///
/// Defines the diff result types produced by comparing C7's [legacyRoomSchema]
/// against [flutterDriftSchema]. This is used by [LegacySchemaValidator] to
/// generate the schema diff report that C9 LegacyDbImporter depends on.
///
/// This file does NOT read any real database file, does NOT implement the
/// importer, and does NOT modify the Flutter drift schema or its schemaVersion.
library;

import 'legacy_room_column.dart';

/// The kind of difference found for a legacy column.
enum LegacyColumnDiffKind {
  /// Column maps to an existing Flutter column with matching name.
  matched,

  /// Column maps to a Flutter column with a different name (rename).
  renamed,

  /// Column is marked mapsToFlutterColumn but the target Flutter column does
  /// not exist in the current drift schema.
  missingFlutterColumn,

  /// Column is deferred to a later batch (Flutter has no corresponding column
  /// yet). C9 must decide: drop data, extend schema, or store in JSON.
  deferred,

  /// Column is out-of-scope (TTS/RSS/dict/manga/audio/video/lyrics).
  ignoredOutOfScope,

  /// Column is deprecated in the legacy schema.
  ignoredDeprecated,

  /// Column mapping is unsupported (e.g., type mismatch that C9 cannot
  /// automatically convert).
  unsupported,
}

/// The kind of difference found for a legacy table.
enum LegacyTableDiffKind {
  /// Table maps to an existing Flutter table, all key columns matched.
  matched,

  /// Table maps to a Flutter table with a different name (rename).
  renamed,

  /// Table is marked as having a Flutter counterpart but the target table
  /// does not exist in the current drift schema.
  missingFlutterTable,

  /// Table is deferred to a later batch.
  deferred,

  /// Table is out-of-scope (TTS/RSS/dict/ruleSub/manga/audio/video).
  ignoredOutOfScope,

  /// Table is an ignored view or unknown relation.
  ignored,
}

/// C9 importer readiness for a legacy table.
enum ImporterReadiness {
  /// All columns matched. C9 can directly import rows.
  readyToImport,

  /// Most columns matched, but some fields will be dropped (deferred/ignored).
  importWithFieldLoss,

  /// Table can be imported but requires special conversion logic in C9
  /// (primary key change, composite key → unique constraint, type narrowing).
  needsSpecialConversion,

  /// Table must be skipped (out-of-scope, deferred, or missing target).
  mustSkip,
}

/// Diff result for a single legacy column.
class LegacyColumnDiff {
  const LegacyColumnDiff({
    required this.legacyTable,
    required this.legacyColumn,
    required this.kind,
    this.flutterColumn,
    this.note,
  });

  /// Legacy table name.
  final String legacyTable;

  /// Legacy column metadata.
  final LegacyRoomColumn legacyColumn;

  /// Diff kind.
  final LegacyColumnDiffKind kind;

  /// Target Flutter column SQL name (null when not mapped).
  final String? flutterColumn;

  /// Optional note explaining the diff.
  final String? note;

  @override
  String toString() =>
      '[$kind] $legacyTable.${legacyColumn.name}'
      '${flutterColumn != null ? ' -> $flutterColumn' : ''}'
      '${note != null ? ' ($note)' : ''}';
}

/// Diff result for a single legacy table.
class LegacyTableDiff {
  const LegacyTableDiff({
    required this.legacyTable,
    required this.kind,
    required this.readiness,
    required this.columnDiffs,
    this.flutterTable,
    this.note,
  });

  /// Legacy table name.
  final String legacyTable;

  /// Diff kind.
  final LegacyTableDiffKind kind;

  /// C9 importer readiness classification.
  final ImporterReadiness readiness;

  /// Per-column diff results.
  final List<LegacyColumnDiff> columnDiffs;

  /// Target Flutter table SQL name (null when not mapped).
  final String? flutterTable;

  /// Optional note explaining the diff.
  final String? note;

  /// Count of columns by diff kind.
  Map<LegacyColumnDiffKind, int> get columnKindCounts {
    final Map<LegacyColumnDiffKind, int> counts = <LegacyColumnDiffKind, int>{};
    for (final d in columnDiffs) {
      counts[d.kind] = (counts[d.kind] ?? 0) + 1;
    }
    return counts;
  }

  @override
  String toString() =>
      '[$kind/$readiness] $legacyTable'
      '${flutterTable != null ? ' -> $flutterTable' : ''}'
      ' (${columnDiffs.length} columns)'
      '${note != null ? ' ($note)' : ''}';
}

/// Overall schema diff result.
class LegacySchemaDiffResult {
  const LegacySchemaDiffResult({
    required this.legacySchemaVersion,
    required this.flutterSchemaVersion,
    required this.tableDiffs,
    required this.errors,
  });

  /// Legacy Room schema version (89).
  final int legacySchemaVersion;

  /// Flutter drift schema version (current, not 89).
  final int flutterSchemaVersion;

  /// Per-table diff results.
  final List<LegacyTableDiff> tableDiffs;

  /// Validation errors (e.g., mapping references unknown Flutter table).
  final List<String> errors;

  /// Whether the diff found any validation errors.
  bool get hasErrors => errors.isNotEmpty;

  /// All tables classified as ready to import.
  List<LegacyTableDiff> get readyTables => tableDiffs
      .where((d) => d.readiness == ImporterReadiness.readyToImport)
      .toList();

  /// All tables that need special conversion in C9.
  List<LegacyTableDiff> get specialConversionTables => tableDiffs
      .where((d) => d.readiness == ImporterReadiness.needsSpecialConversion)
      .toList();

  /// All tables that will lose fields during import.
  List<LegacyTableDiff> get fieldLossTables => tableDiffs
      .where((d) => d.readiness == ImporterReadiness.importWithFieldLoss)
      .toList();

  /// All tables that must be skipped.
  List<LegacyTableDiff> get skippedTables => tableDiffs
      .where((d) => d.readiness == ImporterReadiness.mustSkip)
      .toList();

  /// Summary string for reporting.
  String get summary {
    final buf = StringBuffer();
    buf.writeln('Legacy schema: v$legacySchemaVersion');
    buf.writeln('Flutter schema: v$flutterSchemaVersion');
    buf.writeln('Tables: ${tableDiffs.length}');
    buf.writeln('  readyToImport: ${readyTables.length}');
    buf.writeln('  importWithFieldLoss: ${fieldLossTables.length}');
    buf.writeln('  needsSpecialConversion: ${specialConversionTables.length}');
    buf.writeln('  mustSkip: ${skippedTables.length}');
    if (hasErrors) {
      buf.writeln('Errors: ${errors.length}');
      for (final e in errors) {
        buf.writeln('  - $e');
      }
    }
    return buf.toString();
  }
}

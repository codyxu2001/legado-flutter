/// Structured import report for the LegacyDbImporter (C9).
library;

/// Result of a derived import step (C9-fix3).
///
/// Derived steps populate Flutter-native tables that have no direct legacy
/// counterpart, by transforming data from already-imported legacy tables.
/// Examples:
/// - book_group_members: derived from Book.group bitmask + book_groups
/// - reading_progress: derived from Book reading fields (durChapterIndex, etc.)
class LegacyDerivedImportResult {
  const LegacyDerivedImportResult({
    required this.stepName,
    required this.targetTable,
    required this.rowsRead,
    required this.rowsImported,
    required this.rowsSkipped,
    required this.rowsFailed,
    required this.warnings,
    this.error,
  });

  /// Name of the derived step (e.g. "derive_book_group_members").
  final String stepName;

  /// Target Flutter table (e.g. "book_group_members").
  final String targetTable;

  /// Rows examined from source.
  final int rowsRead;

  /// Rows written to the target table.
  final int rowsImported;

  /// Rows skipped (idempotency or non-breaking preservation).
  final int rowsSkipped;

  /// Rows that failed to derive.
  final int rowsFailed;

  /// Warnings (unknown group bits, invalid chapter index, etc.).
  final List<String> warnings;

  /// Error message if the step failed entirely.
  final String? error;

  @override
  String toString() {
    final buf = StringBuffer();
    buf.write('$stepName -> $targetTable');
    buf.write(
      ': read=$rowsRead imported=$rowsImported '
      'skipped=$rowsSkipped failed=$rowsFailed',
    );
    if (warnings.isNotEmpty) buf.write(' warnings=${warnings.length}');
    if (error != null) buf.write(' error=$error');
    return buf.toString();
  }
}

/// Result of importing a single table.
class LegacyTableImportResult {
  const LegacyTableImportResult({
    required this.legacyTable,
    required this.flutterTable,
    required this.rowsRead,
    required this.rowsImported,
    required this.rowsSkipped,
    required this.rowsFailed,
    required this.fieldLosses,
    this.specialConversion,
    this.error,
  });

  /// Legacy table name.
  final String legacyTable;

  /// Target Flutter table name.
  final String? flutterTable;

  /// Rows read from the source database.
  final int rowsRead;

  /// Rows successfully written (or would-be-written in dryRun).
  final int rowsImported;

  /// Rows skipped due to out-of-scope/deferred or idempotency.
  final int rowsSkipped;

  /// Rows that failed to import (type mismatch, constraint violation, etc.).
  final int rowsFailed;

  /// Field loss warnings for this table.
  final List<String> fieldLosses;

  /// Special conversion note (e.g. "composite PK -> UNIQUE constraint").
  final String? specialConversion;

  /// Error message if the table import failed entirely.
  final String? error;

  @override
  String toString() {
    final buf = StringBuffer();
    buf.write(legacyTable);
    if (flutterTable != null) buf.write(' -> $flutterTable');
    buf.write(
      ': read=$rowsRead imported=$rowsImported '
      'skipped=$rowsSkipped failed=$rowsFailed',
    );
    if (fieldLosses.isNotEmpty) buf.write(' fieldLosses=${fieldLosses.length}');
    if (specialConversion != null) buf.write(' special=$specialConversion');
    if (error != null) buf.write(' error=$error');
    return buf.toString();
  }
}

/// Full import report.
class LegacyDbImportReport {
  const LegacyDbImportReport({
    required this.legacyVersion,
    required this.targetSchemaVersion,
    required this.startedAt,
    required this.completedAt,
    required this.dryRun,
    required this.sourcePath,
    required this.importedTables,
    required this.skippedTables,
    required this.tableResults,
    required this.derivedResults,
    required this.totalRowsRead,
    required this.totalRowsImported,
    required this.totalRowsSkipped,
    required this.totalRowsFailed,
    required this.fieldLossWarnings,
    required this.specialConversions,
    required this.errors,
    required this.success,
  });

  /// Legacy Room schema version (expected 89).
  final int legacyVersion;

  /// Flutter drift schema version (expected 3, unchanged).
  final int targetSchemaVersion;

  /// Import start time.
  final DateTime startedAt;

  /// Import completion time.
  final DateTime completedAt;

  /// Whether this was a dry run.
  final bool dryRun;

  /// Source database path (may be redacted in logs).
  final String sourcePath;

  /// Tables that were imported (or would-be-imported in dryRun).
  final List<String> importedTables;

  /// Tables that were skipped (out-of-scope/deferred).
  final List<String> skippedTables;

  /// Per-table results.
  final List<LegacyTableImportResult> tableResults;

  /// Derived import results (C9-fix3): book_group_members, reading_progress.
  final List<LegacyDerivedImportResult> derivedResults;

  /// Total rows read from source.
  final int totalRowsRead;

  /// Total rows imported.
  final int totalRowsImported;

  /// Total rows skipped.
  final int totalRowsSkipped;

  /// Total rows failed.
  final int totalRowsFailed;

  /// All field loss warnings across tables.
  final List<String> fieldLossWarnings;

  /// Special conversions applied (e.g. chapters PK change).
  final List<String> specialConversions;

  /// Fatal errors (empty when success).
  final List<String> errors;

  /// Whether the import completed successfully.
  final bool success;

  /// Duration of the import.
  Duration get duration => completedAt.difference(startedAt);

  @override
  String toString() {
    final buf = StringBuffer();
    buf.writeln('=== LegacyDbImportReport ===');
    buf.writeln('success: $success');
    buf.writeln('dryRun: $dryRun');
    buf.writeln('legacyVersion: $legacyVersion');
    buf.writeln('targetSchemaVersion: $targetSchemaVersion');
    buf.writeln('duration: ${duration.inMilliseconds}ms');
    buf.writeln('source: $sourcePath');
    buf.writeln(
      'totals: read=$totalRowsRead imported=$totalRowsImported '
      'skipped=$totalRowsSkipped failed=$totalRowsFailed',
    );
    buf.writeln('imported tables: ${importedTables.join(", ")}');
    buf.writeln('skipped tables: ${skippedTables.join(", ")}');
    if (derivedResults.isNotEmpty) {
      buf.writeln('derived steps:');
      for (final d in derivedResults) {
        buf.writeln('  - $d');
      }
    }
    if (fieldLossWarnings.isNotEmpty) {
      buf.writeln('field losses:');
      for (final w in fieldLossWarnings) {
        buf.writeln('  - $w');
      }
    }
    if (specialConversions.isNotEmpty) {
      buf.writeln('special conversions:');
      for (final s in specialConversions) {
        buf.writeln('  - $s');
      }
    }
    if (errors.isNotEmpty) {
      buf.writeln('errors:');
      for (final e in errors) {
        buf.writeln('  - $e');
      }
    }
    return buf.toString();
  }
}

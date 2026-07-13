/// Import options for the LegacyDbImporter (C9).
library;

/// Options controlling how the legacy Room v89 database is imported.
class LegacyDbImportOptions {
  const LegacyDbImportOptions({
    required this.sourcePath,
    this.dryRun = false,
    this.stopOnError = true,
    this.batchSize = 500,
  });

  /// Path to the legacy Android SQLite database file (`legado.db`).
  final String sourcePath;

  /// If true, scan and compute counts without writing to the target database.
  final bool dryRun;

  /// If true, stop importing and rollback on the first fatal error.
  ///
  /// When false, the importer continues past per-row errors and records them
  /// in the report. Table-level and schema-level errors always stop the import.
  final bool stopOnError;

  /// Number of rows to read and insert per batch.
  final int batchSize;
}

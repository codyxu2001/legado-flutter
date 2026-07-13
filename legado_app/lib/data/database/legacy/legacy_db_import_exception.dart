/// Exceptions for the LegacyDbImporter (C9).
///
/// Thrown when the legacy database cannot be imported due to validation
/// failures, file access issues, or schema mismatches.
library;

/// Base class for all LegacyDbImporter errors.
class LegacyDbImportException implements Exception {
  const LegacyDbImportException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() =>
      'LegacyDbImportException: $message${cause != null ? ' ($cause)' : ''}';
}

/// Source database file does not exist or is not readable.
class LegacyDbFileNotFoundException extends LegacyDbImportException {
  const LegacyDbFileNotFoundException(String path)
    : super('Legacy database file not found or not readable: $path');
}

/// Source database user_version does not match expected legacy version (89).
class LegacyDbVersionMismatchException extends LegacyDbImportException {
  const LegacyDbVersionMismatchException({
    required int actual,
    required int expected,
  }) : super(
         'Legacy database user_version mismatch: got $actual, expected $expected',
       );
}

/// Schema diff validation found errors.
class LegacySchemaValidationException extends LegacyDbImportException {
  LegacySchemaValidationException(List<String> errors)
    : super(
        'Legacy schema validation failed with ${errors.length} error(s):\n'
        '${errors.map((e) => '  - $e').join('\n')}',
      );
}

/// A required legacy table is missing from the source database.
class LegacyTableMissingException extends LegacyDbImportException {
  LegacyTableMissingException(String tableName)
    : super('Required legacy table not found in source database: $tableName');
}

/// Target database transaction failed and was rolled back.
class LegacyImportTransactionException extends LegacyDbImportException {
  const LegacyImportTransactionException(super.detail, {super.cause});
}

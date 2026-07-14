/// LegacyDbImporter (C9).
///
/// Reads an Android Room v89 SQLite database file and imports in-scope data
/// into the Flutter drift database.
///
/// Design:
/// - Opens the source database in **read-only** mode (never modifies source).
/// - Validates `PRAGMA user_version` equals 89 before importing.
/// - Calls [validateLegacySchema] (C8) to ensure mapping is error-free.
/// - Validates [legacyImportPlan] covers all in-scope tables (C9-fix).
/// - Uses the explicit [legacyImportPlan] order (C9-fix), not schema order.
/// - Uses the C7 [legacyRoomSchema] mapping to translate columns.
/// - Writes to the target [AppDatabase] within a single transaction.
/// - **Non-destructive**: never uses INSERT OR REPLACE / DELETE / DROP.
///   Uses per-table conflict keys, update whitelists, timestamp guards, or
///   ON CONFLICT DO NOTHING when a safe merge cannot be proven.
/// - Fatal errors trigger a full transaction rollback.
/// - Non-fatal field losses are recorded in the report.
/// - Out-of-scope and deferred tables are skipped.
/// - Special conversions: chapters composite PK -> UNIQUE constraint;
///   bookmarks `time` PK -> autoIncrement `id`.
///
/// This file does NOT modify the Flutter drift schema or schemaVersion.
library;

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart';

import '../app_database.dart';
import 'flutter_schema_metadata.dart';
import 'legacy_db_import_exception.dart';
import 'legacy_db_import_options.dart';
import 'legacy_db_import_report.dart';
import 'legacy_import_plan.dart';
import 'legacy_room_column.dart';
import 'legacy_room_schema.dart';
import 'legacy_room_table.dart';
import 'legacy_schema_validator.dart';

/// Imports data from a legacy Room v89 database into the Flutter drift database.
class LegacyDbImporter {
  LegacyDbImporter(this._targetDb);

  final AppDatabase _targetDb;

  /// Runs the import according to [options].
  ///
  /// Returns a structured [LegacyDbImportReport]. Throws
  /// [LegacyDbImportException] on fatal errors (file not found, version
  /// mismatch, schema validation failure).
  Future<LegacyDbImportReport> import(LegacyDbImportOptions options) async {
    final startedAt = DateTime.now();
    final sourceFile = File(options.sourcePath);
    if (!sourceFile.existsSync()) {
      throw LegacyDbFileNotFoundException(options.sourcePath);
    }

    _assertNoSourceSidecars(options.sourcePath);
    final sourceModifiedAt = sourceFile.lastModifiedSync();
    final sourceLength = sourceFile.lengthSync();

    Database? sourceDb;
    var sourceTransactionOpen = false;
    try {
      sourceDb = _openReadOnly(options.sourcePath);
      // A persisted WAL journal mode is safe after a complete checkpoint and
      // clean close. Active sidecars, not the historical mode flag, determine
      // whether the source snapshot can be proven self-contained.
      _assertNoSourceSidecars(options.sourcePath);
      sourceDb.execute('BEGIN');
      sourceTransactionOpen = true;

      final versionResult = sourceDb.select('PRAGMA user_version').first;
      final legacyVersion = versionResult['user_version'] as int;
      if (legacyVersion != legacyRoomSchemaVersion) {
        throw LegacyDbVersionMismatchException(
          actual: legacyVersion,
          expected: legacyRoomSchemaVersion,
        );
      }

      final schemaDiff = validateLegacySchema();
      if (schemaDiff.hasErrors) {
        throw LegacySchemaValidationException(schemaDiff.errors);
      }
      final planErrors = validateImportPlan();
      if (planErrors.isNotEmpty) {
        throw LegacySchemaValidationException(planErrors);
      }
      final derivedErrors = validateDerivedSteps();
      if (derivedErrors.isNotEmpty) {
        throw LegacySchemaValidationException(derivedErrors);
      }

      final tableResults = <LegacyTableImportResult>[];
      final derivedResults = <LegacyDerivedImportResult>[];
      final importedTables = <String>[];
      final skippedTables = <String>[];
      final fieldLossWarnings = <String>[];
      final specialConversions = <String>[];

      final plannedNames = legacyImportPlan.map((e) => e.legacyTable).toSet();
      for (final legacyTable in legacyRoomSchema) {
        if (legacyTable.scope == LegacyTableScope.outOfScope ||
            legacyTable.scope == LegacyTableScope.deferred ||
            legacyTable.scope == LegacyTableScope.ignored ||
            !legacyTable.hasFlutterCounterpart) {
          skippedTables.add(legacyTable.name);
          continue;
        }
        if (!plannedNames.contains(legacyTable.name)) {
          throw LegacySchemaValidationException(<String>[
            'In-scope table "${legacyTable.name}" has a Flutter counterpart '
                'but is missing from legacyImportPlan',
          ]);
        }
      }

      Future<void> executeImport() async {
        for (final legacyTable in orderedInScopeTables()) {
          final LegacyTableImportResult result;
          if (legacyTable.name == 'bookmarks') {
            result = await _importBookmarks(
              sourceDb: sourceDb!,
              legacyTable: legacyTable,
              options: options,
            );
          } else if (legacyTable.name == 'replace_rules') {
            result = await _importReplaceRules(
              sourceDb: sourceDb!,
              legacyTable: legacyTable,
              options: options,
            );
          } else {
            result = await _importTable(
              sourceDb: sourceDb!,
              legacyTable: legacyTable,
              options: options,
            );
          }

          tableResults.add(result);
          if (result.rowsRead > 0) importedTables.add(legacyTable.name);
          fieldLossWarnings.addAll(result.fieldLosses);
          if (result.specialConversion != null) {
            specialConversions.add(result.specialConversion!);
          }
          if (result.error != null || result.rowsFailed > 0) {
            final detail = result.error ?? '${result.rowsFailed} row(s) failed';
            throw LegacyImportTransactionException(
              '${legacyTable.name} import failed: $detail',
            );
          }
        }

        if (!options.dryRun) {
          for (final step in orderedDerivedSteps()) {
            final LegacyDerivedImportResult result;
            if (step.name == 'derive_book_group_members') {
              result = await _deriveBookGroupMembers(options: options);
            } else if (step.name == 'derive_reading_progress') {
              result = await _deriveReadingProgress(options: options);
            } else {
              continue;
            }
            derivedResults.add(result);
            fieldLossWarnings.addAll(result.warnings);
            if (result.error != null || result.rowsFailed > 0) {
              final detail =
                  result.error ?? '${result.rowsFailed} row(s) failed';
              throw LegacyImportTransactionException(
                '${step.name} failed: $detail',
              );
            }
          }
        }

        _verifySourceUnchanged(
          sourceFile,
          expectedModifiedAt: sourceModifiedAt,
          expectedLength: sourceLength,
        );
      }

      if (options.dryRun) {
        await executeImport();
      } else {
        await _targetDb.transaction(executeImport);
      }

      sourceDb.execute('COMMIT');
      sourceTransactionOpen = false;
      final completedAt = DateTime.now();
      return LegacyDbImportReport(
        legacyVersion: legacyVersion,
        targetSchemaVersion: _targetDb.schemaVersion,
        startedAt: startedAt,
        completedAt: completedAt,
        dryRun: options.dryRun,
        sourcePath: options.sourcePath,
        importedTables: importedTables,
        skippedTables: skippedTables,
        tableResults: tableResults,
        derivedResults: derivedResults,
        totalRowsRead: tableResults.fold(0, (sum, row) => sum + row.rowsRead),
        totalRowsImported: tableResults.fold(
          0,
          (sum, row) => sum + row.rowsImported,
        ),
        totalRowsSkipped: tableResults.fold(
          0,
          (sum, row) => sum + row.rowsSkipped,
        ),
        totalRowsFailed: tableResults.fold(
          0,
          (sum, row) => sum + row.rowsFailed,
        ),
        fieldLossWarnings: fieldLossWarnings,
        specialConversions: specialConversions,
        errors: const <String>[],
        success: true,
      );
    } on LegacyDbImportException {
      rethrow;
    } catch (error) {
      throw LegacyImportTransactionException(
        'Legacy database import failed; target transaction was rolled back',
        cause: error,
      );
    } finally {
      if (sourceTransactionOpen) {
        try {
          sourceDb?.execute('ROLLBACK');
        } catch (_) {
          // Closing the read-only connection below still releases the snapshot.
        }
      }
      sourceDb?.close();
    }
  }

  Database _openReadOnly(String path) {
    Database? db;
    try {
      final uri = Uri.file(path)
          .replace(
            queryParameters: const <String, String>{
              'mode': 'ro',
              'immutable': '1',
            },
          )
          .toString();
      db = sqlite3.open(uri, mode: OpenMode.readOnly, uri: true);
      db.execute('PRAGMA query_only = 1');
      return db;
    } catch (error) {
      db?.close();
      throw LegacyDbImportException(
        'Unable to open legacy database in read-only mode',
        cause: error,
      );
    }
  }

  void _assertNoSourceSidecars(String path) {
    for (final suffix in const <String>['-wal', '-shm', '-journal']) {
      final sidecar = File('$path$suffix');
      if (sidecar.existsSync()) {
        throw LegacyDbImportException(
          'Unsafe legacy database snapshot: ${sidecar.path} exists '
          '(${sidecar.lengthSync()} bytes). Checkpoint and close the Android '
          'database before importing.',
        );
      }
    }
  }

  void _verifySourceUnchanged(
    File sourceFile, {
    required DateTime expectedModifiedAt,
    required int expectedLength,
  }) {
    _assertNoSourceSidecars(sourceFile.path);
    final actualModifiedAt = sourceFile.lastModifiedSync();
    final actualLength = sourceFile.lengthSync();
    if (actualModifiedAt != expectedModifiedAt ||
        actualLength != expectedLength) {
      throw LegacyDbImportException(
        'Legacy database changed during import; refusing an inconsistent '
        'snapshot ($expectedModifiedAt/$expectedLength -> '
        '$actualModifiedAt/$actualLength)',
      );
    }
  }

  Future<T> _runImportStep<T>(Future<T> Function() action) => action();

  /// Imports a single table.
  Future<LegacyTableImportResult> _importTable({
    required Database sourceDb,
    required LegacyRoomTable legacyTable,
    required LegacyDbImportOptions options,
  }) async {
    final flutterTable = legacyTable.flutterTable!;
    final mappedColumns = legacyTable.mappedColumns;
    final unmappedColumns = legacyTable.unmappedColumns;

    // Check if source table exists.
    final tableExists = _tableExists(sourceDb, legacyTable.name);
    if (!tableExists) {
      // Table not in source database: not an error, just no data to import.
      return LegacyTableImportResult(
        legacyTable: legacyTable.name,
        flutterTable: flutterTable,
        rowsRead: 0,
        rowsImported: 0,
        rowsSkipped: 0,
        rowsFailed: 0,
        fieldLosses: <String>[],
      );
    }

    // Build SELECT column list (legacy column names, quoted for SQL keywords).
    // Only select columns that exist in the source table to handle partial
    // schemas gracefully.
    final sourceColumns = _getSourceColumns(sourceDb, legacyTable.name);
    final availableMappedColumns = mappedColumns
        .where((c) => sourceColumns.contains(c.name))
        .toList();
    final unmappedAvailableColumns = unmappedColumns
        .where((c) => sourceColumns.contains(c.name))
        .toList();

    // Update field losses to only include columns that were actually present.
    final actualFieldLosses = <String>[];
    for (final col in unmappedAvailableColumns) {
      actualFieldLosses.add(
        '${legacyTable.name}.${col.name}: ${_fieldLossReason(col)}',
      );
    }

    if (availableMappedColumns.isEmpty) {
      return LegacyTableImportResult(
        legacyTable: legacyTable.name,
        flutterTable: flutterTable,
        rowsRead: 0,
        rowsImported: 0,
        rowsSkipped: 0,
        rowsFailed: 0,
        fieldLosses: actualFieldLosses,
        error: 'No mappable columns found in source table',
      );
    }

    final legacyColNames = availableMappedColumns
        .map((c) => '"${c.name}"')
        .join(', ');
    final selectSql = 'SELECT $legacyColNames FROM "${legacyTable.name}"';

    // Build INSERT column list (flutter column names).
    final flutterColNames = availableMappedColumns
        .map((c) => '"${c.flutterColumn!}"')
        .toList();

    // Determine upsert strategy.
    final strategy = _upsertStrategy(legacyTable, flutterTable);

    // Compute extra required columns that don't exist in the legacy source
    // (e.g., createdAt, updatedAt in Flutter schema). These must be
    // populated with sensible defaults to satisfy NOT NULL constraints.
    final extraColumns = _computeExtraRequiredColumns(
      flutterTable,
      flutterColNames,
    );

    // Read rows.
    final rows = sourceDb.select(selectSql);

    // In dryRun mode, just count and return.
    if (options.dryRun) {
      return LegacyTableImportResult(
        legacyTable: legacyTable.name,
        flutterTable: flutterTable,
        rowsRead: rows.length,
        rowsImported: rows.length,
        rowsSkipped: 0,
        rowsFailed: 0,
        fieldLosses: actualFieldLosses,
        specialConversion: strategy.note,
      );
    }

    // Execute import within a transaction.
    var rowsImported = 0;
    var rowsFailed = 0;
    var rowsSkipped = 0;

    try {
      await _runImportStep(() async {
        for (final row in rows) {
          try {
            final values = <dynamic>[];
            for (final col in availableMappedColumns) {
              values.add(row[col.name]);
            }
            // Append default values for extra required columns.
            for (final ec in extraColumns) {
              values.add(ec.$2);
            }
            final allColumns = [
              ...flutterColNames,
              ...extraColumns.map((e) => '"${e.$1}"'),
            ];

            final inserted = await _insertRow(
              flutterTable: flutterTable,
              columns: allColumns,
              values: values,
              strategy: strategy,
              legacyTable: legacyTable,
              legacyMappedColumns: flutterColNames,
            );

            if (inserted) {
              rowsImported++;
            } else {
              rowsSkipped++;
              actualFieldLosses.add(
                '${legacyTable.name}: target conflict preserved existing '
                'business values (${strategy.note ?? "conservative policy"})',
              );
            }
          } catch (e) {
            rowsFailed++;
            if (options.stopOnError) {
              throw LegacyImportTransactionException(
                'Row import failed for ${legacyTable.name}: $e',
                cause: e,
              );
            }
          }
        }
      });
    } catch (e) {
      return LegacyTableImportResult(
        legacyTable: legacyTable.name,
        flutterTable: flutterTable,
        rowsRead: rows.length,
        rowsImported: rowsImported,
        rowsSkipped: rowsSkipped,
        rowsFailed: rowsFailed,
        fieldLosses: actualFieldLosses,
        specialConversion: strategy.note,
        error: e.toString(),
      );
    }

    return LegacyTableImportResult(
      legacyTable: legacyTable.name,
      flutterTable: flutterTable,
      rowsRead: rows.length,
      rowsImported: rowsImported,
      rowsSkipped: rowsSkipped,
      rowsFailed: rowsFailed,
      fieldLosses: actualFieldLosses,
      specialConversion: strategy.note,
    );
  }

  /// Special handler for the legacy `bookmarks` table.
  ///
  /// Legacy bookmarks has `bookName` + `bookAuthor` (no `bookUrl`), while
  /// the Flutter `bookmarks` table has a `bookUrl` FK to `books`. This method:
  /// 1. Reads each legacy bookmark row.
  /// 2. Resolves `bookUrl` by looking up `(bookName, bookAuthor)` in the
  ///    already-imported `books` table.
  /// 3. If no matching book is found, the row is skipped and a field loss
  ///    is recorded.
  /// 4. Maps `time` -> `created_at` and `updated_at`.
  /// 5. Uses legacy time as the stable migration identity. If the same
  ///    identity has different payload, preserves the target row and reports
  ///    the conflict.
  Future<LegacyTableImportResult> _importBookmarks({
    required Database sourceDb,
    required LegacyRoomTable legacyTable,
    required LegacyDbImportOptions options,
  }) async {
    const flutterTable = 'bookmarks';
    const specialConversionNote =
        'time PK -> autoIncrement id; '
        'bookName+bookAuthor -> bookUrl FK lookup; '
        'time PK -> created_at stable identity; '
        'same-time payload conflicts preserve the target row';

    // Check if source table exists.
    final tableExists = _tableExists(sourceDb, legacyTable.name);
    if (!tableExists) {
      return LegacyTableImportResult(
        legacyTable: legacyTable.name,
        flutterTable: flutterTable,
        rowsRead: 0,
        rowsImported: 0,
        rowsSkipped: 0,
        rowsFailed: 0,
        fieldLosses: <String>[],
      );
    }

    final sourceColumns = _getSourceColumns(sourceDb, legacyTable.name);
    if (!sourceColumns.contains('time')) {
      return LegacyTableImportResult(
        legacyTable: legacyTable.name,
        flutterTable: flutterTable,
        rowsRead: 0,
        rowsImported: 0,
        rowsSkipped: 0,
        rowsFailed: 0,
        fieldLosses: const <String>[],
        error: 'Legacy bookmarks.time primary key is required for safe import',
      );
    }

    // Build the list of columns to SELECT from the source. We read all
    // columns that the legacy schema defines, as long as they exist in the
    // source table.
    final readColumns = <String>[];
    for (final col in legacyTable.columns) {
      if (sourceColumns.contains(col.name)) {
        readColumns.add(col.name);
      }
    }
    if (readColumns.isEmpty) {
      return LegacyTableImportResult(
        legacyTable: legacyTable.name,
        flutterTable: flutterTable,
        rowsRead: 0,
        rowsImported: 0,
        rowsSkipped: 0,
        rowsFailed: 0,
        fieldLosses: <String>[],
        error: 'No columns found in source bookmarks table',
      );
    }

    final selectCols = readColumns.map((c) => '"$c"').join(', ');
    final selectSql = 'SELECT $selectCols FROM "${legacyTable.name}"';
    final rows = sourceDb.select(selectSql);

    // Record field losses for unmapped legacy columns that exist in source.
    final fieldLosses = <String>[];
    for (final col in legacyTable.columns) {
      if (sourceColumns.contains(col.name) &&
          col.mappingKind != LegacyColumnMappingKind.mapsToFlutterColumn) {
        fieldLosses.add(
          '${legacyTable.name}.${col.name}: ${_fieldLossReason(col)}',
        );
      }
    }

    // DryRun: just count.
    if (options.dryRun) {
      return LegacyTableImportResult(
        legacyTable: legacyTable.name,
        flutterTable: flutterTable,
        rowsRead: rows.length,
        rowsImported: rows.length,
        rowsSkipped: 0,
        rowsFailed: 0,
        fieldLosses: fieldLosses,
        specialConversion: specialConversionNote,
      );
    }

    var rowsImported = 0;
    var rowsFailed = 0;
    var rowsSkipped = 0;
    final errors = <String>[];

    try {
      await _runImportStep(() async {
        for (final row in rows) {
          try {
            final bookName = (row['bookName'] as String?) ?? '';
            final bookAuthor = (row['bookAuthor'] as String?) ?? '';

            // Resolve bookUrl by looking up (bookName, bookAuthor) in books.
            final bookUrl = await _lookupBookUrlByName(bookName, bookAuthor);
            if (bookUrl == null) {
              rowsSkipped++;
              fieldLosses.add(
                'bookmarks: skipped row with bookName="$bookName", '
                'bookAuthor="$bookAuthor" (no matching book in books table)',
              );
              continue;
            }

            // Map columns. Note: legacy fixture may store integers as TEXT,
            // so we use a helper to coerce values.
            final chapterIndex = _coerceInt(row['chapterIndex']) ?? 0;
            final chapterPos = _coerceInt(row['chapterPos']) ?? 0;
            final chapterName = (row['chapterName'] as String?) ?? '';
            final bookText = (row['bookText'] as String?) ?? '';
            final content = (row['content'] as String?) ?? '';
            final createdAt = _coerceInt(row['time']);
            if (createdAt == null) {
              throw const LegacyDbImportException(
                'Legacy bookmarks.time must be a valid millisecond timestamp',
              );
            }
            final updatedAt = createdAt;

            final sameIdentity = await _targetDb
                .customSelect(
                  'SELECT book_url, chapter_index, position, chapter_title, '
                  'content_preview, note FROM bookmarks '
                  'WHERE created_at = ? ORDER BY id LIMIT 1',
                  variables: <Variable<Object>>[Variable<int>(createdAt)],
                )
                .get();
            if (sameIdentity.isNotEmpty) {
              final existing = sameIdentity.first.data;
              final samePayload =
                  existing['book_url'] == bookUrl &&
                  existing['chapter_index'] == chapterIndex &&
                  existing['position'] == chapterPos &&
                  existing['chapter_title'] == chapterName &&
                  existing['content_preview'] == bookText &&
                  existing['note'] == content;
              if (!samePayload) {
                fieldLosses.add(
                  'bookmarks: legacy time $createdAt conflicts with an '
                  'existing bookmark payload; preserved target row',
                );
              }
              rowsSkipped++;
              continue;
            }

            await _targetDb.customStatement(
              'INSERT INTO bookmarks '
              '("book_url", "chapter_index", "position", "chapter_title", '
              '"content_preview", "note", "created_at", "updated_at") '
              'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
              <dynamic>[
                bookUrl,
                chapterIndex,
                chapterPos,
                chapterName,
                bookText,
                content,
                createdAt,
                updatedAt,
              ],
            );
            rowsImported++;
          } catch (e) {
            rowsFailed++;
            if (options.stopOnError) {
              throw LegacyImportTransactionException(
                'Row import failed for bookmarks: $e',
                cause: e,
              );
            }
            errors.add('bookmarks row failed: $e');
          }
        }
      });
    } catch (e) {
      return LegacyTableImportResult(
        legacyTable: legacyTable.name,
        flutterTable: flutterTable,
        rowsRead: rows.length,
        rowsImported: rowsImported,
        rowsSkipped: rowsSkipped,
        rowsFailed: rowsFailed,
        fieldLosses: fieldLosses,
        specialConversion: specialConversionNote,
        error: e.toString(),
      );
    }

    return LegacyTableImportResult(
      legacyTable: legacyTable.name,
      flutterTable: flutterTable,
      rowsRead: rows.length,
      rowsImported: rowsImported,
      rowsSkipped: rowsSkipped,
      rowsFailed: rowsFailed,
      fieldLosses: fieldLosses,
      specialConversion: specialConversionNote,
      error: errors.isEmpty ? null : errors.join('; '),
    );
  }

  /// Looks up a book's `bookUrl` by its `(name, author)` in the target
  /// database. Returns null if no matching book is found.
  Future<String?> _lookupBookUrlByName(String name, String author) async {
    final result = await _targetDb
        .customSelect(
          'SELECT book_url FROM books WHERE name = ? AND author = ? LIMIT 1',
          variables: <Variable<Object>>[
            Variable<String>(name),
            Variable<String>(author),
          ],
        )
        .get();
    if (result.isEmpty) return null;
    return result.first.data['book_url'] as String?;
  }

  /// Special handler for the legacy `replace_rules` table (C9-fix2).
  ///
  /// `replace_rules` has an autoIncrement `id` primary key with no natural
  /// UNIQUE constraint. The generic `ON CONFLICT DO NOTHING` strategy cannot
  /// detect duplicate business content (it only conflicts on PK, which is
  /// autoIncrement and never conflicts). This handler implements idempotency
  /// by pre-checking a content fingerprint of all legacy-mapped business
  /// columns before each INSERT.
  ///
  /// The fingerprint covers every legacy-mapped business field (excluding
  /// the autoIncrement `id`): name, group, pattern, replacement, scope,
  /// exclude_scope, scope_title, scope_content, enabled, is_regex,
  /// timeout_millisecond, sort_order.
  ///
  /// If a row with the same fingerprint already exists in the target, the
  /// legacy row is skipped (counted as rowsSkipped). This makes repeated
  /// imports idempotent without modifying the drift schema or adding a
  /// UNIQUE constraint.
  Future<LegacyTableImportResult> _importReplaceRules({
    required Database sourceDb,
    required LegacyRoomTable legacyTable,
    required LegacyDbImportOptions options,
  }) async {
    const flutterTable = 'replace_rules';
    const specialConversionNote =
        'autoIncrement id; idempotency by content fingerprint pre-check '
        '(name, group, pattern, replacement, scope, exclude_scope, '
        'scope_title, scope_content, enabled, is_regex, '
        'timeout_millisecond, sort_order)';

    // Check if source table exists.
    final tableExists = _tableExists(sourceDb, legacyTable.name);
    if (!tableExists) {
      return LegacyTableImportResult(
        legacyTable: legacyTable.name,
        flutterTable: flutterTable,
        rowsRead: 0,
        rowsImported: 0,
        rowsSkipped: 0,
        rowsFailed: 0,
        fieldLosses: <String>[],
      );
    }

    final sourceColumns = _getSourceColumns(sourceDb, legacyTable.name);

    // Build the list of mapped columns that exist in the source.
    final availableMappedColumns = legacyTable.mappedColumns
        .where((c) => sourceColumns.contains(c.name))
        .toList();
    // Field losses for unmapped columns present in source.
    final actualFieldLosses = <String>[];
    for (final col in legacyTable.unmappedColumns) {
      if (sourceColumns.contains(col.name)) {
        actualFieldLosses.add(
          '${legacyTable.name}.${col.name}: ${_fieldLossReason(col)}',
        );
      }
    }

    if (availableMappedColumns.isEmpty) {
      return LegacyTableImportResult(
        legacyTable: legacyTable.name,
        flutterTable: flutterTable,
        rowsRead: 0,
        rowsImported: 0,
        rowsSkipped: 0,
        rowsFailed: 0,
        fieldLosses: actualFieldLosses,
        error: 'No mappable columns found in source replace_rules',
      );
    }

    // The legacy autoIncrement id is neither selected nor inserted. Target
    // SQLite owns id allocation, so an unrelated target row with the same id
    // can never conflict with this import.
    final businessColumns = availableMappedColumns
        .where((column) => column.name != 'id')
        .toList();
    if (businessColumns.isEmpty) {
      return LegacyTableImportResult(
        legacyTable: legacyTable.name,
        flutterTable: flutterTable,
        rowsRead: 0,
        rowsImported: 0,
        rowsSkipped: 0,
        rowsFailed: 0,
        fieldLosses: actualFieldLosses,
        error: 'No replace_rules business columns available for safe import',
      );
    }
    final fingerprintColumns = businessColumns;

    final legacyColNames = businessColumns
        .map((column) => '"${column.name}"')
        .join(', ');
    final selectSql = 'SELECT $legacyColNames FROM "${legacyTable.name}"';
    final rows = sourceDb.select(selectSql);

    // DryRun: just count.
    if (options.dryRun) {
      return LegacyTableImportResult(
        legacyTable: legacyTable.name,
        flutterTable: flutterTable,
        rowsRead: rows.length,
        rowsImported: rows.length,
        rowsSkipped: 0,
        rowsFailed: 0,
        fieldLosses: actualFieldLosses,
        specialConversion: specialConversionNote,
      );
    }

    // Compute extra required columns (created_at/updated_at not in legacy).
    final flutterColNames = businessColumns
        .map((column) => '"${column.flutterColumn!}"')
        .toList();
    final extraColumns = _computeExtraRequiredColumns(
      flutterTable,
      flutterColNames,
    );

    var rowsImported = 0;
    var rowsFailed = 0;
    var rowsSkipped = 0;

    try {
      await _runImportStep(() async {
        for (final row in rows) {
          try {
            // Check if a row with the same fingerprint already exists.
            // We compare all business columns (excluding id).
            final whereParts = <String>[];
            final whereValues = <Variable<Object>>[];
            for (final col in fingerprintColumns) {
              // Quote column name to handle SQL keywords like "group".
              final flutterCol = '"${col.flutterColumn!}"';
              final normalized = _normalizeFingerprintValue(row[col.name]);
              if (normalized == null) {
                whereParts.add('$flutterCol IS NULL');
              } else {
                whereParts.add('$flutterCol = ?');
                whereValues.add(Variable<Object>(normalized));
              }
            }
            final whereClause = whereParts.join(' AND ');
            final existing = await _targetDb
                .customSelect(
                  'SELECT count(*) as c FROM $flutterTable WHERE $whereClause',
                  variables: whereValues,
                )
                .getSingle();
            if ((existing.data['c'] as int) > 0) {
              rowsSkipped++;
              continue;
            }

            // Insert the new row.
            final values = <dynamic>[];
            for (final column in businessColumns) {
              values.add(row[column.name]);
            }
            for (final ec in extraColumns) {
              values.add(ec.$2);
            }
            final allColumns = [
              ...flutterColNames,
              ...extraColumns.map((e) => '"${e.$1}"'),
            ];
            final placeholders = List.filled(allColumns.length, '?').join(', ');
            final colList = allColumns.join(', ');
            final sql =
                'INSERT INTO $flutterTable ($colList) '
                'VALUES ($placeholders)';
            await _targetDb.customStatement(sql, values);
            rowsImported++;
          } catch (e) {
            rowsFailed++;
            if (options.stopOnError) {
              throw LegacyImportTransactionException(
                'Row import failed for replace_rules: $e',
                cause: e,
              );
            }
          }
        }
      });
    } catch (e) {
      return LegacyTableImportResult(
        legacyTable: legacyTable.name,
        flutterTable: flutterTable,
        rowsRead: rows.length,
        rowsImported: rowsImported,
        rowsSkipped: rowsSkipped,
        rowsFailed: rowsFailed,
        fieldLosses: actualFieldLosses,
        specialConversion: specialConversionNote,
        error: e.toString(),
      );
    }

    return LegacyTableImportResult(
      legacyTable: legacyTable.name,
      flutterTable: flutterTable,
      rowsRead: rows.length,
      rowsImported: rowsImported,
      rowsSkipped: rowsSkipped,
      rowsFailed: rowsFailed,
      fieldLosses: actualFieldLosses,
      specialConversion: specialConversionNote,
    );
  }

  /// Normalizes a value for fingerprint comparison.
  ///
  /// Coerces integers stored as strings to int for consistent comparison.
  /// Returns null for null values (so they can be compared with IS NULL).
  Object? _normalizeFingerprintValue(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) {
      // Try to parse as int for consistent comparison with INTEGER columns.
      final parsed = int.tryParse(value);
      if (parsed != null) return parsed;
      return value;
    }
    if (value is num) return value.toInt();
    return value;
  }

  /// Derives `book_group_members` rows from legacy `Book.group` bitmask (C9-fix3).
  ///
  /// Legacy Android stores book→group relationships as a Long bitmask in
  /// `books.group`. Each bit position corresponds to a `book_groups.groupId`
  /// (which is a power of 2, e.g. 1, 2, 4, 8). A book belongs to group X if
  /// `book.group & group.groupId > 0`.
  ///
  /// Special groups (negative IDs like IdAll=-1, IdLocal=-2) are NOT part of
  /// the bitmask — they are virtual groups computed from book type at runtime.
  /// Only `groupId > 0` groups are real user groups that participate in the
  /// bitmask.
  ///
  /// Non-breaking: skips existing (book_url, group_id) pairs; does not delete
  /// existing memberships.
  Future<LegacyDerivedImportResult> _deriveBookGroupMembers({
    required LegacyDbImportOptions options,
  }) async {
    const stepName = 'derive_book_group_members';
    const targetTable = 'book_group_members';

    var rowsRead = 0;
    var rowsImported = 0;
    var rowsSkipped = 0;
    var rowsFailed = 0;
    final warnings = <String>[];

    try {
      await _runImportStep(() async {
        // Load all user-defined groups (groupId > 0) from the target.
        final groups = await _targetDb
            .customSelect('SELECT id FROM book_groups WHERE id > 0')
            .get();
        final groupIds = groups.map((r) => r.data['id'] as int).toList();

        // Load all books that have a non-null, non-zero group bitmask.
        final books = await _targetDb
            .customSelect(
              'SELECT book_url, group_id FROM books '
              'WHERE group_id IS NOT NULL AND group_id > 0',
            )
            .get();

        rowsRead = books.length;

        for (final bookRow in books) {
          final bookUrl = bookRow.data['book_url'] as String;
          final groupBitmask = bookRow.data['group_id'] as int;

          for (final groupId in groupIds) {
            if ((groupBitmask & groupId) > 0) {
              // Check if membership already exists (non-breaking).
              final existing = await _targetDb
                  .customSelect(
                    'SELECT count(*) as c FROM $targetTable '
                    'WHERE book_url = ? AND group_id = ?',
                    variables: <Variable<Object>>[
                      Variable<String>(bookUrl),
                      Variable<int>(groupId),
                    ],
                  )
                  .getSingle();
              if ((existing.data['c'] as int) > 0) {
                rowsSkipped++;
                continue;
              }

              try {
                final now = DateTime.now().millisecondsSinceEpoch;
                await _targetDb.customStatement(
                  'INSERT INTO $targetTable (book_url, group_id, created_at) '
                  'VALUES (?, ?, ?)',
                  <dynamic>[bookUrl, groupId, now],
                );
                rowsImported++;
              } catch (e) {
                rowsFailed++;
                if (options.stopOnError) {
                  throw LegacyImportTransactionException(
                    'Failed to insert book_group_members for '
                    'book_url=$bookUrl group_id=$groupId: $e',
                    cause: e,
                  );
                }
              }
            }
          }

          // Detect unknown group bits (bits set in bitmask but no matching
          // group in book_groups).
          final knownBits = groupIds.fold<int>(0, (acc, g) => acc | g);
          final unknownBits = groupBitmask & ~knownBits;
          if (unknownBits != 0) {
            warnings.add(
              'Book "$bookUrl" has unknown group bits: '
              'bitmask=$groupBitmask unknown=$unknownBits',
            );
          }
        }
      });
    } catch (e) {
      return LegacyDerivedImportResult(
        stepName: stepName,
        targetTable: targetTable,
        rowsRead: rowsRead,
        rowsImported: rowsImported,
        rowsSkipped: rowsSkipped,
        rowsFailed: rowsFailed,
        warnings: warnings,
        error: e.toString(),
      );
    }

    return LegacyDerivedImportResult(
      stepName: stepName,
      targetTable: targetTable,
      rowsRead: rowsRead,
      rowsImported: rowsImported,
      rowsSkipped: rowsSkipped,
      rowsFailed: rowsFailed,
      warnings: warnings,
    );
  }

  /// Derives `reading_progress` rows from legacy Book reading fields (C9-fix3).
  ///
  /// Legacy Android stores reading position in the `books` table:
  /// - `durChapterIndex` (Int) → reading_progress.chapter_index
  /// - `durChapterPos` (Int) → reading_progress.position
  /// - `durChapterTime` (Long) → reading_progress.updated_at
  /// - `durChapterTitle` (String?) → used for chapter_url lookup (optional)
  ///
  /// Only creates reading_progress rows for books that have actual reading
  /// data (durChapterTime > 0 OR durChapterIndex > 0 OR durChapterPos > 0).
  ///
  /// Non-breaking: if target reading_progress.updated_at >= legacy
  /// last_read_time, the row is skipped (target is newer).
  Future<LegacyDerivedImportResult> _deriveReadingProgress({
    required LegacyDbImportOptions options,
  }) async {
    const stepName = 'derive_reading_progress';
    const targetTable = 'reading_progress';

    var rowsRead = 0;
    var rowsImported = 0;
    var rowsSkipped = 0;
    var rowsFailed = 0;
    final warnings = <String>[];

    try {
      await _runImportStep(() async {
        final books = await _targetDb
            .customSelect(
              'SELECT book_url, dur_chapter_index, dur_chapter_pos, '
              'last_read_time, total_chapter_num FROM books '
              'WHERE last_read_time != 0 OR dur_chapter_index != 0 '
              'OR dur_chapter_pos != 0',
            )
            .get();
        rowsRead = books.length;

        for (final bookRow in books) {
          final bookUrl = bookRow.data['book_url'] as String;
          final rawChapterIndex = bookRow.data['dur_chapter_index'] as int;
          final rawPosition = bookRow.data['dur_chapter_pos'] as int;
          final rawLastReadTime = bookRow.data['last_read_time'] as int;
          final totalChapterNum = bookRow.data['total_chapter_num'] as int;

          final existing = await _targetDb
              .customSelect(
                'SELECT updated_at FROM $targetTable WHERE book_url = ?',
                variables: <Variable<Object>>[Variable<String>(bookUrl)],
              )
              .get();
          final legacyUpdatedAt = rawLastReadTime < 0 ? 0 : rawLastReadTime;
          if (rawLastReadTime < 0) {
            warnings.add(
              'Book "$bookUrl" has negative durChapterTime '
              '$rawLastReadTime; clamped to 0 milliseconds',
            );
          }
          if (existing.isNotEmpty) {
            final targetUpdatedAt = existing.first.data['updated_at'] as int;
            if (targetUpdatedAt >= legacyUpdatedAt) {
              rowsSkipped++;
              continue;
            }
          }

          var chapterIndex = rawChapterIndex < 0 ? 0 : rawChapterIndex;
          if (rawChapterIndex < 0) {
            warnings.add(
              'Book "$bookUrl" has negative chapter index '
              '$rawChapterIndex; clamped to 0',
            );
          }

          final actualChapters = await _targetDb
              .customSelect(
                'SELECT chapter_index, chapter_url FROM book_chapters '
                'WHERE book_url = ? ORDER BY chapter_index',
                variables: <Variable<Object>>[Variable<String>(bookUrl)],
              )
              .get();
          String? chapterUrl;
          if (actualChapters.isNotEmpty) {
            if (totalChapterNum <= 0 ||
                totalChapterNum != actualChapters.length) {
              warnings.add(
                'Book "$bookUrl" totalChapterNum=$totalChapterNum differs '
                'from ${actualChapters.length} imported chapters; using the '
                'actual chapter index set as the safe boundary',
              );
            }

            QueryRow? selectedChapter;
            for (final chapter in actualChapters) {
              final actualIndex = chapter.data['chapter_index'] as int;
              if (actualIndex == chapterIndex) {
                selectedChapter = chapter;
                break;
              }
              if (actualIndex <= chapterIndex) {
                selectedChapter = chapter;
              }
            }
            selectedChapter ??= actualChapters.first;
            final recoveredIndex = selectedChapter.data['chapter_index'] as int;
            if (recoveredIndex != chapterIndex) {
              warnings.add(
                'Book "$bookUrl" chapter index $chapterIndex is not present '
                'in book_chapters; corrected to recoverable index '
                '$recoveredIndex (clamped to $recoveredIndex)',
              );
              chapterIndex = recoveredIndex;
            }
            chapterUrl = selectedChapter.data['chapter_url'] as String?;
          } else {
            final fallbackIndex = totalChapterNum <= 0
                ? 0
                : chapterIndex >= totalChapterNum
                ? totalChapterNum - 1
                : chapterIndex;
            if (fallbackIndex != chapterIndex) {
              warnings.add(
                'Book "$bookUrl" has no imported chapters; clamped chapter '
                'index $chapterIndex to metadata boundary $fallbackIndex',
              );
              chapterIndex = fallbackIndex;
            }
            warnings.add(
              'Book "$bookUrl" has no imported chapters; progress kept '
              'without a fabricated chapter_url',
            );
          }

          if (totalChapterNum > 0 &&
              actualChapters.isEmpty &&
              rawChapterIndex >= totalChapterNum) {
            warnings.add(
              'Book "$bookUrl" chapter index $rawChapterIndex exceeds '
              'totalChapterNum=$totalChapterNum',
            );
          }

          final position = rawPosition < 0 ? 0 : rawPosition;
          if (rawPosition < 0) {
            warnings.add(
              'Book "$bookUrl" has negative position $rawPosition; '
              'clamped to 0',
            );
          }

          if (chapterUrl == null || chapterUrl.isEmpty) {
            warnings.add(
              'Book "$bookUrl" chapter index $chapterIndex has no matching '
              'chapter_url; progress imported without chapter_url',
            );
          }

          try {
            if (existing.isNotEmpty) {
              await _targetDb.customStatement(
                'UPDATE $targetTable SET chapter_url = ?, chapter_index = ?, '
                'position = ?, updated_at = ? WHERE book_url = ?',
                <dynamic>[
                  chapterUrl,
                  chapterIndex,
                  position,
                  legacyUpdatedAt,
                  bookUrl,
                ],
              );
            } else {
              await _targetDb.customStatement(
                'INSERT INTO $targetTable '
                '(book_url, chapter_url, chapter_index, position, updated_at) '
                'VALUES (?, ?, ?, ?, ?)',
                <dynamic>[
                  bookUrl,
                  chapterUrl,
                  chapterIndex,
                  position,
                  legacyUpdatedAt,
                ],
              );
            }
            rowsImported++;
          } catch (error) {
            rowsFailed++;
            if (options.stopOnError) {
              throw LegacyImportTransactionException(
                'Failed to write reading_progress for book_url=$bookUrl',
                cause: error,
              );
            }
          }
        }
      });
    } catch (error) {
      return LegacyDerivedImportResult(
        stepName: stepName,
        targetTable: targetTable,
        rowsRead: rowsRead,
        rowsImported: rowsImported,
        rowsSkipped: rowsSkipped,
        rowsFailed: rowsFailed,
        warnings: warnings,
        error: error.toString(),
      );
    }

    return LegacyDerivedImportResult(
      stepName: stepName,
      targetTable: targetTable,
      rowsRead: rowsRead,
      rowsImported: rowsImported,
      rowsSkipped: rowsSkipped,
      rowsFailed: rowsFailed,
      warnings: warnings,
    );
  }

  /// Checks if a table exists in the source database.
  bool _tableExists(Database db, String tableName) {
    final result = db.select(
      'SELECT count(*) as c FROM sqlite_master '
      "WHERE type='table' AND name='$tableName'",
    );
    return (result.first['c'] as int) > 0;
  }

  /// Gets the set of column names in a source table.
  Set<String> _getSourceColumns(Database db, String tableName) {
    final result = db.select('PRAGMA table_info("$tableName")');
    return result.map((row) => row['name'] as String).toSet();
  }

  /// Computes extra required columns that exist in the Flutter target table
  /// but are NOT in the mapped legacy columns.
  ///
  /// These are columns like `createdAt`, `updatedAt` that are NOT NULL in
  /// the Flutter schema but have no counterpart in the legacy Room v89 schema.
  /// They must be populated with sensible defaults during import.
  List<(String, dynamic)> _computeExtraRequiredColumns(
    String targetTableName,
    List<String> mappedFlutterColNames,
  ) {
    final flutterTableMeta = flutterTable(targetTableName);
    if (flutterTableMeta == null) return [];

    // Strip quotes from mapped column names for comparison.
    final mappedNames = mappedFlutterColNames
        .map((c) => c.replaceAll('"', ''))
        .toSet();

    final extras = <(String, dynamic)>[];
    for (final col in flutterTableMeta.columns) {
      if (mappedNames.contains(col.sqlName)) continue;
      // Skip autoIncrement PK columns - SQLite assigns these automatically.
      if (col.autoIncrement && col.primaryKey) continue;
      if (col.notNull && !col.hasDefault) {
        // Provide a sensible default based on type.
        final defaultValue = _defaultForType(col.type);
        extras.add((col.sqlName, defaultValue));
      }
    }
    return extras;
  }

  /// Returns a sensible default value for a Flutter column type.
  dynamic _defaultForType(FlutterColumnType type) {
    switch (type) {
      case FlutterColumnType.text:
        return '';
      case FlutterColumnType.integer:
      case FlutterColumnType.int64:
        return 0;
      case FlutterColumnType.bool:
        return 0;
      case FlutterColumnType.real:
        return 0.0;
      case FlutterColumnType.blob:
        return null;
      case FlutterColumnType.datetime:
        return DateTime.now().millisecondsSinceEpoch;
    }
  }

  /// Inserts a single row into the target database.
  ///
  /// C9-fix: This method is **non-destructive**. It never uses
  /// INSERT OR REPLACE, DELETE, or DROP. Depending on the strategy:
  /// - [insertOnConflictUpdate]: INSERT ... ON CONFLICT(...) DO UPDATE SET
  ///   with COALESCE(excluded.col, table.col) so that null legacy values
  ///   do NOT overwrite existing target values. Only legacy-mapped columns
  ///   are included in the UPDATE SET; extra required columns (e.g.
  ///   created_at, updated_at) are only used for the INSERT, preserving
  ///   target values for existing rows.
  /// - [insertOnConflictDoNothing]: INSERT ... ON CONFLICT DO NOTHING
  ///   (skip if any conflict).
  /// - [insertWithPreCheck]: pre-check by business key, skip if exists.
  Future<bool> _insertRow({
    required String flutterTable,
    required List<String> columns,
    required List<dynamic> values,
    required _UpsertStrategy strategy,
    required LegacyRoomTable legacyTable,
    required List<String> legacyMappedColumns,
  }) async {
    final placeholders = List.filled(columns.length, '?').join(', ');
    final colList = columns.join(', ');

    if (legacyTable.name == 'books') {
      final bookUrlIndex = columns.indexOf('"book_url"');
      final nameIndex = columns.indexOf('"name"');
      final authorIndex = columns.indexOf('"author"');
      if (bookUrlIndex >= 0 && nameIndex >= 0 && authorIndex >= 0) {
        final alternateConflict = await _targetDb
            .customSelect(
              'SELECT count(*) AS c FROM books '
              'WHERE name = ? AND author = ? AND book_url != ?',
              variables: <Variable<Object>>[
                Variable<Object>(values[nameIndex] as Object),
                Variable<Object>(values[authorIndex] as Object),
                Variable<Object>(values[bookUrlIndex] as Object),
              ],
            )
            .getSingle();
        if ((alternateConflict.data['c'] as int) > 0) return false;
      }
    }

    switch (strategy.kind) {
      case _UpsertKind.insertOnConflictUpdate:
        // Non-destructive UPSERT: ON CONFLICT(conflictCols) DO UPDATE SET
        // only legacy-mapped columns, using COALESCE to preserve target
        // values when legacy is null.
        final conflictCols = strategy.conflictColumns!.join(', ');
        // Build UPDATE SET only from legacy-mapped columns (not extra
        // required columns like created_at/updated_at).
        final mappedColSet = legacyMappedColumns
            .map((column) => column.replaceAll('"', ''))
            .toSet();
        final updateCols = strategy.updateColumns
            .where(mappedColSet.contains)
            .where((column) => !strategy.conflictColumns!.contains(column))
            .map((column) {
              final mergeValue =
                  'COALESCE(excluded."$column", $flutterTable."$column")';
              final guard = strategy.updateGuards[column];
              if (guard == null) return '"$column" = $mergeValue';
              return '"$column" = CASE WHEN $guard THEN $mergeValue '
                  'ELSE $flutterTable."$column" END';
            })
            .join(', ');
        final updateWhere = strategy.updateWhere == null
            ? ''
            : ' WHERE ${strategy.updateWhere}';
        final sql = updateCols.isEmpty
            ? 'INSERT INTO $flutterTable ($colList) '
                  'VALUES ($placeholders) '
                  'ON CONFLICT($conflictCols) DO NOTHING'
            : 'INSERT INTO $flutterTable ($colList) '
                  'VALUES ($placeholders) '
                  'ON CONFLICT($conflictCols) DO UPDATE SET $updateCols'
                  '$updateWhere';
        await _targetDb.customStatement(sql, values);
        return _lastStatementChangedRows();

      case _UpsertKind.insertOnConflictDoNothing:
        // Skip if any conflict (PK or UNIQUE). Truly non-destructive:
        // never modifies existing rows.
        final sql =
            'INSERT INTO $flutterTable ($colList) '
            'VALUES ($placeholders) '
            'ON CONFLICT DO NOTHING';
        await _targetDb.customStatement(sql, values);
        return _lastStatementChangedRows();

      case _UpsertKind.insertWithPreCheck:
        // For bookmarks: check if a similar row already exists.
        // Build check clause from available columns.
        final checkColToIndex = <String, int>{};
        for (final checkCol in strategy.checkColumns!) {
          final idx = columns.indexOf('"$checkCol"');
          if (idx >= 0) {
            checkColToIndex[checkCol] = idx;
          }
        }
        if (checkColToIndex.isEmpty) {
          // Can't check for duplicates, just insert.
          final sql =
              'INSERT INTO $flutterTable ($colList) '
              'VALUES ($placeholders)';
          await _targetDb.customStatement(sql, values);
          return true;
        }
        final whereClause = checkColToIndex.keys
            .map((c) => '$c = ?')
            .join(' AND ');
        final checkValues = checkColToIndex.values
            .map((i) => values[i])
            .toList();
        final existing = await _targetDb
            .customSelect(
              'SELECT count(*) as c FROM $flutterTable WHERE $whereClause',
              variables: checkValues
                  .map((v) => Variable<Object>(v as Object?))
                  .toList(),
            )
            .getSingle();
        if ((existing.data['c'] as int) > 0) {
          return false; // Skip duplicate.
        }
        final insertSql =
            'INSERT INTO $flutterTable ($colList) '
            'VALUES ($placeholders)';
        await _targetDb.customStatement(insertSql, values);
        return true;
    }
  }

  Future<bool> _lastStatementChangedRows() async {
    final result = await _targetDb
        .customSelect('SELECT changes() AS c')
        .getSingle();
    return (result.data['c'] as int) > 0;
  }

  /// Determines the non-destructive upsert strategy for a table (C9-fix).
  ///
  /// Every strategy here avoids INSERT OR REPLACE / DELETE / DROP.
  /// Conflict targets are based on the actual Flutter drift schema's
  /// primary keys and UNIQUE constraints (see [flutterDriftSchema]).
  _UpsertStrategy _upsertStrategy(
    LegacyRoomTable legacyTable,
    String flutterTable,
  ) {
    if (legacyTable.name == 'chapters') {
      return const _UpsertStrategy(
        kind: _UpsertKind.insertOnConflictDoNothing,
        note:
            'UNIQUE(book_url, chapter_url) and UNIQUE(book_url, chapter_index); '
            'no reliable update timestamp, preserve target on conflict',
      );
    }

    if (legacyTable.name == 'bookmarks') {
      return const _UpsertStrategy(
        kind: _UpsertKind.insertWithPreCheck,
        checkColumns: <String>['created_at'],
        note: 'legacy time identity; preserve target on payload conflict',
      );
    }

    if (legacyTable.name == 'book_sources') {
      return const _UpsertStrategy(
        kind: _UpsertKind.insertOnConflictUpdate,
        conflictColumns: <String>['source_url'],
        updateColumns: <String>[
          'name',
          'source_group',
          'source_type',
          'custom_order',
          'enabled',
          'enabled_explore',
          'header',
          'login_url',
          'variable_comment',
          'last_update_time',
          'explore_url',
          'search_url',
          'rule_search',
          'rule_book_info',
          'rule_toc',
          'rule_content',
        ],
        updateWhere:
            'COALESCE(excluded.last_update_time, 0) > '
            'COALESCE(book_sources.last_update_time, 0)',
        note: 'update only when legacy last_update_time is newer',
      );
    }

    if (legacyTable.name == 'books') {
      return const _UpsertStrategy(
        kind: _UpsertKind.insertOnConflictUpdate,
        conflictColumns: <String>['book_url'],
        updateColumns: <String>[
          'toc_url',
          'origin',
          'origin_name',
          'name',
          'author',
          'kind',
          'cover_url',
          'intro',
          'type',
          'latest_chapter_title',
          'latest_chapter_time',
          'last_check_time',
          'total_chapter_num',
          'dur_chapter_title',
          'dur_chapter_index',
          'dur_chapter_pos',
          'last_read_time',
        ],
        updateGuards: <String, String>{
          'toc_url':
              'COALESCE(excluded.last_check_time, 0) > COALESCE(books.last_check_time, 0)',
          'origin':
              'COALESCE(excluded.last_check_time, 0) > COALESCE(books.last_check_time, 0)',
          'origin_name':
              'COALESCE(excluded.last_check_time, 0) > COALESCE(books.last_check_time, 0)',
          'name':
              'COALESCE(excluded.last_check_time, 0) > COALESCE(books.last_check_time, 0)',
          'author':
              'COALESCE(excluded.last_check_time, 0) > COALESCE(books.last_check_time, 0)',
          'kind':
              'COALESCE(excluded.last_check_time, 0) > COALESCE(books.last_check_time, 0)',
          'cover_url':
              'COALESCE(excluded.last_check_time, 0) > COALESCE(books.last_check_time, 0)',
          'intro':
              'COALESCE(excluded.last_check_time, 0) > COALESCE(books.last_check_time, 0)',
          'type':
              'COALESCE(excluded.last_check_time, 0) > COALESCE(books.last_check_time, 0)',
          'last_check_time':
              'COALESCE(excluded.last_check_time, 0) > COALESCE(books.last_check_time, 0)',
          'latest_chapter_title':
              'COALESCE(excluded.latest_chapter_time, 0) > COALESCE(books.latest_chapter_time, 0)',
          'latest_chapter_time':
              'COALESCE(excluded.latest_chapter_time, 0) > COALESCE(books.latest_chapter_time, 0)',
          'total_chapter_num':
              'COALESCE(excluded.latest_chapter_time, 0) > COALESCE(books.latest_chapter_time, 0)',
          'dur_chapter_title':
              'COALESCE(excluded.last_read_time, 0) > COALESCE(books.last_read_time, 0)',
          'dur_chapter_index':
              'COALESCE(excluded.last_read_time, 0) > COALESCE(books.last_read_time, 0)',
          'dur_chapter_pos':
              'COALESCE(excluded.last_read_time, 0) > COALESCE(books.last_read_time, 0)',
          'last_read_time':
              'COALESCE(excluded.last_read_time, 0) > COALESCE(books.last_read_time, 0)',
        },
        updateWhere:
            'COALESCE(excluded.last_read_time, 0) > '
            'COALESCE(books.last_read_time, 0) OR '
            'COALESCE(excluded.last_check_time, 0) > '
            'COALESCE(books.last_check_time, 0) OR '
            'COALESCE(excluded.latest_chapter_time, 0) > '
            'COALESCE(books.latest_chapter_time, 0)',
        note: 'update only when a legacy book activity timestamp is newer',
      );
    }

    if (legacyTable.name == 'searchBooks') {
      return const _UpsertStrategy(
        kind: _UpsertKind.insertOnConflictUpdate,
        conflictColumns: <String>['book_url'],
        updateColumns: <String>[
          'origin',
          'origin_name',
          'type',
          'name',
          'author',
          'kind',
          'cover_url',
          'intro',
          'word_count',
          'latest_chapter_title',
          'toc_url',
          'time',
          'variable',
          'origin_order',
          'chapter_word_count_text',
          'chapter_word_count',
          'respond_time',
        ],
        updateWhere:
            'COALESCE(excluded.time, 0) > COALESCE(searchBooks.time, 0)',
        note: 'update only when legacy searchBooks.time is newer',
      );
    }

    if (legacyTable.name == 'cookies') {
      return const _UpsertStrategy(
        kind: _UpsertKind.insertOnConflictDoNothing,
        note: 'cookies has no update timestamp; preserve target cookie',
      );
    }

    if (legacyTable.name == 'search_keywords') {
      return const _UpsertStrategy(
        kind: _UpsertKind.insertOnConflictUpdate,
        conflictColumns: <String>['keyword'],
        updateColumns: <String>['count', 'last_search_time'],
        updateWhere:
            'COALESCE(excluded.last_search_time, 0) > '
            'COALESCE(search_history.last_search_time, 0)',
        note: 'update only when legacy last_search_time is newer',
      );
    }

    if (legacyTable.name == 'caches') {
      return const _UpsertStrategy(
        kind: _UpsertKind.insertOnConflictDoNothing,
        note:
            'cache deadline is expiry, not modification time; preserve target '
            'and report conflicts',
      );
    }

    if (legacyTable.name == 'readRecord') {
      return const _UpsertStrategy(
        kind: _UpsertKind.insertOnConflictDoNothing,
        note:
            'readTime is accumulated duration, not modification time; '
            'preserve target and report conflicts',
      );
    }

    if (legacyTable.name == 'book_groups' ||
        legacyTable.name == 'txtTocRules' ||
        legacyTable.name == 'replace_rules') {
      return const _UpsertStrategy(
        kind: _UpsertKind.insertOnConflictDoNothing,
        note: 'no reliable update timestamp; preserve existing target row',
      );
    }

    return const _UpsertStrategy(
      kind: _UpsertKind.insertOnConflictDoNothing,
      note: 'unknown merge semantics; preserve existing target row',
    );
  }

  String _fieldLossReason(LegacyRoomColumn col) {
    switch (col.mappingKind) {
      case LegacyColumnMappingKind.ignoredBecauseOutOfScope:
        return 'out-of-scope (${col.note ?? "ignored"})';
      case LegacyColumnMappingKind.ignoredBecauseDeprecated:
        return 'deprecated (${col.note ?? "ignored"})';
      case LegacyColumnMappingKind.deferredToLaterBatch:
        return 'deferred (${col.note ?? "no target column"})';
      case LegacyColumnMappingKind.mapsToFlutterColumn:
        return 'mapped';
    }
  }

  /// Coerces a dynamic value (which may be int or String) to int.
  ///
  /// Legacy fixture databases may store integers as TEXT; real Room
  /// databases store them as INTEGER. This helper handles both cases.
  int? _coerceInt(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) {
      return int.tryParse(value);
    }
    if (value is num) return value.toInt();
    return null;
  }
}

/// Upsert strategy for a single table.
class _UpsertStrategy {
  const _UpsertStrategy({
    required this.kind,
    this.conflictColumns,
    this.checkColumns,
    this.updateColumns = const <String>[],
    this.updateGuards = const <String, String>{},
    this.updateWhere,
    this.note,
  });

  final _UpsertKind kind;
  final List<String>? conflictColumns;
  final List<String>? checkColumns;
  final List<String> updateColumns;
  final Map<String, String> updateGuards;
  final String? updateWhere;
  final String? note;
}

/// Kind of upsert operation (C9-fix: all non-destructive).
enum _UpsertKind {
  /// INSERT ... ON CONFLICT(...) DO UPDATE SET with COALESCE.
  /// Non-destructive: only updates legacy-mapped columns, preserves
  /// target values when legacy is null.
  insertOnConflictUpdate,

  /// INSERT ... ON CONFLICT DO NOTHING.
  /// Non-destructive: skips existing rows entirely.
  insertOnConflictDoNothing,

  /// INSERT with pre-check to skip duplicates (for tables without unique keys).
  insertWithPreCheck,
}

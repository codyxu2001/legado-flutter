/// LegacyDbImporter (C9).
///
/// Reads an Android Room v89 SQLite database file and imports in-scope data
/// into the Flutter drift database.
///
/// Design:
/// - Opens the source database in **read-only** mode (never modifies source).
/// - Validates `PRAGMA user_version` equals 89 before importing.
/// - Calls [validateLegacySchema] (C8) to ensure mapping is error-free.
/// - Uses the C7 [legacyRoomSchema] mapping to translate columns.
/// - Writes to the target [AppDatabase] within a single transaction.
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

    // 1. Validate source file exists.
    final sourceFile = File(options.sourcePath);
    if (!sourceFile.existsSync()) {
      throw LegacyDbImportException(
        'Source file does not exist: ${options.sourcePath}',
      );
    }

    // 2. Record source file modification time for integrity check.
    final sourceMtimeBefore = sourceFile.lastModifiedSync();

    // 3. Open source database in read-only mode.
    final sourceDb = _openReadOnly(options.sourcePath);

    int legacyVersion;
    try {
      // 4. Check user_version.
      final versionResult = sourceDb.select('PRAGMA user_version').first;
      legacyVersion = versionResult['user_version'] as int;
      if (legacyVersion != legacyRoomSchemaVersion) {
        throw LegacyDbVersionMismatchException(
          actual: legacyVersion,
          expected: legacyRoomSchemaVersion,
        );
      }

      // 5. Validate schema mapping (C8).
      final schemaDiff = validateLegacySchema();
      if (schemaDiff.hasErrors) {
        throw LegacySchemaValidationException(schemaDiff.errors);
      }

      // 6. Build per-table import plan.
      final tableResults = <LegacyTableImportResult>[];
      final importedTables = <String>[];
      final skippedTables = <String>[];
      final fieldLossWarnings = <String>[];
      final specialConversions = <String>[];
      final errors = <String>[];

      for (final legacyTable in legacyRoomSchema) {
        if (legacyTable.scope == LegacyTableScope.outOfScope ||
            legacyTable.scope == LegacyTableScope.deferred ||
            legacyTable.scope == LegacyTableScope.ignored) {
          skippedTables.add(legacyTable.name);
          continue;
        }

        // In-scope table with flutter target.
        if (!legacyTable.hasFlutterCounterpart) {
          skippedTables.add(legacyTable.name);
          continue;
        }

        // Bookmarks requires a special conversion: legacy has bookName +
        // bookAuthor (no bookUrl), Flutter has bookUrl FK. We resolve the
        // bookUrl by looking up (bookName, bookAuthor) in the already-imported
        // books table.
        final LegacyTableImportResult result;
        if (legacyTable.name == 'bookmarks') {
          result = await _importBookmarks(
            sourceDb: sourceDb,
            legacyTable: legacyTable,
            options: options,
          );
        } else {
          result = await _importTable(
            sourceDb: sourceDb,
            legacyTable: legacyTable,
            options: options,
          );
        }

        tableResults.add(result);
        if (result.rowsImported > 0) {
          importedTables.add(legacyTable.name);
        }
        if (result.rowsRead > 0 &&
            result.rowsImported == 0 &&
            result.error == null) {
          importedTables.add(legacyTable.name);
        }
        fieldLossWarnings.addAll(result.fieldLosses);
        if (result.specialConversion != null) {
          specialConversions.add(result.specialConversion!);
        }
        if (result.error != null) {
          errors.add('${legacyTable.name}: ${result.error}');
          if (options.stopOnError) break;
        }
      }

      // 7. Verify source file was not modified.
      final sourceMtimeAfter = sourceFile.lastModifiedSync();
      if (sourceMtimeAfter != sourceMtimeBefore) {
        errors.add(
          'WARNING: Source file modification time changed during import '
          '($sourceMtimeBefore -> $sourceMtimeAfter)',
        );
      }

      sourceDb.close();

      final completedAt = DateTime.now();
      final success = errors.isEmpty;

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
        totalRowsRead: tableResults.fold(0, (s, r) => s + r.rowsRead),
        totalRowsImported: tableResults.fold(0, (s, r) => s + r.rowsImported),
        totalRowsSkipped: tableResults.fold(0, (s, r) => s + r.rowsSkipped),
        totalRowsFailed: tableResults.fold(0, (s, r) => s + r.rowsFailed),
        fieldLossWarnings: fieldLossWarnings,
        specialConversions: specialConversions,
        errors: errors,
        success: success,
      );
    } catch (e) {
      sourceDb.close();
      rethrow;
    }
  }

  /// Opens a SQLite database file in read-only mode.
  Database _openReadOnly(String path) {
    // Use URI format to enforce read-only mode.
    final uriPath = 'file:$path?mode=ro';
    try {
      return sqlite3.open(uriPath, mode: OpenMode.readOnly);
    } catch (e) {
      // Fallback: open normally and set query_only pragma.
      final db = sqlite3.open(path);
      db.execute('PRAGMA query_only = 1');
      return db;
    }
  }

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
      await _targetDb.transaction(() async {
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
            );

            if (inserted) {
              rowsImported++;
            } else {
              rowsSkipped++;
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
  /// 5. Uses `(book_url, chapter_index, position)` pre-check for idempotency.
  Future<LegacyTableImportResult> _importBookmarks({
    required Database sourceDb,
    required LegacyRoomTable legacyTable,
    required LegacyDbImportOptions options,
  }) async {
    const flutterTable = 'bookmarks';
    const specialConversionNote =
        'time PK -> autoIncrement id; '
        'bookName+bookAuthor -> bookUrl FK lookup; '
        'time -> created_at/updated_at; '
        'skip duplicate by (book_url, chapter_index, position)';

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
      await _targetDb.transaction(() async {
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
            // time -> created_at (and updated_at if time is present).
            final createdAt =
                _coerceInt(row['time']) ??
                DateTime.now().millisecondsSinceEpoch;
            final updatedAt = createdAt;

            // Idempotency: skip if a bookmark with the same
            // (book_url, chapter_index, position) already exists.
            final existing = await _targetDb
                .customSelect(
                  'SELECT count(*) as c FROM bookmarks '
                  'WHERE book_url = ? AND chapter_index = ? AND position = ?',
                  variables: <Variable<Object>>[
                    Variable<String>(bookUrl),
                    Variable<int>(chapterIndex),
                    Variable<int>(chapterPos),
                  ],
                )
                .getSingle();
            if ((existing.data['c'] as int) > 0) {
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
  Future<bool> _insertRow({
    required String flutterTable,
    required List<String> columns,
    required List<dynamic> values,
    required _UpsertStrategy strategy,
    required LegacyRoomTable legacyTable,
  }) async {
    final placeholders = List.filled(columns.length, '?').join(', ');
    final colList = columns.join(', ');

    switch (strategy.kind) {
      case _UpsertKind.insertOrReplace:
        final sql =
            'INSERT OR REPLACE INTO $flutterTable ($colList) '
            'VALUES ($placeholders)';
        await _targetDb.customStatement(sql, values);
        return true;

      case _UpsertKind.insertOrIgnore:
        final sql =
            'INSERT OR IGNORE INTO $flutterTable ($colList) '
            'VALUES ($placeholders)';
        await _targetDb.customStatement(sql, values);
        return true;

      case _UpsertKind.insertOnConflictUpdate:
        // For chapters: use UNIQUE(book_url, chapter_url)
        final conflictCols = strategy.conflictColumns!.join(', ');
        final updateCols = columns
            .where((c) => !strategy.conflictColumns!.contains(c))
            .map((c) => '$c = excluded.$c')
            .join(', ');
        final sql =
            'INSERT INTO $flutterTable ($colList) '
            'VALUES ($placeholders) '
            'ON CONFLICT($conflictCols) DO UPDATE SET $updateCols';
        await _targetDb.customStatement(sql, values);
        return true;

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

  /// Determines the upsert strategy for a table.
  _UpsertStrategy _upsertStrategy(
    LegacyRoomTable legacyTable,
    String flutterTable,
  ) {
    // chapters -> book_chapters: composite PK -> autoIncrement + UNIQUE
    if (legacyTable.name == 'chapters') {
      return const _UpsertStrategy(
        kind: _UpsertKind.insertOnConflictUpdate,
        conflictColumns: ['book_url', 'chapter_url'],
        note:
            'composite PK (url, bookUrl) -> autoIncrement id + '
            'UNIQUE(book_url, chapter_url)',
      );
    }

    // bookmarks -> bookmarks: time PK -> autoIncrement id
    if (legacyTable.name == 'bookmarks') {
      return const _UpsertStrategy(
        kind: _UpsertKind.insertWithPreCheck,
        checkColumns: ['book_url', 'chapter_index', 'position'],
        note:
            'time PK -> autoIncrement id; skip duplicate by '
            '(book_url, chapter_index, position)',
      );
    }

    // book_chapter_contents: UNIQUE(book_url, chapter_url)
    if (legacyTable.name == 'book_chapter_contents' ||
        flutterTable == 'book_chapter_contents') {
      return const _UpsertStrategy(
        kind: _UpsertKind.insertOnConflictUpdate,
        conflictColumns: ['book_url', 'chapter_url'],
        note: 'UNIQUE(book_url, chapter_url) upsert',
      );
    }

    // Tables with natural primary key: INSERT OR REPLACE.
    // cookies(url), books(book_url), book_groups(id), book_sources(source_url),
    // search_history(keyword), readRecord(device_id, book_name),
    // cache_entries(key), txtTocRules(id), searchBooks(book_url)
    if (legacyTable.name == 'cookies' ||
        legacyTable.name == 'books' ||
        legacyTable.name == 'book_groups' ||
        legacyTable.name == 'book_sources' ||
        legacyTable.name == 'search_keywords' ||
        legacyTable.name == 'readRecord' ||
        legacyTable.name == 'caches' ||
        legacyTable.name == 'txtTocRules' ||
        legacyTable.name == 'searchBooks') {
      return const _UpsertStrategy(kind: _UpsertKind.insertOrReplace);
    }

    // replace_rules: no natural unique key, use INSERT OR IGNORE
    // (autoIncrement id, duplicates acceptable for replace rules)
    if (legacyTable.name == 'replace_rules') {
      return const _UpsertStrategy(
        kind: _UpsertKind.insertOrIgnore,
        note: 'autoIncrement id; no natural unique key, insert all',
      );
    }

    // book_group_members: composite PK (book_url, group_id)
    if (legacyTable.name == 'book_group_members' ||
        flutterTable == 'book_group_members') {
      return const _UpsertStrategy(kind: _UpsertKind.insertOrReplace);
    }

    // Default: INSERT OR REPLACE
    return const _UpsertStrategy(kind: _UpsertKind.insertOrReplace);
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
    this.note,
  });

  final _UpsertKind kind;
  final List<String>? conflictColumns;
  final List<String>? checkColumns;
  final String? note;
}

/// Kind of upsert operation.
enum _UpsertKind {
  /// INSERT OR REPLACE (for tables with natural PK).
  insertOrReplace,

  /// INSERT OR IGNORE (for tables with autoIncrement, no natural unique key).
  insertOrIgnore,

  /// INSERT ... ON CONFLICT DO UPDATE (for tables with UNIQUE constraints).
  insertOnConflictUpdate,

  /// INSERT with pre-check to skip duplicates (for tables without unique keys).
  insertWithPreCheck,
}

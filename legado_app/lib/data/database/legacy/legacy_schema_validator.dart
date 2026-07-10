/// Legacy Room v89 -> Flutter drift schema validator (C8).
///
/// Compares C7's [legacyRoomSchema] against [flutterDriftSchema] and produces
/// a [LegacySchemaDiffResult] that C9 LegacyDbImporter depends on.
///
/// Validation rules:
/// 1. Every in-scope legacy table with `flutterTable` must have its target
///    table exist in the Flutter drift schema.
/// 2. Every legacy column with `mapsToFlutterColumn` must have its target
///    column exist in the target Flutter table.
/// 3. Out-of-scope tables/columns are marked as ignored, not missing.
/// 4. Deferred tables/columns are marked as deferred, not missing.
/// 5. Primary key differences are recorded as C9 conversion risks.
///
/// This file does NOT read any real database file, does NOT implement the
/// importer, and does NOT modify the Flutter drift schema or its schemaVersion.
library;

import 'flutter_schema_metadata.dart';
import 'legacy_room_column.dart';
import 'legacy_room_schema.dart';
import 'legacy_room_table.dart';
import 'legacy_schema_diff.dart';

/// Validates the C7 legacy schema mapping against the Flutter drift schema.
///
/// Returns a [LegacySchemaDiffResult] containing per-table and per-column
/// diffs, plus any validation errors.
LegacySchemaDiffResult validateLegacySchema() {
  final errors = <String>[];
  final tableDiffs = <LegacyTableDiff>[];

  for (final legacyTable in legacyRoomSchema) {
    final diff = _diffTable(legacyTable, errors);
    tableDiffs.add(diff);
  }

  return LegacySchemaDiffResult(
    legacySchemaVersion: legacyRoomSchemaVersion,
    flutterSchemaVersion: flutterSchemaVersion,
    tableDiffs: tableDiffs,
    errors: errors,
  );
}

/// Diff a single legacy table against the Flutter schema.
LegacyTableDiff _diffTable(LegacyRoomTable legacyTable, List<String> errors) {
  switch (legacyTable.scope) {
    case LegacyTableScope.outOfScope:
      return _diffOutOfScopeTable(legacyTable);
    case LegacyTableScope.deferred:
      return _diffDeferredTable(legacyTable);
    case LegacyTableScope.ignored:
      return _diffIgnoredTable(legacyTable);
    case LegacyTableScope.inScope:
      return _diffInScopeTable(legacyTable, errors);
  }
}

LegacyTableDiff _diffOutOfScopeTable(LegacyRoomTable legacyTable) {
  final columnDiffs = <LegacyColumnDiff>[];
  for (final col in legacyTable.columns) {
    columnDiffs.add(
      LegacyColumnDiff(
        legacyTable: legacyTable.name,
        legacyColumn: col,
        kind: LegacyColumnDiffKind.ignoredOutOfScope,
      ),
    );
  }
  return LegacyTableDiff(
    legacyTable: legacyTable.name,
    kind: LegacyTableDiffKind.ignoredOutOfScope,
    readiness: ImporterReadiness.mustSkip,
    columnDiffs: columnDiffs,
    note: legacyTable.note ?? 'out-of-scope area',
  );
}

LegacyTableDiff _diffDeferredTable(LegacyRoomTable legacyTable) {
  final columnDiffs = <LegacyColumnDiff>[];
  for (final col in legacyTable.columns) {
    columnDiffs.add(
      LegacyColumnDiff(
        legacyTable: legacyTable.name,
        legacyColumn: col,
        kind: LegacyColumnDiffKind.deferred,
      ),
    );
  }
  return LegacyTableDiff(
    legacyTable: legacyTable.name,
    kind: LegacyTableDiffKind.deferred,
    readiness: ImporterReadiness.mustSkip,
    columnDiffs: columnDiffs,
    note: legacyTable.note ?? 'deferred to later batch',
  );
}

LegacyTableDiff _diffIgnoredTable(LegacyRoomTable legacyTable) {
  final columnDiffs = <LegacyColumnDiff>[];
  for (final col in legacyTable.columns) {
    columnDiffs.add(
      LegacyColumnDiff(
        legacyTable: legacyTable.name,
        legacyColumn: col,
        kind: LegacyColumnDiffKind.ignoredDeprecated,
      ),
    );
  }
  return LegacyTableDiff(
    legacyTable: legacyTable.name,
    kind: LegacyTableDiffKind.ignored,
    readiness: ImporterReadiness.mustSkip,
    columnDiffs: columnDiffs,
  );
}

LegacyTableDiff _diffInScopeTable(
  LegacyRoomTable legacyTable,
  List<String> errors,
) {
  final flutterTableName = legacyTable.flutterTable;

  // If no flutterTable, this is a missing target.
  if (flutterTableName == null) {
    errors.add(
      'Legacy table "${legacyTable.name}" is inScope but has no flutterTable target',
    );
    return LegacyTableDiff(
      legacyTable: legacyTable.name,
      kind: LegacyTableDiffKind.missingFlutterTable,
      readiness: ImporterReadiness.mustSkip,
      columnDiffs: <LegacyColumnDiff>[],
      note: 'inScope but no flutter target',
    );
  }

  // Check if the Flutter table exists.
  final targetTable = flutterTable(flutterTableName);
  if (targetTable == null) {
    errors.add(
      'Legacy table "${legacyTable.name}" maps to Flutter table "$flutterTableName" but it does not exist in drift schema',
    );
    return LegacyTableDiff(
      legacyTable: legacyTable.name,
      kind: LegacyTableDiffKind.missingFlutterTable,
      readiness: ImporterReadiness.mustSkip,
      columnDiffs: <LegacyColumnDiff>[],
      flutterTable: flutterTableName,
      note: 'Flutter table "$flutterTableName" not found',
    );
  }

  // Diff each column.
  final columnDiffs = <LegacyColumnDiff>[];
  var hasMissingColumn = false;
  var hasDeferredColumn = false;
  var hasIgnoredColumn = false;
  var hasUnsupportedColumn = false;

  for (final legacyCol in legacyTable.columns) {
    final colDiff = _diffColumn(
      legacyTable.name,
      legacyCol,
      targetTable,
      errors,
    );
    columnDiffs.add(colDiff);

    switch (colDiff.kind) {
      case LegacyColumnDiffKind.renamed:
        break;
      case LegacyColumnDiffKind.missingFlutterColumn:
        hasMissingColumn = true;
      case LegacyColumnDiffKind.deferred:
        hasDeferredColumn = true;
      case LegacyColumnDiffKind.ignoredOutOfScope:
      case LegacyColumnDiffKind.ignoredDeprecated:
        hasIgnoredColumn = true;
      case LegacyColumnDiffKind.unsupported:
        hasUnsupportedColumn = true;
      case LegacyColumnDiffKind.matched:
        break;
    }
  }

  // Determine table diff kind.
  final isRenamed = legacyTable.name != flutterTableName;
  final tableKind = isRenamed
      ? LegacyTableDiffKind.renamed
      : LegacyTableDiffKind.matched;

  // Determine importer readiness.
  final readiness = _classifyReadiness(
    legacyTable: legacyTable,
    flutterTable: targetTable,
    hasMissingColumn: hasMissingColumn,
    hasDeferredColumn: hasDeferredColumn,
    hasIgnoredColumn: hasIgnoredColumn,
    hasUnsupportedColumn: hasUnsupportedColumn,
  );

  // Check primary key differences.
  final pkNote = _checkPrimaryKeyDiff(legacyTable, targetTable);
  final note = pkNote != null ? 'PK: $pkNote' : null;

  return LegacyTableDiff(
    legacyTable: legacyTable.name,
    kind: tableKind,
    readiness: readiness,
    columnDiffs: columnDiffs,
    flutterTable: flutterTableName,
    note: note,
  );
}

/// Diff a single legacy column.
LegacyColumnDiff _diffColumn(
  String legacyTableName,
  LegacyRoomColumn legacyCol,
  FlutterTable flutterTable,
  List<String> errors,
) {
  switch (legacyCol.mappingKind) {
    case LegacyColumnMappingKind.ignoredBecauseOutOfScope:
      return LegacyColumnDiff(
        legacyTable: legacyTableName,
        legacyColumn: legacyCol,
        kind: LegacyColumnDiffKind.ignoredOutOfScope,
      );

    case LegacyColumnMappingKind.ignoredBecauseDeprecated:
      return LegacyColumnDiff(
        legacyTable: legacyTableName,
        legacyColumn: legacyCol,
        kind: LegacyColumnDiffKind.ignoredDeprecated,
      );

    case LegacyColumnMappingKind.deferredToLaterBatch:
      return LegacyColumnDiff(
        legacyTable: legacyTableName,
        legacyColumn: legacyCol,
        kind: LegacyColumnDiffKind.deferred,
        note: legacyCol.note,
      );

    case LegacyColumnMappingKind.mapsToFlutterColumn:
      final flutterColName = legacyCol.flutterColumn;
      if (flutterColName == null) {
        errors.add(
          'Column "$legacyTableName.${legacyCol.name}" is mapsToFlutterColumn but has no flutterColumn target',
        );
        return LegacyColumnDiff(
          legacyTable: legacyTableName,
          legacyColumn: legacyCol,
          kind: LegacyColumnDiffKind.missingFlutterColumn,
        );
      }

      // Check if the Flutter column exists.
      final flutterCol = flutterTable.column(flutterColName);
      if (flutterCol == null) {
        errors.add(
          'Column "$legacyTableName.${legacyCol.name}" maps to "$flutterTable.name.$flutterColName" but the column does not exist',
        );
        return LegacyColumnDiff(
          legacyTable: legacyTableName,
          legacyColumn: legacyCol,
          kind: LegacyColumnDiffKind.missingFlutterColumn,
          flutterColumn: flutterColName,
        );
      }

      // Check for rename.
      // Legacy column names are camelCase (from Android Room @Entity Kotlin
      // property names). Flutter drift SQL column names are snake_case by
      // default. When the legacy name converted to snake_case equals the
      // flutter column name, it is NOT a rename — both sides refer to the
      // same logical column with the same SQL storage name.
      final isRenamed = _toSnakeCase(legacyCol.name) != flutterColName;
      return LegacyColumnDiff(
        legacyTable: legacyTableName,
        legacyColumn: legacyCol,
        kind: isRenamed
            ? LegacyColumnDiffKind.renamed
            : LegacyColumnDiffKind.matched,
        flutterColumn: flutterColName,
        note: isRenamed ? '${legacyCol.name} -> $flutterColName' : null,
      );
  }
}

/// Classify C9 importer readiness for an in-scope table.
ImporterReadiness _classifyReadiness({
  required LegacyRoomTable legacyTable,
  required FlutterTable flutterTable,
  required bool hasMissingColumn,
  required bool hasDeferredColumn,
  required bool hasIgnoredColumn,
  required bool hasUnsupportedColumn,
}) {
  // Missing or unsupported columns require special conversion.
  if (hasMissingColumn || hasUnsupportedColumn) {
    return ImporterReadiness.needsSpecialConversion;
  }

  // Check primary key differences.
  final pkDiff = _primaryKeyDiffers(legacyTable, flutterTable);
  if (pkDiff) {
    return ImporterReadiness.needsSpecialConversion;
  }

  // Deferred or ignored columns mean data loss.
  if (hasDeferredColumn || hasIgnoredColumn) {
    return ImporterReadiness.importWithFieldLoss;
  }

  return ImporterReadiness.readyToImport;
}

/// Check if the primary key strategy differs between legacy and Flutter.
bool _primaryKeyDiffers(
  LegacyRoomTable legacyTable,
  FlutterTable flutterTable,
) {
  // Legacy primary key columns.
  final legacyPk = legacyTable.columns
      .where((c) => c.primaryKey)
      .map((c) => c.name)
      .toList();

  // Flutter primary key columns (SQL names).
  final flutterPk = flutterTable.primaryKeyColumns;

  // If legacy has PK but Flutter uses autoIncrement id, that's a difference.
  if (legacyPk.isNotEmpty && flutterTable.hasAutoIncrementId) {
    return true;
  }

  // Compare PK column names (accounting for renames).
  if (legacyPk.length != flutterPk.length) {
    return true;
  }

  // Check if each legacy PK maps to a Flutter PK.
  for (final legacyPkCol in legacyPk) {
    final flutterColName = legacyTable.column(legacyPkCol)?.flutterColumn;
    if (flutterColName == null || !flutterPk.contains(flutterColName)) {
      return true;
    }
  }

  return false;
}

/// Get a description of the primary key difference, if any.
String? _checkPrimaryKeyDiff(
  LegacyRoomTable legacyTable,
  FlutterTable flutterTable,
) {
  final legacyPk = legacyTable.columns
      .where((c) => c.primaryKey)
      .map((c) => c.name)
      .toList();
  final flutterPk = flutterTable.primaryKeyColumns;

  if (legacyPk.isEmpty && flutterTable.hasAutoIncrementId) {
    return null; // No difference worth noting.
  }

  if (legacyPk.isNotEmpty && flutterTable.hasAutoIncrementId) {
    return 'legacy(${legacyPk.join(",")}) -> Flutter autoIncrement(id)';
  }

  if (legacyPk.length != flutterPk.length) {
    return 'legacy(${legacyPk.join(",")}) -> Flutter(${flutterPk.join(",")})';
  }

  return null;
}

/// Convert a camelCase name to snake_case.
///
/// Used to compare legacy Room column names (camelCase Kotlin property names)
/// with Flutter drift SQL column names (snake_case by default).
String _toSnakeCase(String camelCase) {
  final buf = StringBuffer();
  for (var i = 0; i < camelCase.length; i++) {
    final ch = camelCase[i];
    if (ch.toUpperCase() == ch && ch.toLowerCase() != ch && i > 0) {
      buf.write('_');
    }
    buf.write(ch.toLowerCase());
  }
  return buf.toString();
}

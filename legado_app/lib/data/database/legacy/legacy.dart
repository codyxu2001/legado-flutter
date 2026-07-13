/// Legacy Room v89 schema mapping (C7) + schema diff (C8) + importer (C9).
///
/// Barrel export for the legacy schema metadata and importer used by C8
/// (schema diff) and C9 (LegacyDbImporter). C9 reads the legacy Android
/// Room v89 SQLite file and imports in-scope data into Flutter drift.
///
/// The barrel exports the public importer API and report types, but NOT
/// any platform-specific impl.
library;

export 'flutter_schema_metadata.dart';
export 'legacy_db_import_exception.dart';
export 'legacy_db_import_options.dart';
export 'legacy_db_import_report.dart';
export 'legacy_db_importer.dart';
export 'legacy_import_plan.dart';
export 'legacy_migration_scope.dart';
export 'legacy_room_column.dart';
export 'legacy_room_mapping.dart';
export 'legacy_room_schema.dart';
export 'legacy_room_table.dart';
export 'legacy_schema_diff.dart';
export 'legacy_schema_validator.dart';

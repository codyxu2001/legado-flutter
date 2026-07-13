/// Legacy Room v89 schema mapping (C7) + schema diff (C8).
///
/// Barrel export for the legacy schema metadata used by C8 (schema diff) and
/// C9 (LegacyDbImporter). This module does NOT read any real database file,
/// does NOT implement the importer, and does NOT modify the Flutter drift
/// schema or its schemaVersion.
library;

export 'flutter_schema_metadata.dart';
export 'legacy_migration_scope.dart';
export 'legacy_room_column.dart';
export 'legacy_room_mapping.dart';
export 'legacy_room_schema.dart';
export 'legacy_room_table.dart';
export 'legacy_schema_diff.dart';
export 'legacy_schema_validator.dart';

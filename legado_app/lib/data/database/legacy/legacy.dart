/// Legacy Room v89 schema mapping (C7).
///
/// Barrel export for the legacy schema metadata used by C8 (schema diff) and
/// C9 (LegacyDbImporter). This module does NOT read any real database file,
/// does NOT implement the importer, and does NOT modify the Flutter drift
/// schema or its schemaVersion.
library;

export 'legacy_migration_scope.dart';
export 'legacy_room_column.dart';
export 'legacy_room_mapping.dart';
export 'legacy_room_schema.dart';
export 'legacy_room_table.dart';

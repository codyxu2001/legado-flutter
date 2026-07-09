part of '../app_database.dart';

@DriftAccessor(tables: <Type>[AppMetadata])
class AppMetadataDao extends DatabaseAccessor<AppDatabase>
    with _$AppMetadataDaoMixin {
  AppMetadataDao(super.db);

  Future<AppMetadataData?> getByKey(String key) {
    return (select(
      appMetadata,
    )..where((tbl) => tbl.key.equals(key))).getSingleOrNull();
  }

  Stream<AppMetadataData?> watchByKey(String key) {
    return (select(
      appMetadata,
    )..where((tbl) => tbl.key.equals(key))).watchSingleOrNull();
  }

  Future<void> upsertValue({
    required String key,
    required String? value,
    required DateTime updatedAt,
  }) {
    return into(appMetadata).insertOnConflictUpdate(
      AppMetadataCompanion.insert(
        key: key,
        value: Value<String?>(value),
        updatedAt: updatedAt,
      ),
    );
  }

  Future<int> deleteByKey(String key) {
    return (delete(appMetadata)..where((tbl) => tbl.key.equals(key))).go();
  }
}

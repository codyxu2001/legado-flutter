import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/app_database.dart';
import 'package:legado_app/data/database/database_connection.dart';
import 'package:legado_app/data/database/database_constants.dart';
import 'package:legado_app/data/database/database_migrations.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(openInMemoryDatabaseConnection());
  });

  tearDown(() async {
    await database.close();
  });

  test('AppDatabase opens in memory with schemaVersion 3', () {
    expect(database.schemaVersion, DatabaseConstants.currentSchemaVersion);
    expect(database.schemaVersion, 3);
  });

  test('migration strategy can be constructed', () {
    expect(createDatabaseMigrationStrategy(database), isNotNull);
    expect(database.migration, isNotNull);
  });

  test('app_metadata supports insert read update delete', () async {
    final updatedAt = DateTime.utc(2026, 7, 9, 12);
    await database.appMetadataDao.upsertValue(
      key: 'schema_check',
      value: 'initial',
      updatedAt: updatedAt,
    );

    final inserted = await database.appMetadataDao.getByKey('schema_check');
    expect(inserted, isNotNull);
    expect(inserted!.key, 'schema_check');
    expect(inserted.value, 'initial');
    expect(inserted.updatedAt, updatedAt);

    await database.appMetadataDao.upsertValue(
      key: 'schema_check',
      value: 'updated',
      updatedAt: updatedAt.add(const Duration(minutes: 1)),
    );

    final updated = await database.appMetadataDao.getByKey('schema_check');
    expect(updated!.value, 'updated');
    expect(updated.updatedAt, updatedAt.add(const Duration(minutes: 1)));

    final deleted = await database.appMetadataDao.deleteByKey('schema_check');
    expect(deleted, 1);
    expect(await database.appMetadataDao.getByKey('schema_check'), isNull);
  });
}

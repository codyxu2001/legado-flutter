import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:legado_app/core/di/app_providers.dart';
import 'package:legado_app/core/platform/impl/path/fake_path_service.dart';
import 'package:legado_app/core/platform/services/path_service.dart';
import 'package:legado_app/data/data.dart';
import 'package:legado_app/data/database/database_type_converters.dart';

void main() {
  late GetIt getIt;
  late Directory tempRoot;
  late AppDatabase database;

  setUp(() async {
    getIt = GetIt.instance;
    await getIt.reset();
    tempRoot = await Directory.systemTemp.createTemp('legado_db_di_test_');
    database = AppDatabase(openInMemoryDatabaseConnection());
  });

  tearDown(() async {
    await database.close();
    await getIt.reset();
    if (tempRoot.existsSync()) {
      await tempRoot.delete(recursive: true);
    }
  });

  test('GetIt and Riverpod can resolve AppDatabase and factory', () {
    getIt
      ..registerSingleton<PathService>(FakePathService(tempRoot))
      ..registerSingleton<DatabaseConnectionFactory>(
        DatabaseConnectionFactory(pathService: getIt<PathService>()),
      )
      ..registerSingleton<AppDatabase>(database);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(getIt<AppDatabase>(), same(database));
    expect(container.read(appDatabaseProvider), same(database));
    expect(
      container.read(databaseConnectionFactoryProvider),
      isA<DatabaseConnectionFactory>(),
    );
  });

  test('data.dart exports database API but not generated internals', () {
    AppDatabase? appDatabase;
    DatabaseConnectionFactory? factory;
    const int schemaVersion = DatabaseConstants.currentSchemaVersion;
    const converter = DateTimeMillisecondsConverter();

    expect(appDatabase, isNull);
    expect(factory, isNull);
    expect(schemaVersion, 2);
    expect(converter.toSql(DateTime.utc(2026)), isA<int>());
  });
}

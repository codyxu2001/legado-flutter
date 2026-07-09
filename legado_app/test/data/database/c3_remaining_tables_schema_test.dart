import 'package:drift/drift.dart' hide isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/app_database.dart';
import 'package:legado_app/data/database/database_connection.dart';
import 'package:legado_app/data/database/database_constants.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(openInMemoryDatabaseConnection());
  });

  tearDown(() async {
    await database.close();
  });

  test('C3 remaining tables are created in memory', () async {
    final tables = await _sqliteTables(database);

    expect(
      tables,
      containsAll(<String>[
        DatabaseConstants.replaceRulesTableName,
        DatabaseConstants.cookiesTableName,
        DatabaseConstants.cacheEntriesTableName,
        DatabaseConstants.txtTocRulesTableName,
        DatabaseConstants.searchBooksTableName,
        DatabaseConstants.readRecordsTableName,
      ]),
    );
  });

  test('C3 tables support minimal insert and read', () async {
    final now = DateTime.utc(2026, 7, 9, 20);

    // ReplaceRules
    await database
        .into(database.replaceRules)
        .insert(
          ReplaceRulesCompanion.insert(
            pattern: const Value<String>('old'),
            replacement: const Value<String>('new'),
          ),
        );
    expect(await database.select(database.replaceRules).get(), hasLength(1));

    // Cookies
    await database
        .into(database.cookies)
        .insert(
          CookiesCompanion.insert(
            url: 'https://example.com',
            cookie: const Value<String>('session=abc'),
          ),
        );
    expect(await database.select(database.cookies).get(), hasLength(1));

    // CacheEntries
    await database
        .into(database.cacheEntries)
        .insert(
          CacheEntriesCompanion.insert(
            key: 'cache_key_1',
            value: const Value<String>('cached_value'),
          ),
        );
    expect(await database.select(database.cacheEntries).get(), hasLength(1));

    // TxtTocRules
    await database
        .into(database.txtTocRules)
        .insert(TxtTocRulesCompanion.insert(createdAt: now, updatedAt: now));
    expect(await database.select(database.txtTocRules).get(), hasLength(1));

    // SearchBooks (needs a BookSource first for FK)
    await database
        .into(database.bookSources)
        .insert(
          BookSourcesCompanion.insert(
            sourceUrl: 'https://example.com/source',
            name: 'Example Source',
            lastUpdateTime: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
    await database
        .into(database.searchBooks)
        .insert(
          SearchBooksCompanion.insert(
            bookUrl: 'https://example.com/search/1',
            origin: 'https://example.com/source',
            time: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
    expect(await database.select(database.searchBooks).get(), hasLength(1));

    // ReadRecords
    await database
        .into(database.readRecords)
        .insert(
          ReadRecordsCompanion.insert(
            deviceId: 'device1',
            bookName: 'Book One',
          ),
        );
    expect(await database.select(database.readRecords).get(), hasLength(1));
  });

  test('C3 table primary keys and constraints work', () async {
    // Cookies: primary key is url, duplicate should fail
    await database
        .into(database.cookies)
        .insert(CookiesCompanion.insert(url: 'https://dup.com'));
    expect(
      () => database
          .into(database.cookies)
          .insert(CookiesCompanion.insert(url: 'https://dup.com')),
      throwsA(isA<Exception>()),
    );

    // ReadRecords: composite PK (deviceId, bookName)
    await database
        .into(database.readRecords)
        .insert(ReadRecordsCompanion.insert(deviceId: 'd1', bookName: 'b1'));
    expect(
      () => database
          .into(database.readRecords)
          .insert(ReadRecordsCompanion.insert(deviceId: 'd1', bookName: 'b1')),
      throwsA(isA<Exception>()),
    );
  });

  test('SearchBooks cascade deletes when BookSource is removed', () async {
    final now = DateTime.utc(2026, 7, 9, 22);

    await database
        .into(database.bookSources)
        .insert(
          BookSourcesCompanion.insert(
            sourceUrl: 'https://cascade.test/source',
            name: 'Cascade Source',
            lastUpdateTime: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
    await database
        .into(database.searchBooks)
        .insert(
          SearchBooksCompanion.insert(
            bookUrl: 'https://cascade.test/search/1',
            origin: 'https://cascade.test/source',
            time: now,
            createdAt: now,
            updatedAt: now,
          ),
        );

    expect(await database.select(database.searchBooks).get(), hasLength(1));

    // Delete the book source → search books should cascade
    await (database.delete(
      database.bookSources,
    )..where((t) => t.sourceUrl.equals('https://cascade.test/source'))).go();

    expect(await database.select(database.searchBooks).get(), isEmpty);
  });

  test('C3 converter-backed fields round trip', () async {
    // ReplaceRules: BoolIntConverter for scopeTitle, scopeContent, etc.
    await database
        .into(database.replaceRules)
        .insert(
          ReplaceRulesCompanion.insert(
            pattern: const Value<String>(r'\d+'),
            replacement: const Value<String>('NUM'),
            scopeTitle: const Value<bool>(true),
            scopeContent: const Value<bool>(false),
            isRegex: const Value<bool>(true),
            enabled: const Value<bool>(false),
          ),
        );
    final rule = await database.select(database.replaceRules).getSingle();
    expect(rule.scopeTitle, isTrue);
    expect(rule.scopeContent, isFalse);
    expect(rule.isRegex, isTrue);
    expect(rule.enabled, isFalse);
  });

  test('total table count matches C1+C2+C3', () async {
    final tables = await _sqliteTables(database);
    // Filter out internal sqlite tables
    final appTables = tables
        .where((name) => !name.startsWith('sqlite_'))
        .toSet();

    // 1 (app_metadata) + 9 (C2) + 6 (C3) = 16
    expect(appTables.length, 16);
  });
}

Future<Set<String>> _sqliteTables(AppDatabase database) async {
  final rows = await database
      .customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
        readsFrom: <ResultSetImplementation<Table, Object?>>{},
      )
      .get();
  return rows.map((row) => row.read<String>('name')).toSet();
}

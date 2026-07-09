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
        DatabaseConstants.httpTTSTableName,
        DatabaseConstants.serversTableName,
        DatabaseConstants.dictRulesTableName,
        DatabaseConstants.keyboardAssistsTableName,
        DatabaseConstants.ruleSubsTableName,
        DatabaseConstants.rssArticlesTableName,
        DatabaseConstants.rssReadRecordsTableName,
        DatabaseConstants.rssSourcesTableName,
        DatabaseConstants.rssStarsTableName,
      ]),
    );
  });

  test('C3 tables support minimal insert and read', () async {
    final now = DateTime.utc(2026, 7, 9, 20);

    // ReplaceRules — all columns have withDefault, companion params are Value.absent
    await database.into(database.replaceRules).insert(
          ReplaceRulesCompanion.insert(
            pattern: const Value<String>('old'),
            replacement: const Value<String>('new'),
          ),
        );
    expect(
      await database.select(database.replaceRules).get(),
      hasLength(1),
    );

    // Cookies — url is required String, cookie is Value.absent
    await database.into(database.cookies).insert(
          CookiesCompanion.insert(
            url: 'https://example.com',
            cookie: const Value<String>('session=abc'),
          ),
        );
    expect(await database.select(database.cookies).get(), hasLength(1));

    // CacheEntries — key is required String, value is Value.absent
    await database.into(database.cacheEntries).insert(
          CacheEntriesCompanion.insert(
            key: 'cache_key_1',
            value: const Value<String>('cached_value'),
          ),
        );
    expect(await database.select(database.cacheEntries).get(), hasLength(1));

    // TxtTocRules — createdAt/updatedAt are required
    await database.into(database.txtTocRules).insert(
          TxtTocRulesCompanion.insert(
            createdAt: now,
            updatedAt: now,
          ),
        );
    expect(await database.select(database.txtTocRules).get(), hasLength(1));

    // SearchBooks (needs a BookSource first for FK)
    await database.into(database.bookSources).insert(
          BookSourcesCompanion.insert(
            sourceUrl: 'https://example.com/source',
            name: 'Example Source',
            lastUpdateTime: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
    await database.into(database.searchBooks).insert(
          SearchBooksCompanion.insert(
            bookUrl: 'https://example.com/search/1',
            origin: 'https://example.com/source',
            time: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
    expect(await database.select(database.searchBooks).get(), hasLength(1));

    // ReadRecords — deviceId/bookName are required
    await database.into(database.readRecords).insert(
          ReadRecordsCompanion.insert(
            deviceId: 'device1',
            bookName: 'Book One',
          ),
        );
    expect(await database.select(database.readRecords).get(), hasLength(1));

    // HttpTTS — all params are Value.absent
    await database.into(database.httpTTS).insert(
          HttpTTSCompanion.insert(),
        );
    expect(await database.select(database.httpTTS).get(), hasLength(1));

    // Servers — createdAt/updatedAt are required
    await database.into(database.servers).insert(
          ServersCompanion.insert(
            createdAt: now,
            updatedAt: now,
          ),
        );
    expect(await database.select(database.servers).get(), hasLength(1));

    // DictRules — name is required String
    await database.into(database.dictRules).insert(
          DictRulesCompanion.insert(
            name: 'test_dict',
          ),
        );
    expect(await database.select(database.dictRules).get(), hasLength(1));

    // KeyboardAssists — all params are Value.absent
    await database.into(database.keyboardAssists).insert(
          KeyboardAssistsCompanion.insert(),
        );
    expect(
      await database.select(database.keyboardAssists).get(),
      hasLength(1),
    );

    // RuleSubs — update (BigInt) + createdAt/updatedAt are required
    await database.into(database.ruleSubs).insert(
          RuleSubsCompanion.insert(
            update: BigInt.zero,
            createdAt: now,
            updatedAt: now,
          ),
        );
    expect(await database.select(database.ruleSubs).get(), hasLength(1));

    // RssArticles — origin/link are required
    await database.into(database.rssArticles).insert(
          RssArticlesCompanion.insert(
            origin: 'rss_source',
            link: 'https://example.com/article/1',
          ),
        );
    expect(await database.select(database.rssArticles).get(), hasLength(1));

    // RssReadRecords — record is required
    await database.into(database.rssReadRecords).insert(
          RssReadRecordsCompanion.insert(
            record: 'rss_record_1',
          ),
        );
    expect(
      await database.select(database.rssReadRecords).get(),
      hasLength(1),
    );

    // RssSources — sourceUrl is required
    await database.into(database.rssSources).insert(
          RssSourcesCompanion.insert(
            sourceUrl: 'https://example.com/rss',
          ),
        );
    expect(await database.select(database.rssSources).get(), hasLength(1));

    // RssStars — origin/link/starTime (BigInt) are required
    await database.into(database.rssStars).insert(
          RssStarsCompanion.insert(
            origin: 'rss_source',
            link: 'https://example.com/star/1',
            starTime: BigInt.zero,
          ),
        );
    expect(await database.select(database.rssStars).get(), hasLength(1));
  });

  test('C3 table primary keys and constraints work', () async {
    // Cookies: primary key is url, duplicate should fail
    await database.into(database.cookies).insert(
          CookiesCompanion.insert(url: 'https://dup.com'),
        );
    expect(
      () => database.into(database.cookies).insert(
            CookiesCompanion.insert(url: 'https://dup.com'),
          ),
      throwsA(isA<Exception>()),
    );

    // ReadRecords: composite PK (deviceId, bookName)
    await database.into(database.readRecords).insert(
          ReadRecordsCompanion.insert(
            deviceId: 'd1',
            bookName: 'b1',
          ),
        );
    expect(
      () => database.into(database.readRecords).insert(
            ReadRecordsCompanion.insert(
              deviceId: 'd1',
              bookName: 'b1',
            ),
          ),
      throwsA(isA<Exception>()),
    );

    // DictRules: primary key is name
    await database.into(database.dictRules).insert(
          DictRulesCompanion.insert(name: 'unique_dict'),
        );
    expect(
      () => database.into(database.dictRules).insert(
            DictRulesCompanion.insert(name: 'unique_dict'),
          ),
      throwsA(isA<Exception>()),
    );
  });

  test('SearchBooks cascade deletes when BookSource is removed', () async {
    final now = DateTime.utc(2026, 7, 9, 22);

    await database.into(database.bookSources).insert(
          BookSourcesCompanion.insert(
            sourceUrl: 'https://cascade.test/source',
            name: 'Cascade Source',
            lastUpdateTime: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
    await database.into(database.searchBooks).insert(
          SearchBooksCompanion.insert(
            bookUrl: 'https://cascade.test/search/1',
            origin: 'https://cascade.test/source',
            time: now,
            createdAt: now,
            updatedAt: now,
          ),
        );

    expect(
      await database.select(database.searchBooks).get(),
      hasLength(1),
    );

    // Delete the book source → search books should cascade
    await (database.delete(database.bookSources)
          ..where((t) => t.sourceUrl.equals('https://cascade.test/source')))
        .go();

    expect(
      await database.select(database.searchBooks).get(),
      isEmpty,
    );
  });

  test('C3 converter-backed fields round trip', () async {
    // ReplaceRules: BoolIntConverter for scopeTitle, scopeContent, etc.
    await database.into(database.replaceRules).insert(
          ReplaceRulesCompanion.insert(
            pattern: const Value<String>(r'\d+'),
            replacement: const Value<String>('NUM'),
            scopeTitle: const Value<bool>(true),
            scopeContent: const Value<bool>(false),
            isRegex: const Value<bool>(true),
            enabled: const Value<bool>(false),
          ),
        );
    final rule =
        await database.select(database.replaceRules).getSingle();
    expect(rule.scopeTitle, isTrue);
    expect(rule.scopeContent, isFalse);
    expect(rule.isRegex, isTrue);
    expect(rule.enabled, isFalse);

    // HttpTTS: BoolIntConverter for enabledCookieJar
    await database.into(database.httpTTS).insert(
          HttpTTSCompanion.insert(
            enabledCookieJar: const Value<bool>(true),
          ),
        );
    final tts = await database.select(database.httpTTS).getSingle();
    expect(tts.enabledCookieJar, isTrue);

    // DictRules: BoolIntConverter for enabled
    await database.into(database.dictRules).insert(
          DictRulesCompanion.insert(
            name: 'bool_test',
            enabled: const Value<bool>(false),
          ),
        );
    final dict = await database.select(database.dictRules).getSingle();
    expect(dict.enabled, isFalse);
  });

  test('total table count matches C1+C2+C3', () async {
    final tables = await _sqliteTables(database);
    // Filter out internal sqlite tables
    final appTables =
        tables.where((name) => !name.startsWith('sqlite_')).toSet();

    // 1 (app_metadata) + 9 (C2) + 15 (C3) = 25
    expect(appTables.length, 25);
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

import 'package:drift/drift.dart' hide isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/app_database.dart';
import 'package:legado_app/data/database/converters/rule_models.dart';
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

  test('C2 core tables are created in memory', () async {
    final tables = await _sqliteTables(database);

    expect(database.schemaVersion, DatabaseConstants.currentSchemaVersion);
    expect(database.schemaVersion, 3);
    expect(
      tables,
      containsAll(<String>{
        DatabaseConstants.appMetadataTableName,
        DatabaseConstants.bookSourcesTableName,
        DatabaseConstants.booksTableName,
        DatabaseConstants.bookGroupsTableName,
        DatabaseConstants.bookGroupMembersTableName,
        DatabaseConstants.bookChaptersTableName,
        DatabaseConstants.bookChapterContentsTableName,
        DatabaseConstants.bookmarksTableName,
        DatabaseConstants.readingProgressTableName,
        DatabaseConstants.searchHistoryTableName,
      }),
    );
  });

  test('C2 core indexes are created', () async {
    final indexes = await _sqliteIndexes(database);

    expect(
      indexes,
      containsAll(<String>{
        'idx_book_sources_source_url',
        'idx_book_sources_enabled',
        'idx_books_name_author',
        'idx_books_origin',
        'idx_book_groups_name',
        'idx_book_group_members_book_url',
        'idx_book_chapters_book_index',
        'idx_book_chapter_contents_book_chapter',
        'idx_bookmarks_book_chapter',
        'idx_reading_progress_updated_at',
        'idx_search_history_last_search_time',
      }),
    );
  });

  test('every C2 table supports minimal insert and read', () async {
    final now = DateTime.utc(2026, 7, 9, 16);

    await _insertBookSource(database, now);
    await _insertBook(database, now);
    await _insertBookGroup(database, now);

    await database
        .into(database.bookGroupMembers)
        .insert(
          BookGroupMembersCompanion.insert(
            bookUrl: 'https://example.com/book',
            groupId: BigInt.one,
            createdAt: now,
          ),
        );
    await database
        .into(database.bookChapters)
        .insert(
          BookChaptersCompanion.insert(
            bookUrl: 'https://example.com/book',
            chapterUrl: 'https://example.com/chapter/1',
            title: 'Chapter 1',
            updatedAt: now,
          ),
        );
    await database
        .into(database.bookChapterContents)
        .insert(
          BookChapterContentsCompanion.insert(
            bookUrl: 'https://example.com/book',
            chapterUrl: 'https://example.com/chapter/1',
            content: 'Plain text content',
            updatedAt: now,
          ),
        );
    await database
        .into(database.bookmarks)
        .insert(
          BookmarksCompanion.insert(
            bookUrl: 'https://example.com/book',
            createdAt: now,
            updatedAt: now,
          ),
        );
    await database
        .into(database.readingProgress)
        .insert(
          ReadingProgressCompanion.insert(
            bookUrl: 'https://example.com/book',
            updatedAt: now,
          ),
        );
    await database
        .into(database.searchHistory)
        .insert(
          SearchHistoryCompanion.insert(keyword: 'legado', lastSearchTime: now),
        );

    expect(await database.select(database.bookSources).get(), hasLength(1));
    expect(await database.select(database.books).get(), hasLength(1));
    expect(await database.select(database.bookGroups).get(), hasLength(1));
    expect(
      await database.select(database.bookGroupMembers).get(),
      hasLength(1),
    );
    expect(await database.select(database.bookChapters).get(), hasLength(1));
    expect(
      await database.select(database.bookChapterContents).get(),
      hasLength(1),
    );
    expect(await database.select(database.bookmarks).get(), hasLength(1));
    expect(await database.select(database.readingProgress).get(), hasLength(1));
    expect(await database.select(database.searchHistory).get(), hasLength(1));
  });

  test('converter-backed fields round trip through core tables', () async {
    final now = DateTime.utc(2026, 7, 9, 17);
    await _insertBookSource(database, now);

    final source = await database.select(database.bookSources).getSingle();
    expect(source.enabled, isTrue);
    expect(source.enabledExplore, isTrue);
    expect(source.ruleSearch, isA<SearchRule>());
    expect(source.ruleSearch?.name, 'search');
    expect(source.lastUpdateTime, now);
  });

  test('out-of-scope fields are not part of C2 schema', () async {
    final columns = await _allColumnNames(database);

    expect(columns, isNot(contains('tts_engine')));
    expect(columns, isNot(contains('open_credits')));
    expect(columns, isNot(contains('close_credits')));
    expect(columns, isNot(contains('play_mode')));
    expect(columns, isNot(contains('play_speed')));
    expect(columns, isNot(contains('img_url')));
    expect(columns, isNot(contains('lyric')));
    expect(columns, isNot(contains('danmaku')));
  });

  test('AppMetadata remains usable after C2 tables are added', () async {
    final now = DateTime.utc(2026, 7, 9, 18);

    await database.appMetadataDao.upsertValue(
      key: 'c2_schema_check',
      value: 'ok',
      updatedAt: now,
    );

    final metadata = await database.appMetadataDao.getByKey('c2_schema_check');
    expect(metadata?.value, 'ok');
    expect(metadata?.updatedAt, now);
  });

  test('MigrationStrategy can still be constructed for C2', () {
    expect(createDatabaseMigrationStrategy(database), isNotNull);
  });
}

Future<void> _insertBookSource(AppDatabase database, DateTime now) {
  return database
      .into(database.bookSources)
      .insert(
        BookSourcesCompanion.insert(
          sourceUrl: 'https://example.com/source',
          name: 'Example Source',
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
          ruleSearch: const Value<SearchRule?>(SearchRule(name: 'search')),
        ),
      );
}

Future<void> _insertBook(AppDatabase database, DateTime now) {
  return database
      .into(database.books)
      .insert(
        BooksCompanion.insert(
          bookUrl: 'https://example.com/book',
          latestChapterTime: now,
          lastCheckTime: now,
          lastReadTime: now,
          createdAt: now,
          updatedAt: now,
          name: const Value<String>('Example Book'),
          author: const Value<String>('Example Author'),
        ),
      );
}

Future<void> _insertBookGroup(AppDatabase database, DateTime now) {
  return database
      .into(database.bookGroups)
      .insert(
        BookGroupsCompanion.insert(
          id: Value<BigInt>(BigInt.one),
          name: 'Reading',
          createdAt: now,
          updatedAt: now,
        ),
      );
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

Future<Set<String>> _sqliteIndexes(AppDatabase database) async {
  final rows = await database
      .customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'index'",
        readsFrom: <ResultSetImplementation<Table, Object?>>{},
      )
      .get();
  return rows.map((row) => row.read<String>('name')).toSet();
}

Future<Set<String>> _allColumnNames(AppDatabase database) async {
  final tables = await _sqliteTables(database);
  final columns = <String>{};
  for (final table in tables.where((name) => !name.startsWith('sqlite_'))) {
    final rows = await database
        .customSelect("PRAGMA table_info('$table')")
        .get();
    columns.addAll(rows.map((row) => row.read<String>('name')));
  }
  return columns;
}

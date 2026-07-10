import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/app_database.dart';
import 'package:legado_app/data/database/converters/book_source_type.dart';
import 'package:legado_app/data/database/converters/rule_models.dart';
import 'package:legado_app/data/database/database_connection.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(openInMemoryDatabaseConnection());
  });

  tearDown(() async {
    await database.close();
  });

  group('C6 BookSources typed rule converters', () {
    final now = DateTime.utc(2026, 7, 10, 10);

    test('all rule fields round trip through the database', () async {
      await database
          .into(database.bookSources)
          .insert(
            BookSourcesCompanion.insert(
              sourceUrl: 'https://c6.test/source',
              name: 'C6 Source',
              lastUpdateTime: now,
              createdAt: now,
              updatedAt: now,
              ruleSearch: const Value<SearchRule?>(
                SearchRule(
                  checkKeyWord: 'kw',
                  bookList: '.list',
                  name: '.name',
                  author: '.author',
                ),
              ),
              ruleBookInfo: const Value<BookInfoRule?>(
                BookInfoRule(
                  name: '.name',
                  author: '.author',
                  intro: '.intro',
                  tocUrl: '.tocUrl',
                ),
              ),
              ruleToc: const Value<TocRule?>(
                TocRule(
                  chapterList: '.chapterList',
                  chapterName: '.chapterName',
                  chapterUrl: '.chapterUrl',
                  nextTocUrl: '.nextTocUrl',
                ),
              ),
              ruleContent: const Value<ContentRule?>(
                ContentRule(
                  content: '.content',
                  nextContentUrl: '.nextContentUrl',
                  replaceRegex: 'replaceRegex',
                ),
              ),
            ),
          );

      final source = await database.select(database.bookSources).getSingle();

      // SearchRule
      expect(source.ruleSearch, isA<SearchRule>());
      expect(source.ruleSearch?.checkKeyWord, 'kw');
      expect(source.ruleSearch?.bookList, '.list');
      expect(source.ruleSearch?.name, '.name');
      expect(source.ruleSearch?.author, '.author');

      // BookInfoRule
      expect(source.ruleBookInfo, isA<BookInfoRule>());
      expect(source.ruleBookInfo?.name, '.name');
      expect(source.ruleBookInfo?.author, '.author');
      expect(source.ruleBookInfo?.intro, '.intro');
      expect(source.ruleBookInfo?.tocUrl, '.tocUrl');

      // TocRule
      expect(source.ruleToc, isA<TocRule>());
      expect(source.ruleToc?.chapterList, '.chapterList');
      expect(source.ruleToc?.chapterName, '.chapterName');
      expect(source.ruleToc?.chapterUrl, '.chapterUrl');
      expect(source.ruleToc?.nextTocUrl, '.nextTocUrl');

      // ContentRule
      expect(source.ruleContent, isA<ContentRule>());
      expect(source.ruleContent?.content, '.content');
      expect(source.ruleContent?.nextContentUrl, '.nextContentUrl');
      expect(source.ruleContent?.replaceRegex, 'replaceRegex');
    });

    test('null rule fields are stored and retrieved as null', () async {
      await database
          .into(database.bookSources)
          .insert(
            BookSourcesCompanion.insert(
              sourceUrl: 'https://c6.test/null-rules',
              name: 'Null Rules Source',
              lastUpdateTime: now,
              createdAt: now,
              updatedAt: now,
            ),
          );

      final source = await database.select(database.bookSources).getSingle();

      expect(source.ruleSearch, isNull);
      expect(source.ruleBookInfo, isNull);
      expect(source.ruleToc, isNull);
      expect(source.ruleContent, isNull);
    });

    test(
      'Android legacy "null" string in rule field is safely handled',
      () async {
        // Simulate legacy data where Android ReviewRule converter writes "null".
        final epoch = now.millisecondsSinceEpoch;
        await database.customStatement('''
INSERT INTO book_sources
(source_url, name, enabled, source_type, source_order,
enabled_explore, custom_order, last_update_time, created_at, updated_at,
rule_search)
VALUES ('https://c6.test/legacy', 'Legacy', 1, 0, 0, 1, 0,
$epoch, $epoch, $epoch, 'null')
''');

        final source = await database.select(database.bookSources).getSingle();

        // "null" string should be safely converted to null, not throw.
        expect(source.ruleSearch, isNull);
      },
    );

    test('sourceType round trips as BookSourceType', () async {
      await database
          .into(database.bookSources)
          .insert(
            BookSourcesCompanion.insert(
              sourceUrl: 'https://c6.test/type',
              name: 'Typed Source',
              lastUpdateTime: now,
              createdAt: now,
              updatedAt: now,
              sourceType: const Value<BookSourceType>(BookSourceType.text),
            ),
          );

      final source = await database.select(database.bookSources).getSingle();
      expect(source.sourceType, BookSourceType.text);
    });
  });

  group('C6 Books BookSourceType', () {
    final now = DateTime.utc(2026, 7, 10, 11);

    test('type field round trips as BookSourceType', () async {
      await database
          .into(database.books)
          .insert(
            BooksCompanion.insert(
              bookUrl: 'https://c6.test/book',
              name: const Value<String>('C6 Book'),
              author: const Value<String>('Author'),
              latestChapterTime: now,
              lastCheckTime: now,
              lastReadTime: now,
              createdAt: now,
              updatedAt: now,
              type: const Value<BookSourceType>(BookSourceType.text),
            ),
          );

      final book = await database.select(database.books).getSingle();
      expect(book.type, BookSourceType.text);
    });

    test('default type is BookSourceType.text', () async {
      await database
          .into(database.books)
          .insert(
            BooksCompanion.insert(
              bookUrl: 'https://c6.test/book-default',
              name: const Value<String>('Default Type Book'),
              author: const Value<String>('Author'),
              latestChapterTime: now,
              lastCheckTime: now,
              lastReadTime: now,
              createdAt: now,
              updatedAt: now,
            ),
          );

      final book = await database.select(database.books).getSingle();
      expect(book.type, BookSourceType.text);
    });
  });

  group('C6 SearchBooks BookSourceType', () {
    final now = DateTime.utc(2026, 7, 10, 12);

    test('type field round trips as BookSourceType', () async {
      await database
          .into(database.bookSources)
          .insert(
            BookSourcesCompanion.insert(
              sourceUrl: 'https://c6.test/sb-source',
              name: 'SB Source',
              lastUpdateTime: now,
              createdAt: now,
              updatedAt: now,
            ),
          );

      await database
          .into(database.searchBooks)
          .insert(
            SearchBooksCompanion.insert(
              bookUrl: 'https://c6.test/search/1',
              origin: 'https://c6.test/sb-source',
              time: now,
              createdAt: now,
              updatedAt: now,
              type: const Value<BookSourceType>(BookSourceType.file),
            ),
          );

      final sb = await database.select(database.searchBooks).getSingle();
      expect(sb.type, BookSourceType.file);
    });
  });
}

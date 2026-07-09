import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/app_database.dart';
import 'package:legado_app/data/database/database_connection.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(openInMemoryDatabaseConnection());
  });

  tearDown(() async {
    await database.close();
  });

  test('book_sources enforce unique sourceUrl', () async {
    final now = DateTime.utc(2026, 7, 9, 19);
    final source = BookSourcesCompanion.insert(
      sourceUrl: 'https://example.com/source',
      name: 'Example Source',
      lastUpdateTime: now,
      createdAt: now,
      updatedAt: now,
    );

    await database.into(database.bookSources).insert(source);

    expect(
      () => database.into(database.bookSources).insert(source),
      throwsA(isA<Exception>()),
    );
  });

  test('books enforce unique name and author index', () async {
    final now = DateTime.utc(2026, 7, 9, 20);

    await _insertBook(
      database,
      now,
      bookUrl: 'https://example.com/book/1',
      name: 'Same Name',
      author: 'Same Author',
    );

    expect(
      () => _insertBook(
        database,
        now,
        bookUrl: 'https://example.com/book/2',
        name: 'Same Name',
        author: 'Same Author',
      ),
      throwsA(isA<Exception>()),
    );
  });

  test('book_chapters enforce one chapter index per book', () async {
    final now = DateTime.utc(2026, 7, 9, 21);
    await _insertBook(database, now);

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

    expect(
      () => database
          .into(database.bookChapters)
          .insert(
            BookChaptersCompanion.insert(
              bookUrl: 'https://example.com/book',
              chapterUrl: 'https://example.com/chapter/1b',
              title: 'Chapter 1b',
              updatedAt: now,
            ),
          ),
      throwsA(isA<Exception>()),
    );
  });

  test('reading_progress allows one progress row per book', () async {
    final now = DateTime.utc(2026, 7, 9, 22);
    await _insertBook(database, now);

    await database
        .into(database.readingProgress)
        .insert(
          ReadingProgressCompanion.insert(
            bookUrl: 'https://example.com/book',
            updatedAt: now,
          ),
        );

    expect(
      () => database
          .into(database.readingProgress)
          .insert(
            ReadingProgressCompanion.insert(
              bookUrl: 'https://example.com/book',
              updatedAt: now,
              position: const Value<int>(20),
            ),
          ),
      throwsA(isA<Exception>()),
    );
  });

  test('foreign keys cascade from books to core child tables', () async {
    final now = DateTime.utc(2026, 7, 9, 23);
    await _insertBook(database, now);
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
        .into(database.bookmarks)
        .insert(
          BookmarksCompanion.insert(
            bookUrl: 'https://example.com/book',
            createdAt: now,
            updatedAt: now,
          ),
        );

    await (database.delete(
      database.books,
    )..where((tbl) => tbl.bookUrl.equals('https://example.com/book'))).go();

    expect(await database.select(database.bookChapters).get(), isEmpty);
    expect(await database.select(database.bookmarks).get(), isEmpty);
  });
}

Future<void> _insertBook(
  AppDatabase database,
  DateTime now, {
  String bookUrl = 'https://example.com/book',
  String name = 'Example Book',
  String author = 'Example Author',
}) {
  return database
      .into(database.books)
      .insert(
        BooksCompanion.insert(
          bookUrl: bookUrl,
          name: Value<String>(name),
          author: Value<String>(author),
          latestChapterTime: now,
          lastCheckTime: now,
          lastReadTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
}

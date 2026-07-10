import 'package:drift/drift.dart';

import '../converters/book_source_type.dart';
import '../database_type_converters.dart';
import 'book_sources.dart';

@TableIndex(
  name: 'idx_search_books_book_url',
  columns: <Object>{#bookUrl},
  unique: true,
)
@TableIndex(name: 'idx_search_books_origin', columns: <Object>{#origin})
@TableIndex(name: 'idx_search_books_time', columns: <Object>{#time})
class SearchBooks extends Table {
  @override
  String get tableName => 'searchBooks';

  TextColumn get bookUrl => text()();

  TextColumn get origin =>
      text().references(BookSources, #sourceUrl, onDelete: KeyAction.cascade)();

  TextColumn get originName => text().withDefault(const Constant<String>(''))();

  IntColumn get type => integer()
      .map(const BookSourceTypeConverter())
      .withDefault(const Constant<int>(0))();

  TextColumn get name => text().withDefault(const Constant<String>(''))();

  TextColumn get author => text().withDefault(const Constant<String>(''))();

  TextColumn get kind => text().nullable()();

  TextColumn get coverUrl => text().nullable()();

  TextColumn get intro => text().nullable()();

  TextColumn get wordCount => text().nullable()();

  TextColumn get latestChapterTitle => text().nullable()();

  TextColumn get tocUrl => text().withDefault(const Constant<String>(''))();

  IntColumn get time => integer().map(const DateTimeMillisecondsConverter())();

  TextColumn get variable => text().nullable()();

  IntColumn get originOrder => integer().withDefault(const Constant<int>(0))();

  TextColumn get chapterWordCountText => text().nullable()();

  IntColumn get chapterWordCount =>
      integer().withDefault(const Constant<int>(-1))();

  IntColumn get respondTime => integer().withDefault(const Constant<int>(-1))();

  IntColumn get createdAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  IntColumn get updatedAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{bookUrl};
}

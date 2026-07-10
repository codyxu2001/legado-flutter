import 'package:drift/drift.dart';

import '../converters/book_source_type.dart';
import '../database_type_converters.dart';

@TableIndex(
  name: 'idx_books_name_author',
  columns: <Object>{#name, #author},
  unique: true,
)
@TableIndex(name: 'idx_books_origin', columns: <Object>{#origin})
@TableIndex(name: 'idx_books_group_id', columns: <Object>{#groupId})
@TableIndex(name: 'idx_books_last_read_time', columns: <Object>{#lastReadTime})
class Books extends Table {
  @override
  String get tableName => 'books';

  TextColumn get bookUrl => text()();

  TextColumn get tocUrl => text().withDefault(const Constant<String>(''))();

  TextColumn get origin =>
      text().withDefault(const Constant<String>('local'))();

  TextColumn get originName => text().withDefault(const Constant<String>(''))();

  TextColumn get name => text().withDefault(const Constant<String>(''))();

  TextColumn get author => text().withDefault(const Constant<String>(''))();

  TextColumn get kind => text().nullable()();

  TextColumn get coverUrl => text().nullable()();

  TextColumn get intro => text().nullable()();

  TextColumn get latestChapterTitle => text().nullable()();

  IntColumn get latestChapterTime =>
      integer().map(const DateTimeMillisecondsConverter())();

  IntColumn get totalChapterNum =>
      integer().withDefault(const Constant<int>(0))();

  TextColumn get durChapterTitle => text().nullable()();

  IntColumn get durChapterIndex =>
      integer().withDefault(const Constant<int>(0))();

  IntColumn get durChapterPos =>
      integer().withDefault(const Constant<int>(0))();

  IntColumn get lastCheckTime =>
      integer().map(const DateTimeMillisecondsConverter())();

  IntColumn get lastReadTime =>
      integer().map(const DateTimeMillisecondsConverter())();

  IntColumn get canUpdate => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(1))();

  IntColumn get bookOrder =>
      integer().named('book_order').withDefault(const Constant<int>(0))();

  IntColumn get type => integer()
      .map(const BookSourceTypeConverter())
      .withDefault(const Constant<int>(0))();

  Int64Column get groupId => int64().nullable()();

  IntColumn get createdAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  IntColumn get updatedAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{bookUrl};
}

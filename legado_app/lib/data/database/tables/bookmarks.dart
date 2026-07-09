import 'package:drift/drift.dart';

import '../database_type_converters.dart';
import 'books.dart';

@TableIndex(name: 'idx_bookmarks_book_url', columns: <Object>{#bookUrl})
@TableIndex(
  name: 'idx_bookmarks_book_chapter',
  columns: <Object>{#bookUrl, #chapterIndex},
)
class Bookmarks extends Table {
  @override
  String get tableName => 'bookmarks';

  IntColumn get id => integer().autoIncrement()();

  TextColumn get bookUrl =>
      text().references(Books, #bookUrl, onDelete: KeyAction.cascade)();

  TextColumn get chapterUrl => text().nullable()();

  IntColumn get chapterIndex =>
      integer().named('chapter_index').withDefault(const Constant<int>(0))();

  TextColumn get chapterTitle =>
      text().withDefault(const Constant<String>(''))();

  IntColumn get position => integer().withDefault(const Constant<int>(0))();

  TextColumn get contentPreview => text().nullable()();

  TextColumn get note => text().nullable()();

  IntColumn get createdAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  IntColumn get updatedAt =>
      integer().map(const DateTimeMillisecondsConverter())();
}

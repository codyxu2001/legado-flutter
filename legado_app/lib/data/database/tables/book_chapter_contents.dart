import 'package:drift/drift.dart';

import '../database_type_converters.dart';
import 'books.dart';

@TableIndex(
  name: 'idx_book_chapter_contents_book_chapter',
  columns: <Object>{#bookUrl, #chapterUrl},
  unique: true,
)
@TableIndex(
  name: 'idx_book_chapter_contents_book_index',
  columns: <Object>{#bookUrl, #chapterIndex},
)
class BookChapterContents extends Table {
  @override
  String get tableName => 'book_chapter_contents';

  IntColumn get id => integer().autoIncrement()();

  TextColumn get bookUrl =>
      text().references(Books, #bookUrl, onDelete: KeyAction.cascade)();

  TextColumn get chapterUrl => text()();

  IntColumn get chapterIndex =>
      integer().named('chapter_index').withDefault(const Constant<int>(0))();

  TextColumn get content => text()();

  TextColumn get sourceHash => text().nullable()();

  IntColumn get updatedAt =>
      integer().map(const DateTimeMillisecondsConverter())();
}

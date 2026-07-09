import 'package:drift/drift.dart';

import '../database_type_converters.dart';
import 'books.dart';

@TableIndex(name: 'idx_book_chapters_book_url', columns: <Object>{#bookUrl})
@TableIndex(
  name: 'idx_book_chapters_book_index',
  columns: <Object>{#bookUrl, #chapterIndex},
  unique: true,
)
@TableIndex(
  name: 'idx_book_chapters_chapter_url',
  columns: <Object>{#chapterUrl},
)
class BookChapters extends Table {
  @override
  String get tableName => 'book_chapters';

  IntColumn get id => integer().autoIncrement()();

  TextColumn get bookUrl =>
      text().references(Books, #bookUrl, onDelete: KeyAction.cascade)();

  TextColumn get chapterUrl => text()();

  TextColumn get title => text()();

  IntColumn get chapterIndex =>
      integer().named('chapter_index').withDefault(const Constant<int>(0))();

  TextColumn get baseUrl => text().withDefault(const Constant<String>(''))();

  IntColumn get isVolume => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(0))();

  IntColumn get isVip => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(0))();

  IntColumn get isPay => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(0))();

  TextColumn get wordCount => text().nullable()();

  TextColumn get resourceUrl => text().nullable()();

  IntColumn get updatedAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  @override
  List<String> get customConstraints => <String>[
    'UNIQUE(book_url, chapter_url)',
  ];
}

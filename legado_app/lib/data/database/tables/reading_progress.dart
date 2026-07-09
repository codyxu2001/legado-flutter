import 'package:drift/drift.dart';

import '../database_type_converters.dart';
import 'books.dart';

@TableIndex(
  name: 'idx_reading_progress_updated_at',
  columns: <Object>{#updatedAt},
)
class ReadingProgress extends Table {
  @override
  String get tableName => 'reading_progress';

  TextColumn get bookUrl =>
      text().references(Books, #bookUrl, onDelete: KeyAction.cascade)();

  TextColumn get chapterUrl => text().nullable()();

  IntColumn get chapterIndex =>
      integer().named('chapter_index').withDefault(const Constant<int>(0))();

  IntColumn get position => integer().withDefault(const Constant<int>(0))();

  IntColumn get pageIndex => integer().withDefault(const Constant<int>(0))();

  IntColumn get pageCount => integer().withDefault(const Constant<int>(0))();

  RealColumn get progress => real().withDefault(const Constant<double>(0))();

  IntColumn get updatedAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{bookUrl};
}

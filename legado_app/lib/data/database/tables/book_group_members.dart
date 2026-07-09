import 'package:drift/drift.dart';

import '../database_type_converters.dart';
import 'book_groups.dart';
import 'books.dart';

@TableIndex(
  name: 'idx_book_group_members_book_url',
  columns: <Object>{#bookUrl},
)
@TableIndex(
  name: 'idx_book_group_members_group_id',
  columns: <Object>{#groupId},
)
class BookGroupMembers extends Table {
  @override
  String get tableName => 'book_group_members';

  TextColumn get bookUrl =>
      text().references(Books, #bookUrl, onDelete: KeyAction.cascade)();

  Int64Column get groupId =>
      int64().references(BookGroups, #id, onDelete: KeyAction.cascade)();

  IntColumn get createdAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{bookUrl, groupId};
}

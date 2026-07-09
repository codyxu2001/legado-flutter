import 'package:drift/drift.dart';

import '../database_type_converters.dart';

@TableIndex(name: 'idx_book_groups_order', columns: <Object>{#groupOrder})
@TableIndex(
  name: 'idx_book_groups_name',
  columns: <Object>{#name},
  unique: true,
)
class BookGroups extends Table {
  @override
  String get tableName => 'book_groups';

  Int64Column get id => int64()();

  TextColumn get name => text()();

  TextColumn get cover => text().nullable()();

  IntColumn get groupOrder =>
      integer().named('group_order').withDefault(const Constant<int>(0))();

  IntColumn get enableRefresh => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(1))();

  IntColumn get show => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(1))();

  IntColumn get bookSort => integer().withDefault(const Constant<int>(-1))();

  IntColumn get onlyUpdateRead => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(0))();

  IntColumn get createdAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  IntColumn get updatedAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

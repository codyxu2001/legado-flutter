import 'package:drift/drift.dart';

class CacheEntries extends Table {
  @override
  String get tableName => 'cache_entries';

  TextColumn get key => text()();

  TextColumn get value => text().nullable()();

  IntColumn get deadline => integer().withDefault(const Constant<int>(0))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{key};
}

import 'package:drift/drift.dart';

import '../database_type_converters.dart';

@TableIndex(
  name: 'idx_search_history_last_search_time',
  columns: <Object>{#lastSearchTime},
)
class SearchHistory extends Table {
  @override
  String get tableName => 'search_history';

  TextColumn get keyword => text()();

  IntColumn get lastSearchTime =>
      integer().map(const DateTimeMillisecondsConverter())();

  IntColumn get count => integer().withDefault(const Constant<int>(1))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{keyword};
}

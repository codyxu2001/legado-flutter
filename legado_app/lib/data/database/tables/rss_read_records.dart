import 'package:drift/drift.dart';

import '../database_type_converters.dart';

@TableIndex(
  name: 'idx_rss_read_records_origin',
  columns: <Object>{#origin},
)
class RssReadRecords extends Table {
  @override
  String get tableName => 'rssReadRecords';

  TextColumn get record => text()();

  TextColumn get title => text().nullable()();

  Int64Column get readTime => int64().nullable()();

  IntColumn get read => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(1))();

  TextColumn get origin => text().withDefault(const Constant<String>(''))();

  TextColumn get sort => text().withDefault(const Constant<String>(''))();

  TextColumn get image => text().nullable()();

  IntColumn get type => integer().withDefault(const Constant<int>(0))();

  IntColumn get durPos => integer().withDefault(const Constant<int>(0))();

  TextColumn get pubDate => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{record};
}

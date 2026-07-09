import 'package:drift/drift.dart';

import '../database_type_converters.dart';

@TableIndex(
  name: 'idx_rss_articles_origin',
  columns: <Object>{#origin},
)
class RssArticles extends Table {
  @override
  String get tableName => 'rssArticles';

  TextColumn get origin => text()();

  TextColumn get link => text()();

  TextColumn get sort => text().withDefault(const Constant<String>(''))();

  TextColumn get title => text().withDefault(const Constant<String>(''))();

  Int64Column get order =>
      int64().withDefault(Constant<BigInt>(BigInt.zero))();

  TextColumn get pubDate => text().nullable()();

  TextColumn get description => text().nullable()();

  TextColumn get content => text().nullable()();

  TextColumn get image => text().nullable()();

  TextColumn get group =>
      text().withDefault(const Constant<String>('默认分组'))();

  IntColumn get read => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(0))();

  TextColumn get variable => text().nullable()();

  IntColumn get type => integer().withDefault(const Constant<int>(0))();

  IntColumn get durPos => integer().withDefault(const Constant<int>(0))();

  @override
  Set<Column<Object>> get primaryKey =>
      <Column<Object>>{origin, link, sort};
}

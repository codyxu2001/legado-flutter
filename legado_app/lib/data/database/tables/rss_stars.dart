import 'package:drift/drift.dart';

class RssStars extends Table {
  @override
  String get tableName => 'rssStars';

  TextColumn get origin => text()();

  TextColumn get link => text()();

  TextColumn get sort => text().withDefault(const Constant<String>(''))();

  TextColumn get title => text().withDefault(const Constant<String>(''))();

  Int64Column get starTime => int64()();

  TextColumn get pubDate => text().nullable()();

  TextColumn get description => text().nullable()();

  TextColumn get content => text().nullable()();

  TextColumn get image => text().nullable()();

  TextColumn get group =>
      text().withDefault(const Constant<String>('默认分组'))();

  TextColumn get variable => text().nullable()();

  IntColumn get type => integer().withDefault(const Constant<int>(0))();

  IntColumn get durPos => integer().withDefault(const Constant<int>(0))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{origin, link};
}

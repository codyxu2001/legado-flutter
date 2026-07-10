import 'package:drift/drift.dart';

import '../converters/book_source_type.dart';
import '../converters/rule_type_converters.dart';
import '../database_type_converters.dart';

@TableIndex(name: 'idx_book_sources_source_url', columns: <Object>{#sourceUrl})
@TableIndex(name: 'idx_book_sources_enabled', columns: <Object>{#enabled})
@TableIndex(name: 'idx_book_sources_group', columns: <Object>{#sourceGroup})
class BookSources extends Table {
  @override
  String get tableName => 'book_sources';

  IntColumn get id => integer().autoIncrement()();

  TextColumn get sourceUrl => text()();

  TextColumn get name => text()();

  TextColumn get sourceGroup => text().nullable()();

  IntColumn get sourceType => integer()
      .map(const BookSourceTypeConverter())
      .withDefault(const Constant<int>(0))();

  IntColumn get enabled => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(1))();

  IntColumn get sourceOrder =>
      integer().named('source_order').withDefault(const Constant<int>(0))();

  TextColumn get loginUrl => text().nullable()();

  TextColumn get header => text().nullable()();

  TextColumn get variableComment => text().nullable()();

  TextColumn get searchUrl => text().nullable()();

  TextColumn get ruleSearch =>
      text().map(const SearchRuleConverter()).nullable()();

  TextColumn get ruleBookInfo =>
      text().map(const BookInfoRuleConverter()).nullable()();

  TextColumn get ruleToc => text().map(const TocRuleConverter()).nullable()();

  TextColumn get ruleContent =>
      text().map(const ContentRuleConverter()).nullable()();

  TextColumn get exploreUrl => text().nullable()();

  IntColumn get enabledExplore => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(1))();

  IntColumn get customOrder => integer().withDefault(const Constant<int>(0))();

  IntColumn get lastUpdateTime =>
      integer().map(const DateTimeMillisecondsConverter())();

  IntColumn get createdAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  IntColumn get updatedAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  @override
  List<String> get customConstraints => <String>['UNIQUE(source_url)'];
}

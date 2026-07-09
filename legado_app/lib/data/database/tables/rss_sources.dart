import 'package:drift/drift.dart';

import '../database_type_converters.dart';

@TableIndex(
  name: 'idx_rss_sources_source_url',
  columns: <Object>{#sourceUrl},
)
@TableIndex(name: 'idx_rss_sources_enabled', columns: <Object>{#enabled})
class RssSources extends Table {
  @override
  String get tableName => 'rssSources';

  TextColumn get sourceUrl => text()();

  TextColumn get sourceName =>
      text().withDefault(const Constant<String>(''))();

  TextColumn get sourceIcon =>
      text().withDefault(const Constant<String>(''))();

  TextColumn get sourceGroup => text().nullable()();

  TextColumn get sourceComment => text().nullable()();

  IntColumn get enabled => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(1))();

  TextColumn get variableComment => text().nullable()();

  TextColumn get jsLib => text().nullable()();

  IntColumn get enabledCookieJar => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(1))();

  TextColumn get concurrentRate => text().nullable()();

  TextColumn get header => text().nullable()();

  TextColumn get loginUrl => text().nullable()();

  TextColumn get loginUi => text().nullable()();

  TextColumn get loginCheckJs => text().nullable()();

  TextColumn get coverDecodeJs => text().nullable()();

  TextColumn get sortUrl => text().nullable()();

  IntColumn get singleUrl => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(0))();

  IntColumn get articleStyle =>
      integer().withDefault(const Constant<int>(0))();

  TextColumn get ruleArticles => text().nullable()();

  TextColumn get ruleNextPage => text().nullable()();

  TextColumn get ruleTitle => text().nullable()();

  TextColumn get rulePubDate => text().nullable()();

  TextColumn get ruleDescription => text().nullable()();

  TextColumn get ruleImage => text().nullable()();

  TextColumn get ruleLink => text().nullable()();

  TextColumn get ruleContent => text().nullable()();

  TextColumn get contentWhitelist => text().nullable()();

  TextColumn get contentBlacklist => text().nullable()();

  TextColumn get shouldOverrideUrlLoading => text().nullable()();

  TextColumn get style => text().nullable()();

  IntColumn get enableJs => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(1))();

  IntColumn get loadWithBaseUrl => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(1))();

  TextColumn get injectJs => text().nullable()();

  TextColumn get preloadJs => text().nullable()();

  TextColumn get startHtml => text().nullable()();

  TextColumn get startStyle => text().nullable()();

  TextColumn get startJs => text().nullable()();

  IntColumn get showWebLog => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(0))();

  Int64Column get lastUpdateTime =>
      int64().withDefault(Constant<BigInt>(BigInt.zero))();

  IntColumn get customOrder =>
      integer().withDefault(const Constant<int>(0))();

  IntColumn get type => integer().withDefault(const Constant<int>(0))();

  IntColumn get preload => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(0))();

  IntColumn get cacheFirst => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(0))();

  TextColumn get searchUrl => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{sourceUrl};
}

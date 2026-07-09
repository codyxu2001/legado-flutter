import 'package:drift/drift.dart';

import '../database_type_converters.dart';

class HttpTTS extends Table {
  @override
  String get tableName => 'httpTTS';

  Int64Column get id => int64()();

  TextColumn get name => text().withDefault(const Constant<String>(''))();

  TextColumn get url => text().withDefault(const Constant<String>(''))();

  TextColumn get contentType => text().nullable()();

  TextColumn get concurrentRate =>
      text().withDefault(const Constant<String>('0'))();

  TextColumn get loginUrl => text().nullable()();

  TextColumn get loginUi => text().nullable()();

  TextColumn get header => text().nullable()();

  TextColumn get jsLib => text().nullable()();

  IntColumn get enabledCookieJar => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(0))();

  TextColumn get loginCheckJs => text().nullable()();

  Int64Column get lastUpdateTime =>
      int64().withDefault(Constant<BigInt>(BigInt.zero))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

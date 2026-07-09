import 'package:drift/drift.dart';

import '../database_type_converters.dart';

@TableIndex(name: 'idx_rule_subs_type', columns: <Object>{#type})
@TableIndex(name: 'idx_rule_subs_auto_update', columns: <Object>{#autoUpdate})
class RuleSubs extends Table {
  @override
  String get tableName => 'ruleSubs';

  Int64Column get id => int64()();

  TextColumn get name => text().withDefault(const Constant<String>(''))();

  TextColumn get url => text().withDefault(const Constant<String>(''))();

  IntColumn get type => integer().withDefault(const Constant<int>(0))();

  IntColumn get customOrder =>
      integer().withDefault(const Constant<int>(0))();

  IntColumn get autoUpdate => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(0))();

  Int64Column get update => int64()();

  IntColumn get updateInterval =>
      integer().withDefault(const Constant<int>(0))();

  IntColumn get silentUpdate => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(0))();

  TextColumn get js => text().nullable()();

  TextColumn get showRule => text().nullable()();

  TextColumn get sourceUrl => text().nullable()();

  IntColumn get createdAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  IntColumn get updatedAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

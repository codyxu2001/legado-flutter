import 'package:drift/drift.dart';

import '../database_type_converters.dart';

@TableIndex(name: 'idx_replace_rules_enabled', columns: <Object>{#enabled})
@TableIndex(name: 'idx_replace_rules_group', columns: <Object>{#group})
@TableIndex(name: 'idx_replace_rules_order', columns: <Object>{#sortOrder})
class ReplaceRules extends Table {
  @override
  String get tableName => 'replace_rules';

  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text().withDefault(const Constant<String>(''))();

  TextColumn get group => text().nullable()();

  TextColumn get pattern => text().withDefault(const Constant<String>(''))();

  TextColumn get replacement =>
      text().withDefault(const Constant<String>(''))();

  TextColumn get scope => text().nullable()();

  IntColumn get scopeTitle => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(0))();

  IntColumn get scopeContent => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(1))();

  TextColumn get excludeScope => text().nullable()();

  IntColumn get enabled => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(1))();

  IntColumn get isRegex => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(1))();

  IntColumn get timeoutMillisecond =>
      integer().withDefault(const Constant<int>(3000))();

  IntColumn get sortOrder =>
      integer().named('sort_order').withDefault(const Constant<int>(0))();
}

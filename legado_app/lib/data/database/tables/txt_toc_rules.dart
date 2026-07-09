import 'package:drift/drift.dart';

import '../database_type_converters.dart';

@TableIndex(name: 'idx_txt_toc_rules_enable', columns: <Object>{#enable})
@TableIndex(
  name: 'idx_txt_toc_rules_serial',
  columns: <Object>{#serialNumber},
)
class TxtTocRules extends Table {
  @override
  String get tableName => 'txtTocRules';

  Int64Column get id => int64()();

  TextColumn get name => text().withDefault(const Constant<String>(''))();

  TextColumn get rule => text().withDefault(const Constant<String>(''))();

  TextColumn get replacement =>
      text().withDefault(const Constant<String>(''))();

  TextColumn get example => text().nullable()();

  IntColumn get serialNumber =>
      integer().withDefault(const Constant<int>(-1))();

  IntColumn get enable => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(1))();

  IntColumn get createdAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  IntColumn get updatedAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

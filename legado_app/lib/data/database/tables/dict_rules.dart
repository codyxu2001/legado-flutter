import 'package:drift/drift.dart';

import '../database_type_converters.dart';

class DictRules extends Table {
  @override
  String get tableName => 'dictRules';

  TextColumn get name => text()();

  TextColumn get urlRule => text().withDefault(const Constant<String>(''))();

  TextColumn get showRule => text().withDefault(const Constant<String>(''))();

  IntColumn get enabled => integer()
      .map(const BoolIntConverter())
      .withDefault(const Constant<int>(1))();

  IntColumn get sortNumber =>
      integer().withDefault(const Constant<int>(0))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{name};
}

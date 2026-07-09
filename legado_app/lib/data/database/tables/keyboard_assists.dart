import 'package:drift/drift.dart';

class KeyboardAssists extends Table {
  @override
  String get tableName => 'keyboardAssists';

  IntColumn get type =>
      integer().withDefault(const Constant<int>(0))();

  TextColumn get key => text().withDefault(const Constant<String>(''))();

  TextColumn get value => text().withDefault(const Constant<String>(''))();

  IntColumn get serialNo =>
      integer().withDefault(const Constant<int>(0))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{type, key};
}

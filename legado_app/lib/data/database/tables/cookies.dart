import 'package:drift/drift.dart';

class Cookies extends Table {
  @override
  String get tableName => 'cookies';

  TextColumn get url => text()();

  TextColumn get cookie => text().withDefault(const Constant<String>(''))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{url};
}

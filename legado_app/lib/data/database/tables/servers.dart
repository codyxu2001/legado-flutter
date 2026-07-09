import 'package:drift/drift.dart';

import '../database_type_converters.dart';

class Servers extends Table {
  @override
  String get tableName => 'servers';

  Int64Column get id => int64()();

  TextColumn get name => text().withDefault(const Constant<String>(''))();

  IntColumn get type => integer().withDefault(const Constant<int>(0))();

  TextColumn get config => text().nullable()();

  IntColumn get sortNumber =>
      integer().withDefault(const Constant<int>(0))();

  IntColumn get createdAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  IntColumn get updatedAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

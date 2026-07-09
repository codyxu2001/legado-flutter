import 'package:drift/drift.dart';

import '../database_type_converters.dart';

/// Internal metadata table for validating the drift skeleton.
///
/// This is not a business table. Real book/source/chapter/history tables are
/// intentionally left for later C batches.
class AppMetadata extends Table {
  @override
  String get tableName => 'app_metadata';

  TextColumn get key => text()();

  TextColumn get value => text().nullable()();

  IntColumn get updatedAt =>
      integer().map(const DateTimeMillisecondsConverter())();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

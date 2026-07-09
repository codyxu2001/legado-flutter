import 'package:drift/drift.dart';

@TableIndex(
  name: 'idx_read_records_book_name',
  columns: <Object>{#bookName},
)
class ReadRecords extends Table {
  @override
  String get tableName => 'readRecord';

  TextColumn get deviceId => text()();

  TextColumn get bookName => text()();

  Int64Column get readTime =>
      int64().withDefault(Constant<BigInt>(BigInt.zero))();

  Int64Column get lastRead =>
      int64().withDefault(Constant<BigInt>(BigInt.zero))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{deviceId, bookName};
}

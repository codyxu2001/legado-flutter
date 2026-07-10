part of '../app_database.dart';

/// 阅读时长聚合结果（对应 Android `ReadRecordShow`）。
///
/// 按 `bookName` 聚合后的阅读时长和最后阅读时间。
class ReadRecordShow {
  ReadRecordShow({
    required this.bookName,
    required this.readTime,
    required this.lastRead,
  });

  final String bookName;
  final BigInt readTime;
  final BigInt lastRead;
}

/// 阅读时长记录 DAO（对应 Android `ReadRecordDao`）。
///
/// Flutter schema 差异：
/// - 表名 `readRecord`，复合主键 `(deviceId, bookName)`。
/// - 字段 `readTime`/`lastRead` 为 Int64（毫秒）。
@DriftAccessor(tables: <Type>[ReadRecords])
class ReadRecordDao extends DatabaseAccessor<AppDatabase>
    with _$ReadRecordDaoMixin {
  ReadRecordDao(super.db);

  /// 全部记录（对应 Android `all`）。
  Future<List<ReadRecord>> all() {
    return select(readRecords).get();
  }

  /// 总阅读时长（对应 Android `allTime`，毫秒）。
  Future<BigInt> allTime() async {
    final expr = readRecords.readTime.sum();
    final row = await (selectOnly(
      readRecords,
    )..addColumns([expr])).map((row) => row.read(expr)).getSingleOrNull();
    return row ?? BigInt.zero;
  }

  /// 按书名查询阅读时长（对应 Android `getReadTime(bookName)`，毫秒）。
  Future<BigInt?> getReadTimeByBook(String bookName) async {
    final expr = readRecords.readTime.sum();
    final row =
        await (selectOnly(readRecords)
              ..addColumns([expr])
              ..where(readRecords.bookName.equals(bookName)))
            .map((row) => row.read(expr))
            .getSingleOrNull();
    return row;
  }

  /// 按设备+书名查询阅读时长（对应 Android `getReadTime(androidId, bookName)`）。
  Future<BigInt?> getReadTimeByDevice(String deviceId, String bookName) async {
    final row =
        await (select(readRecords)..where(
              (t) => t.deviceId.equals(deviceId) & t.bookName.equals(bookName),
            ))
            .map((row) => row.readTime)
            .getSingleOrNull();
    return row;
  }

  // ---- C5 聚合查询 ----

  /// 全部阅读记录聚合视图（对应 Android `allShow`）。
  ///
  /// 按 `bookName` 分组，`sum(readTime)` + `max(lastRead)`。
  /// 排序：按 `bookName` 升序（Flutter 简化，不实现 `collate localized`）。
  Future<List<ReadRecordShow>> allShow() async {
    final readTimeSum = readRecords.readTime.sum();
    final lastReadMax = readRecords.lastRead.max();
    final rows =
        await (selectOnly(readRecords)
              ..addColumns([readRecords.bookName, readTimeSum, lastReadMax])
              ..groupBy([readRecords.bookName])
              ..orderBy([OrderingTerm.asc(readRecords.bookName)]))
            .map(
              (row) => ReadRecordShow(
                bookName: row.read(readRecords.bookName)!,
                readTime: row.read(readTimeSum) ?? BigInt.zero,
                lastRead: row.read(lastReadMax) ?? BigInt.zero,
              ),
            )
            .get();
    return rows;
  }

  /// 按关键词搜索聚合阅读记录（对应 Android `search`）。
  Future<List<ReadRecordShow>> search(String searchKey) async {
    final readTimeSum = readRecords.readTime.sum();
    final lastReadMax = readRecords.lastRead.max();
    final rows =
        await (selectOnly(readRecords)
              ..addColumns([readRecords.bookName, readTimeSum, lastReadMax])
              ..where(readRecords.bookName.like('%$searchKey%'))
              ..groupBy([readRecords.bookName])
              ..orderBy([OrderingTerm.asc(readRecords.bookName)]))
            .map(
              (row) => ReadRecordShow(
                bookName: row.read(readRecords.bookName)!,
                readTime: row.read(readTimeSum) ?? BigInt.zero,
                lastRead: row.read(lastReadMax) ?? BigInt.zero,
              ),
            )
            .get();
    return rows;
  }

  /// 插入或替换（对应 Android `insert` REPLACE）。
  Future<void> upsert(ReadRecordsCompanion record) {
    return into(readRecords).insertOnConflictUpdate(record);
  }

  /// 更新（对应 Android `update`）。
  Future<bool> updateRecord(ReadRecord record) {
    return (update(readRecords)..where(
          (t) =>
              t.deviceId.equals(record.deviceId) &
              t.bookName.equals(record.bookName),
        ))
        .write(record)
        .then((rows) => rows > 0);
  }

  /// 删除（对应 Android `delete`）。
  Future<int> deleteRecord(ReadRecord record) {
    return (delete(readRecords)..where(
          (t) =>
              t.deviceId.equals(record.deviceId) &
              t.bookName.equals(record.bookName),
        ))
        .go();
  }

  /// 清空全部（对应 Android `clear`）。
  Future<int> clear() {
    return delete(readRecords).go();
  }

  /// 按书名删除（对应 Android `deleteByName`）。
  Future<int> deleteByName(String bookName) {
    return (delete(
      readRecords,
    )..where((t) => t.bookName.equals(bookName))).go();
  }
}

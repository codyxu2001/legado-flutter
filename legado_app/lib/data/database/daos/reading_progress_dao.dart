part of '../app_database.dart';

/// 阅读进度 DAO（Flutter 扩展）。
///
/// Flutter schema 用独立表 `reading_progress` 存储每本书的阅读进度
/// （Android 进度内嵌在 `books` 表的 `dur*` 字段）。无对应 Android DAO，
/// 作为 Flutter 文本阅读主链路的进度访问器实现。
@DriftAccessor(tables: <Type>[ReadingProgress])
class ReadingProgressDao extends DatabaseAccessor<AppDatabase>
    with _$ReadingProgressDaoMixin {
  ReadingProgressDao(super.db);

  /// 按 `bookUrl` 取进度。
  Future<ReadingProgressData?> getByBookUrl(String bookUrl) {
    return (select(
      readingProgress,
    )..where((t) => t.bookUrl.equals(bookUrl))).getSingleOrNull();
  }

  /// 监听某书进度变化。
  Stream<ReadingProgressData?> watchByBookUrl(String bookUrl) {
    return (select(
      readingProgress,
    )..where((t) => t.bookUrl.equals(bookUrl))).watchSingleOrNull();
  }

  /// 按 `updatedAt` 倒序监听全部进度。
  Stream<List<ReadingProgressData>> watchAll() {
    return (select(
      readingProgress,
    )..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).watch();
  }

  /// 插入或更新进度（按 `bookUrl` 主键 upsert）。
  Future<void> upsert(ReadingProgressCompanion progress) {
    return into(readingProgress).insertOnConflictUpdate(progress);
  }

  /// 删除某书进度。
  Future<int> deleteByBookUrl(String bookUrl) {
    return (delete(
      readingProgress,
    )..where((t) => t.bookUrl.equals(bookUrl))).go();
  }
}

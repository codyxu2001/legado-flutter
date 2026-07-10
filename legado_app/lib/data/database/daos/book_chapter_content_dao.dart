part of '../app_database.dart';

/// 章节正文缓存 DAO（Flutter 扩展）。
///
/// Flutter schema 用独立表 `book_chapter_contents` 存储正文缓存
/// （Android 正文缓存在文件系统）。无对应 Android DAO，作为 Flutter
/// 文本阅读主链路的正文访问器实现。
@DriftAccessor(tables: <Type>[BookChapterContents])
class BookChapterContentDao extends DatabaseAccessor<AppDatabase>
    with _$BookChapterContentDaoMixin {
  BookChapterContentDao(super.db);

  /// 按 `bookUrl` + `chapterUrl` 取正文（UNIQUE 约束保证唯一）。
  Future<BookChapterContent?> get(String bookUrl, String chapterUrl) {
    return (select(bookChapterContents)..where(
          (t) => t.bookUrl.equals(bookUrl) & t.chapterUrl.equals(chapterUrl),
        ))
        .getSingleOrNull();
  }

  /// 按 `bookUrl` + `chapterIndex` 取正文。
  Future<BookChapterContent?> getByIndex(String bookUrl, int chapterIndex) {
    return (select(bookChapterContents)..where(
          (t) =>
              t.bookUrl.equals(bookUrl) & t.chapterIndex.equals(chapterIndex),
        ))
        .getSingleOrNull();
  }

  /// 按 `bookUrl` 取全部正文缓存。
  Future<List<BookChapterContent>> getByBook(String bookUrl) {
    return (select(bookChapterContents)
          ..where((t) => t.bookUrl.equals(bookUrl))
          ..orderBy([(t) => OrderingTerm.asc(t.chapterIndex)]))
        .get();
  }

  /// 监听某书全部正文缓存变化。
  Stream<List<BookChapterContent>> watchByBook(String bookUrl) {
    return (select(bookChapterContents)
          ..where((t) => t.bookUrl.equals(bookUrl))
          ..orderBy([(t) => OrderingTerm.asc(t.chapterIndex)]))
        .watch();
  }

  /// 插入或替换正文（按 UNIQUE(book_url, chapter_url)）。
  ///
  /// 使用 insertOrReplace 以正确处理非主键 UNIQUE 约束。
  Future<void> upsert(BookChapterContentsCompanion content) {
    return into(
      bookChapterContents,
    ).insert(content, mode: InsertMode.insertOrReplace);
  }

  /// 批量插入或替换。
  Future<void> upsertAll(List<BookChapterContentsCompanion> contents) async {
    await batch((batch) {
      batch.insertAll(
        bookChapterContents,
        contents,
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  /// 删除该书全部正文缓存（级联删除已由外键保证，此为显式入口）。
  Future<int> deleteByBook(String bookUrl) {
    return (delete(
      bookChapterContents,
    )..where((t) => t.bookUrl.equals(bookUrl))).go();
  }

  /// 删除指定章节正文。
  Future<int> deleteChapter(String bookUrl, String chapterUrl) {
    return (delete(bookChapterContents)..where(
          (t) => t.bookUrl.equals(bookUrl) & t.chapterUrl.equals(chapterUrl),
        ))
        .go();
  }
}

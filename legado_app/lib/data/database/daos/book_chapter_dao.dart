part of '../app_database.dart';

/// 章节元数据 DAO（对应 Android `BookChapterDao`）。
///
/// Flutter schema 差异：
/// - 表名 `book_chapters`（Android `chapters`）。
/// - 字段 `chapterIndex`（Android `index`）。
/// - 外键 `bookUrl` 级联删除。
@DriftAccessor(tables: <Type>[BookChapters])
class BookChapterDao extends DatabaseAccessor<AppDatabase>
    with _$BookChapterDaoMixin {
  BookChapterDao(super.db);

  /// 按书名关键词搜索章节（对应 Android `search(bookUrl, key)`）。
  Future<List<BookChapter>> search(String bookUrl, String key) {
    final pattern = '%$key%';
    return (select(bookChapters)
          ..where((t) => t.bookUrl.equals(bookUrl) & t.title.like(pattern))
          ..orderBy([(t) => OrderingTerm.asc(t.chapterIndex)]))
        .get();
  }

  /// 按书名关键词在 [start, end] 范围搜索（对应 Android `search(bookUrl, key, start, end)`）。
  Future<List<BookChapter>> searchInRange(
    String bookUrl,
    String key,
    int start,
    int end,
  ) {
    final pattern = '%$key%';
    return (select(bookChapters)
          ..where(
            (t) =>
                t.bookUrl.equals(bookUrl) &
                t.title.like(pattern) &
                t.chapterIndex.isBetweenValues(start, end),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.chapterIndex)]))
        .get();
  }

  /// 全部章节（对应 Android `getChapterList(bookUrl)`）。
  Future<List<BookChapter>> getChapterList(String bookUrl) {
    return (select(bookChapters)
          ..where((t) => t.bookUrl.equals(bookUrl))
          ..orderBy([(t) => OrderingTerm.asc(t.chapterIndex)]))
        .get();
  }

  /// 章节范围（对应 Android `getChapterList(bookUrl, start, end)`）。
  Future<List<BookChapter>> getChapterListInRange(
    String bookUrl,
    int start,
    int end,
  ) {
    return (select(bookChapters)
          ..where(
            (t) =>
                t.bookUrl.equals(bookUrl) &
                t.chapterIndex.isBetweenValues(start, end),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.chapterIndex)]))
        .get();
  }

  /// 监听章节列表变化（Flutter 扩展，替代 Flow）。
  Stream<List<BookChapter>> watchChapterList(String bookUrl) {
    return (select(bookChapters)
          ..where((t) => t.bookUrl.equals(bookUrl))
          ..orderBy([(t) => OrderingTerm.asc(t.chapterIndex)]))
        .watch();
  }

  /// 按索引取章节（对应 Android `getChapter(bookUrl, index)`）。
  Future<BookChapter?> getByIndex(String bookUrl, int index) {
    return (select(bookChapters)..where(
          (t) => t.bookUrl.equals(bookUrl) & t.chapterIndex.equals(index),
        ))
        .getSingleOrNull();
  }

  /// 按标题取章节（对应 Android `getChapter(bookUrl, title)`）。
  Future<BookChapter?> getByTitle(String bookUrl, String title) {
    return (select(bookChapters)
          ..where((t) => t.bookUrl.equals(bookUrl) & t.title.equals(title)))
        .getSingleOrNull();
  }

  /// 章节总数（对应 Android `getChapterCount`）。
  Future<int> getChapterCount(String bookUrl) async {
    final countExpr = bookChapters.id.count();
    final row =
        await (selectOnly(bookChapters)
              ..addColumns([countExpr])
              ..where(bookChapters.bookUrl.equals(bookUrl)))
            .map((row) => row.read(countExpr))
            .getSingle();
    return row ?? 0;
  }

  /// 插入或替换（对应 Android `insert` REPLACE）。
  ///
  /// 使用 insertOrReplace 以正确处理 UNIQUE(book_url, chapter_url) 约束。
  Future<void> insertChapter(BookChaptersCompanion chapter) {
    return into(bookChapters).insert(chapter, mode: InsertMode.insertOrReplace);
  }

  /// 批量插入或替换。
  Future<void> insertAll(List<BookChaptersCompanion> chapters) async {
    await batch((batch) {
      batch.insertAll(bookChapters, chapters, mode: InsertMode.insertOrReplace);
    });
  }

  /// 更新（对应 Android `update`）。
  Future<bool> updateChapter(BookChapter chapter) {
    return (update(bookChapters)..where((t) => t.id.equals(chapter.id)))
        .write(chapter)
        .then((rows) => rows > 0);
  }

  /// 删除该书全部章节（对应 Android `delByBook`）。
  Future<int> deleteByBook(String bookUrl) {
    return (delete(bookChapters)..where((t) => t.bookUrl.equals(bookUrl))).go();
  }

  /// 更新章节字数（对应 Android `upWordCount`）。
  Future<int> upWordCount(String bookUrl, String chapterUrl, String wordCount) {
    return (update(bookChapters)..where(
          (t) => t.bookUrl.equals(bookUrl) & t.chapterUrl.equals(chapterUrl),
        ))
        .write(BookChaptersCompanion(wordCount: Value<String?>(wordCount)));
  }
}

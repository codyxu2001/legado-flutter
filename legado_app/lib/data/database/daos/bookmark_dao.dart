part of '../app_database.dart';

/// 书签 DAO（对应 Android `BookmarkDao`）。
///
/// Flutter schema 差异：
/// - 按 `bookUrl` 关联（Android `bookName`+`bookAuthor`）。
/// - 字段 `chapterIndex`、`position`（Android `chapterPos`）。
@DriftAccessor(tables: <Type>[Bookmarks])
class BookmarkDao extends DatabaseAccessor<AppDatabase>
    with _$BookmarkDaoMixin {
  BookmarkDao(super.db);

  /// 全部书签，按 `bookUrl`、`chapterIndex`、`position` 排序（对应 Android `all`）。
  Future<List<Bookmark>> all() {
    return (select(bookmarks)..orderBy([
          (t) => OrderingTerm.asc(t.bookUrl),
          (t) => OrderingTerm.asc(t.chapterIndex),
          (t) => OrderingTerm.asc(t.position),
        ]))
        .get();
  }

  /// 监听全部书签（对应 Android `flowAll`）。
  Stream<List<Bookmark>> watchAll() {
    return (select(bookmarks)..orderBy([
          (t) => OrderingTerm.asc(t.bookUrl),
          (t) => OrderingTerm.asc(t.chapterIndex),
          (t) => OrderingTerm.asc(t.position),
        ]))
        .watch();
  }

  /// 按 `bookUrl` 监听书签（对应 Android `flowByBook`）。
  Stream<List<Bookmark>> watchByBook(String bookUrl) {
    return (select(bookmarks)
          ..where((t) => t.bookUrl.equals(bookUrl))
          ..orderBy([(t) => OrderingTerm.asc(t.chapterIndex)]))
        .watch();
  }

  /// 按 `bookUrl` 查询书签快照（对应 Android `getByBook`）。
  Future<List<Bookmark>> getByBook(String bookUrl) {
    return (select(bookmarks)
          ..where((t) => t.bookUrl.equals(bookUrl))
          ..orderBy([(t) => OrderingTerm.asc(t.chapterIndex)]))
        .get();
  }

  /// 在某书内搜索书签（对应 Android `search`，匹配 `chapterTitle` 或 `note`）。
  Future<List<Bookmark>> search(String bookUrl, String key) {
    final pattern = '%$key%';
    return (select(bookmarks)
          ..where(
            (t) =>
                t.bookUrl.equals(bookUrl) &
                (t.chapterTitle.like(pattern) | t.note.like(pattern)),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.chapterIndex)]))
        .get();
  }

  /// 插入或替换（对应 Android `insert` REPLACE）。
  Future<void> insertBookmark(BookmarksCompanion bookmark) {
    return into(bookmarks).insertOnConflictUpdate(bookmark);
  }

  /// 更新（对应 Android `update`）。
  Future<bool> updateBookmark(Bookmark bookmark) {
    return (update(bookmarks)..where((t) => t.id.equals(bookmark.id)))
        .write(bookmark)
        .then((rows) => rows > 0);
  }

  /// 删除（对应 Android `delete`）。
  Future<int> deleteBookmark(Bookmark bookmark) {
    return (delete(bookmarks)..where((t) => t.id.equals(bookmark.id))).go();
  }

  /// 删除某书全部书签。
  Future<int> deleteByBook(String bookUrl) {
    return (delete(bookmarks)..where((t) => t.bookUrl.equals(bookUrl))).go();
  }
}

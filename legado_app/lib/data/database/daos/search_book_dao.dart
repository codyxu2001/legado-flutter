part of '../app_database.dart';

/// 搜索结果暂存 DAO（对应 Android `SearchBookDao`）。
///
/// Flutter schema 差异：
/// - 外键 `origin` → `book_sources.source_url`，级联删除。
/// - 字段 `originOrder`（Android 同名）。
@DriftAccessor(tables: <Type>[SearchBooks, BookSources])
class SearchBookDao extends DatabaseAccessor<AppDatabase>
    with _$SearchBookDaoMixin {
  SearchBookDao(super.db);

  /// 按 `bookUrl` 查询（对应 Android `getSearchBook`）。
  Future<SearchBook?> getByBookUrl(String bookUrl) {
    return (select(
      searchBooks,
    )..where((t) => t.bookUrl.equals(bookUrl))).getSingleOrNull();
  }

  /// 按书名+作者查询首个结果（对应 Android `getFirstByNameAuthor`）。
  ///
  /// 限定 `origin` 存在于 `book_sources`，按 `originOrder` 升序。
  Future<SearchBook?> getFirstByNameAuthor(String name, String author) async {
    final query = select(searchBooks).join(<Join<HasResultSet, dynamic>>[
      innerJoin(
        bookSources,
        bookSources.sourceUrl.equalsExp(searchBooks.origin),
      ),
    ]);
    query.where(
      searchBooks.name.equals(name) & searchBooks.author.equals(author),
    );
    query.orderBy([OrderingTerm.asc(searchBooks.originOrder)]);
    final row = await query
        .map((row) => row.readTable(searchBooks))
        .getSingleOrNull();
    return row;
  }

  /// 清除某书名+作者的搜索结果（对应 Android `clear`）。
  Future<int> clear(String name, String author) {
    return (delete(
      searchBooks,
    )..where((t) => t.name.equals(name) & t.author.equals(author))).go();
  }

  /// 清除过期结果（对应 Android `clearExpired`，`time < timestamp`）。
  Future<int> clearExpired(int timestampMs) {
    return (delete(
      searchBooks,
    )..where((t) => t.time.isSmallerThanValue(timestampMs))).go();
  }

  /// 插入或替换（对应 Android `insert` REPLACE）。
  Future<void> upsert(SearchBooksCompanion book) {
    return into(searchBooks).insertOnConflictUpdate(book);
  }

  /// 批量插入或替换。
  Future<void> upsertAll(List<SearchBooksCompanion> books) async {
    await batch((batch) {
      batch.insertAll(searchBooks, books, mode: InsertMode.insertOrReplace);
    });
  }

  /// 更新（对应 Android `update`）。
  Future<bool> updateBook(SearchBook book) {
    return (update(searchBooks)..where((t) => t.bookUrl.equals(book.bookUrl)))
        .write(book)
        .then((rows) => rows > 0);
  }

  /// 删除（对应 Android `delete`）。
  Future<int> deleteBook(SearchBook book) {
    return (delete(
      searchBooks,
    )..where((t) => t.bookUrl.equals(book.bookUrl))).go();
  }

  // ---- C5 高级查询（换源）----

  /// 按分组换源查询（对应 Android `changeSourceByGroup`）。
  ///
  /// Join `searchBooks` → `book_sources`，按 name + author like + 分组 + enabled 过滤。
  /// 返回的 `SearchBook` 中 `originOrder` 被 `book_sources.customOrder` 覆盖。
  Future<List<SearchBook>> changeSourceByGroup(
    String name,
    String author,
    String sourceGroup,
  ) async {
    final query = select(searchBooks).join(<Join<HasResultSet, dynamic>>[
      innerJoin(
        bookSources,
        bookSources.sourceUrl.equalsExp(searchBooks.origin),
      ),
    ]);
    query.where(
      searchBooks.name.equals(name) &
          searchBooks.author.like('%$author%') &
          bookSources.enabled.equals(1) &
          bookSources.sourceGroup.like('%$sourceGroup%'),
    );
    query.orderBy([OrderingTerm.asc(bookSources.customOrder)]);
    final rows = await query.map((row) {
      final sb = row.readTable(searchBooks);
      return sb.copyWith(originOrder: row.read(bookSources.customOrder)!);
    }).get();
    return rows;
  }

  /// 换源搜索（对应 Android `changeSourceSearch`）。
  ///
  /// 在 [changeSourceByGroup] 基础上增加 originName / latestChapterTitle 模糊匹配。
  Future<List<SearchBook>> changeSourceSearch(
    String name,
    String author,
    String key,
    String sourceGroup,
  ) async {
    final query = select(searchBooks).join(<Join<HasResultSet, dynamic>>[
      innerJoin(
        bookSources,
        bookSources.sourceUrl.equalsExp(searchBooks.origin),
      ),
    ]);
    query.where(
      searchBooks.name.equals(name) &
          searchBooks.author.like('%$author%') &
          bookSources.sourceGroup.like('%$sourceGroup%') &
          (searchBooks.originName.like('%$key%') |
              searchBooks.latestChapterTitle.like('%$key%')) &
          bookSources.enabled.equals(1),
    );
    query.orderBy([OrderingTerm.asc(bookSources.customOrder)]);
    final rows = await query.map((row) {
      final sb = row.readTable(searchBooks);
      return sb.copyWith(originOrder: row.read(bookSources.customOrder)!);
    }).get();
    return rows;
  }

  /// 启用且有封面的搜索结果（对应 Android `getEnableHasCover`）。
  Future<List<SearchBook>> getEnableHasCover(String name, String author) async {
    final query = select(searchBooks).join(<Join<HasResultSet, dynamic>>[
      innerJoin(
        bookSources,
        bookSources.sourceUrl.equalsExp(searchBooks.origin),
      ),
    ]);
    query.where(
      searchBooks.name.equals(name) &
          searchBooks.author.equals(author) &
          searchBooks.coverUrl.isNotNull() &
          searchBooks.coverUrl.equals('').not() &
          bookSources.enabled.equals(1),
    );
    query.orderBy([OrderingTerm.asc(bookSources.customOrder)]);
    final rows = await query.map((row) {
      final sb = row.readTable(searchBooks);
      return sb.copyWith(originOrder: row.read(bookSources.customOrder)!);
    }).get();
    return rows;
  }
}

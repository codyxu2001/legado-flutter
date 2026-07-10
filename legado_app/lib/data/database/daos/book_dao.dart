part of '../app_database.dart';

/// 书架与阅读入口 DAO（对应 Android `BookDao`）。
///
/// Flutter schema 差异：
/// - 主键为 `book_url`（Android `bookUrl` 同义）。
/// - 分组关系由独立表 `book_group_members` 维护（Android 用 `group` 位标记），
///   `watchByGroup` 经 join 查询，`upGroup`/`removeGroup` 操作成员表。
/// - 范围 v2 仅文本阅读主链路；`flowAudio`/`flowVideo` 等 out-of-scope 方法未实现。
@DriftAccessor(tables: <Type>[Books, BookGroupMembers, BookSources])
class BookDao extends DatabaseAccessor<AppDatabase> with _$BookDaoMixin {
  BookDao(super.db);

  /// 全部书架书籍，按最后阅读时间倒序（对应 Android `flowAll`）。
  Stream<List<Book>> watchAll() {
    return (select(
      books,
    )..orderBy([(t) => OrderingTerm.desc(t.lastReadTime)])).watch();
  }

  /// 全部书架书籍快照（对应 Android `all`）。
  Future<List<Book>> all() {
    return (select(
      books,
    )..orderBy([(t) => OrderingTerm.desc(t.lastReadTime)])).get();
  }

  /// 按关键词搜索书名或作者（对应 Android `flowSearch`）。
  Stream<List<Book>> search(String key) {
    final pattern = '%$key%';
    return (select(
      books,
    )..where((t) => t.name.like(pattern) | t.author.like(pattern))).watch();
  }

  /// 按分组 ID 查询书籍（对应 Android `flowByUserGroup`）。
  ///
  /// Flutter 经 `book_group_members` 表 join 查询。
  Stream<List<Book>> watchByGroup(BigInt groupId) {
    final query = select(books).join(<Join<HasResultSet, dynamic>>[
      innerJoin(
        bookGroupMembers,
        bookGroupMembers.bookUrl.equalsExp(books.bookUrl),
      ),
    ]);
    query.where(bookGroupMembers.groupId.equals(groupId));
    query.orderBy([OrderingTerm.asc(books.bookOrder)]);
    return query.map((row) => row.readTable(books)).watch();
  }

  /// 按分组 ID 查询书籍快照（对应 Android `getBooksByGroup`）。
  Future<List<Book>> getByGroup(BigInt groupId) {
    final query = select(books).join(<Join<HasResultSet, dynamic>>[
      innerJoin(
        bookGroupMembers,
        bookGroupMembers.bookUrl.equalsExp(books.bookUrl),
      ),
    ]);
    query.where(bookGroupMembers.groupId.equals(groupId));
    query.orderBy([OrderingTerm.asc(books.bookOrder)]);
    return query.map((row) => row.readTable(books)).get();
  }

  /// 按 `bookUrl` 查询（对应 Android `getBook(bookUrl)`）。
  Future<Book?> getByBookUrl(String bookUrl) {
    return (select(
      books,
    )..where((t) => t.bookUrl.equals(bookUrl))).getSingleOrNull();
  }

  /// 按书名+作者查询（对应 Android `getBook(name, author)`）。
  Future<Book?> getByNameAuthor(String name, String author) {
    return (select(books)
          ..where((t) => t.name.equals(name) & t.author.equals(author)))
        .getSingleOrNull();
  }

  /// 按 origin + 书名查询（对应 Android `getBookByOrigin`）。
  Future<Book?> getByOrigin(String name, String origin) {
    return (select(books)
          ..where((t) => t.name.equals(name) & t.origin.equals(origin)))
        .getSingleOrNull();
  }

  /// 是否存在该 `bookUrl`（对应 Android `has(bookUrl)`）。
  Future<bool> hasBook(String bookUrl) async {
    final row = await (select(books)..where((t) => t.bookUrl.equals(bookUrl)))
        .map((row) => const Constant<int>(1))
        .getSingleOrNull();
    return row != null;
  }

  /// 是否存在该书名+作者（对应 Android `has(name, author)`）。
  Future<bool> hasBookByNameAuthor(String name, String author) async {
    final row =
        await (select(books)
              ..where((t) => t.name.equals(name) & t.author.equals(author)))
            .map((row) => const Constant<int>(1))
            .getSingleOrNull();
    return row != null;
  }

  /// 全部 `bookUrl`（对应 Android `allBookUrls`）。
  Future<List<String>> allBookUrls() async {
    final rows = await (selectOnly(
      books,
    )..addColumns([books.bookUrl])).map((row) => row.read(books.bookUrl)).get();
    return rows.whereType<String>().toList(growable: false);
  }

  /// 书架书籍总数（对应 Android `allBookCount`）。
  Future<int> allBookCount() async {
    final countExpr = books.bookUrl.count();
    final row = await (selectOnly(
      books,
    )..addColumns([countExpr])).map((row) => row.read(countExpr)).getSingle();
    return row ?? 0;
  }

  /// 最小排序值（对应 Android `minOrder`，字段 `bookOrder`）。
  Future<int?> minOrder() {
    final expr = books.bookOrder.min();
    return (selectOnly(
      books,
    )..addColumns([expr])).map((row) => row.read(expr)).getSingleOrNull();
  }

  /// 最大排序值（对应 Android `maxOrder`，字段 `bookOrder`）。
  Future<int?> maxOrder() {
    final expr = books.bookOrder.max();
    return (selectOnly(
      books,
    )..addColumns([expr])).map((row) => row.read(expr)).getSingleOrNull();
  }

  /// 插入或替换（对应 Android `insert` REPLACE）。
  ///
  /// 使用 insertOrReplace 以正确处理 UNIQUE(name, author) 约束。
  Future<void> insertBook(BooksCompanion book) {
    return into(books).insert(book, mode: InsertMode.insertOrReplace);
  }

  /// 批量插入或替换。
  Future<void> insertAll(List<BooksCompanion> booksList) async {
    await batch((batch) {
      batch.insertAll(books, booksList, mode: InsertMode.insertOrReplace);
    });
  }

  /// 更新（对应 Android `update`）。
  Future<bool> updateBook(Book book) {
    return (update(books)..where((t) => t.bookUrl.equals(book.bookUrl)))
        .write(book)
        .then((rows) => rows > 0);
  }

  /// 删除（对应 Android `delete`）。
  Future<int> deleteBook(Book book) {
    return (delete(books)..where((t) => t.bookUrl.equals(book.bookUrl))).go();
  }

  /// 按 `bookUrl` 删除。
  Future<int> deleteByBookUrl(String bookUrl) {
    return (delete(books)..where((t) => t.bookUrl.equals(bookUrl))).go();
  }

  /// 更新阅读进度位置（对应 Android `upProgress`）。
  Future<int> upProgress(String bookUrl, int pos) {
    return (update(books)..where((t) => t.bookUrl.equals(bookUrl))).write(
      BooksCompanion(durChapterPos: Value<int>(pos)),
    );
  }

  /// 旧分组 ID → 新分组 ID 迁移（对应 Android `upGroup(old, new)`）。
  ///
  /// Flutter 操作 `book_group_members` 表。
  Future<int> migrateGroup(BigInt oldGroupId, BigInt newGroupId) {
    return (update(bookGroupMembers)
          ..where((t) => t.groupId.equals(oldGroupId)))
        .write(BookGroupMembersCompanion(groupId: Value<BigInt>(newGroupId)));
  }

  /// 移除分组关系（对应 Android `removeGroup`）。
  Future<int> removeGroup(BigInt groupId) {
    return (delete(
      bookGroupMembers,
    )..where((t) => t.groupId.equals(groupId))).go();
  }

  // ---- C5 高级查询 ----

  /// 分页查询书架书籍（对应 Android 分页能力）。
  ///
  /// 按 `lastReadTime` 倒序，返回 [limit] 条，跳过 [offset] 条。
  Future<List<Book>> page({required int limit, int offset = 0}) {
    return (select(books)
          ..orderBy([(t) => OrderingTerm.desc(t.lastReadTime)])
          ..limit(limit, offset: offset))
        .get();
  }

  /// 按书名批量查询（对应 Android `findByName`）。
  Future<List<Book>> findByName(List<String> names) {
    return (select(books)..where((t) => t.name.isIn(names))).get();
  }

  /// 按本地文件名查询（对应 Android `getBookByFileName`）。
  Future<Book?> getBookByFileName(String fileName) {
    return (select(
      books,
    )..where((t) => t.originName.equals(fileName))).getSingleOrNull();
  }

  /// 网络书籍（origin 非 local，对应 Android `webBooks`）。
  Future<List<Book>> webBooks() {
    return (select(books)..where(
          (t) => t.origin.equals('local').not() & t.origin.equals('').not(),
        ))
        .get();
  }

  /// 可更新的网络书籍（对应 Android `hasUpdateBooks`）。
  Future<List<Book>> hasUpdateBooks() {
    return (select(books)..where(
          (t) =>
              t.origin.equals('local').not() &
              t.origin.equals('').not() &
              t.canUpdate.equals(1),
        ))
        .get();
  }

  /// 最近阅读的文本类型书籍（对应 Android `lastReadBook`）。
  Future<Book?> lastReadBook() {
    return (select(books)
          ..where((t) => t.type.equals(BookSourceType.text.intValue))
          ..orderBy([(t) => OrderingTerm.desc(t.lastReadTime)])
          ..limit(1))
        .getSingleOrNull();
  }

  /// 按类型查询非本地书籍（对应 Android `getByTypeOnLine`）。
  Future<List<Book>> getByTypeOnLine(BookSourceType type) {
    return (select(books)..where(
          (t) => t.type.equals(type.intValue) & t.origin.equals('local').not(),
        ))
        .get();
  }

  /// 全部正在使用的书源（对应 Android `getAllUseBookSource`）。
  ///
  /// Join `books` → `book_sources`，返回去重后的 `BookSource` 列表。
  /// 排除 local / webDav origin。
  Future<List<BookSource>> getAllUseBookSource() async {
    final query = select(bookSources).join(<Join<HasResultSet, dynamic>>[
      innerJoin(books, books.origin.equalsExp(bookSources.sourceUrl)),
    ]);
    query.where(
      books.origin.like('local%').not() & books.origin.like('webDav%').not(),
    );
    query.groupBy([bookSources.sourceUrl]);
    query.orderBy([OrderingTerm.asc(bookSources.customOrder)]);
    final rows = await query.map((row) => row.readTable(bookSources)).get();
    // 去重（groupBy 已处理，但 safety net）
    final seen = <String>{};
    return rows
        .where((source) {
          if (seen.contains(source.sourceUrl)) return false;
          seen.add(source.sourceUrl);
          return true;
        })
        .toList(growable: false);
  }

  /// 替换书籍（对应 Android `replace` 事务）。
  Future<void> replaceBook(Book oldBook, Book newBook) async {
    await transaction(() async {
      await (delete(
        books,
      )..where((t) => t.bookUrl.equals(oldBook.bookUrl))).go();
      await into(books).insert(newBook, mode: InsertMode.insertOrReplace);
    });
  }

  /// 检查文件是否已存在（对应 Android `hasFile`）。
  Future<bool> hasFile(String fileName) async {
    final row =
        await (select(books)..where(
              (t) =>
                  t.originName.equals(fileName) |
                  (t.origin.like('local%').not() &
                      t.origin.like('%$fileName%')),
            ))
            .map((row) => const Constant<int>(1))
            .getSingleOrNull();
    return row != null;
  }
}

part of '../app_database.dart';

/// 书架分组 DAO（对应 Android `BookGroupDao`）。
///
/// Flutter schema 差异：
/// - 表名 `book_groups`，主键 `id`（Int64，对应 Android `groupId`）。
/// - 字段 `groupOrder`（Android `order`）、`enableRefresh`、`show`、
///   `bookSort`、`onlyUpdateRead`。
/// - Flutter 用 `book_group_members` 表维护书籍-分组关系，不再用位标记。
///   成员关系操作见 [BookGroupMemberDao]。
/// - 范围 v2：Android `show` 查询里的 audio/video 子句不实现。
/// - BoolIntConverter 列（enableRefresh/show/onlyUpdateRead）在 where 中用 SQL 侧 0/1。
@DriftAccessor(tables: <Type>[BookGroups])
class BookGroupDao extends DatabaseAccessor<AppDatabase>
    with _$BookGroupDaoMixin {
  BookGroupDao(super.db);

  /// 按 ID 查询（对应 Android `getByID`）。
  Future<BookGroup?> getById(BigInt id) {
    return (select(
      bookGroups,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// 按名称查询（对应 Android `getByName`）。
  Future<BookGroup?> getByName(String groupName) {
    return (select(
      bookGroups,
    )..where((t) => t.name.equals(groupName))).getSingleOrNull();
  }

  /// 全部分组，按 `groupOrder` 升序（对应 Android `all`）。
  Future<List<BookGroup>> all() {
    return (select(
      bookGroups,
    )..orderBy([(t) => OrderingTerm.asc(t.groupOrder)])).get();
  }

  /// 监听全部分组（对应 Android `flowAll`）。
  Stream<List<BookGroup>> watchAll() {
    return (select(
      bookGroups,
    )..orderBy([(t) => OrderingTerm.asc(t.groupOrder)])).watch();
  }

  /// 监听可选用户分组（`id >= 0`，对应 Android `flowSelect`）。
  Stream<List<BookGroup>> watchSelectable() {
    return (select(bookGroups)
          ..where((t) => t.id.isBiggerOrEqualValue(BigInt.zero))
          ..orderBy([(t) => OrderingTerm.asc(t.groupOrder)]))
        .watch();
  }

  /// 所有用户分组 ID 之和（对应 Android `idsSum`）。
  ///
  /// Flutter 不再依赖位标记判断分组存在，此方法保留供兼容性查询。
  Future<BigInt> idsSum() async {
    final expr = bookGroups.id.sum();
    final row =
        await (selectOnly(bookGroups)
              ..addColumns([expr])
              ..where(bookGroups.id.isBiggerOrEqualValue(BigInt.zero)))
            .map((row) => row.read(expr))
            .getSingleOrNull();
    return row ?? BigInt.zero;
  }

  /// 最大排序值（对应 Android `maxOrder`）。
  Future<int?> maxOrder() {
    final expr = bookGroups.groupOrder.max();
    return (selectOnly(bookGroups)
          ..addColumns([expr])
          ..where(bookGroups.id.isBiggerOrEqualValue(BigInt.zero)))
        .map((row) => row.read(expr))
        .getSingleOrNull();
  }

  /// 启用分组显示（对应 Android `enableGroup`）。
  Future<int> enableGroup(BigInt groupId) {
    return (update(bookGroups)..where((t) => t.id.equals(groupId))).write(
      const BookGroupsCompanion(show: Value<bool>(true)),
    );
  }

  /// 插入或替换（对应 Android `insert` REPLACE）。
  Future<void> insertGroup(BookGroupsCompanion group) {
    return into(bookGroups).insertOnConflictUpdate(group);
  }

  /// 更新（对应 Android `update`）。
  Future<bool> updateGroup(BookGroup group) {
    return (update(bookGroups)..where((t) => t.id.equals(group.id)))
        .write(group)
        .then((rows) => rows > 0);
  }

  /// 删除（对应 Android `delete`）。
  Future<int> deleteGroup(BookGroup group) {
    return (delete(bookGroups)..where((t) => t.id.equals(group.id))).go();
  }

  /// 按 ID 删除。
  Future<int> deleteById(BigInt id) {
    return (delete(bookGroups)..where((t) => t.id.equals(id))).go();
  }

  // ---- C5 高级查询 ----

  /// 可添加分组数量是否未达上限（对应 Android `canAddGroup`）。
  ///
  /// Flutter 简化：用户分组（id >= 0）数量 < 64。
  Future<bool> canAddGroup() async {
    final countExpr = bookGroups.id.count();
    final row =
        await (selectOnly(bookGroups)
              ..addColumns([countExpr])
              ..where(bookGroups.id.isBiggerOrEqualValue(BigInt.zero)))
            .map((row) => row.read(countExpr))
            .getSingle();
    return (row ?? 0) < 64;
  }

  /// 获取可用分组 ID（对应 Android `getUnusedId`）。
  ///
  /// Flutter 简化：返回最小未使用的正整数 ID。
  /// Android 用位标记判断，Flutter 用 `book_group_members` 表。
  Future<BigInt> getUnusedId() async {
    final rows =
        await (select(bookGroups)
              ..where((t) => t.id.isBiggerOrEqualValue(BigInt.zero)))
            .map((row) => row.id)
            .get();
    final usedIds = rows.toSet();
    var id = BigInt.one;
    while (usedIds.contains(id)) {
      id += BigInt.one;
    }
    return id;
  }
}

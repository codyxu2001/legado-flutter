part of '../app_database.dart';

/// 书源 DAO（对应 Android `BookSourceDao`）。
///
/// Flutter schema 差异：
/// - 表名 `book_sources`（Android `book_sources` + `book_sources_part` 视图）。
///   C4 不实现 BookSourcePart 视图/拆表（属 C5 范围）。
/// - 字段名 camelCase（Android `bookSourceUrl` → `sourceUrl` 等）。
/// - 排序字段 `customOrder`。
/// - BoolIntConverter 列（enabled/enabledExplore）在 where 中用 SQL 侧 0/1。
@DriftAccessor(tables: <Type>[BookSources])
class BookSourceDao extends DatabaseAccessor<AppDatabase>
    with _$BookSourceDaoMixin {
  BookSourceDao(super.db);

  /// 全部书源（对应 Android `all`），按 `customOrder` 升序。
  Future<List<BookSource>> all() {
    return (select(
      bookSources,
    )..orderBy([(t) => OrderingTerm.asc(t.customOrder)])).get();
  }

  /// 监听全部书源（对应 Android `flowAll`）。
  Stream<List<BookSource>> watchAll() {
    return (select(
      bookSources,
    )..orderBy([(t) => OrderingTerm.asc(t.customOrder)])).watch();
  }

  /// 启用的书源（对应 Android `allEnabled`）。
  Future<List<BookSource>> allEnabled() {
    return (select(bookSources)
          ..where((t) => t.enabled.equals(1))
          ..orderBy([(t) => OrderingTerm.asc(t.customOrder)]))
        .get();
  }

  /// 监听启用的书源（对应 Android `flowEnabled`）。
  Stream<List<BookSource>> watchEnabled() {
    return (select(bookSources)
          ..where((t) => t.enabled.equals(1))
          ..orderBy([(t) => OrderingTerm.asc(t.customOrder)]))
        .watch();
  }

  /// 监听禁用的书源（对应 Android `flowDisabled`）。
  Stream<List<BookSource>> watchDisabled() {
    return (select(bookSources)
          ..where((t) => t.enabled.equals(0))
          ..orderBy([(t) => OrderingTerm.asc(t.customOrder)]))
        .watch();
  }

  /// 未分组书源（对应 Android `noGroup`）。
  Future<List<BookSource>> noGroup() {
    return (select(
      bookSources,
    )..where((t) => t.sourceGroup.isNull() | t.sourceGroup.equals(''))).get();
  }

  /// 按关键词搜索（对应 Android `search`），匹配 name/group/url/comment。
  Future<List<BookSource>> search(String searchKey) {
    final pattern = '%$searchKey%';
    return (select(bookSources)
          ..where(
            (t) =>
                t.name.like(pattern) |
                t.sourceGroup.like(pattern) |
                t.sourceUrl.like(pattern) |
                t.variableComment.like(pattern),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.customOrder)]))
        .get();
  }

  /// 按分组精确匹配（对应 Android `groupSearch`）。
  ///
  /// 匹配 `group` 等于 `searchKey`，或为逗号分隔列表的任一元素。
  Future<List<BookSource>> groupSearch(String searchKey) {
    final exact = searchKey;
    final startPattern = '$searchKey,%';
    final midPattern = '%,$searchKey,%';
    final endPattern = '%,$searchKey';
    return (select(bookSources)
          ..where(
            (t) =>
                t.sourceGroup.equals(exact) |
                t.sourceGroup.like(startPattern) |
                t.sourceGroup.like(midPattern) |
                t.sourceGroup.like(endPattern),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.customOrder)]))
        .get();
  }

  /// 按分组模糊匹配（对应 Android `getByGroup`）。
  Future<List<BookSource>> getByGroup(String group) {
    final pattern = '%$group%';
    return (select(bookSources)
          ..where((t) => t.sourceGroup.like(pattern))
          ..orderBy([(t) => OrderingTerm.asc(t.customOrder)]))
        .get();
  }

  /// 启用且分组匹配的书源（对应 Android `getEnabledByGroup`）。
  Future<List<BookSource>> getEnabledByGroup(String group) {
    final exact = group;
    final startPattern = '$group,%';
    final midPattern = '%,$group,%';
    final endPattern = '%,$group';
    return (select(bookSources)
          ..where(
            (t) =>
                t.enabled.equals(1) &
                (t.sourceGroup.equals(exact) |
                    t.sourceGroup.like(startPattern) |
                    t.sourceGroup.like(midPattern) |
                    t.sourceGroup.like(endPattern)),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.customOrder)]))
        .get();
  }

  /// 按 `sourceUrl` 查询（对应 Android `getBookSource`）。
  Future<BookSource?> getByUrl(String key) {
    return (select(
      bookSources,
    )..where((t) => t.sourceUrl.equals(key))).getSingleOrNull();
  }

  /// 书源总数（对应 Android `allCount`）。
  Future<int> allCount() async {
    final countExpr = bookSources.id.count();
    final row = await (selectOnly(
      bookSources,
    )..addColumns([countExpr])).map((row) => row.read(countExpr)).getSingle();
    return row ?? 0;
  }

  /// 是否存在该 `sourceUrl`（对应 Android `has`）。
  Future<bool> has(String key) async {
    final row =
        await (select(bookSources)..where((t) => t.sourceUrl.equals(key)))
            .map((row) => const Constant<int>(1))
            .getSingleOrNull();
    return row != null;
  }

  /// 最小排序值（对应 Android `minOrder`）。
  Future<int?> minOrder() {
    final expr = bookSources.customOrder.min();
    return (selectOnly(
      bookSources,
    )..addColumns([expr])).map((row) => row.read(expr)).getSingleOrNull();
  }

  /// 最大排序值（对应 Android `maxOrder`）。
  Future<int?> maxOrder() {
    final expr = bookSources.customOrder.max();
    return (selectOnly(
      bookSources,
    )..addColumns([expr])).map((row) => row.read(expr)).getSingleOrNull();
  }

  /// 所有未处理的分组字符串（对应 Android `allGroupsUnProcessed`）。
  Future<List<String>> allGroupsUnProcessed() async {
    final rows =
        await (select(bookSources)..where(
              (t) => t.sourceGroup.isNotNull() & t.sourceGroup.equals('').not(),
            ))
            .map((row) => row.sourceGroup)
            .get();
    return rows.whereType<String>().toSet().toList(growable: false);
  }

  /// 插入或替换（对应 Android `insert` REPLACE）。
  ///
  /// 使用 insertOrReplace 以正确处理 UNIQUE(source_url) 约束。
  Future<void> insertSource(BookSourcesCompanion source) {
    return into(bookSources).insert(source, mode: InsertMode.insertOrReplace);
  }

  /// 批量插入或替换。
  Future<void> insertAll(List<BookSourcesCompanion> sources) async {
    await batch((batch) {
      batch.insertAll(bookSources, sources, mode: InsertMode.insertOrReplace);
    });
  }

  /// 更新（对应 Android `update`）。
  Future<bool> updateSource(BookSource source) {
    return (update(bookSources)..where((t) => t.id.equals(source.id)))
        .write(source)
        .then((rows) => rows > 0);
  }

  /// 删除（对应 Android `delete`）。
  Future<int> deleteSource(BookSource source) {
    return (delete(bookSources)..where((t) => t.id.equals(source.id))).go();
  }

  /// 按 `sourceUrl` 删除（对应 Android `delete(key)`）。
  Future<int> deleteByUrl(String key) {
    return (delete(bookSources)..where((t) => t.sourceUrl.equals(key))).go();
  }

  /// 启用/禁用（对应 Android `enable(bookSourceUrl, enable)`）。
  Future<int> enable(String sourceUrl, bool enable) {
    return (update(bookSources)..where((t) => t.sourceUrl.equals(sourceUrl)))
        .write(BookSourcesCompanion(enabled: Value<bool>(enable)));
  }

  /// 启用/禁用发现（对应 Android `enableExplore(bookSourceUrl, enable)`）。
  Future<int> enableExplore(String sourceUrl, bool enable) {
    return (update(bookSources)..where((t) => t.sourceUrl.equals(sourceUrl)))
        .write(BookSourcesCompanion(enabledExplore: Value<bool>(enable)));
  }

  /// 更新排序（对应 Android `upOrder(bookSourceUrl, customOrder)`）。
  Future<int> upOrder(String sourceUrl, int customOrder) {
    return (update(bookSources)..where((t) => t.sourceUrl.equals(sourceUrl)))
        .write(BookSourcesCompanion(customOrder: Value<int>(customOrder)));
  }

  /// 更新分组（对应 Android `upGroup(bookSourceUrl, bookSourceGroup)`）。
  Future<int> upGroup(String sourceUrl, String? sourceGroup) {
    return (update(bookSources)..where((t) => t.sourceUrl.equals(sourceUrl)))
        .write(BookSourcesCompanion(sourceGroup: Value<String?>(sourceGroup)));
  }

  // ---- C5 高级查询 ----

  /// 分页查询全部书源（对应 Android 分页能力）。
  Future<List<BookSource>> page({
    required int limit,
    int offset = 0,
    bool onlyEnabled = false,
  }) {
    final query = select(bookSources);
    if (onlyEnabled) {
      query.where((t) => t.enabled.equals(1));
    }
    query.orderBy([(t) => OrderingTerm.asc(t.customOrder)]);
    query.limit(limit, offset: offset);
    return query.get();
  }

  /// 是否存在重复排序值（对应 Android `hasDuplicateOrder`）。
  Future<bool> hasDuplicateOrder() async {
    final rows = await (select(
      bookSources,
    )).map((row) => row.customOrder).get();
    return rows.toSet().length != rows.length;
  }

  /// 所有分组字符串去重 + 拆分 + 排序（对应 Android `allGroups`）。
  ///
  /// Flutter 简化：中文排序使用默认 String.compareTo，不实现 Android 的
  /// `cnCompare`（pinyin 排序）。见 known_differences D52。
  Future<List<String>> allGroups() async {
    final raw = await allGroupsUnProcessed();
    return _dedupAndSortGroups(raw);
  }

  /// 启用书源的所有分组去重 + 拆分 + 排序（对应 Android `allEnabledGroups`）。
  Future<List<String>> allEnabledGroups() async {
    final rows =
        await (select(bookSources)..where(
              (t) =>
                  t.enabled.equals(1) &
                  t.sourceGroup.isNotNull() &
                  t.sourceGroup.equals('').not(),
            ))
            .map((row) => row.sourceGroup)
            .get();
    return _dedupAndSortGroups(rows.whereType<String>().toList());
  }

  /// 有登录 URL 的书源（对应 Android `allLogin`）。
  Future<List<BookSource>> allLogin() {
    return (select(bookSources)
          ..where((t) => t.loginUrl.isNotNull() & t.loginUrl.equals('').not()))
        .get();
  }

  /// 按类型查询启用的书源（对应 Android `getEnabledByType`）。
  Future<List<BookSource>> getEnabledByType(BookSourceType type) {
    return (select(bookSources)
          ..where(
            (t) => t.enabled.equals(1) & t.sourceType.equals(type.intValue),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.customOrder)]))
        .get();
  }

  /// 按启用的 URL 查询书源（对应 Android `getBookSourceAddBook`）。
  Future<BookSource?> getBookSourceAddBook(String baseUrl) {
    return (select(bookSources)
          ..where((t) => t.enabled.equals(1) & t.sourceUrl.equals(baseUrl)))
        .getSingleOrNull();
  }

  /// 批量启用/禁用（对应 Android `enable(enable, list)` 事务）。
  Future<void> enableList(List<String> sourceUrls, bool enable) async {
    await (update(bookSources)..where((t) => t.sourceUrl.isIn(sourceUrls)))
        .write(BookSourcesCompanion(enabled: Value<bool>(enable)));
  }

  /// 批量启用/禁用发现（对应 Android `enableExplore(enable, list)` 事务）。
  Future<void> enableExploreList(List<String> sourceUrls, bool enable) async {
    await (update(bookSources)..where((t) => t.sourceUrl.isIn(sourceUrls)))
        .write(BookSourcesCompanion(enabledExplore: Value<bool>(enable)));
  }

  /// 批量更新排序（对应 Android `upOrder(list)` 事务）。
  Future<void> upOrderList(Map<String, int> sourceUrlToOrder) async {
    await batch((batch) {
      for (final entry in sourceUrlToOrder.entries) {
        batch.update(
          bookSources,
          BookSourcesCompanion(customOrder: Value<int>(entry.value)),
          where: (t) => t.sourceUrl.equals(entry.key),
        );
      }
    });
  }

  /// 批量更新分组（对应 Android `upGroup(list)` 事务）。
  Future<void> upGroupList(Map<String, String?> sourceUrlToGroup) async {
    await batch((batch) {
      for (final entry in sourceUrlToGroup.entries) {
        batch.update(
          bookSources,
          BookSourcesCompanion(sourceGroup: Value<String?>(entry.value)),
          where: (t) => t.sourceUrl.equals(entry.key),
        );
      }
    });
  }

  /// 启用的发现书源（对应 Android `flowEnabledExplore`）。
  Future<List<BookSource>> allEnabledExplore() {
    return (select(bookSources)
          ..where((t) => t.enabledExplore.equals(1))
          ..orderBy([(t) => OrderingTerm.asc(t.customOrder)]))
        .get();
  }

  /// 未分组书源快照（对应 Android `allNoGroup`）。
  Future<List<BookSource>> allNoGroup() {
    return (select(bookSources)..where(
          (t) =>
              t.sourceGroup.isNull() |
              t.sourceGroup.equals('') |
              t.sourceGroup.like('%未分组%'),
        ))
        .get();
  }
}

/// 将分组字符串列表去重 + 拆分 + 排序。
///
/// Flutter 简化：使用默认 String.compareTo 排序，不实现 Android 的
/// `cnCompare`（拼音排序）。见 known_differences D52。
List<String> _dedupAndSortGroups(List<String> raw) {
  final groups = <String>{};
  for (final groupStr in raw) {
    if (groupStr.trim().isEmpty) continue;
    for (final part in groupStr.split(RegExp(r'[,，;；]'))) {
      final trimmed = part.trim();
      if (trimmed.isNotEmpty) groups.add(trimmed);
    }
  }
  return groups.toList()..sort();
}

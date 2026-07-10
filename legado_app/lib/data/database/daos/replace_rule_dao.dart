part of '../app_database.dart';

/// 文本替换规则 DAO（对应 Android `ReplaceRuleDao`）。
///
/// Flutter schema 差异：
/// - 字段 `enabled`（Android `isEnabled`）、`isRegex`、`sortOrder`
///   （Android `sortOrder`）、`scopeTitle`/`scopeContent`。
/// - BoolIntConverter 列（enabled/isRegex/scopeTitle/scopeContent）在 where
///   中用 SQL 侧 0/1。
@DriftAccessor(tables: <Type>[ReplaceRules])
class ReplaceRuleDao extends DatabaseAccessor<AppDatabase>
    with _$ReplaceRuleDaoMixin {
  ReplaceRuleDao(super.db);

  /// 全部替换规则，按 `sortOrder` 升序（对应 Android `all`）。
  Future<List<ReplaceRule>> all() {
    return (select(
      replaceRules,
    )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();
  }

  /// 监听全部（对应 Android `flowAll`）。
  Stream<List<ReplaceRule>> watchAll() {
    return (select(
      replaceRules,
    )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).watch();
  }

  /// 监听启用的规则（对应 Android `flowEnabled`）。
  Stream<List<ReplaceRule>> watchEnabled() {
    return (select(replaceRules)
          ..where((t) => t.enabled.equals(1))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  /// 监听禁用的规则（对应 Android `flowDisabled`）。
  Stream<List<ReplaceRule>> watchDisabled() {
    return (select(replaceRules)
          ..where((t) => t.enabled.equals(0))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  /// 按 group/name 搜索（对应 Android `flowSearch`）。
  Stream<List<ReplaceRule>> search(String key) {
    final pattern = '%$key%';
    return (select(replaceRules)
          ..where((t) => t.group.like(pattern) | t.name.like(pattern))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  /// 按分组搜索（对应 Android `flowGroupSearch`）。
  Stream<List<ReplaceRule>> groupSearch(String key) {
    final pattern = '%$key%';
    return (select(replaceRules)
          ..where((t) => t.group.like(pattern))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  /// 未分组规则（对应 Android `flowNoGroup`）。
  Stream<List<ReplaceRule>> watchNoGroup() {
    return (select(replaceRules)
          ..where(
            (t) =>
                t.group.isNull() | t.group.equals('') | t.group.like('%未分组%'),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  /// 按 ID 查询（对应 Android `findById`）。
  Future<ReplaceRule?> findById(int id) {
    return (select(
      replaceRules,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// 按分组模糊匹配（对应 Android `getByGroup`）。
  Future<List<ReplaceRule>> getByGroup(String group) {
    final pattern = '%$group%';
    return (select(replaceRules)
          ..where((t) => t.group.like(pattern))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
  }

  /// 启用的内容范围替换规则（对应 Android `findEnabledByContentScope`）。
  Future<List<ReplaceRule>> findEnabledByContentScope(
    String name,
    String origin,
  ) {
    final namePattern = '%$name%';
    final originPattern = '%$origin%';
    return (select(replaceRules)
          ..where(
            (t) =>
                t.enabled.equals(1) &
                t.scopeContent.equals(1) &
                (t.scope.like(namePattern) |
                    t.scope.like(originPattern) |
                    t.scope.isNull() |
                    t.scope.equals('')) &
                (t.excludeScope.isNull() |
                    (t.excludeScope.like(namePattern).not() &
                        t.excludeScope.like(originPattern).not())),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
  }

  /// 启用的标题范围替换规则（对应 Android `findEnabledByTitleScope`）。
  Future<List<ReplaceRule>> findEnabledByTitleScope(
    String name,
    String origin,
  ) {
    final namePattern = '%$name%';
    final originPattern = '%$origin%';
    return (select(replaceRules)
          ..where(
            (t) =>
                t.enabled.equals(1) &
                t.scopeTitle.equals(1) &
                (t.scope.like(namePattern) |
                    t.scope.like(originPattern) |
                    t.scope.isNull() |
                    t.scope.equals('')) &
                (t.excludeScope.isNull() |
                    (t.excludeScope.like(namePattern).not() &
                        t.excludeScope.like(originPattern).not())),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
  }

  /// 最小排序值（对应 Android `minOrder`）。
  Future<int?> minOrder() {
    final expr = replaceRules.sortOrder.min();
    return (selectOnly(
      replaceRules,
    )..addColumns([expr])).map((row) => row.read(expr)).getSingleOrNull();
  }

  /// 最大排序值（对应 Android `maxOrder`）。
  Future<int?> maxOrder() {
    final expr = replaceRules.sortOrder.max();
    return (selectOnly(
      replaceRules,
    )..addColumns([expr])).map((row) => row.read(expr)).getSingleOrNull();
  }

  /// 所有未处理的分组字符串（对应 Android `allGroupsUnProcessed`）。
  Future<List<String>> allGroupsUnProcessed() async {
    final rows =
        await (select(replaceRules)
              ..where((t) => t.group.isNotNull() & t.group.equals('').not()))
            .map((row) => row.group)
            .get();
    return rows.whereType<String>().toSet().toList(growable: false);
  }

  /// 启用/禁用全部（对应 Android `enableAll`）。
  Future<int> enableAll(bool enable) {
    return update(
      replaceRules,
    ).write(ReplaceRulesCompanion(enabled: Value<bool>(enable)));
  }

  /// 插入或替换（对应 Android `insert` REPLACE）。
  Future<void> insertRule(ReplaceRulesCompanion rule) {
    return into(replaceRules).insertOnConflictUpdate(rule);
  }

  /// 批量插入或替换。
  Future<void> insertAll(List<ReplaceRulesCompanion> rules) async {
    await batch((batch) {
      batch.insertAll(replaceRules, rules, mode: InsertMode.insertOrReplace);
    });
  }

  /// 更新（对应 Android `update`）。
  Future<bool> updateRule(ReplaceRule rule) {
    return (update(
      replaceRules,
    )..where((t) => t.id.equals(rule.id))).write(rule).then((rows) => rows > 0);
  }

  /// 删除（对应 Android `delete`）。
  Future<int> deleteRule(ReplaceRule rule) {
    return (delete(replaceRules)..where((t) => t.id.equals(rule.id))).go();
  }

  // ---- C5 高级查询 ----

  /// 按 ID 批量查询（对应 Android `findByIds`）。
  Future<List<ReplaceRule>> findByIds(List<int> ids) {
    return (select(replaceRules)..where((t) => t.id.isIn(ids))).get();
  }

  /// 未启用规则数（对应 Android `summary`，COUNT - SUM(isEnabled)）。
  Future<int> summary() async {
    final countExpr = replaceRules.id.count();
    final enabledSum = replaceRules.enabled.sum();
    final row =
        await (selectOnly(
          replaceRules,
        )..addColumns([countExpr, enabledSum])).map((row) {
          final count = row.read(countExpr) ?? 0;
          final enabled = row.read(enabledSum) ?? 0;
          return count - enabled;
        }).getSingle();
    return row;
  }

  /// 未分组规则快照（对应 Android `noGroup`）。
  Future<List<ReplaceRule>> noGroup() {
    return (select(
      replaceRules,
    )..where((t) => t.group.isNull() | t.group.equals(''))).get();
  }
}

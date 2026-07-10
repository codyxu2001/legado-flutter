part of '../app_database.dart';

/// TXT 目录识别规则 DAO（对应 Android `TxtTocRuleDao`）。
///
/// Flutter schema 差异：
/// - 表名 `txtTocRules`，主键 `id`（Int64）。
/// - 字段 `enable`（Android `enable`）、`serialNumber`。
/// - BoolIntConverter 列（enable）在 where 中用 SQL 侧 0/1。
@DriftAccessor(tables: <Type>[TxtTocRules])
class TxtTocRuleDao extends DatabaseAccessor<AppDatabase>
    with _$TxtTocRuleDaoMixin {
  TxtTocRuleDao(super.db);

  /// 全部规则，按 `serialNumber` 升序（对应 Android `all`）。
  Future<List<TxtTocRule>> all() {
    return (select(
      txtTocRules,
    )..orderBy([(t) => OrderingTerm.asc(t.serialNumber)])).get();
  }

  /// 监听全部（对应 Android `observeAll`）。
  Stream<List<TxtTocRule>> watchAll() {
    return (select(
      txtTocRules,
    )..orderBy([(t) => OrderingTerm.asc(t.serialNumber)])).watch();
  }

  /// 启用的规则（对应 Android `enabled`）。
  Future<List<TxtTocRule>> enabled() {
    return (select(txtTocRules)
          ..where((t) => t.enable.equals(1))
          ..orderBy([(t) => OrderingTerm.asc(t.serialNumber)]))
        .get();
  }

  /// 禁用的规则（对应 Android `disabled`）。
  Future<List<TxtTocRule>> disabled() {
    return (select(txtTocRules)
          ..where((t) => t.enable.equals(0))
          ..orderBy([(t) => OrderingTerm.asc(t.serialNumber)]))
        .get();
  }

  /// 规则总数（对应 Android `count`）。
  Future<int> count() async {
    final countExpr = txtTocRules.id.count();
    final row = await (selectOnly(
      txtTocRules,
    )..addColumns([countExpr])).map((row) => row.read(countExpr)).getSingle();
    return row ?? 0;
  }

  /// 按 ID 查询（对应 Android `get(id)`）。
  Future<TxtTocRule?> getById(BigInt id) {
    return (select(
      txtTocRules,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// 最小序号（对应 Android `minOrder`，null 视为 0）。
  Future<int> minOrder() async {
    final expr = txtTocRules.serialNumber.min();
    final row = await (selectOnly(
      txtTocRules,
    )..addColumns([expr])).map((row) => row.read(expr)).getSingleOrNull();
    return row ?? 0;
  }

  /// 最大序号（对应 Android `maxOrder`，null 视为 0）。
  Future<int> maxOrder() async {
    final expr = txtTocRules.serialNumber.max();
    final row = await (selectOnly(
      txtTocRules,
    )..addColumns([expr])).map((row) => row.read(expr)).getSingleOrNull();
    return row ?? 0;
  }

  /// 插入或替换（对应 Android `insert` REPLACE）。
  Future<void> insertRule(TxtTocRulesCompanion rule) {
    return into(txtTocRules).insertOnConflictUpdate(rule);
  }

  /// 批量插入或替换。
  Future<void> insertAll(List<TxtTocRulesCompanion> rules) async {
    await batch((batch) {
      batch.insertAll(txtTocRules, rules, mode: InsertMode.insertOrReplace);
    });
  }

  /// 更新（对应 Android `update`）。
  Future<bool> updateRule(TxtTocRule rule) {
    return (update(
      txtTocRules,
    )..where((t) => t.id.equals(rule.id))).write(rule).then((rows) => rows > 0);
  }

  /// 删除（对应 Android `delete`）。
  Future<int> deleteRule(TxtTocRule rule) {
    return (delete(txtTocRules)..where((t) => t.id.equals(rule.id))).go();
  }

  /// 删除内置规则（`id < 0`，对应 Android `deleteDefault`）。
  Future<int> deleteDefault() {
    return (delete(
      txtTocRules,
    )..where((t) => t.id.isSmallerThanValue(BigInt.zero))).go();
  }
}

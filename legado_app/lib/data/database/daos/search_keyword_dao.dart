part of '../app_database.dart';

/// 搜索关键词历史 DAO（对应 Android `SearchKeywordDao`）。
///
/// Flutter schema 差异：
/// - 表名 `search_history`（Android `search_keywords`）。
/// - 字段 `keyword`（Android `word`）、`count`（Android `usage`）、
///   `lastSearchTime`（Android `lastUseTime`）。
/// - drift 生成数据类为 `SearchHistoryData`（基于表类名 `SearchHistory`）。
@DriftAccessor(tables: <Type>[SearchHistory])
class SearchKeywordDao extends DatabaseAccessor<AppDatabase>
    with _$SearchKeywordDaoMixin {
  SearchKeywordDao(super.db);

  /// 全部历史（对应 Android `all`）。
  Future<List<SearchHistoryData>> all() {
    return select(searchHistory).get();
  }

  /// 按使用次数倒序监听（对应 Android `flowByUsage`）。
  Stream<List<SearchHistoryData>> watchByUsage() {
    return (select(
      searchHistory,
    )..orderBy([(t) => OrderingTerm.desc(t.count)])).watch();
  }

  /// 按最后搜索时间倒序监听（对应 Android `flowByTime`）。
  Stream<List<SearchHistoryData>> watchByTime() {
    return (select(
      searchHistory,
    )..orderBy([(t) => OrderingTerm.desc(t.lastSearchTime)])).watch();
  }

  /// 按关键词模糊搜索（对应 Android `flowSearch`）。
  Stream<List<SearchHistoryData>> search(String key) {
    final pattern = '%$key%';
    return (select(searchHistory)
          ..where((t) => t.keyword.like(pattern))
          ..orderBy([(t) => OrderingTerm.desc(t.count)]))
        .watch();
  }

  /// 按 keyword 查询（对应 Android `get`）。
  Future<SearchHistoryData?> get(String key) {
    return (select(
      searchHistory,
    )..where((t) => t.keyword.equals(key))).getSingleOrNull();
  }

  /// 插入或替换（对应 Android `insert` REPLACE）。
  Future<void> upsert(SearchHistoryCompanion keyword) {
    return into(searchHistory).insertOnConflictUpdate(keyword);
  }

  /// 更新（对应 Android `update`）。
  Future<bool> updateKeyword(SearchHistoryData keyword) {
    return (update(searchHistory)
          ..where((t) => t.keyword.equals(keyword.keyword)))
        .write(keyword)
        .then((rows) => rows > 0);
  }

  /// 删除（对应 Android `delete`）。
  Future<int> deleteKeyword(SearchHistoryData keyword) {
    return (delete(
      searchHistory,
    )..where((t) => t.keyword.equals(keyword.keyword))).go();
  }

  /// 清空全部（对应 Android `deleteAll`）。
  Future<int> deleteAll() {
    return delete(searchHistory).go();
  }
}

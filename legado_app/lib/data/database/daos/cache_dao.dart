part of '../app_database.dart';

/// 通用 KV 缓存 DAO（对应 Android `CacheDao`）。
///
/// Flutter schema 差异：
/// - 表名 `cache_entries`（Android `caches`）。
/// - 字段 `deadline` 为 Unix 毫秒（0 表示永不过期）。
@DriftAccessor(tables: <Type>[CacheEntries])
class CacheDao extends DatabaseAccessor<AppDatabase> with _$CacheDaoMixin {
  CacheDao(super.db);

  /// 按 key 取缓存条目（对应 Android `get(key)`）。
  Future<CacheEntry?> get(String key) {
    return (select(
      cacheEntries,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
  }

  /// 按 key 取未过期值（对应 Android `get(key, now)`）。
  ///
  /// `nowMs` 为当前 Unix 毫秒；`deadline = 0` 视为永不过期。
  Future<String?> getValueIfFresh(String key, int nowMs) {
    return (select(cacheEntries)..where(
          (t) =>
              t.key.equals(key) &
              (t.deadline.equals(0) | t.deadline.isBiggerThanValue(nowMs)),
        ))
        .map((row) => row.value)
        .getSingleOrNull();
  }

  /// 插入或替换（对应 Android `insert` REPLACE）。
  Future<void> upsert(CacheEntriesCompanion entry) {
    return into(cacheEntries).insertOnConflictUpdate(entry);
  }

  /// 按 key 删除（对应 Android `delete(key)`）。
  ///
  /// 方法名避开 `DatabaseAccessor.delete`。
  Future<int> deleteByKey(String key) {
    return (delete(cacheEntries)..where((t) => t.key.equals(key))).go();
  }

  /// 删除过期缓存（对应 Android `clearDeadline(now)`）。
  Future<int> clearExpired(int nowMs) {
    return (delete(cacheEntries)..where(
          (t) =>
              t.deadline.isBiggerThanValue(0) &
              t.deadline.isSmallerThanValue(nowMs),
        ))
        .go();
  }

  // ---- C5 高级查询 ----

  /// 删除书源相关缓存变量（对应 Android `deleteSourceVariables`）。
  ///
  /// 匹配 key 前缀模式：`v_*_key`、`userInfo_key`、`loginHeader_key`、
  /// `sourceVariable_key`、`infoMap_key`。
  Future<int> deleteSourceVariables(String key) {
    final patterns = <String>[
      'v_$key'
          '_%',
      'userInfo_$key',
      'loginHeader_$key',
      'sourceVariable_$key',
      'infoMap_$key',
    ];
    return (delete(cacheEntries)..where(
          (t) =>
              t.key.like(patterns[0]) |
              t.key.equals(patterns[1]) |
              t.key.equals(patterns[2]) |
              t.key.equals(patterns[3]) |
              t.key.equals(patterns[4]),
        ))
        .go();
  }
}

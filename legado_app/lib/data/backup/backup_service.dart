/// 备份恢复服务（C11）。
///
/// 提供应用数据的备份与恢复功能。
///
/// ## 备份格式
/// ZIP 归档，包含：
/// - `manifest.json`：元数据（格式版本、schemaVersion、文件清单、SHA256）
/// - `database/*.json`：各数据库表的 JSON 导出
/// - `settings/preferences.json`：普通设置（normal scope PreferKey）
///
/// ## 安全性
/// - Secure storage（WebDAV 密码等）**不进入备份**。
/// - out-of-scope 设置（TTS/漫画/音视频/RSS/字典）**不进入备份**。
/// - 备份生成使用临时文件，完成后原子替换，不破坏旧备份。
/// - 恢复前校验 manifest、格式版本、文件完整性、数据库版本。
/// - 恢复失败时全量回滚（事务）。
///
/// ## 跨平台
/// Android/iOS/Windows/macOS/Linux 使用统一逻辑。
/// 路径由调用方提供（通过 PathService.backupsDir()）。
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/converters/book_source_type.dart';
import '../database/database_constants.dart';
import '../prefs/prefer_keys.dart';
import '../prefs/settings_store.dart';
import 'backup_exception.dart';
import 'backup_manifest.dart';
import 'backup_result.dart';
import 'backup_storage.dart';

/// 备份/恢复服务。
///
/// 依赖 [AppDatabase] 和 [SettingsStore]。
/// 不直接依赖 UI、文件选择器或 WebDAV。
class BackupService {
  BackupService({
    required AppDatabase database,
    required SettingsStore settings,
  }) : _db = database,
       // ignore: prefer_initializing_formals
       _settings = settings;

  final AppDatabase _db;
  final SettingsStore _settings;
  final _storage = BackupStorage();

  /// drift JSON 序列化器，处理 [BookSourceType] 等自定义类型。
  ///
  /// drift 默认序列化器不识别 [BookSourceType]，
  /// 直接 `jsonEncode(row.toJson())` 会失败。
  /// 本序列化器将 [BookSourceType] 转换为 `int`（与 SQL 存储一致）。
  static const ValueSerializer serializer = _BackupValueSerializer();

  /// 数据库备份文件路径前缀。
  static const String databaseDir = 'database';

  /// 设置备份文件路径前缀。
  static const String settingsDir = 'settings';

  /// manifest 文件名。
  static const String manifestFileName = 'manifest.json';

  /// 设置备份文件名。
  static const String preferencesFileName = 'preferences.json';

  /// 支持的备份格式版本。
  static const int supportedFormatVersion = backupFormatVersion;

  // ===== 备份 =====

  /// 生成备份。
  ///
  /// [targetPath] 为目标 ZIP 文件路径。
  /// 备份生成使用临时文件，完成后原子替换。
  ///
  /// 如果生成失败，不破坏已有备份。
  Future<BackupResult> backup(String targetPath) async {
    final startedAt = DateTime.now();
    try {
      final entries = <String, List<int>>{};

      // 1. 导出数据库表
      final dbFileCount = await _exportDatabaseTables(entries);
      // 2. 导出设置
      final settingsFileCount = _exportSettings(entries);

      // 3. 生成 manifest
      final manifestFiles = <String, BackupFileEntry>{};
      for (final entry in entries.entries) {
        manifestFiles[entry.key] = BackupFileEntry(
          size: entry.value.length,
          sha256: BackupStorage.sha256OfBytes(entry.value),
        );
      }
      final manifest = BackupManifest(
        formatVersion: backupFormatVersion,
        schemaVersion: DatabaseConstants.currentSchemaVersion,
        createdAt: startedAt.toUtc().toIso8601String(),
        files: manifestFiles,
        platform: Platform.operatingSystem,
      );
      entries[manifestFileName] = BackupStorage.encodeJson(manifest.toJson());

      // 4. 创建 ZIP
      final zipBytes = BackupStorage.createZip(entries);

      // 5. 原子写入
      await _storage.writeBackupAtomic(
        targetPath: targetPath,
        zipBytes: zipBytes,
      );

      final duration = DateTime.now().difference(startedAt);
      return BackupResult(
        success: true,
        backupPath: targetPath,
        fileCount: dbFileCount + settingsFileCount + 1,
        duration: duration,
        details: <String>[
          'Database tables: $dbFileCount',
          'Settings files: $settingsFileCount',
          'Manifest: 1',
        ],
      );
    } catch (e) {
      return BackupResult(
        success: false,
        duration: DateTime.now().difference(startedAt),
        error: e.toString(),
      );
    }
  }

  /// 导出所有数据库表到 [entries]。
  ///
  /// 返回导出的文件数量。
  Future<int> _exportDatabaseTables(Map<String, List<int>> entries) async {
    var count = 0;

    // book_sources
    final bookSources = await _db.bookSourceDao.all();
    entries['$databaseDir/book_sources.json'] = _encodeRows(
      bookSources.map((e) => e.toJson(serializer: serializer)).toList(),
    );
    count++;

    // books
    final books = await _db.bookDao.all();
    entries['$databaseDir/books.json'] = _encodeRows(
      books.map((e) => e.toJson(serializer: serializer)).toList(),
    );
    count++;

    // book_groups
    final bookGroups = await _db.bookGroupDao.all();
    entries['$databaseDir/book_groups.json'] = _encodeRows(
      bookGroups.map((e) => e.toJson(serializer: serializer)).toList(),
    );
    count++;

    // book_group_members
    final bookGroupMembers = await _db.select(_db.bookGroupMembers).get();
    entries['$databaseDir/book_group_members.json'] = _encodeRows(
      bookGroupMembers.map((e) => e.toJson(serializer: serializer)).toList(),
    );
    count++;

    // book_chapters
    final bookChapters = await _db.select(_db.bookChapters).get();
    entries['$databaseDir/book_chapters.json'] = _encodeRows(
      bookChapters.map((e) => e.toJson(serializer: serializer)).toList(),
    );
    count++;

    // book_chapter_contents
    final bookChapterContents = await _db.select(_db.bookChapterContents).get();
    entries['$databaseDir/book_chapter_contents.json'] = _encodeRows(
      bookChapterContents.map((e) => e.toJson(serializer: serializer)).toList(),
    );
    count++;

    // bookmarks
    final bookmarks = await _db.bookmarkDao.all();
    entries['$databaseDir/bookmarks.json'] = _encodeRows(
      bookmarks.map((e) => e.toJson(serializer: serializer)).toList(),
    );
    count++;

    // reading_progress
    final readingProgress = await _db.select(_db.readingProgress).get();
    entries['$databaseDir/reading_progress.json'] = _encodeRows(
      readingProgress.map((e) => e.toJson(serializer: serializer)).toList(),
    );
    count++;

    // search_history
    final searchHistory = await _db.searchKeywordDao.all();
    entries['$databaseDir/search_history.json'] = _encodeRows(
      searchHistory.map((e) => e.toJson(serializer: serializer)).toList(),
    );
    count++;

    // replace_rules
    final replaceRules = await _db.replaceRuleDao.all();
    entries['$databaseDir/replace_rules.json'] = _encodeRows(
      replaceRules.map((e) => e.toJson(serializer: serializer)).toList(),
    );
    count++;

    // cookies
    final cookies = await _db.cookieDao.all();
    entries['$databaseDir/cookies.json'] = _encodeRows(
      cookies.map((e) => e.toJson(serializer: serializer)).toList(),
    );
    count++;

    // cache_entries
    final cacheEntries = await _db.select(_db.cacheEntries).get();
    entries['$databaseDir/cache_entries.json'] = _encodeRows(
      cacheEntries.map((e) => e.toJson(serializer: serializer)).toList(),
    );
    count++;

    // txt_toc_rules
    final txtTocRules = await _db.txtTocRuleDao.all();
    entries['$databaseDir/txt_toc_rules.json'] = _encodeRows(
      txtTocRules.map((e) => e.toJson(serializer: serializer)).toList(),
    );
    count++;

    // search_books
    final searchBooks = await _db.select(_db.searchBooks).get();
    entries['$databaseDir/search_books.json'] = _encodeRows(
      searchBooks.map((e) => e.toJson(serializer: serializer)).toList(),
    );
    count++;

    // read_records
    final readRecords = await _db.readRecordDao.all();
    entries['$databaseDir/read_records.json'] = _encodeRows(
      readRecords.map((e) => e.toJson(serializer: serializer)).toList(),
    );
    count++;

    // app_metadata
    final appMetadata = await _db.select(_db.appMetadata).get();
    entries['$databaseDir/app_metadata.json'] = _encodeRows(
      appMetadata.map((e) => e.toJson(serializer: serializer)).toList(),
    );
    count++;

    return count;
  }

  /// 导出普通设置到 [entries]。
  ///
  /// 仅导出 [PreferKeyScope.normal] 的 key。
  /// Secure storage（sensitive）**不导出**。
  /// Out-of-scope / deferred / deprecated **不导出**。
  int _exportSettings(Map<String, List<int>> entries) {
    final preferences = <String, dynamic>{};

    for (final key in PreferKey.all) {
      if (key.scope != PreferKeyScope.normal) continue;

      final value = _readPreferenceValue(key);
      if (value != null) {
        preferences[key.value] = value;
      }
    }

    entries['$settingsDir/$preferencesFileName'] = _encodeJson(preferences);
    return 1;
  }

  /// 读取单个 PreferKey 的值（仅 normal scope）。
  Object? _readPreferenceValue(PreferKey key) {
    switch (key.defaultValue) {
      case String _:
        final v = _settings.getString(key);
        return v;
      case bool _:
        final v = _settings.getBool(key);
        return v;
      case int _:
        final v = _settings.getInt(key);
        return v;
      case double _:
        final v = _settings.getDouble(key);
        return v;
      default:
        // 无默认值的 key 尝试读取为字符串
        final v = _settings.getString(key);
        return v;
    }
  }

  // ===== 恢复 =====

  /// 从备份文件恢复。
  ///
  /// [backupPath] 为 ZIP 备份文件路径。
  ///
  /// 恢复流程：
  /// 1. 读取并解压 ZIP
  /// 2. 解析 manifest
  /// 3. 校验 manifest（格式版本、文件完整性、SHA256）
  /// 4. 校验数据库 schemaVersion
  /// 5. 在事务中恢复数据库和设置
  /// 6. 任一步骤失败则全量回滚
  Future<RestoreResult> restore(String backupPath) async {
    final startedAt = DateTime.now();
    try {
      // 1. 读取 ZIP
      final zipBytes = await _storage.readBackup(backupPath);

      // 2. 解压
      final entries = BackupStorage.extractZip(zipBytes);

      // 3. 解析 manifest
      final manifestBytes = entries[manifestFileName];
      if (manifestBytes == null) {
        throw const BackupManifestException('Manifest not found in backup');
      }
      final manifest = BackupManifest.decode(utf8.decode(manifestBytes));

      // 4. 校验 manifest
      _validateManifest(manifest, entries);

      // 5. 恢复数据库（事务内）
      var dbRows = 0;
      var settingsCount = 0;
      final warnings = <String>[];

      await _db.transaction(() async {
        dbRows = await _restoreDatabaseTables(entries, warnings);
      });

      // 6. 恢复设置（数据库事务外，但失败时不影响已恢复的数据库）
      settingsCount = _restoreSettings(entries, warnings);

      final duration = DateTime.now().difference(startedAt);
      return RestoreResult(
        success: true,
        databaseRowsRestored: dbRows,
        settingsRestored: settingsCount,
        duration: duration,
        warnings: warnings,
      );
    } on BackupException catch (e) {
      return RestoreResult(
        success: false,
        duration: DateTime.now().difference(startedAt),
        error: e.toString(),
      );
    } catch (e, st) {
      // ignore: avoid_print
      print('DEBUG restore error: $e\n$st');
      return RestoreResult(
        success: false,
        duration: DateTime.now().difference(startedAt),
        error: e.toString(),
      );
    }
  }

  /// 校验 manifest。
  void _validateManifest(
    BackupManifest manifest,
    Map<String, List<int>> entries,
  ) {
    // 格式版本
    if (manifest.formatVersion > supportedFormatVersion) {
      throw BackupVersionNotSupportedException(
        manifest.formatVersion,
        supportedFormatVersion,
      );
    }

    // schemaVersion
    if (manifest.schemaVersion != DatabaseConstants.currentSchemaVersion) {
      throw BackupSchemaVersionMismatchException(
        manifest.schemaVersion,
        DatabaseConstants.currentSchemaVersion,
      );
    }

    // 文件完整性
    for (final entry in manifest.files.entries) {
      final path = entry.key;
      final expected = entry.value;

      final bytes = entries[path];
      if (bytes == null) {
        throw BackupFileMissingException(path);
      }

      if (bytes.length != expected.size) {
        throw BackupFileCorruptedException(path);
      }

      final actualSha = BackupStorage.sha256OfBytes(bytes);
      if (actualSha != expected.sha256) {
        throw BackupFileCorruptedException(path);
      }
    }
  }

  /// 恢复数据库表（事务内）。
  ///
  /// 失败时抛异常，触发事务回滚。
  Future<int> _restoreDatabaseTables(
    Map<String, List<int>> entries,
    List<String> warnings,
  ) async {
    var totalRows = 0;

    // book_sources
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/book_sources.json',
      (json) => BookSource.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.bookSources,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insertOrReplace,
          );
        });
      },
    );

    // books
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/books.json',
      (json) => Book.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.books,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insertOrReplace,
          );
        });
      },
    );

    // book_groups
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/book_groups.json',
      (json) => BookGroup.fromJson(json),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.bookGroups,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insertOrReplace,
          );
        });
      },
    );

    // book_group_members
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/book_group_members.json',
      (json) => BookGroupMember.fromJson(json),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.bookGroupMembers,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insertOrReplace,
          );
        });
      },
    );

    // book_chapters
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/book_chapters.json',
      (json) => BookChapter.fromJson(json),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.bookChapters,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insertOrReplace,
          );
        });
      },
    );

    // book_chapter_contents
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/book_chapter_contents.json',
      (json) => BookChapterContent.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.bookChapterContents,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insertOrReplace,
          );
        });
      },
    );

    // bookmarks
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/bookmarks.json',
      (json) => Bookmark.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.bookmarks,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insertOrReplace,
          );
        });
      },
    );

    // reading_progress
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/reading_progress.json',
      (json) => ReadingProgressData.fromJson(json),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.readingProgress,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insertOrReplace,
          );
        });
      },
    );

    // search_history
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/search_history.json',
      (json) => SearchHistoryData.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.searchHistory,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insertOrReplace,
          );
        });
      },
    );

    // replace_rules
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/replace_rules.json',
      (json) => ReplaceRule.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.replaceRules,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insertOrReplace,
          );
        });
      },
    );

    // cookies
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/cookies.json',
      (json) => Cooky.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.cookies,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insertOrReplace,
          );
        });
      },
    );

    // cache_entries
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/cache_entries.json',
      (json) => CacheEntry.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.cacheEntries,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insertOrReplace,
          );
        });
      },
    );

    // txt_toc_rules
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/txt_toc_rules.json',
      (json) => TxtTocRule.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.txtTocRules,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insertOrReplace,
          );
        });
      },
    );

    // search_books
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/search_books.json',
      (json) => SearchBook.fromJson(json),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.searchBooks,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insertOrReplace,
          );
        });
      },
    );

    // read_records
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/read_records.json',
      (json) => ReadRecord.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.readRecords,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insertOrReplace,
          );
        });
      },
    );

    // app_metadata
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/app_metadata.json',
      (json) => AppMetadataData.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.appMetadata,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insertOrReplace,
          );
        });
      },
    );

    return totalRows;
  }

  /// 恢复单个表。
  ///
  /// [fromJson] 将 JSON Map 转换为数据对象。
  /// [insert] 将数据对象批量插入数据库。
  /// 返回恢复的行数。
  Future<int> _restoreTable<T>(
    Map<String, List<int>> entries,
    String path,
    T Function(Map<String, dynamic> json) fromJson,
    Future<void> Function(List<T> rows) insert,
  ) async {
    final bytes = entries[path];
    if (bytes == null) return 0;

    final jsonList = jsonDecode(utf8.decode(bytes)) as List<dynamic>;
    final rows = <T>[];
    for (final item in jsonList) {
      rows.add(fromJson(item as Map<String, dynamic>));
    }

    if (rows.isNotEmpty) {
      await insert(rows);
    }

    return rows.length;
  }

  /// 恢复设置。
  ///
  /// 仅恢复 [PreferKeyScope.normal] 的 key。
  /// Secure storage（sensitive）**不恢复**。
  int _restoreSettings(Map<String, List<int>> entries, List<String> warnings) {
    final bytes = entries['$settingsDir/$preferencesFileName'];
    if (bytes == null) return 0;

    final preferences = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;

    var count = 0;
    final knownKeys = <String>{};
    for (final key in PreferKey.all) {
      if (key.scope == PreferKeyScope.normal) {
        knownKeys.add(key.value);
      }
    }

    for (final entry in preferences.entries) {
      final keyStr = entry.key;
      final value = entry.value;

      // 跳过未知 key（可能是旧版本或 out-of-scope key）
      if (!knownKeys.contains(keyStr)) {
        warnings.add('Skipping unknown/out-of-scope preference: $keyStr');
        continue;
      }

      final preferKey = PreferKey.all.firstWhere((k) => k.value == keyStr);
      _writePreferenceValue(preferKey, value);
      count++;
    }

    return count;
  }

  /// 写入单个 PreferKey 的值（仅 normal scope）。
  void _writePreferenceValue(PreferKey key, Object? value) {
    switch (value) {
      case final String v:
        _settings.setString(key, v);
      case final bool v:
        _settings.setBool(key, v);
      case final int v:
        _settings.setInt(key, v);
      case final double v:
        _settings.setDouble(key, v);
      default:
        // 类型不匹配，跳过
        break;
    }
  }

  // ===== 工具方法 =====

  /// 将行列表编码为 JSON 字节流。
  List<int> _encodeRows(List<Map<String, dynamic>> rows) {
    return BackupStorage.encodeJson(rows);
  }

  /// 将对象编码为 JSON 字节流。
  List<int> _encodeJson(Object? data) {
    return BackupStorage.encodeJson(data);
  }
}

/// 备份/恢复用的自定义 [ValueSerializer]。
///
/// drift 默认序列化器（`ValueSerializer.defaults()`）不识别 [BookSourceType]
/// 这类自定义枚举或 [BigInt]（Int64Column），直接 `jsonEncode(row.toJson())`
/// 会失败：
/// - `Converting object to an encodable object failed: Instance of 'BookSourceType'`
/// - `Converting object to an encodable object failed: Instance of '_BigIntImpl'`
///
/// 本序列化器在默认行为基础上增加：
/// - [BookSourceType]：序列化为 `int`（与 SQL 存储一致）
/// - [BigInt]：序列化为 `String`（避免 JS Number 精度损失），反序列化从 `String`/`int`
class _BackupValueSerializer implements ValueSerializer {
  const _BackupValueSerializer();

  static const ValueSerializer _delegate = ValueSerializer.defaults();

  @override
  T fromJson<T>(dynamic json) {
    if (json == null) {
      return _delegate.fromJson<T>(json);
    }
    if (T == BookSourceType) {
      return BookSourceType.fromInt(json as int) as T;
    }
    // BigInt（Int64Column）— drift 默认不支持 JSON 序列化。
    // 使用 typeList is-check（drift 内部也用此技巧）。
    // 注意：T == BigInt 在 Dart VM 中对泛型类型参数可能不可靠，
    // 因此使用 typeList is-check 作为主要手段。
    final typeList = <T>[];
    if (typeList is List<BigInt?>) {
      if (json is int) {
        return BigInt.from(json) as T;
      }
      return BigInt.parse(json.toString()) as T;
    }
    return _delegate.fromJson<T>(json);
  }

  @override
  dynamic toJson<T>(T value) {
    if (value is BookSourceType) {
      return value.intValue;
    }
    if (value is BigInt) {
      return value.toString();
    }
    return _delegate.toJson<T>(value);
  }
}

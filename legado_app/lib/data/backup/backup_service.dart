/// 备份恢复服务（C11）。
///
/// 提供应用数据的备份与恢复功能。
///
/// ## 备份格式
/// ZIP 归档，包含：
/// - `manifest.json`：元数据（格式版本、schemaVersion、文件清单、SHA256）
/// - `database/*.ndjson`：各数据库表的流式 NDJSON 导出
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

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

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
typedef BackupOperationHook = Future<void> Function(String phase);

class BackupService {
  factory BackupService({
    required AppDatabase database,
    required SettingsStore settings,
    BackupStorage? storage,
    BackupOperationHook? operationHook,
  }) {
    return BackupService._(
      db: database,
      settings: settings,
      storage: storage ?? BackupStorage(),
      operationHook: operationHook,
    );
  }

  BackupService._({
    required this._db,
    required this._settings,
    required this._storage,
    required this._operationHook,
  });

  final AppDatabase _db;
  final SettingsStore _settings;
  final BackupStorage _storage;
  final BackupOperationHook? _operationHook;
  Future<void> _operationTail = Future<void>.value();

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

  static const int exportPageRows = 32;
  static const int chapterContentPageRows = 1;
  static const int restoreBatchRows = 64;
  static const int maxManifestBytes = 1024 * 1024;
  static const int maxSettingsBytes = 1024 * 1024;

  static const Set<String> requiredDataFiles = <String>{
    'database/book_sources.ndjson',
    'database/books.ndjson',
    'database/book_groups.ndjson',
    'database/book_group_members.ndjson',
    'database/book_chapters.ndjson',
    'database/book_chapter_contents.ndjson',
    'database/bookmarks.ndjson',
    'database/reading_progress.ndjson',
    'database/search_history.ndjson',
    'database/replace_rules.ndjson',
    'database/cookies.ndjson',
    'database/cache_entries.ndjson',
    'database/txt_toc_rules.ndjson',
    'database/search_books.ndjson',
    'database/read_records.ndjson',
    'database/app_metadata.ndjson',
    'settings/preferences.json',
  };

  /// 支持的备份格式版本。
  static const int supportedFormatVersion = backupFormatVersion;

  // ===== 备份 =====

  /// 生成备份。
  ///
  /// [targetPath] 为目标 ZIP 文件路径。
  /// 备份生成使用临时文件，完成后原子替换。
  ///
  /// 如果生成失败，不破坏已有备份。
  Future<BackupResult> backup(String targetPath) =>
      _runExclusive(() => _backup(targetPath));

  Future<BackupResult> _backup(String targetPath) async {
    final startedAt = DateTime.now();
    Directory? staging;
    try {
      staging = await _storage.createTemporaryDirectory('legado_backup_');
      final activeStaging = staging;
      final entries = <String, File>{};

      var dbFileCount = 0;
      var settingsFileCount = 0;
      // SQLite establishes one point-in-time snapshot at the first read.
      // Settings are captured at the end of that same transaction.
      await _db.transaction(() async {
        dbFileCount = await _exportDatabaseTables(activeStaging, entries);
        settingsFileCount = await _exportSettings(activeStaging, entries);
      });

      // 3. 生成 manifest
      final manifestFiles = <String, BackupFileEntry>{};
      for (final entry in entries.entries) {
        manifestFiles[entry.key] = BackupFileEntry(
          size: await entry.value.length(),
          sha256: await BackupStorage.sha256OfFile(entry.value),
        );
      }
      final manifest = BackupManifest(
        formatVersion: backupFormatVersion,
        schemaVersion: DatabaseConstants.currentSchemaVersion,
        createdAt: startedAt.toUtc().toIso8601String(),
        files: manifestFiles,
        platform: Platform.operatingSystem,
      );
      final manifestFile = File('${staging.path}/manifest.json');
      await manifestFile.writeAsString(manifest.encode(), flush: true);
      entries[manifestFileName] = manifestFile;

      // 4. 创建 ZIP
      await _storage.writeStagedBackupAtomic(
        targetPath: targetPath,
        entries: entries,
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
    } finally {
      if (staging != null && await staging.exists()) {
        await staging.delete(recursive: true);
      }
    }
  }

  /// 导出所有数据库表到 [entries]。
  ///
  /// 返回导出的文件数量。
  Future<int> _exportDatabaseTables(
    Directory staging,
    Map<String, File> entries,
  ) async {
    var fileIndex = 0;
    Future<void> export<T>(
      String path,
      Future<List<T>> Function(int limit, int offset) load,
      Map<String, dynamic> Function(T row) encode, {
      int pageRows = exportPageRows,
    }) async {
      final file = File('${staging.path}/table_${fileIndex++}.ndjson');
      await _exportPagedNdjson(file, path, load, encode, pageRows: pageRows);
      entries[path] = file;
    }

    await export(
      '$databaseDir/book_sources.ndjson',
      (limit, offset) =>
          (_db.select(_db.bookSources)
                ..orderBy([(table) => OrderingTerm.asc(table.id)])
                ..limit(limit, offset: offset))
              .get(),
      (row) => row.toJson(serializer: serializer),
    );
    await _operationHook?.call('backupAfterBookSources');
    await export(
      '$databaseDir/books.ndjson',
      (limit, offset) =>
          (_db.select(_db.books)
                ..orderBy([(table) => OrderingTerm.asc(table.bookUrl)])
                ..limit(limit, offset: offset))
              .get(),
      (row) => row.toJson(serializer: serializer),
    );
    await export(
      '$databaseDir/book_groups.ndjson',
      (limit, offset) =>
          (_db.select(_db.bookGroups)
                ..orderBy([(table) => OrderingTerm.asc(table.id)])
                ..limit(limit, offset: offset))
              .get(),
      (row) => row.toJson(),
    );
    await export(
      '$databaseDir/book_group_members.ndjson',
      (limit, offset) =>
          (_db.select(_db.bookGroupMembers)
                ..orderBy([
                  (table) => OrderingTerm.asc(table.bookUrl),
                  (table) => OrderingTerm.asc(table.groupId),
                ])
                ..limit(limit, offset: offset))
              .get(),
      (row) => row.toJson(),
    );
    await export(
      '$databaseDir/book_chapters.ndjson',
      (limit, offset) =>
          (_db.select(_db.bookChapters)
                ..orderBy([(table) => OrderingTerm.asc(table.id)])
                ..limit(limit, offset: offset))
              .get(),
      (row) => row.toJson(),
    );
    await export(
      '$databaseDir/book_chapter_contents.ndjson',
      (limit, offset) =>
          (_db.select(_db.bookChapterContents)
                ..orderBy([(table) => OrderingTerm.asc(table.id)])
                ..limit(limit, offset: offset))
              .get(),
      (row) => row.toJson(serializer: serializer),
      pageRows: chapterContentPageRows,
    );
    await export(
      '$databaseDir/bookmarks.ndjson',
      (limit, offset) =>
          (_db.select(_db.bookmarks)
                ..orderBy([(table) => OrderingTerm.asc(table.id)])
                ..limit(limit, offset: offset))
              .get(),
      (row) => row.toJson(serializer: serializer),
    );
    await export(
      '$databaseDir/reading_progress.ndjson',
      (limit, offset) =>
          (_db.select(_db.readingProgress)
                ..orderBy([(table) => OrderingTerm.asc(table.bookUrl)])
                ..limit(limit, offset: offset))
              .get(),
      (row) => row.toJson(),
    );
    await export(
      '$databaseDir/search_history.ndjson',
      (limit, offset) =>
          (_db.select(_db.searchHistory)
                ..orderBy([(table) => OrderingTerm.asc(table.keyword)])
                ..limit(limit, offset: offset))
              .get(),
      (row) => row.toJson(serializer: serializer),
    );
    await export(
      '$databaseDir/replace_rules.ndjson',
      (limit, offset) =>
          (_db.select(_db.replaceRules)
                ..orderBy([(table) => OrderingTerm.asc(table.id)])
                ..limit(limit, offset: offset))
              .get(),
      (row) => row.toJson(serializer: serializer),
    );
    await export(
      '$databaseDir/cookies.ndjson',
      (limit, offset) =>
          (_db.select(_db.cookies)
                ..orderBy([(table) => OrderingTerm.asc(table.url)])
                ..limit(limit, offset: offset))
              .get(),
      (row) => row.toJson(serializer: serializer),
    );
    await export(
      '$databaseDir/cache_entries.ndjson',
      (limit, offset) =>
          (_db.select(_db.cacheEntries)
                ..orderBy([(table) => OrderingTerm.asc(table.key)])
                ..limit(limit, offset: offset))
              .get(),
      (row) => row.toJson(serializer: serializer),
    );
    await export(
      '$databaseDir/txt_toc_rules.ndjson',
      (limit, offset) =>
          (_db.select(_db.txtTocRules)
                ..orderBy([(table) => OrderingTerm.asc(table.id)])
                ..limit(limit, offset: offset))
              .get(),
      (row) => row.toJson(serializer: serializer),
    );
    await export(
      '$databaseDir/search_books.ndjson',
      (limit, offset) =>
          (_db.select(_db.searchBooks)
                ..orderBy([(table) => OrderingTerm.asc(table.bookUrl)])
                ..limit(limit, offset: offset))
              .get(),
      (row) => row.toJson(),
    );
    await export(
      '$databaseDir/read_records.ndjson',
      (limit, offset) =>
          (_db.select(_db.readRecords)
                ..orderBy([
                  (table) => OrderingTerm.asc(table.deviceId),
                  (table) => OrderingTerm.asc(table.bookName),
                ])
                ..limit(limit, offset: offset))
              .get(),
      (row) => row.toJson(serializer: serializer),
    );
    await export(
      '$databaseDir/app_metadata.ndjson',
      (limit, offset) =>
          (_db.select(_db.appMetadata)
                ..orderBy([(table) => OrderingTerm.asc(table.key)])
                ..limit(limit, offset: offset))
              .get(),
      (row) => row.toJson(serializer: serializer),
    );
    return 16;
  }

  Future<void> _exportPagedNdjson<T>(
    File file,
    String archivePath,
    Future<List<T>> Function(int limit, int offset) load,
    Map<String, dynamic> Function(T row) encode, {
    required int pageRows,
  }) async {
    final sink = file.openWrite();
    var offset = 0;
    var entryBytes = 0;
    try {
      while (true) {
        final rows = await load(pageRows, offset);
        if (rows.isEmpty) break;
        var pageBytes = 0;
        for (final row in rows) {
          final bytes = utf8.encode('${jsonEncode(encode(row))}\n');
          if (bytes.length > BackupStorage.maxNdjsonRowBytes) {
            throw BackupFailedException(
              'Backup row exceeds limit: $archivePath',
            );
          }
          pageBytes += bytes.length;
          if (pageBytes > BackupStorage.maxWorkingMemoryBytes) {
            throw BackupFailedException(
              'Backup page exceeds memory budget: $archivePath',
            );
          }
          entryBytes += bytes.length;
          if (entryBytes > _storage.entryLimitBytes) {
            throw BackupFailedException(
              'Backup entry exceeds limit: $archivePath',
            );
          }
          sink.add(bytes);
        }
        await sink.flush();
        await _operationHook?.call(
          'backupPage:$archivePath:${rows.length}:$pageBytes',
        );
        offset += rows.length;
        if (rows.length < pageRows) break;
      }
    } finally {
      await sink.close();
    }
  }

  /// 导出普通设置到 [entries]。
  ///
  /// 仅导出 [PreferKeyScope.normal] 的 key。
  /// Secure storage（sensitive）**不导出**。
  /// Out-of-scope / deferred / deprecated **不导出**。
  Future<int> _exportSettings(
    Directory staging,
    Map<String, File> entries,
  ) async {
    final preferences = <String, dynamic>{};

    for (final key in PreferKey.all) {
      if (key.scope != PreferKeyScope.normal) continue;

      final value = _readPreferenceValue(key);
      if (_settings.contains(key) && value == null) {
        throw BackupFailedException(
          'Invalid stored preference type: ${key.value}',
        );
      }
      if (value != null) {
        preferences[key.value] = value;
      }
    }

    final file = File('${staging.path}/preferences.json');
    await file.writeAsString(jsonEncode(preferences), flush: true);
    entries['$settingsDir/$preferencesFileName'] = file;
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
  Future<RestoreResult> restore(String backupPath) =>
      _runExclusive(() => _restore(backupPath));

  Future<RestoreResult> _restore(String backupPath) async {
    final startedAt = DateTime.now();
    var settingsMutated = false;
    Map<PreferKey, _PreferenceSnapshot>? settingsBefore;
    StagedBackup? staged;
    try {
      staged = await _storage.stageBackup(backupPath);
      final manifestEntry = staged.files[manifestFileName];
      if (manifestEntry == null) {
        throw const BackupManifestException('Manifest not found in backup');
      }
      if (manifestEntry.size > maxManifestBytes) {
        throw const BackupManifestException('Manifest exceeds size limit');
      }

      final BackupManifest manifest;
      try {
        manifest = BackupManifest.decode(
          await manifestEntry.file.readAsString(),
        );
      } catch (error) {
        throw BackupManifestException('Manifest is invalid', cause: error);
      }
      _validateManifest(manifest, staged.files);

      final warnings = <String>[];
      final restoredSettings = await _parseSettings(staged.files, warnings);
      settingsBefore = _captureSettings();
      var dbRows = 0;
      var settingsCount = 0;

      try {
        await _db.transaction(() async {
          dbRows = await _restoreDatabaseTables(staged!.files, warnings);
          settingsMutated = true;
          settingsCount = await _applySettings(restoredSettings);
          await _settings.reload();
          await _operationHook?.call('beforeDatabaseCommit');
        });
      } catch (error) {
        if (settingsMutated) {
          try {
            await _restoreSettingsSnapshot(settingsBefore);
            await _settings.reload();
          } catch (rollbackError) {
            throw RestoreRollbackException(
              cause: error,
              rollbackCause: rollbackError,
            );
          }
        }
        throw RestoreFailedException(
          'Restore transaction failed',
          cause: error,
        );
      }

      return RestoreResult(
        success: true,
        databaseRowsRestored: dbRows,
        settingsRestored: settingsCount,
        duration: DateTime.now().difference(startedAt),
        warnings: warnings,
      );
    } on BackupException catch (error) {
      return RestoreResult(
        success: false,
        duration: DateTime.now().difference(startedAt),
        error: error.toString(),
      );
    } catch (error) {
      return RestoreResult(
        success: false,
        duration: DateTime.now().difference(startedAt),
        error: RestoreFailedException(
          'Restore validation failed',
          cause: error,
        ).toString(),
      );
    } finally {
      await staged?.dispose();
    }
  }

  /// 校验 manifest。
  void _validateManifest(
    BackupManifest manifest,
    Map<String, StagedBackupFile> entries,
  ) {
    if (manifest.formatVersion != supportedFormatVersion) {
      throw BackupVersionNotSupportedException(
        manifest.formatVersion,
        supportedFormatVersion,
      );
    }
    if (manifest.schemaVersion != DatabaseConstants.currentSchemaVersion) {
      throw BackupSchemaVersionMismatchException(
        manifest.schemaVersion,
        DatabaseConstants.currentSchemaVersion,
      );
    }

    final manifestPaths = manifest.files.keys.toSet();
    if (manifestPaths.length != requiredDataFiles.length ||
        !manifestPaths.containsAll(requiredDataFiles)) {
      throw const BackupManifestException(
        'Manifest file set does not match format version 2',
      );
    }
    final expectedArchivePaths = <String>{
      manifestFileName,
      ...requiredDataFiles,
    };
    if (entries.keys.length != expectedArchivePaths.length ||
        !entries.keys.toSet().containsAll(expectedArchivePaths)) {
      throw const BackupManifestException(
        'Archive contains missing or undeclared files',
      );
    }

    for (final entry in manifest.files.entries) {
      final staged = entries[entry.key];
      if (staged == null) throw BackupFileMissingException(entry.key);
      if (staged.size != entry.value.size ||
          staged.sha256 != entry.value.sha256) {
        throw BackupFileCorruptedException(entry.key);
      }
    }
  }

  /// 恢复数据库表（事务内）。
  ///
  /// 失败时抛异常，触发事务回滚。
  Future<int> _restoreDatabaseTables(
    Map<String, StagedBackupFile> entries,
    List<String> warnings,
  ) async {
    var totalRows = 0;
    await _clearDatabaseTables();

    // book_sources
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/book_sources.ndjson',
      (json) => BookSource.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.bookSources,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insert,
          );
        });
      },
    );

    // books
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/books.ndjson',
      (json) => Book.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.books,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insert,
          );
        });
      },
    );

    // book_groups
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/book_groups.ndjson',
      (json) => BookGroup.fromJson(json),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.bookGroups,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insert,
          );
        });
      },
    );

    // book_group_members
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/book_group_members.ndjson',
      (json) => BookGroupMember.fromJson(json),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.bookGroupMembers,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insert,
          );
        });
      },
    );

    // book_chapters
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/book_chapters.ndjson',
      (json) => BookChapter.fromJson(json),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.bookChapters,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insert,
          );
        });
      },
    );

    // book_chapter_contents
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/book_chapter_contents.ndjson',
      (json) => BookChapterContent.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.bookChapterContents,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insert,
          );
        });
      },
    );

    // bookmarks
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/bookmarks.ndjson',
      (json) => Bookmark.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.bookmarks,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insert,
          );
        });
      },
    );

    // reading_progress
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/reading_progress.ndjson',
      (json) => ReadingProgressData.fromJson(json),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.readingProgress,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insert,
          );
        });
      },
    );

    // search_history
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/search_history.ndjson',
      (json) => SearchHistoryData.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.searchHistory,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insert,
          );
        });
      },
    );

    // replace_rules
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/replace_rules.ndjson',
      (json) => ReplaceRule.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.replaceRules,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insert,
          );
        });
      },
    );

    // cookies
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/cookies.ndjson',
      (json) => Cooky.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.cookies,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insert,
          );
        });
      },
    );

    // cache_entries
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/cache_entries.ndjson',
      (json) => CacheEntry.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.cacheEntries,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insert,
          );
        });
      },
    );

    // txt_toc_rules
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/txt_toc_rules.ndjson',
      (json) => TxtTocRule.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.txtTocRules,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insert,
          );
        });
      },
    );

    // search_books
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/search_books.ndjson',
      (json) => SearchBook.fromJson(json),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.searchBooks,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insert,
          );
        });
      },
    );

    // read_records
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/read_records.ndjson',
      (json) => ReadRecord.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.readRecords,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insert,
          );
        });
      },
    );

    // app_metadata
    totalRows += await _restoreTable(
      entries,
      '$databaseDir/app_metadata.ndjson',
      (json) => AppMetadataData.fromJson(json, serializer: serializer),
      (rows) async {
        await _db.batch((batch) {
          batch.insertAll(
            _db.appMetadata,
            rows.map((e) => e.toCompanion(true)),
            mode: InsertMode.insert,
          );
        });
      },
    );

    return totalRows;
  }

  /// Deletes every backed-up table in reverse foreign-key order.
  Future<void> _clearDatabaseTables() async {
    await _db.batch((batch) {
      batch.deleteAll(_db.bookGroupMembers);
      batch.deleteAll(_db.bookChapterContents);
      batch.deleteAll(_db.bookChapters);
      batch.deleteAll(_db.bookmarks);
      batch.deleteAll(_db.readingProgress);
      batch.deleteAll(_db.searchBooks);
      batch.deleteAll(_db.books);
      batch.deleteAll(_db.bookGroups);
      batch.deleteAll(_db.bookSources);
      batch.deleteAll(_db.searchHistory);
      batch.deleteAll(_db.replaceRules);
      batch.deleteAll(_db.cookies);
      batch.deleteAll(_db.cacheEntries);
      batch.deleteAll(_db.txtTocRules);
      batch.deleteAll(_db.readRecords);
      batch.deleteAll(_db.appMetadata);
    });
  }

  /// 恢复单个表。
  ///
  /// [fromJson] 将 JSON Map 转换为数据对象。
  /// [insert] 将数据对象批量插入数据库。
  /// 返回恢复的行数。
  Future<int> _restoreTable<T>(
    Map<String, StagedBackupFile> entries,
    String path,
    T Function(Map<String, dynamic> json) fromJson,
    Future<void> Function(List<T> rows) insert,
  ) async {
    final entry = entries[path];
    if (entry == null) return 0;

    final rows = <T>[];
    var batchBytes = 0;
    var totalRows = 0;
    Future<void> flush() async {
      if (rows.isEmpty) return;
      final count = rows.length;
      final bytes = batchBytes;
      await insert(List<T>.of(rows));
      totalRows += count;
      rows.clear();
      batchBytes = 0;
      await _operationHook?.call('restoreBatch:$path:$count:$bytes');
    }

    await for (final line in _boundedNdjsonLines(entry.file)) {
      if (line.text.trim().isEmpty) continue;
      if (rows.isNotEmpty &&
          (rows.length >= restoreBatchRows ||
              batchBytes + line.byteLength >
                  BackupStorage.maxRestoreBatchBytes)) {
        await flush();
      }
      final decoded = jsonDecode(line.text);
      if (decoded is! Map<String, dynamic>) {
        throw BackupManifestException('$path contains a non-object row');
      }
      rows.add(fromJson(decoded));
      batchBytes += line.byteLength;
    }
    await flush();
    return totalRows;
  }

  Stream<_NdjsonLine> _boundedNdjsonLines(File file) async* {
    var line = BytesBuilder(copy: false);
    var lineBytes = 0;
    await for (final chunk in file.openRead()) {
      var segmentStart = 0;
      for (var index = 0; index < chunk.length; index++) {
        if (chunk[index] != 0x0a) continue;
        if (index > segmentStart) {
          final segment = chunk.sublist(segmentStart, index);
          lineBytes += segment.length;
          if (lineBytes > BackupStorage.maxNdjsonRowBytes) {
            throw const BackupArchiveException('NDJSON row exceeds limit');
          }
          line.add(segment);
        }
        final bytes = line.takeBytes();
        final effective = bytes.isNotEmpty && bytes.last == 0x0d
            ? bytes.sublist(0, bytes.length - 1)
            : bytes;
        yield _NdjsonLine(utf8.decode(effective), lineBytes);
        line = BytesBuilder(copy: false);
        lineBytes = 0;
        segmentStart = index + 1;
      }
      if (segmentStart < chunk.length) {
        final segment = chunk.sublist(segmentStart);
        lineBytes += segment.length;
        if (lineBytes > BackupStorage.maxNdjsonRowBytes) {
          throw const BackupArchiveException('NDJSON row exceeds limit');
        }
        line.add(segment);
      }
    }
    if (lineBytes > 0) {
      final bytes = line.takeBytes();
      final effective = bytes.isNotEmpty && bytes.last == 0x0d
          ? bytes.sublist(0, bytes.length - 1)
          : bytes;
      yield _NdjsonLine(utf8.decode(effective), lineBytes);
    }
  }

  /// Parses and type-checks normal settings before any mutation.
  Future<Map<PreferKey, Object>> _parseSettings(
    Map<String, StagedBackupFile> entries,
    List<String> warnings,
  ) async {
    final entry = entries['$settingsDir/$preferencesFileName'];
    if (entry == null) {
      throw const BackupFileMissingException('settings/preferences.json');
    }
    if (entry.size > maxSettingsBytes) {
      throw const BackupManifestException('preferences.json exceeds limit');
    }
    final decoded = jsonDecode(await entry.file.readAsString());
    if (decoded is! Map<String, dynamic>) {
      throw const BackupManifestException('preferences.json must be an object');
    }

    final keysByName = <String, PreferKey>{
      for (final key in PreferKey.all) key.value: key,
    };
    final result = <PreferKey, Object>{};
    for (final entry in decoded.entries) {
      final key = keysByName[entry.key];
      if (key == null) {
        warnings.add('Skipping unknown preference key: ${entry.key}');
        continue;
      }
      if (key.scope != PreferKeyScope.normal) {
        throw BackupManifestException(
          'Non-normal preference is not allowed in backup: ${entry.key}',
        );
      }
      final value = _validatePreferenceValue(key, entry.value);
      result[key] = value;
    }
    return result;
  }

  Object _validatePreferenceValue(PreferKey key, Object? value) {
    final Object validated;
    switch (key.defaultValue) {
      case String _ when value is String:
        validated = value;
      case bool _ when value is bool:
        validated = value;
      case int _ when value is int:
        validated = value;
      case double _ when value is num:
        validated = value.toDouble();
      default:
        throw BackupManifestException(
          'Invalid preference type for ${key.value}',
        );
    }
    if (key == PreferKey.customHosts &&
        validated is String &&
        validated.isNotEmpty) {
      try {
        jsonDecode(validated);
      } catch (error) {
        throw BackupManifestException(
          'Invalid JSON preference: ${key.value}',
          cause: error,
        );
      }
    }
    return validated;
  }

  Map<PreferKey, _PreferenceSnapshot> _captureSettings() {
    final snapshot = <PreferKey, _PreferenceSnapshot>{};
    for (final key in PreferKey.all) {
      if (key.scope != PreferKeyScope.normal) continue;
      final present = _settings.contains(key);
      final value = present ? _readPreferenceValue(key) : null;
      if (present && value == null) {
        throw RestoreFailedException(
          'Existing preference has invalid type: ${key.value}',
        );
      }
      snapshot[key] = _PreferenceSnapshot(present: present, value: value);
    }
    return snapshot;
  }

  Future<int> _applySettings(Map<PreferKey, Object> values) async {
    for (final key in PreferKey.all) {
      if (key.scope == PreferKeyScope.normal && _settings.contains(key)) {
        await _settings.remove(key);
      }
    }
    for (final entry in values.entries) {
      await _writePreferenceValue(entry.key, entry.value);
    }
    return values.length;
  }

  Future<void> _restoreSettingsSnapshot(
    Map<PreferKey, _PreferenceSnapshot> snapshot,
  ) async {
    for (final key in PreferKey.all) {
      if (key.scope == PreferKeyScope.normal && _settings.contains(key)) {
        await _settings.remove(key);
      }
    }
    for (final entry in snapshot.entries) {
      if (entry.value.present) {
        await _writePreferenceValue(entry.key, entry.value.value!);
      }
    }
  }

  Future<void> _writePreferenceValue(PreferKey key, Object value) async {
    switch (value) {
      case final String stringValue:
        await _settings.setString(key, stringValue);
      case final bool boolValue:
        await _settings.setBool(key, boolValue);
      case final int intValue:
        await _settings.setInt(key, intValue);
      case final double doubleValue:
        await _settings.setDouble(key, doubleValue);
      default:
        throw BackupManifestException(
          'Unsupported preference type: ${key.value}',
        );
    }
  }

  Future<T> _runExclusive<T>(Future<T> Function() operation) async {
    final previous = _operationTail;
    final completed = Completer<void>();
    _operationTail = completed.future;
    await previous;
    try {
      return await operation();
    } finally {
      completed.complete();
    }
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

class _PreferenceSnapshot {
  const _PreferenceSnapshot({required this.present, required this.value});

  final bool present;
  final Object? value;
}

class _NdjsonLine {
  const _NdjsonLine(this.text, this.byteLength);

  final String text;
  final int byteLength;
}

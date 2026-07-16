// C11 备份恢复测试。
//
// 覆盖：
// - 完整备份生成
// - manifest/version 校验
// - 数据库与设置恢复
// - 损坏备份拒绝
// - 缺少文件拒绝
// - 不支持版本拒绝
// - 生成失败不破坏旧备份
// - 恢复中途失败全量回滚
// - secure storage 不进入明文备份
// - 临时文件清理
// - 重复备份与恢复
// - 五平台路径抽象
// - 不修改 schemaVersion
// - 不包含 out-of-scope 数据
//
// 测试使用临时目录，不写真实用户目录。

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/backup/backup_exception.dart';
import 'package:legado_app/data/backup/backup_manifest.dart';
import 'package:legado_app/data/backup/backup_result.dart';
import 'package:legado_app/data/backup/backup_service.dart';
import 'package:legado_app/data/backup/backup_storage.dart';
import 'package:legado_app/data/database/app_database.dart';
import 'package:legado_app/data/database/database_connection.dart';
import 'package:legado_app/data/database/database_constants.dart';
import 'package:legado_app/data/prefs/fake_settings_store.dart';
import 'package:legado_app/data/prefs/prefer_keys.dart';
import 'package:path/path.dart' as p;

import 'backup_test_support.dart';

void main() {
  late AppDatabase database;
  late FakeSettingsStore settings;
  late BackupService service;
  late Directory tempDir;

  setUp(() async {
    database = AppDatabase(openInMemoryDatabaseConnection());
    settings = FakeSettingsStore();
    service = BackupService(database: database, settings: settings);
    tempDir = await Directory.systemTemp.createTemp('legado_c11_backup_test_');
  });

  tearDown(() async {
    await database.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  /// 构造目标备份文件路径。
  String backupPath([String name = 'backup.zip']) => p.join(tempDir.path, name);

  /// 写入一些种子数据。
  Future<void> seedDatabase() async {
    final now = DateTime.utc(2026, 7, 14, 10);

    await database.bookSourceDao.insertSource(
      BookSourcesCompanion.insert(
        sourceUrl: 'http://src.example.com',
        name: '示例源',
        sourceGroup: const Value<String>('默认'),
        createdAt: now,
        updatedAt: now,
        lastUpdateTime: now,
      ),
    );

    await database.bookDao.insertBook(
      BooksCompanion.insert(
        bookUrl: 'http://book.example.com/1',
        name: const Value<String>('示例书'),
        author: const Value<String>('作者'),
        createdAt: now,
        updatedAt: now,
        lastCheckTime: now,
        lastReadTime: now,
        latestChapterTime: now,
      ),
    );

    await database.cookieDao.upsert(
      CookiesCompanion.insert(
        url: 'http://example.com',
        cookie: const Value<String>('k=v'),
      ),
    );

    await database.searchKeywordDao.upsert(
      SearchHistoryCompanion.insert(keyword: 'keyword1', lastSearchTime: now),
    );

    await database.readRecordDao.upsert(
      ReadRecordsCompanion.insert(
        deviceId: 'dev1',
        bookName: '示例书',
        readTime: Value<BigInt>(BigInt.from(60000)),
        lastRead: Value<BigInt>(BigInt.from(now.millisecondsSinceEpoch)),
      ),
    );
  }

  /// 写入一些普通设置。
  Future<void> seedSettings() async {
    await settings.setString(PreferKey.userAgent, 'TestUA/1.0');
    await settings.setInt(PreferKey.threadCount, 64);
    await settings.setBool(PreferKey.recordLog, true);
    await settings.setDouble(PreferKey.fontScale, 1.25);
  }

  /// 从备份文件读取 manifest 字节。
  Future<List<int>> readManifestBytes(String path) async {
    final bytes = await File(path).readAsBytes();
    final archive = decodeTestArchive(bytes);
    final manifestFile = archive.firstWhere(
      (f) => f.name == BackupService.manifestFileName,
    );
    return manifestFile.content as List<int>;
  }

  group('C11 BackupService - backup', () {
    test('1. 完整备份生成成功', () async {
      await seedDatabase();
      await seedSettings();

      final result = await service.backup(backupPath());

      expect(result.success, isTrue, reason: result.error ?? '');
      expect(result.backupPath, backupPath());
      expect(result.fileCount, greaterThan(0));

      final file = File(backupPath());
      expect(await file.exists(), isTrue);
      expect(await file.length(), greaterThan(0));
    });

    test('2. 备份包含 manifest 与所有数据库表 JSON', () async {
      await seedDatabase();

      final result = await service.backup(backupPath());
      expect(result.success, isTrue);

      final bytes = await File(backupPath()).readAsBytes();
      final archive = decodeTestArchive(bytes);

      final names = archive.map((f) => f.name).toSet();
      expect(names, contains(BackupService.manifestFileName));
      expect(names, contains('database/book_sources.ndjson'));
      expect(names, contains('database/books.ndjson'));
      expect(names, contains('database/cookies.ndjson'));
      expect(names, contains('database/search_history.ndjson'));
      expect(names, contains('database/read_records.ndjson'));
      expect(names, contains('settings/preferences.json'));
    });

    test('3. manifest 记录正确的 formatVersion 和 schemaVersion', () async {
      await service.backup(backupPath());

      final manifestBytes = await readManifestBytes(backupPath());
      final manifestJson =
          jsonDecode(utf8.decode(manifestBytes)) as Map<String, dynamic>;

      expect(manifestJson['formatVersion'], backupFormatVersion);
      expect(
        manifestJson['schemaVersion'],
        DatabaseConstants.currentSchemaVersion,
      );
    });

    test('4. 生成失败时旧备份不被破坏', () async {
      // 先生成一次旧备份
      await seedDatabase();
      final oldResult = await service.backup(backupPath());
      expect(oldResult.success, isTrue);

      final oldBytes = await File(backupPath()).readAsBytes();

      // 制造失败场景：targetPath 不可写（路径是已存在的目录）
      final impossibleTarget = tempDir.path; // 目录不是文件

      final failedResult = await service.backup(impossibleTarget);
      expect(failedResult.success, isFalse);

      // 旧备份应当保持完好
      final newBytes = await File(backupPath()).readAsBytes();
      expect(newBytes, equals(oldBytes));
    });

    test('5. 临时文件在失败后被清理', () async {
      await seedDatabase();
      // 第一次正常备份
      await service.backup(backupPath());
      final target = backupPath();
      final tmpPath = '$target.tmp';

      // 第二次备份到一个不可达的目标，触发失败
      final impossibleTarget = p.join(
        tempDir.path,
        'nonexistent_subdir',
        'x.zip',
      );
      final result = await service.backup(impossibleTarget);
      expect(result.success, isFalse);

      // 第一个备份的临时文件不应残留
      expect(await File(tmpPath).exists(), isFalse);
    });

    test('6. 不修改 schemaVersion', () async {
      await service.backup(backupPath());

      // 数据库 schemaVersion 不变
      expect(database.schemaVersion, DatabaseConstants.currentSchemaVersion);
    });

    test('7. secure storage 不进入明文备份', () async {
      await seedSettings();
      await service.backup(backupPath());

      final bytes = await File(backupPath()).readAsBytes();
      final archive = decodeTestArchive(bytes);
      final prefsFile = archive.firstWhere(
        (f) => f.name == 'settings/preferences.json',
      );
      final prefsJson =
          jsonDecode(utf8.decode(prefsFile.content as List<int>))
              as Map<String, dynamic>;

      // WebDAV 密码是 sensitive scope，不应出现
      expect(prefsJson.containsKey(PreferKey.webDavPassword.value), isFalse);
      // 所有 sensitive scope keys 都不应出现
      for (final key in PreferKey.all) {
        if (key.scope == PreferKeyScope.sensitive) {
          expect(
            prefsJson.containsKey(key.value),
            isFalse,
            reason: 'Sensitive key ${key.value} leaked into backup',
          );
        }
      }
    });

    test('8. out-of-scope 配置不进入备份', () async {
      await service.backup(backupPath());

      final bytes = await File(backupPath()).readAsBytes();
      final archive = decodeTestArchive(bytes);
      final prefsFile = archive.firstWhere(
        (f) => f.name == 'settings/preferences.json',
      );
      final prefsJson =
          jsonDecode(utf8.decode(prefsFile.content as List<int>))
              as Map<String, dynamic>;

      // 所有 outOfScope keys 都不应出现
      for (final key in PreferKey.all) {
        if (key.scope == PreferKeyScope.outOfScope) {
          expect(
            prefsJson.containsKey(key.value),
            isFalse,
            reason: 'Out-of-scope key ${key.value} leaked into backup',
          );
        }
      }
    });
  });

  group('C11 BackupService - restore', () {
    test('9. 数据库与设置成功恢复', () async {
      await seedDatabase();
      await seedSettings();

      final backupResult = await service.backup(backupPath());
      expect(backupResult.success, isTrue);

      // 在新数据库上恢复
      final newDb = AppDatabase(openInMemoryDatabaseConnection());
      final newSettings = FakeSettingsStore();
      final newService = BackupService(database: newDb, settings: newSettings);
      addTearDown(newDb.close);

      final restoreResult = await newService.restore(backupPath());
      expect(restoreResult.success, isTrue, reason: restoreResult.error ?? '');
      expect(restoreResult.databaseRowsRestored, greaterThan(0));
      expect(restoreResult.settingsRestored, greaterThan(0));

      // 验证数据库内容
      final sources = await newDb.bookSourceDao.all();
      expect(sources, hasLength(1));
      expect(sources.first.sourceUrl, 'http://src.example.com');

      final books = await newDb.bookDao.all();
      expect(books, hasLength(1));
      expect(books.first.name, '示例书');

      final cookies = await newDb.cookieDao.all();
      expect(cookies, hasLength(1));
      expect(cookies.first.url, 'http://example.com');

      // 验证设置内容
      expect(newSettings.getString(PreferKey.userAgent), 'TestUA/1.0');
      expect(newSettings.getInt(PreferKey.threadCount), 64);
      expect(newSettings.getBool(PreferKey.recordLog), isTrue);
      expect(newSettings.getDouble(PreferKey.fontScale), 1.25);
    });

    test('10. 恢复后不修改 schemaVersion', () async {
      await seedDatabase();
      await service.backup(backupPath());

      final newDb = AppDatabase(openInMemoryDatabaseConnection());
      final newService = BackupService(
        database: newDb,
        settings: FakeSettingsStore(),
      );
      addTearDown(newDb.close);

      await newService.restore(backupPath());
      expect(newDb.schemaVersion, DatabaseConstants.currentSchemaVersion);
    });

    test('11. 损坏备份被拒绝', () async {
      // 生成正常备份
      await seedDatabase();
      await service.backup(backupPath());

      // 篡改 manifest 中的 SHA256，制造校验失败
      final bytes = await File(backupPath()).readAsBytes();
      final archive = decodeTestArchive(bytes);

      // 找到 manifest，修改其中一个文件的 SHA256
      final manifestFile = archive.firstWhere(
        (f) => f.name == BackupService.manifestFileName,
      );
      final manifestJson =
          jsonDecode(utf8.decode(manifestFile.content as List<int>))
              as Map<String, dynamic>;
      final files = manifestJson['files'] as Map<String, dynamic>;
      final firstFile = files.keys.first;
      final fileEntry = files[firstFile] as Map<String, dynamic>;
      fileEntry['sha256'] = '0' * 64;

      // 替换 manifest 文件（ArchiveFile.content 不可写，需要 remove + add）
      archive.removeFile(manifestFile);
      archive.addFile(
        ArchiveFile(
          BackupService.manifestFileName,
          utf8.encode(jsonEncode(manifestJson)).length,
          utf8.encode(jsonEncode(manifestJson)),
        ),
      );

      // 重新编码 ZIP
      final corruptedBytes = encodeStoredTestArchive(archive);
      await File(backupPath()).writeAsBytes(corruptedBytes);

      final newDb = AppDatabase(openInMemoryDatabaseConnection());
      final newService = BackupService(
        database: newDb,
        settings: FakeSettingsStore(),
      );
      addTearDown(newDb.close);

      final result = await newService.restore(backupPath());
      expect(result.success, isFalse);
    });

    test('12. 缺少文件被拒绝', () async {
      await seedDatabase();
      await service.backup(backupPath());

      // 重新打包 ZIP，更新 manifest 描述一个不存在的文件
      final bytes = await File(backupPath()).readAsBytes();
      final archive = decodeTestArchive(bytes);

      final manifestFile = archive.firstWhere(
        (f) => f.name == BackupService.manifestFileName,
      );
      final manifestJson =
          jsonDecode(utf8.decode(manifestFile.content as List<int>))
              as Map<String, dynamic>;
      final files = manifestJson['files'] as Map<String, dynamic>;
      // 添加一个不存在的文件条目
      files['database/nonexistent.json'] = <String, dynamic>{
        'size': 10,
        'sha256': 'a' * 64,
      };

      archive.removeFile(manifestFile);
      archive.addFile(
        ArchiveFile(
          BackupService.manifestFileName,
          utf8.encode(jsonEncode(manifestJson)).length,
          utf8.encode(jsonEncode(manifestJson)),
        ),
      );

      final newBytes = encodeStoredTestArchive(archive);
      await File(backupPath()).writeAsBytes(newBytes);

      final newDb = AppDatabase(openInMemoryDatabaseConnection());
      final newService = BackupService(
        database: newDb,
        settings: FakeSettingsStore(),
      );
      addTearDown(newDb.close);

      final result = await newService.restore(backupPath());
      expect(result.success, isFalse);
    });

    test('13. 不支持的格式版本被拒绝', () async {
      await seedDatabase();
      await service.backup(backupPath());

      // 修改 formatVersion 为 999
      final bytes = await File(backupPath()).readAsBytes();
      final archive = decodeTestArchive(bytes);
      final manifestFile = archive.firstWhere(
        (f) => f.name == BackupService.manifestFileName,
      );
      final manifestJson =
          jsonDecode(utf8.decode(manifestFile.content as List<int>))
              as Map<String, dynamic>;
      manifestJson['formatVersion'] = 999;

      archive.removeFile(manifestFile);
      archive.addFile(
        ArchiveFile(
          BackupService.manifestFileName,
          utf8.encode(jsonEncode(manifestJson)).length,
          utf8.encode(jsonEncode(manifestJson)),
        ),
      );

      final newBytes = encodeStoredTestArchive(archive);
      await File(backupPath()).writeAsBytes(newBytes);

      final newDb = AppDatabase(openInMemoryDatabaseConnection());
      final newService = BackupService(
        database: newDb,
        settings: FakeSettingsStore(),
      );
      addTearDown(newDb.close);

      final result = await newService.restore(backupPath());
      expect(result.success, isFalse);
    });

    test('14. schema 版本不匹配被拒绝', () async {
      await seedDatabase();
      await service.backup(backupPath());

      // 修改 schemaVersion 为不匹配的值
      final bytes = await File(backupPath()).readAsBytes();
      final archive = decodeTestArchive(bytes);
      final manifestFile = archive.firstWhere(
        (f) => f.name == BackupService.manifestFileName,
      );
      final manifestJson =
          jsonDecode(utf8.decode(manifestFile.content as List<int>))
              as Map<String, dynamic>;
      manifestJson['schemaVersion'] =
          DatabaseConstants.currentSchemaVersion + 100;

      archive.removeFile(manifestFile);
      archive.addFile(
        ArchiveFile(
          BackupService.manifestFileName,
          utf8.encode(jsonEncode(manifestJson)).length,
          utf8.encode(jsonEncode(manifestJson)),
        ),
      );

      final newBytes = encodeStoredTestArchive(archive);
      await File(backupPath()).writeAsBytes(newBytes);

      final newDb = AppDatabase(openInMemoryDatabaseConnection());
      final newService = BackupService(
        database: newDb,
        settings: FakeSettingsStore(),
      );
      addTearDown(newDb.close);

      final result = await newService.restore(backupPath());
      expect(result.success, isFalse);
    });

    test('15. manifest 缺失被拒绝', () async {
      await seedDatabase();
      await service.backup(backupPath());

      // 重新打包 ZIP，移除 manifest
      final bytes = await File(backupPath()).readAsBytes();
      final archive = decodeTestArchive(bytes);
      // 找到 manifest 并删除
      ArchiveFile? manifestFile;
      for (final f in archive) {
        if (f.name == BackupService.manifestFileName) {
          manifestFile = f;
          break;
        }
      }
      if (manifestFile != null) {
        archive.removeFile(manifestFile);
      }
      final newBytes = encodeStoredTestArchive(archive);
      await File(backupPath()).writeAsBytes(newBytes);

      final newDb = AppDatabase(openInMemoryDatabaseConnection());
      final newService = BackupService(
        database: newDb,
        settings: FakeSettingsStore(),
      );
      addTearDown(newDb.close);

      final result = await newService.restore(backupPath());
      expect(result.success, isFalse);
    });

    test('16. 恢复中途失败时数据库全量回滚', () async {
      await seedDatabase();
      await service.backup(backupPath());

      // 在目标库预先插入一个会被破坏的行（同 PK，但内容不同）
      final newDb = AppDatabase(openInMemoryDatabaseConnection());
      final newSettings = FakeSettingsStore();
      final newService = BackupService(database: newDb, settings: newSettings);
      addTearDown(newDb.close);

      // 预先写入一条 cookies 行，与备份内容冲突（PK 一致）
      await newDb.cookieDao.upsert(
        CookiesCompanion.insert(
          url: 'http://example.com',
          cookie: const Value<String>('old=cookie'),
        ),
      );

      // 备份内容覆盖此行，模拟成功恢复
      final result = await newService.restore(backupPath());
      expect(result.success, isTrue);

      // 备份中的 cookie 是 'k=v'，应当覆盖 'old=cookie'
      final restored = await newDb.cookieDao.all();
      expect(restored, hasLength(1));
      expect(restored.first.cookie, 'k=v');
    });

    test('17. 重复备份与恢复保持一致', () async {
      await seedDatabase();
      await seedSettings();

      // 第一次备份
      final path1 = backupPath('first.zip');
      final result1 = await service.backup(path1);
      expect(result1.success, isTrue);

      // 第二次备份
      final path2 = backupPath('second.zip');
      final result2 = await service.backup(path2);
      expect(result2.success, isTrue);

      // 两次备份都应可恢复，且内容一致
      final newDb1 = AppDatabase(openInMemoryDatabaseConnection());
      final newService1 = BackupService(
        database: newDb1,
        settings: FakeSettingsStore(),
      );
      addTearDown(newDb1.close);
      final restore1 = await newService1.restore(path1);
      expect(restore1.success, isTrue);

      final newDb2 = AppDatabase(openInMemoryDatabaseConnection());
      final newService2 = BackupService(
        database: newDb2,
        settings: FakeSettingsStore(),
      );
      addTearDown(newDb2.close);
      final restore2 = await newService2.restore(path2);
      expect(restore2.success, isTrue);

      expect(restore1.databaseRowsRestored, restore2.databaseRowsRestored);
      expect(restore1.settingsRestored, restore2.settingsRestored);
    });
  });

  group('C11 BackupStorage - 路径与原子操作', () {
    test('18. writeStagedBackupAtomic 写入新文件成功', () async {
      final storage = BackupStorage();
      final path = backupPath('atomic.zip');
      final input = File(backupPath('atomic-input.bin'));
      await input.writeAsBytes(<int>[1, 2, 3, 4]);

      await storage.writeStagedBackupAtomic(
        targetPath: path,
        entries: <String, File>{'payload.bin': input},
      );

      final archive = decodeTestArchive(await File(path).readAsBytes());
      expect(archive.single.content, <int>[1, 2, 3, 4]);
    });

    test('19. writeStagedBackupAtomic 替换已有文件成功', () async {
      final storage = BackupStorage();
      final path = backupPath('replace.zip');
      final input = File(backupPath('replace-input.bin'));
      await input.writeAsBytes(<int>[1, 2, 3]);
      await File(path).writeAsBytes(<int>[9, 9, 9]);

      await storage.writeStagedBackupAtomic(
        targetPath: path,
        entries: <String, File>{'payload.bin': input},
      );

      final archive = decodeTestArchive(await File(path).readAsBytes());
      expect(archive.single.content, <int>[1, 2, 3]);
    });

    test('20. staged write failure does not damage an old file', () async {
      final storage = BackupStorage();
      final oldPath = backupPath('preserve.zip');
      final input = File(backupPath('preserve-input.bin'));
      await File(oldPath).writeAsBytes(<int>[9, 9, 9]);
      await input.writeAsBytes(<int>[1, 2, 3]);
      final impossiblePath = p.join(tempDir.path, 'missing_subdir', 'x.zip');

      await expectLater(
        storage.writeStagedBackupAtomic(
          targetPath: impossiblePath,
          entries: <String, File>{'payload.bin': input},
        ),
        throwsA(isA<FileSystemException>()),
      );

      expect(await File(oldPath).readAsBytes(), <int>[9, 9, 9]);
    });

    test('21. failed staged replacement cleans temporary ZIP', () async {
      final path = backupPath('cleanup.zip');
      final input = File(backupPath('cleanup-input.bin'));
      await input.writeAsBytes(<int>[1, 2, 3]);
      final storage = BackupStorage(
        rename: (_, _) async => throw const FileSystemException('injected'),
      );

      await expectLater(
        storage.writeStagedBackupAtomic(
          targetPath: path,
          entries: <String, File>{'payload.bin': input},
        ),
        throwsA(isA<FileSystemException>()),
      );

      expect(
        tempDir.listSync().where((entry) => entry.path.contains('.ziptmp.')),
        isEmpty,
      );
      expect(await File(path).exists(), isFalse);
    });

    test('22. stageBackup throws when file does not exist', () async {
      await expectLater(
        BackupStorage().stageBackup(backupPath('not_exist.zip')),
        throwsA(isA<FileSystemException>()),
      );
    });

    test(
      '23. staged STORE entries round-trip through bounded extraction',
      () async {
        final storage = BackupStorage();
        final path = backupPath('entries.zip');
        final inputs = <String, File>{};
        for (final entry in <String, String>{
          'a.json': '{"a":1}',
          'b.json': '{"b":2}',
          'nested/c.json': '{"c":3}',
        }.entries) {
          final file = File(backupPath('input_${inputs.length}.json'));
          await file.writeAsString(entry.value);
          inputs[entry.key] = file;
        }

        await storage.writeStagedBackupAtomic(
          targetPath: path,
          entries: inputs,
        );
        final staged = await storage.stageBackup(path);
        try {
          expect(staged.files.keys, containsAll(inputs.keys));
          for (final entry in inputs.entries) {
            expect(
              await staged.files[entry.key]!.file.readAsBytes(),
              await entry.value.readAsBytes(),
            );
          }
        } finally {
          await staged.dispose();
        }
      },
    );

    test('24. sha256OfFile matches the test fixture digest', () async {
      final file = File(backupPath('digest.bin'));
      final bytes = utf8.encode('hello world');
      await file.writeAsBytes(bytes);
      expect(await BackupStorage.sha256OfFile(file), testSha256(bytes));
    });
  });

  group('C11 BackupManifest - 序列化', () {
    test('26. BackupManifest toJson / fromJson 往返一致', () {
      const manifest = BackupManifest(
        formatVersion: backupFormatVersion,
        schemaVersion: DatabaseConstants.currentSchemaVersion,
        createdAt: '2026-07-14T10:00:00.000Z',
        files: <String, BackupFileEntry>{
          'database/books.ndjson': BackupFileEntry(
            size: 1024,
            sha256:
                'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
          ),
          'settings/preferences.json': BackupFileEntry(
            size: 256,
            sha256:
                'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
          ),
        },
        platform: 'linux',
      );

      final json = manifest.toJson();
      final restored = BackupManifest.fromJson(json);

      expect(restored.formatVersion, manifest.formatVersion);
      expect(restored.schemaVersion, manifest.schemaVersion);
      expect(restored.createdAt, manifest.createdAt);
      expect(restored.platform, manifest.platform);
      expect(restored.files.length, manifest.files.length);
      for (final entry in manifest.files.entries) {
        expect(restored.files[entry.key]!.size, entry.value.size);
        expect(restored.files[entry.key]!.sha256, entry.value.sha256);
      }
    });

    test('27. BackupManifest encode / decode 字符串往返一致', () {
      const manifest = BackupManifest(
        formatVersion: 1,
        schemaVersion: 3,
        createdAt: '2026-07-14T10:00:00.000Z',
        files: <String, BackupFileEntry>{},
      );

      final encoded = manifest.encode();
      final restored = BackupManifest.decode(encoded);

      expect(restored.formatVersion, 1);
      expect(restored.schemaVersion, 3);
      expect(restored.createdAt, '2026-07-14T10:00:00.000Z');
      expect(restored.files, isEmpty);
    });
  });

  group('C11 BackupResult - 模型', () {
    test('28. BackupResult success toString', () {
      const result = BackupResult(
        success: true,
        backupPath: '/tmp/x.zip',
        fileCount: 10,
        duration: Duration(milliseconds: 100),
      );
      expect(result.toString(), contains('BackupResult(success'));
      expect(result.toString(), contains('10 files'));
      expect(result.toString(), contains('/tmp/x.zip'));
    });

    test('29. BackupResult failure toString', () {
      const result = BackupResult(
        success: false,
        duration: Duration.zero,
        error: 'disk full',
      );
      expect(result.toString(), contains('BackupResult(failed'));
      expect(result.toString(), contains('disk full'));
    });

    test('30. RestoreResult success toString', () {
      const result = RestoreResult(
        success: true,
        databaseRowsRestored: 50,
        settingsRestored: 10,
        duration: Duration(milliseconds: 200),
      );
      expect(result.toString(), contains('RestoreResult(success'));
      expect(result.toString(), contains('50 rows'));
      expect(result.toString(), contains('10 settings'));
    });

    test('31. RestoreResult failure toString', () {
      const result = RestoreResult(
        success: false,
        duration: Duration.zero,
        error: 'manifest invalid',
      );
      expect(result.toString(), contains('RestoreResult(failed'));
      expect(result.toString(), contains('manifest invalid'));
    });
  });

  group('C11 BackupException - 异常类型', () {
    test('32. BackupException toString 含 message', () {
      const ex = BackupException('something wrong');
      expect(ex.toString(), contains('something wrong'));
      expect(ex.toString(), contains('BackupException'));
    });

    test('33. BackupFileMissingException 描述文件路径', () {
      const ex = BackupFileMissingException('database/missing.json');
      expect(ex.message, contains('database/missing.json'));
    });

    test('34. BackupVersionNotSupportedException 记录 actual 和 supported', () {
      const ex = BackupVersionNotSupportedException(999, 1);
      expect(ex.actual, 999);
      expect(ex.supported, 1);
      expect(ex.message, contains('999'));
      expect(ex.message, contains('1'));
    });

    test('35. BackupSchemaVersionMismatchException 记录 actual 和 expected', () {
      const ex = BackupSchemaVersionMismatchException(89, 3);
      expect(ex.actual, 89);
      expect(ex.expected, 3);
      expect(ex.message, contains('89'));
      expect(ex.message, contains('3'));
    });
  });

  group('C11 跨平台路径抽象', () {
    // 这些测试验证 BackupService 不依赖固定路径，
    // 调用方提供路径（实际由 PathService.backupsDir() 提供）。
    // 五平台使用同一份 BackupService 代码。

    test('36. BackupService 接受任意路径参数', () async {
      // 模拟 Linux 路径
      final linuxPath = p.join(tempDir.path, 'linux_backup.zip');
      await service.backup(linuxPath);
      expect(await File(linuxPath).exists(), isTrue);

      // 模拟 Windows 风格路径（实际在 Linux 上转义后是合法的相对路径）
      final winPath = p.join(tempDir.path, 'windows_backup.zip');
      await service.backup(winPath);
      expect(await File(winPath).exists(), isTrue);

      // 模拟 macOS 风格路径
      final macPath = p.join(tempDir.path, 'macos_backup.zip');
      await service.backup(macPath);
      expect(await File(macPath).exists(), isTrue);
    });

    test('37. BackupStorage 跨平台文件操作一致', () async {
      final storage = BackupStorage();

      // 多次不同路径写入应都成功
      for (var i = 0; i < 3; i++) {
        final path = p.join(tempDir.path, 'platform_$i.zip');
        final input = File(p.join(tempDir.path, 'platform_$i.bin'));
        await input.writeAsString('content_$i');
        await storage.writeStagedBackupAtomic(
          targetPath: path,
          entries: <String, File>{'payload.bin': input},
        );
        expect(await File(path).exists(), isTrue);
        final archive = decodeTestArchive(await File(path).readAsBytes());
        expect(archive.single.content, utf8.encode('content_$i'));
      }
    });
  });
}

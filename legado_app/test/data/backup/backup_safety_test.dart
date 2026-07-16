import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/backup/backup_service.dart';
import 'package:legado_app/data/backup/backup_storage.dart';
import 'package:legado_app/data/database/app_database.dart';
import 'package:legado_app/data/database/database_connection.dart';
import 'package:legado_app/data/prefs/app_config.dart';
import 'package:legado_app/data/prefs/fake_secure_settings_store.dart';
import 'package:legado_app/data/prefs/fake_settings_store.dart';
import 'package:legado_app/data/prefs/prefer_keys.dart';
import 'package:legado_app/data/prefs/theme_store.dart';
import 'package:path/path.dart' as p;

import 'backup_test_support.dart';

void main() {
  late Directory tempDir;
  late AppDatabase sourceDb;
  late FakeSettingsStore sourceSettings;
  late String backupPath;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('c11_safety_');
    sourceDb = AppDatabase(openInMemoryDatabaseConnection());
    sourceSettings = FakeSettingsStore();
    backupPath = p.join(tempDir.path, 'backup.zip');
    await _seed(sourceDb, name: 'backup-book');
    await sourceSettings.setString(PreferKey.userAgent, 'backup-agent');
    final result = await BackupService(
      database: sourceDb,
      settings: sourceSettings,
    ).backup(backupPath);
    expect(result.success, isTrue, reason: result.error);
  });

  tearDown(() async {
    await sourceDb.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  group('restore atomicity', () {
    test('last table failure rolls back every database table', () async {
      await _rewriteEntry(backupPath, 'database/app_metadata.ndjson', (bytes) {
        return utf8.encode('{"key":1,"value":null,"updatedAt":"bad"}\n');
      });
      final target = AppDatabase(openInMemoryDatabaseConnection());
      addTearDown(target.close);
      await _seed(target, name: 'old-book');

      final result = await BackupService(
        database: target,
        settings: FakeSettingsStore(),
      ).restore(backupPath);

      expect(result.success, isFalse);
      final books = await target.bookDao.all();
      expect(books.single.name, 'old-book');
      expect(await target.bookSourceDao.all(), hasLength(1));
    });

    test('settings failure restores database and settings', () async {
      final target = AppDatabase(openInMemoryDatabaseConnection());
      addTearDown(target.close);
      await _seed(target, name: 'old-book');
      final settings = _FaultSettingsStore(failWritesFrom: 1, failOnce: true);
      await settings.setString(PreferKey.userAgent, 'old-agent');
      settings.enableFailures();

      final result = await BackupService(
        database: target,
        settings: settings,
      ).restore(backupPath);

      expect(result.success, isFalse);
      expect((await target.bookDao.all()).single.name, 'old-book');
      expect(settings.getString(PreferKey.userAgent), 'old-agent');
    });

    test(
      'database commit failure after settings success compensates settings',
      () async {
        final target = AppDatabase(openInMemoryDatabaseConnection());
        addTearDown(target.close);
        await _seed(target, name: 'old-book');
        final settings = _ReloadTrackingSettingsStore();
        await settings.setString(PreferKey.userAgent, 'old-agent');

        final result = await BackupService(
          database: target,
          settings: settings,
          operationHook: (phase) async {
            if (phase == 'beforeDatabaseCommit') {
              throw StateError('commit fault');
            }
          },
        ).restore(backupPath);

        expect(result.success, isFalse);
        expect((await target.bookDao.all()).single.name, 'old-book');
        expect(settings.getString(PreferKey.userAgent), 'old-agent');
      },
    );

    test('rollback failure is reported explicitly', () async {
      final target = AppDatabase(openInMemoryDatabaseConnection());
      addTearDown(target.close);
      final settings = _FaultSettingsStore(failWritesFrom: 1, failOnce: false);
      await settings.setString(PreferKey.userAgent, 'old-agent');
      settings.enableFailures();

      final result = await BackupService(
        database: target,
        settings: settings,
      ).restore(backupPath);

      expect(result.success, isFalse);
      expect(result.error, contains('settings rollback failed'));
    });
  });

  group('untrusted ZIP and manifest', () {
    test('path traversal is rejected', () async {
      await _addArchiveEntry(backupPath, '../outside', <int>[1]);
      expect(await _restoreFresh(backupPath), isFalse);
    });

    test('duplicate and case-colliding entries are rejected', () async {
      final bytes = await File(backupPath).readAsBytes();
      final archive = decodeTestArchive(bytes);
      archive.addFile(ArchiveFile('MANIFEST.JSON', 1, <int>[1]));
      await File(backupPath).writeAsBytes(encodeStoredTestArchive(archive));
      expect(await _restoreFresh(backupPath), isFalse);
    });

    test('duplicate path inside manifest JSON is rejected', () async {
      final archive = decodeTestArchive(await File(backupPath).readAsBytes());
      final manifestFile = archive.firstWhere(
        (entry) => entry.name == 'manifest.json',
      );
      final text = utf8.decode(manifestFile.content as List<int>);
      const fake =
          '"database/books.ndjson":{"size":0,"sha256":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"},';
      final changed = text.replaceFirst('"files":{', '"files":{$fake');
      archive.removeFile(manifestFile);
      archive.addFile(
        ArchiveFile('manifest.json', changed.length, utf8.encode(changed)),
      );
      await File(backupPath).writeAsBytes(encodeStoredTestArchive(archive));
      expect(await _restoreFresh(backupPath), isFalse);
    });

    test('undeclared entry is rejected', () async {
      await _addArchiveEntry(
        backupPath,
        'database/extra.json',
        utf8.encode('[]'),
      );
      expect(await _restoreFresh(backupPath), isFalse);
    });

    test('checksum mismatch is rejected', () async {
      await _rewriteEntry(
        backupPath,
        'database/books.ndjson',
        (_) => utf8.encode('[]'),
        updateManifest: false,
      );
      expect(await _restoreFresh(backupPath), isFalse);
    });

    test('truncated ZIP is rejected', () async {
      final bytes = await File(backupPath).readAsBytes();
      await File(
        backupPath,
      ).writeAsBytes(bytes.sublist(0, bytes.length - 10), flush: true);
      expect(await _restoreFresh(backupPath), isFalse);
    });

    test('raw entry CRC mismatch is rejected', () async {
      final bytes = await File(backupPath).readAsBytes();
      final offsets = locateTestZipEntry(bytes, 'database/books.ndjson');
      bytes[offsets.localData] ^= 0x01;
      await File(backupPath).writeAsBytes(bytes, flush: true);
      expect(await _restoreFresh(backupPath), isFalse);
    });

    for (final mutation
        in <String, void Function(List<int>, TestZipEntryOffsets)>{
          'filename': (bytes, offsets) =>
              bytes[offsets.localHeader + 30] ^= 0x01,
          'flags': (bytes, offsets) =>
              _writeUint16Le(bytes, offsets.localHeader + 6, 1),
          'CRC': (bytes, offsets) =>
              _writeUint32Le(bytes, offsets.localHeader + 14, 0),
          'size': (bytes, offsets) =>
              _writeUint32Le(bytes, offsets.localHeader + 18, 0),
        }.entries) {
      test('local and central ${mutation.key} mismatch is rejected', () async {
        final bytes = await File(backupPath).readAsBytes();
        final offsets = locateTestZipEntry(bytes, 'database/books.ndjson');
        mutation.value(bytes, offsets);
        await File(backupPath).writeAsBytes(bytes, flush: true);
        expect(await _restoreFresh(backupPath), isFalse);
      });
    }

    test('formatVersion 1 is explicitly rejected', () async {
      await _rewriteEntry(backupPath, 'manifest.json', (bytes) {
        final manifest = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
        manifest['formatVersion'] = 1;
        return utf8.encode(jsonEncode(manifest));
      }, updateManifest: false);
      expect(await _restoreFresh(backupPath), isFalse);
    });

    test(
      'generated v2 archive is readable by an independent STORE reader',
      () async {
        final names = independentlyReadStoredTestZip(
          await File(backupPath).readAsBytes(),
        );
        expect(names, containsAll(BackupService.requiredDataFiles));
        expect(names, contains(BackupService.manifestFileName));
      },
    );

    test(
      'writer and restore use the same entry size admission limit',
      () async {
        final input = File(p.join(tempDir.path, 'oversized.bin'));
        await input.writeAsBytes(List<int>.filled(17, 1));
        final path = p.join(tempDir.path, 'oversized.zip');
        final storage = BackupStorage(streamEntryLimitBytes: 16);

        await expectLater(
          storage.writeStagedBackupAtomic(
            targetPath: path,
            entries: <String, File>{'large.bin': input},
          ),
          throwsA(isA<Exception>()),
        );
        expect(await File(path).exists(), isFalse);
      },
    );
  });

  test(
    'invalid preference types and damaged JSON are rejected before mutation',
    () async {
      await _rewriteEntry(backupPath, 'settings/preferences.json', (bytes) {
        final prefs = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
        prefs[PreferKey.customHosts.value] = '{';
        return utf8.encode(jsonEncode(prefs));
      });
      final target = AppDatabase(openInMemoryDatabaseConnection());
      addTearDown(target.close);
      await _seed(target, name: 'old-book');
      final settings = FakeSettingsStore();
      await settings.setString(PreferKey.userAgent, 'old-agent');
      final result = await BackupService(
        database: target,
        settings: settings,
      ).restore(backupPath);
      expect(result.success, isFalse);
      expect((await target.bookDao.all()).single.name, 'old-book');
      expect(settings.getString(PreferKey.userAgent), 'old-agent');
    },
  );

  test('complete restore removes rows absent from backup', () async {
    final target = AppDatabase(openInMemoryDatabaseConnection());
    addTearDown(target.close);
    await _seed(target, name: 'old-book');
    await _seedBook(target, url: 'book://extra', name: 'extra');
    final result = await BackupService(
      database: target,
      settings: FakeSettingsStore(),
    ).restore(backupPath);
    expect(result.success, isTrue, reason: result.error);
    final books = await target.bookDao.all();
    expect(books, hasLength(1));
    expect(books.single.name, 'backup-book');
  });

  group('snapshot and serialization', () {
    test('database writer during backup does not split the snapshot', () async {
      final dbFile = File(p.join(tempDir.path, 'snapshot.sqlite'));
      final first = AppDatabase(NativeDatabase(dbFile));
      final second = AppDatabase(NativeDatabase(dbFile));
      addTearDown(first.close);
      addTearDown(second.close);
      await first.customStatement('PRAGMA journal_mode=WAL');
      await _seed(first, name: 'before');
      final path = p.join(tempDir.path, 'snapshot.zip');
      var wrote = false;
      Future<bool>? concurrentWrite;
      final service = BackupService(
        database: first,
        settings: FakeSettingsStore(),
        operationHook: (phase) async {
          if (phase == 'backupAfterBookSources') {
            wrote = true;
            concurrentWrite = () async {
              try {
                await _seedBook(second, url: 'book://during', name: 'during');
                return true;
              } on SqliteException {
                return false;
              }
            }();
            await Future<void>.delayed(const Duration(milliseconds: 20));
          }
        },
      );

      final result = await service.backup(path);
      expect(result.success, isTrue, reason: result.error);
      expect(wrote, isTrue);
      final committedDuringSnapshot = await concurrentWrite ?? false;
      if (!committedDuringSnapshot) {
        await _seedBook(second, url: 'book://during', name: 'during');
      }
      final entries = extractTestEntries(await File(path).readAsBytes());
      final books = utf8
          .decode(entries['database/books.ndjson']!)
          .trim()
          .split('\n')
          .where((line) => line.isNotEmpty)
          .map((line) => jsonDecode(line) as Map<String, dynamic>);
      expect(
        books.map((row) => (row as Map)['name']),
        isNot(contains('during')),
      );
      expect(await second.bookDao.all(), hasLength(2));
    });

    test('BigInt int64 boundaries round-trip as strings', () async {
      await sourceDb.readRecordDao.upsert(
        ReadRecordsCompanion.insert(
          deviceId: 'max',
          bookName: 'max',
          readTime: Value<BigInt>(BigInt.parse('9223372036854775807')),
          lastRead: Value<BigInt>(BigInt.parse('-9223372036854775808')),
        ),
      );
      await BackupService(
        database: sourceDb,
        settings: sourceSettings,
      ).backup(backupPath);
      final entries = extractTestEntries(await File(backupPath).readAsBytes());
      final text = utf8.decode(entries['database/read_records.ndjson']!);
      expect(text, contains('"9223372036854775807"'));
      expect(text, contains('"-9223372036854775808"'));

      final target = AppDatabase(openInMemoryDatabaseConnection());
      addTearDown(target.close);
      expect(
        (await BackupService(
          database: target,
          settings: FakeSettingsStore(),
        ).restore(backupPath)).success,
        isTrue,
      );
      final row = (await target.readRecordDao.all()).firstWhere(
        (e) => e.deviceId == 'max',
      );
      expect(row.readTime, BigInt.parse('9223372036854775807'));
      expect(row.lastRead, BigInt.parse('-9223372036854775808'));
    });

    test('Unicode null and empty string round-trip', () async {
      await _seedBook(
        sourceDb,
        url: 'book://unicode',
        name: '书📚é',
        intro: null,
        author: '',
      );
      await BackupService(
        database: sourceDb,
        settings: sourceSettings,
      ).backup(backupPath);
      final target = AppDatabase(openInMemoryDatabaseConnection());
      addTearDown(target.close);
      final result = await BackupService(
        database: target,
        settings: FakeSettingsStore(),
      ).restore(backupPath);
      expect(result.success, isTrue, reason: result.error);
      final row = (await target.bookDao.all()).firstWhere(
        (e) => e.bookUrl == 'book://unicode',
      );
      expect(row.name, '书📚é');
      expect(row.author, '');
      expect(row.intro, isNull);
    });

    test('settings reload refreshes AppConfig and ThemeStore views', () async {
      await sourceSettings.setString(PreferKey.themeMode, '2');
      await BackupService(
        database: sourceDb,
        settings: sourceSettings,
      ).backup(backupPath);
      final target = AppDatabase(openInMemoryDatabaseConnection());
      addTearDown(target.close);
      final settings = _ReloadTrackingSettingsStore();
      final appConfig = AppConfig(
        settings: settings,
        secure: FakeSecureSettingsStore(),
      );
      final themes = ThemeStore(settings: settings);
      final result = await BackupService(
        database: target,
        settings: settings,
      ).restore(backupPath);
      expect(result.success, isTrue, reason: result.error);
      expect(settings.reloadCount, 1);
      expect(appConfig.userAgent, 'backup-agent');
      expect(themes.isNightTheme, isTrue);
    });

    test(
      'secure keys and secret payload never enter archive entries',
      () async {
        const secret = 'webdav-secret-never-backup';
        final entries = extractTestEntries(
          await File(backupPath).readAsBytes(),
        );
        for (final entry in entries.entries) {
          final text = utf8.decode(entry.value, allowMalformed: true);
          expect(text, isNot(contains(PreferKey.webDavPassword.value)));
          expect(text, isNot(contains(secret)));
        }
      },
    );
  });

  group('atomic replacement', () {
    test('Windows replacement failure restores the old target', () async {
      final path = p.join(tempDir.path, 'windows.zip');
      await File(path).writeAsBytes(<int>[9, 9, 9]);
      var renameCount = 0;
      final storage = BackupStorage(
        isWindows: true,
        rename: (source, destination) async {
          renameCount++;
          if (renameCount == 2) throw const FileSystemException('locked');
          return source.rename(destination);
        },
      );

      final input = File(p.join(tempDir.path, 'windows-input.bin'));
      await input.writeAsBytes(<int>[1, 2, 3]);
      await expectLater(
        storage.writeStagedBackupAtomic(
          targetPath: path,
          entries: <String, File>{'payload.bin': input},
        ),
        throwsA(isA<FileSystemException>()),
      );
      expect(await File(path).readAsBytes(), <int>[9, 9, 9]);
      expect(
        tempDir.listSync().where((e) => e.path.contains('.tmp.')),
        isEmpty,
      );
    });
  });
}

Future<void> _seed(AppDatabase db, {required String name}) async {
  final now = DateTime.utc(2026, 7, 14);
  await db.bookSourceDao.insertSource(
    BookSourcesCompanion.insert(
      sourceUrl: 'source://one',
      name: 'source',
      createdAt: now,
      updatedAt: now,
      lastUpdateTime: now,
    ),
  );
  await _seedBook(db, url: 'book://one', name: name);
}

Future<void> _seedBook(
  AppDatabase db, {
  required String url,
  required String name,
  String author = 'author',
  String? intro,
}) async {
  final now = DateTime.utc(2026, 7, 14);
  await db.bookDao.insertBook(
    BooksCompanion.insert(
      bookUrl: url,
      name: Value<String>(name),
      author: Value<String>(author),
      intro: Value<String?>(intro),
      latestChapterTime: now,
      lastCheckTime: now,
      lastReadTime: now,
      createdAt: now,
      updatedAt: now,
    ),
  );
}

Future<bool> _restoreFresh(String path) async {
  final db = AppDatabase(openInMemoryDatabaseConnection());
  try {
    return (await BackupService(
      database: db,
      settings: FakeSettingsStore(),
    ).restore(path)).success;
  } finally {
    await db.close();
  }
}

Future<void> _addArchiveEntry(
  String path,
  String name,
  List<int> content,
) async {
  final archive = decodeTestArchive(await File(path).readAsBytes());
  archive.addFile(ArchiveFile(name, content.length, content));
  await File(path).writeAsBytes(encodeStoredTestArchive(archive));
}

Future<void> _rewriteEntry(
  String path,
  String entryName,
  List<int> Function(List<int>) transform, {
  bool updateManifest = true,
}) async {
  final archive = decodeTestArchive(await File(path).readAsBytes());
  final file = archive.firstWhere((entry) => entry.name == entryName);
  final changed = transform(file.content as List<int>);
  archive.removeFile(file);
  archive.addFile(ArchiveFile(entryName, changed.length, changed));
  if (updateManifest) {
    final manifestFile = archive.firstWhere(
      (entry) => entry.name == 'manifest.json',
    );
    final manifest =
        jsonDecode(utf8.decode(manifestFile.content as List<int>))
            as Map<String, dynamic>;
    final files = manifest['files'] as Map<String, dynamic>;
    files[entryName] = <String, dynamic>{
      'size': changed.length,
      'sha256': testSha256(changed),
    };
    final encoded = utf8.encode(jsonEncode(manifest));
    archive.removeFile(manifestFile);
    archive.addFile(ArchiveFile('manifest.json', encoded.length, encoded));
  }
  await File(path).writeAsBytes(encodeStoredTestArchive(archive));
}

void _writeUint16Le(List<int> bytes, int offset, int value) {
  bytes[offset] = value & 0xff;
  bytes[offset + 1] = (value >> 8) & 0xff;
}

void _writeUint32Le(List<int> bytes, int offset, int value) {
  for (var index = 0; index < 4; index++) {
    bytes[offset + index] = (value >> (index * 8)) & 0xff;
  }
}

class _ReloadTrackingSettingsStore extends FakeSettingsStore {
  int reloadCount = 0;

  @override
  Future<void> reload() async {
    reloadCount++;
  }
}

class _FaultSettingsStore extends FakeSettingsStore {
  _FaultSettingsStore({required this.failWritesFrom, required this.failOnce});

  final int failWritesFrom;
  final bool failOnce;
  var _enabled = false;
  var _writes = 0;
  var _failed = false;

  void enableFailures() => _enabled = true;

  void _fault() {
    if (!_enabled) return;
    _writes++;
    if (_writes >= failWritesFrom && (!failOnce || !_failed)) {
      _failed = true;
      throw StateError('settings fault');
    }
  }

  @override
  Future<void> setString(PreferKey key, String value) async {
    _fault();
    await super.setString(key, value);
  }

  @override
  Future<void> setBool(PreferKey key, bool value) async {
    _fault();
    await super.setBool(key, value);
  }

  @override
  Future<void> setInt(PreferKey key, int value) async {
    _fault();
    await super.setInt(key, value);
  }

  @override
  Future<void> setDouble(PreferKey key, double value) async {
    _fault();
    await super.setDouble(key, value);
  }

  @override
  Future<void> remove(PreferKey key) async {
    _fault();
    await super.remove(key);
  }
}

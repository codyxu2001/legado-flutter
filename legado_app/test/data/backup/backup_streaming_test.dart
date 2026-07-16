import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/backup/backup_exception.dart';
import 'package:legado_app/data/backup/backup_manifest.dart';
import 'package:legado_app/data/backup/backup_service.dart';
import 'package:legado_app/data/backup/backup_storage.dart';
import 'package:legado_app/data/database/app_database.dart';
import 'package:legado_app/data/database/database_connection.dart';
import 'package:legado_app/data/prefs/fake_settings_store.dart';
import 'package:path/path.dart' as p;

import 'backup_test_support.dart';

void main() {
  late Directory tempDir;
  late Directory stagingRoot;
  late AppDatabase source;
  late AppDatabase target;
  late int stagingSequence;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('c11_streaming_test_');
    stagingRoot = await Directory(p.join(tempDir.path, 'staging')).create();
    source = AppDatabase(openInMemoryDatabaseConnection());
    target = AppDatabase(openInMemoryDatabaseConnection());
    stagingSequence = 0;
  });

  tearDown(() async {
    await source.close();
    await target.close();
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  BackupStorage storage({int? entryLimit, int? totalLimit}) => BackupStorage(
    streamEntryLimitBytes: entryLimit,
    streamTotalLimitBytes: totalLimit,
    temporaryDirectoryFactory: (prefix) async => Directory(
      p.join(stagingRoot.path, '$prefix${stagingSequence++}'),
    ).create(),
  );

  group('C11 bounded-memory streaming', () {
    test(
      'large chapter contents use one-row export pages and fixed restore batches',
      () async {
        const rowCount = 256;
        const payloadBytes = 16 * 1024;
        await _seedLargeChapterContents(source, rowCount, payloadBytes);
        final backupPhases = <String>[];
        final backupPath = p.join(tempDir.path, 'large.zip');
        final backupResult = await BackupService(
          database: source,
          settings: FakeSettingsStore(),
          storage: storage(),
          operationHook: (phase) async => backupPhases.add(phase),
        ).backup(backupPath);

        expect(backupResult.success, isTrue, reason: backupResult.error);
        expect(backupFormatVersion, 2);
        final contentPages = backupPhases.where(
          (phase) => phase.startsWith(
            'backupPage:database/book_chapter_contents.ndjson:',
          ),
        );
        expect(contentPages, hasLength(rowCount));
        for (final phase in contentPages) {
          final fields = phase.split(':');
          expect(int.parse(fields[2]), 1);
          expect(
            int.parse(fields[3]),
            lessThanOrEqualTo(BackupStorage.maxWorkingMemoryBytes),
          );
        }

        final staged = await storage().stageBackup(backupPath);
        try {
          final content = staged.files['database/book_chapter_contents.ndjson'];
          expect(content, isNotNull);
          expect(await _lineCount(content!.file), rowCount);
        } finally {
          await staged.dispose();
        }

        final restorePhases = <String>[];
        final restoreResult = await BackupService(
          database: target,
          settings: FakeSettingsStore(),
          storage: storage(),
          operationHook: (phase) async => restorePhases.add(phase),
        ).restore(backupPath);

        expect(restoreResult.success, isTrue, reason: restoreResult.error);
        final contentBatches = restorePhases.where(
          (phase) => phase.startsWith(
            'restoreBatch:database/book_chapter_contents.ndjson:',
          ),
        );
        expect(contentBatches.length, greaterThanOrEqualTo(4));
        for (final phase in contentBatches) {
          final fields = phase.split(':');
          expect(
            int.parse(fields[2]),
            lessThanOrEqualTo(BackupService.restoreBatchRows),
          );
          expect(
            int.parse(fields[3]),
            lessThanOrEqualTo(BackupStorage.maxRestoreBatchBytes),
          );
        }
        expect(
          (await target.select(target.bookChapterContents).get()).length,
          rowCount,
        );
        expect(await stagingRoot.list().toList(), isEmpty);
      },
      timeout: const Timeout(Duration(minutes: 2)),
    );

    test('actual streamed bytes stop immediately at the total limit', () async {
      final data = File(p.join(tempDir.path, 'payload.bin'));
      await data.writeAsBytes(List<int>.filled(2048, 0x61));
      final backupPath = p.join(tempDir.path, 'actual-limit.zip');
      await storage().writeStagedBackupAtomic(
        targetPath: backupPath,
        entries: <String, File>{'payload.bin': data},
      );

      await expectLater(
        storage(entryLimit: 4096, totalLimit: 1024).stageBackup(backupPath),
        throwsA(
          isA<BackupArchiveException>().having(
            (error) => error.message,
            'message',
            contains('actual extracted size'),
          ),
        ),
      );
      expect(await stagingRoot.list().toList(), isEmpty);
    });

    test('forged central-directory sizes cannot bypass validation', () async {
      final data = File(p.join(tempDir.path, 'forged-payload.bin'));
      await data.writeAsBytes(List<int>.filled(4096, 0x62));
      final backupPath = p.join(tempDir.path, 'forged.zip');
      await storage().writeStagedBackupAtomic(
        targetPath: backupPath,
        entries: <String, File>{'payload.bin': data},
      );
      final bytes = await File(backupPath).readAsBytes();
      final centralOffset = _findCentralDirectory(bytes);
      _writeUint32Le(bytes, centralOffset + 20, 1);
      _writeUint32Le(bytes, centralOffset + 24, 1);
      await File(backupPath).writeAsBytes(bytes, flush: true);

      await expectLater(
        storage(entryLimit: 1024, totalLimit: 1024).stageBackup(backupPath),
        throwsA(isA<BackupArchiveException>()),
      );
      expect(await stagingRoot.list().toList(), isEmpty);
    });

    for (final rowCount in <int>[0, 1, 31, 32, 33, 64, 65]) {
      test(
        'string primary key pagination is exact for $rowCount rows',
        () async {
          if (rowCount > 0) {
            await source.batch((batch) {
              batch.insertAll(
                source.cacheEntries,
                List<CacheEntriesCompanion>.generate(rowCount, (index) {
                  final key =
                      'key_${(rowCount - index - 1).toString().padLeft(3, '0')}';
                  return CacheEntriesCompanion.insert(
                    key: key,
                    value: Value<String>('value_$index'),
                  );
                }, growable: false),
              );
            });
          }
          final path = p.join(tempDir.path, 'page_string_$rowCount.zip');
          final backupStorage = storage();
          final result = await BackupService(
            database: source,
            settings: FakeSettingsStore(),
            storage: backupStorage,
          ).backup(path);
          expect(result.success, isTrue, reason: result.error);

          final rows = await _readExportRows(
            backupStorage,
            path,
            'database/cache_entries.ndjson',
          );
          final keys = rows.map((row) => row['key']! as String).toList();
          final databaseKeys = (await source.select(source.cacheEntries).get())
              .map((row) => row.key)
              .toSet();
          expect(keys.toSet(), databaseKeys);
          expect(keys, List<String>.from(keys)..sort());
          expect(keys, hasLength(rowCount));
        },
      );
    }

    test(
      'auto-increment primary key pagination has no boundary loss',
      () async {
        const rowCount = BackupService.exportPageRows + 1;
        await source.batch((batch) {
          batch.insertAll(
            source.replaceRules,
            List<ReplaceRulesCompanion>.generate(
              rowCount,
              (index) => ReplaceRulesCompanion.insert(
                name: Value<String>('rule_$index'),
                pattern: Value<String>('pattern_$index'),
              ),
              growable: false,
            ),
          );
        });
        final path = p.join(tempDir.path, 'page_auto.zip');
        final backupStorage = storage();
        expect(
          (await BackupService(
            database: source,
            settings: FakeSettingsStore(),
            storage: backupStorage,
          ).backup(path)).success,
          isTrue,
        );

        final rows = await _readExportRows(
          backupStorage,
          path,
          'database/replace_rules.ndjson',
        );
        final ids = rows.map((row) => row['id']! as int).toList();
        final databaseIds = (await source.select(source.replaceRules).get())
            .map((row) => row.id)
            .toSet();
        expect(ids.toSet(), databaseIds);
        expect(ids, List<int>.from(ids)..sort());
        expect(ids, hasLength(rowCount));
      },
    );

    test('composite primary key pagination orders every key column', () async {
      const rowCount = BackupService.exportPageRows * 2 + 1;
      await source.batch((batch) {
        batch.insertAll(
          source.readRecords,
          List<ReadRecordsCompanion>.generate(rowCount, (index) {
            final reverse = rowCount - index - 1;
            return ReadRecordsCompanion.insert(
              deviceId: 'device_${(reverse % 3).toString().padLeft(2, '0')}',
              bookName: 'book_${reverse.toString().padLeft(3, '0')}',
            );
          }, growable: false),
        );
      });
      final path = p.join(tempDir.path, 'page_composite.zip');
      final backupStorage = storage();
      expect(
        (await BackupService(
          database: source,
          settings: FakeSettingsStore(),
          storage: backupStorage,
        ).backup(path)).success,
        isTrue,
      );

      final rows = await _readExportRows(
        backupStorage,
        path,
        'database/read_records.ndjson',
      );
      final keys = rows
          .map((row) => jsonEncode(<Object?>[row['deviceId'], row['bookName']]))
          .toList();
      final databaseKeys = (await source.select(source.readRecords).get())
          .map((row) => jsonEncode(<String>[row.deviceId, row.bookName]))
          .toSet();
      expect(keys.toSet(), databaseKeys);
      expect(keys, List<String>.from(keys)..sort());
      expect(keys, hasLength(rowCount));
    });

    test('entry limit accepts the exact boundary in both directions', () async {
      const limit = 1024;
      final input = File(p.join(tempDir.path, 'exact-entry.bin'));
      await input.writeAsBytes(List<int>.filled(limit, 0x41));
      final path = p.join(tempDir.path, 'exact-entry.zip');
      final backupStorage = storage(entryLimit: limit, totalLimit: limit);

      await backupStorage.writeStagedBackupAtomic(
        targetPath: path,
        entries: <String, File>{'payload.bin': input},
      );
      final staged = await backupStorage.stageBackup(path);
      try {
        expect(staged.files['payload.bin']!.size, limit);
      } finally {
        await staged.dispose();
      }
    });

    test(
      'entry limit rejects writer overflow and preserves old backup',
      () async {
        const limit = 1024;
        final input = File(p.join(tempDir.path, 'oversized-entry.bin'));
        await input.writeAsBytes(List<int>.filled(limit + 1, 0x42));
        final path = p.join(tempDir.path, 'old-backup.zip');
        final oldBytes = <int>[9, 8, 7, 6];
        await File(path).writeAsBytes(oldBytes);
        final backupStorage = storage(entryLimit: limit);

        await expectLater(
          backupStorage.writeStagedBackupAtomic(
            targetPath: path,
            entries: <String, File>{'payload.bin': input},
          ),
          throwsA(isA<BackupArchiveException>()),
        );
        expect(await File(path).readAsBytes(), oldBytes);
        expect(
          tempDir.listSync().where((entry) => entry.path.contains('.ziptmp.')),
          isEmpty,
        );
        expect(await stagingRoot.list().toList(), isEmpty);
      },
    );

    test('NDJSON export stops while an entry grows beyond its limit', () async {
      await source.batch((batch) {
        batch.insertAll(
          source.cacheEntries,
          List<CacheEntriesCompanion>.generate(
            12,
            (index) => CacheEntriesCompanion.insert(
              key: 'entry_$index',
              value: Value<String>('x' * 96),
            ),
            growable: false,
          ),
        );
      });
      final path = p.join(tempDir.path, 'entry-growth.zip');
      final oldBytes = <int>[5, 4, 3, 2];
      await File(path).writeAsBytes(oldBytes);
      final result = await BackupService(
        database: source,
        settings: FakeSettingsStore(),
        storage: storage(entryLimit: 512),
      ).backup(path);

      expect(result.success, isFalse);
      expect(result.error, contains('Backup entry exceeds limit'));
      expect(await File(path).readAsBytes(), oldBytes);
      expect(await stagingRoot.list().toList(), isEmpty);
    });

    test(
      'a generated v2 backup always passes the same size admission',
      () async {
        await _seedBook(source, url: 'book://small', name: 'small');
        final path = p.join(tempDir.path, 'same-admission.zip');
        final backupStorage = storage(entryLimit: 64 * 1024);
        final result = await BackupService(
          database: source,
          settings: FakeSettingsStore(),
          storage: backupStorage,
        ).backup(path);
        expect(result.success, isTrue, reason: result.error);

        final staged = await backupStorage.stageBackup(path);
        try {
          expect(
            staged.files,
            hasLength(BackupService.requiredDataFiles.length + 1),
          );
          expect(
            staged.files.values.every(
              (entry) => entry.size <= backupStorage.entryLimitBytes,
            ),
            isTrue,
          );
        } finally {
          await staged.dispose();
        }
        expect(
          independentlyReadStoredTestZip(await File(path).readAsBytes()),
          contains(BackupService.manifestFileName),
        );
      },
    );

    test(
      'streaming failures preserve old backup and current database and clean staging',
      () async {
        const rowCount = 192;
        await _seedLargeChapterContents(source, rowCount, 8 * 1024);
        final backupPath = p.join(tempDir.path, 'preserved.zip');
        final goodService = BackupService(
          database: source,
          settings: FakeSettingsStore(),
          storage: storage(),
        );
        expect((await goodService.backup(backupPath)).success, isTrue);
        final oldBackup = await File(backupPath).readAsBytes();

        final failedBackup = await BackupService(
          database: source,
          settings: FakeSettingsStore(),
          storage: storage(),
          operationHook: (phase) async {
            if (phase.startsWith(
              'backupPage:database/book_chapter_contents.ndjson:',
            )) {
              throw StateError('injected export failure');
            }
          },
        ).backup(backupPath);
        expect(failedBackup.success, isFalse);
        expect(await File(backupPath).readAsBytes(), oldBackup);
        expect(
          (await source.select(source.bookChapterContents).get()).length,
          rowCount,
        );

        await _seedBook(target, url: 'book://existing', name: 'existing');
        final failedRestore = await BackupService(
          database: target,
          settings: FakeSettingsStore(),
          storage: storage(),
          operationHook: (phase) async {
            if (phase.startsWith(
              'restoreBatch:database/book_chapter_contents.ndjson:',
            )) {
              throw StateError('injected restore failure');
            }
          },
        ).restore(backupPath);
        expect(failedRestore.success, isFalse);
        expect(await target.bookDao.getByBookUrl('book://existing'), isNotNull);
        expect(await target.bookDao.getByBookUrl('book://large'), isNull);
        expect(await target.select(target.bookChapterContents).get(), isEmpty);
        expect(await stagingRoot.list().toList(), isEmpty);
      },
      timeout: const Timeout(Duration(minutes: 2)),
    );
  });
}

Future<List<Map<String, dynamic>>> _readExportRows(
  BackupStorage storage,
  String backupPath,
  String entryPath,
) async {
  final staged = await storage.stageBackup(backupPath);
  try {
    final lines = await staged.files[entryPath]!.file.readAsLines();
    return lines
        .where((line) => line.isNotEmpty)
        .map((line) => jsonDecode(line) as Map<String, dynamic>)
        .toList(growable: false);
  } finally {
    await staged.dispose();
  }
}

Future<void> _seedLargeChapterContents(
  AppDatabase database,
  int rowCount,
  int payloadBytes,
) async {
  await _seedBook(database, url: 'book://large', name: 'large');
  final now = DateTime.utc(2026, 7, 15);
  final payload = 'x' * payloadBytes;
  await database.batch((batch) {
    batch.insertAll(
      database.bookChapterContents,
      List<BookChapterContentsCompanion>.generate(
        rowCount,
        (index) => BookChapterContentsCompanion.insert(
          bookUrl: 'book://large',
          chapterUrl: 'chapter://$index',
          chapterIndex: Value<int>(index),
          content: '$index:$payload',
          updatedAt: now,
        ),
        growable: false,
      ),
    );
  });
}

Future<void> _seedBook(
  AppDatabase database, {
  required String url,
  required String name,
}) async {
  final now = DateTime.utc(2026, 7, 15);
  await database.bookDao.insertBook(
    BooksCompanion.insert(
      bookUrl: url,
      name: Value<String>(name),
      author: const Value<String>('author'),
      latestChapterTime: now,
      lastCheckTime: now,
      lastReadTime: now,
      createdAt: now,
      updatedAt: now,
    ),
  );
}

Future<int> _lineCount(File file) async {
  var count = 0;
  await for (final chunk in file.openRead()) {
    for (final byte in chunk) {
      if (byte == 0x0a) count++;
    }
  }
  return count;
}

int _findCentralDirectory(List<int> bytes) {
  for (var index = bytes.length - 4; index >= 0; index--) {
    if (bytes[index] == 0x50 &&
        bytes[index + 1] == 0x4b &&
        bytes[index + 2] == 0x01 &&
        bytes[index + 3] == 0x02) {
      return index;
    }
  }
  throw StateError('ZIP central directory not found');
}

void _writeUint32Le(List<int> bytes, int offset, int value) {
  for (var index = 0; index < 4; index++) {
    bytes[offset + index] = (value >> (index * 8)) & 0xff;
  }
}

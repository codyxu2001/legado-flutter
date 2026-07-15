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

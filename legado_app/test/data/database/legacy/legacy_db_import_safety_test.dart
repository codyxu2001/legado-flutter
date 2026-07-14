import 'dart:io';

import 'package:drift/drift.dart' show QueryRow, Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:legado_app/data/database/app_database.dart';
import 'package:legado_app/data/database/legacy/legacy.dart';

import 'legacy_db_import_fixture.dart';

void main() {
  late AppDatabase targetDb;

  setUp(() => targetDb = AppDatabase(NativeDatabase.memory()));
  tearDown(() async => targetDb.close());

  group('LegacyDbImporter data safety', () {
    test('rejects active WAL sidecars without changing source files', () async {
      final fixture = buildLegacyFixture(
        tableData: {
          'cookies': [
            {'url': 'https://before.example', 'cookie': 'a=b'},
          ],
        },
      );
      addTearDown(fixture.dispose);
      fixture.db.execute('PRAGMA journal_mode = WAL');
      fixture.db.execute('INSERT INTO cookies (url, cookie) VALUES (?, ?)', [
        'https://wal.example',
        'c=d',
      ]);

      final paths = [
        fixture.path,
        '${fixture.path}-wal',
        '${fixture.path}-shm',
      ];
      expect(File(paths[1]).existsSync(), isTrue);
      expect(File(paths[2]).existsSync(), isTrue);
      final before = {
        for (final path in paths)
          path: (
            length: File(path).lengthSync(),
            modified: File(path).lastModifiedSync(),
          ),
      };

      await expectLater(
        LegacyDbImporter(
          targetDb,
        ).import(LegacyDbImportOptions(sourcePath: fixture.path)),
        throwsA(
          isA<LegacyDbImportException>().having(
            (error) => error.message,
            'message',
            contains('Unsafe legacy database snapshot'),
          ),
        ),
      );

      for (final path in paths) {
        expect(File(path).lengthSync(), before[path]!.length);
        expect(File(path).lastModifiedSync(), before[path]!.modified);
      }
      expect(await _count(targetDb, 'cookies'), 0);
      expect(File('${fixture.path}-journal').existsSync(), isFalse);
    });

    test('imports checkpointed WAL database without sidecars', () async {
      final fixture = buildLegacyFixture(
        tableData: {
          'cookies': [
            {'url': 'https://checkpointed.example', 'cookie': 'safe=true'},
          ],
        },
      );
      final sourcePath = fixture.path;
      addTearDown(() {
        final directory = File(sourcePath).parent;
        if (directory.existsSync()) directory.deleteSync(recursive: true);
      });

      final mode = fixture.db
          .select('PRAGMA journal_mode = WAL')
          .first
          .values
          .first;
      expect(mode.toString().toLowerCase(), 'wal');
      fixture.db.execute('PRAGMA wal_checkpoint(TRUNCATE)');
      fixture.db.close();

      for (final suffix in const ['-wal', '-shm', '-journal']) {
        expect(File(sourcePath + suffix).existsSync(), isFalse);
      }
      final source = File(sourcePath);
      final beforeLength = source.lengthSync();
      final beforeModified = source.lastModifiedSync();

      final report = await LegacyDbImporter(
        targetDb,
      ).import(LegacyDbImportOptions(sourcePath: sourcePath));

      expect(report.success, isTrue);
      expect(await _count(targetDb, 'cookies'), 1);
      expect(source.lengthSync(), beforeLength);
      expect(source.lastModifiedSync(), beforeModified);
      for (final suffix in const ['-wal', '-shm', '-journal']) {
        expect(File(sourcePath + suffix).existsSync(), isFalse);
      }
    });

    test('read-only open failure does not create source sidecars', () async {
      final directory = Directory.systemTemp.createTempSync(
        'legado_invalid_legacy_',
      );
      addTearDown(() => directory.deleteSync(recursive: true));
      final source = File('${directory.path}/legacy.db')
        ..writeAsBytesSync([0, 1, 2, 3, 4, 5]);
      final beforeBytes = source.readAsBytesSync();
      final beforeModified = source.lastModifiedSync();

      await expectLater(
        LegacyDbImporter(
          targetDb,
        ).import(LegacyDbImportOptions(sourcePath: source.path)),
        throwsA(isA<LegacyDbImportException>()),
      );

      expect(source.readAsBytesSync(), beforeBytes);
      expect(source.lastModifiedSync(), beforeModified);
      for (final suffix in const ['-wal', '-shm', '-journal']) {
        expect(File(source.path + suffix).existsSync(), isFalse);
      }
    });

    test('last derived-step failure rolls back all target tables', () async {
      final fixture = buildLegacyFixture(
        tableData: {
          'book_sources': [_sourceRow()],
          'books': [_bookRow(lastReadTime: 1234, totalChapterNum: 1)],
          'chapters': [_chapterRow()],
          'cookies': [
            {'url': 'https://transaction.example', 'cookie': 'a=b'},
          ],
        },
      );
      addTearDown(fixture.dispose);
      await targetDb.customStatement(
        'CREATE TRIGGER fail_progress BEFORE INSERT ON reading_progress '
        "BEGIN SELECT RAISE(ABORT, 'forced late failure'); END",
      );
      final tables = [
        'book_sources',
        'books',
        'book_chapters',
        'cookies',
        'book_group_members',
        'reading_progress',
      ];
      final before = {
        for (final table in tables) table: await _count(targetDb, table),
      };

      await expectLater(
        LegacyDbImporter(
          targetDb,
        ).import(LegacyDbImportOptions(sourcePath: fixture.path)),
        throwsA(isA<LegacyImportTransactionException>()),
      );

      for (final table in tables) {
        expect(
          await _count(targetDb, table),
          before[table],
          reason: '$table was not rolled back',
        );
      }
    });

    test('bookmarks preserve same position and stay idempotent', () async {
      final fixture = buildLegacyFixture(
        tableData: {
          'books': [_bookRow()],
          'bookmarks': [
            _bookmarkRow(time: 1000, note: 'first'),
            _bookmarkRow(time: 2000, note: 'second'),
          ],
        },
      );
      addTearDown(fixture.dispose);
      final importer = LegacyDbImporter(targetDb);

      for (var run = 0; run < 3; run++) {
        await importer.import(LegacyDbImportOptions(sourcePath: fixture.path));
      }

      final rows = await targetDb
          .customSelect(
            'SELECT created_at, note FROM bookmarks ORDER BY created_at',
          )
          .get();
      expect(rows, hasLength(2));
      expect(rows.map((row) => row.data['created_at']), [1000, 2000]);
      expect(rows.map((row) => row.data['note']), ['first', 'second']);
    });

    test('bookmarks preserve distinct note and content', () async {
      final fixture = buildLegacyFixture(
        tableData: {
          'books': [_bookRow()],
          'bookmarks': [
            _bookmarkRow(time: 1000, note: 'note-a', preview: 'content-a'),
            _bookmarkRow(time: 2000, note: 'note-b', preview: 'content-b'),
          ],
        },
      );
      addTearDown(fixture.dispose);

      await LegacyDbImporter(
        targetDb,
      ).import(LegacyDbImportOptions(sourcePath: fixture.path));

      final rows = await targetDb
          .customSelect(
            'SELECT content_preview, note FROM bookmarks ORDER BY created_at',
          )
          .get();
      expect(rows, hasLength(2));
      expect(rows[0].data['content_preview'], 'content-a');
      expect(rows[0].data['note'], 'note-a');
      expect(rows[1].data['content_preview'], 'content-b');
      expect(rows[1].data['note'], 'note-b');
    });

    test('same bookmark time with changed payload preserves target', () async {
      final fixture = buildLegacyFixture(
        tableData: {
          'books': [_bookRow()],
          'bookmarks': [
            _bookmarkRow(time: 3000, note: 'original', preview: 'before'),
          ],
        },
      );
      addTearDown(fixture.dispose);
      final importer = LegacyDbImporter(targetDb);
      await importer.import(LegacyDbImportOptions(sourcePath: fixture.path));

      fixture.db.execute(
        'UPDATE bookmarks SET content = ?, bookText = ? WHERE time = ?',
        ['changed', 'after', 3000],
      );
      final report = await importer.import(
        LegacyDbImportOptions(sourcePath: fixture.path),
      );

      final rows = await targetDb
          .customSelect(
            'SELECT content_preview, note FROM bookmarks WHERE created_at = 3000',
          )
          .get();
      expect(rows, hasLength(1));
      expect(rows.single.data['content_preview'], 'before');
      expect(rows.single.data['note'], 'original');
      final result = report.tableResults.singleWhere(
        (value) => value.legacyTable == 'bookmarks',
      );
      expect(result.rowsSkipped, 1);
      expect(
        result.fieldLosses.any(
          (warning) =>
              warning.contains('conflicts with an existing bookmark payload'),
        ),
        isTrue,
      );
    });

    test('replace_rules ignores legacy id and remains idempotent', () async {
      await targetDb.customStatement(
        'INSERT INTO replace_rules '
        '(id, name, pattern, replacement, scope_title, scope_content, '
        'enabled, is_regex, timeout_millisecond, sort_order) '
        "VALUES (7, 'target', 'target-pattern', 'target-replacement', "
        '0, 1, 1, 1, 3000, 0)',
      );
      final fixture = buildLegacyFixture(
        tableData: {
          'replace_rules': [_replaceRuleRow(id: 7)],
        },
      );
      addTearDown(fixture.dispose);
      final importer = LegacyDbImporter(targetDb);

      for (var run = 0; run < 3; run++) {
        await importer.import(LegacyDbImportOptions(sourcePath: fixture.path));
      }

      final rows = await targetDb
          .customSelect(
            'SELECT id, name, pattern FROM replace_rules ORDER BY id',
          )
          .get();
      expect(rows, hasLength(2));
      expect(rows.first.data['id'], 7);
      final imported = rows.singleWhere(
        (row) => row.data['name'] == 'legacy-rule',
      );
      expect(imported.data['id'], isNot(7));
      expect(imported.data['pattern'], 'legacy-pattern');
    });

    test('reading progress clamps index and restores chapter URL', () async {
      final fixture = buildLegacyFixture(
        tableData: {
          'books': [
            _bookRow(
              lastReadTime: 1700000000123,
              chapterIndex: 99,
              chapterPosition: 80,
              totalChapterNum: 2,
            ),
          ],
          'chapters': [_chapterRow(), _chapterRow(index: 1, url: 'chapter-1')],
        },
      );
      addTearDown(fixture.dispose);

      final report = await LegacyDbImporter(
        targetDb,
      ).import(LegacyDbImportOptions(sourcePath: fixture.path));

      final progress = await targetDb
          .customSelect(
            'SELECT * FROM reading_progress WHERE book_url = ?',
            variables: const [Variable<String>('book-1')],
          )
          .getSingle();
      expect(progress.data['chapter_index'], 1);
      expect(progress.data['position'], 80);
      expect(progress.data['chapter_url'], 'chapter-1');
      expect(progress.data['updated_at'], 1700000000123);
      final warnings = report.derivedResults
          .singleWhere((result) => result.stepName == 'derive_reading_progress')
          .warnings;
      expect(
        warnings.any((warning) => warning.contains('clamped to 1')),
        isTrue,
      );
    });

    test('reading progress never writes negative values', () async {
      final fixture = buildLegacyFixture(
        tableData: {
          'books': [
            _bookRow(
              lastReadTime: 1000,
              chapterIndex: -5,
              chapterPosition: -20,
              totalChapterNum: 1,
            ),
          ],
          'chapters': [_chapterRow()],
        },
      );
      addTearDown(fixture.dispose);

      await LegacyDbImporter(
        targetDb,
      ).import(LegacyDbImportOptions(sourcePath: fixture.path));

      final progress = await targetDb
          .customSelect(
            'SELECT chapter_index, position, chapter_url FROM reading_progress',
          )
          .getSingle();
      expect(progress.data['chapter_index'], 0);
      expect(progress.data['position'], 0);
      expect(progress.data['chapter_url'], 'chapter-0');
    });

    test('reading progress uses chapters when total count is zero', () async {
      final fixture = buildLegacyFixture(
        tableData: {
          'books': [
            _bookRow(lastReadTime: 1000, chapterIndex: 9, totalChapterNum: 0),
          ],
          'chapters': [_chapterRow(), _chapterRow(index: 2, url: 'chapter-2')],
        },
      );
      addTearDown(fixture.dispose);

      final report = await LegacyDbImporter(
        targetDb,
      ).import(LegacyDbImportOptions(sourcePath: fixture.path));

      final progress = await _single(
        targetDb,
        'reading_progress',
        'book_url',
        'book-1',
      );
      expect(progress.data['chapter_index'], 2);
      expect(progress.data['chapter_url'], 'chapter-2');
      expect(
        _progressWarnings(
          report,
        ).any((warning) => warning.contains('actual chapter index set')),
        isTrue,
      );
    });

    test(
      'reading progress prefers actual count below metadata count',
      () async {
        final fixture = buildLegacyFixture(
          tableData: {
            'books': [
              _bookRow(lastReadTime: 1000, chapterIndex: 4, totalChapterNum: 5),
            ],
            'chapters': [
              _chapterRow(),
              _chapterRow(index: 1, url: 'chapter-1'),
            ],
          },
        );
        addTearDown(fixture.dispose);

        await LegacyDbImporter(
          targetDb,
        ).import(LegacyDbImportOptions(sourcePath: fixture.path));

        final progress = await _single(
          targetDb,
          'reading_progress',
          'book_url',
          'book-1',
        );
        expect(progress.data['chapter_index'], 1);
        expect(progress.data['chapter_url'], 'chapter-1');
      },
    );

    test(
      'reading progress can recover beyond stale low metadata count',
      () async {
        final fixture = buildLegacyFixture(
          tableData: {
            'books': [
              _bookRow(lastReadTime: 1000, chapterIndex: 2, totalChapterNum: 1),
            ],
            'chapters': [
              _chapterRow(),
              _chapterRow(index: 1, url: 'chapter-1'),
              _chapterRow(index: 2, url: 'chapter-2'),
            ],
          },
        );
        addTearDown(fixture.dispose);

        await LegacyDbImporter(
          targetDb,
        ).import(LegacyDbImportOptions(sourcePath: fixture.path));

        final progress = await _single(
          targetDb,
          'reading_progress',
          'book_url',
          'book-1',
        );
        expect(progress.data['chapter_index'], 2);
        expect(progress.data['chapter_url'], 'chapter-2');
      },
    );

    test('reading progress resolves gaps to a preceding chapter', () async {
      final fixture = buildLegacyFixture(
        tableData: {
          'books': [
            _bookRow(lastReadTime: 1000, chapterIndex: 1, totalChapterNum: 2),
          ],
          'chapters': [_chapterRow(), _chapterRow(index: 2, url: 'chapter-2')],
        },
      );
      addTearDown(fixture.dispose);

      final report = await LegacyDbImporter(
        targetDb,
      ).import(LegacyDbImportOptions(sourcePath: fixture.path));

      final progress = await _single(
        targetDb,
        'reading_progress',
        'book_url',
        'book-1',
      );
      expect(progress.data['chapter_index'], 0);
      expect(progress.data['chapter_url'], 'chapter-0');
      expect(
        _progressWarnings(report).any(
          (warning) => warning.contains('corrected to recoverable index 0'),
        ),
        isTrue,
      );
    });

    test(
      'reading progress never fabricates URL for an empty chapter table',
      () async {
        final fixture = buildLegacyFixture(
          tableData: {
            'books': [
              _bookRow(lastReadTime: 1000, chapterIndex: 9, totalChapterNum: 0),
            ],
          },
        );
        addTearDown(fixture.dispose);

        final report = await LegacyDbImporter(
          targetDb,
        ).import(LegacyDbImportOptions(sourcePath: fixture.path));

        final progress = await _single(
          targetDb,
          'reading_progress',
          'book_url',
          'book-1',
        );
        expect(progress.data['chapter_index'], 0);
        expect(progress.data['chapter_url'], isNull);
        expect(
          _progressWarnings(report).any(
            (warning) => warning.contains('without a fabricated chapter_url'),
          ),
          isTrue,
        );
      },
    );

    test('imports core tables from the real Room v89 schema', () async {
      final fixture = buildRoomV89Fixture(
        tableData: {
          'book_sources': [_realSourceRow()],
          'books': [_bookRow()],
          'chapters': [_chapterRow()],
          'bookmarks': [_bookmarkRow(time: 4000, note: 'room bookmark')],
          'cookies': [
            {'url': 'https://room.example', 'cookie': 'room=true'},
          ],
          'replace_rules': [_realReplaceRuleRow()],
        },
      );
      addTearDown(fixture.dispose);

      final bookmarkColumns = fixture.db.select(
        'PRAGMA table_info("bookmarks")',
      );
      final timeColumn = bookmarkColumns.singleWhere(
        (row) => row['name'] == 'time',
      );
      expect(timeColumn['type'], 'INTEGER');
      expect(timeColumn['notnull'], 1);
      expect(timeColumn['pk'], 1);
      final chapterIndexes = fixture.db.select('PRAGMA index_list("chapters")');
      expect(
        chapterIndexes.any(
          (row) =>
              row['name'] == 'index_chapters_bookUrl_index' &&
              row['unique'] == 1,
        ),
        isTrue,
      );

      final report = await LegacyDbImporter(
        targetDb,
      ).import(LegacyDbImportOptions(sourcePath: fixture.path));

      expect(report.success, isTrue);
      expect(await _count(targetDb, 'book_sources'), 1);
      expect(await _count(targetDb, 'books'), 1);
      expect(await _count(targetDb, 'book_chapters'), 1);
      expect(await _count(targetDb, 'bookmarks'), 1);
      expect(await _count(targetDb, 'cookies'), 1);
      expect(await _count(targetDb, 'replace_rules'), 1);
    });

    test('books merge guards reading fields independently', () async {
      final fixture = buildLegacyFixture(
        tableData: {
          'books': [
            _bookRow(
              lastReadTime: 1000,
              chapterIndex: 1,
              chapterPosition: 10,
              lastCheckTime: 5000,
            ),
          ],
        },
      );
      addTearDown(fixture.dispose);
      final importer = LegacyDbImporter(targetDb);
      await importer.import(LegacyDbImportOptions(sourcePath: fixture.path));

      await targetDb.customStatement(
        "UPDATE books SET name = 'target-name', dur_chapter_index = 8, "
        'dur_chapter_pos = 888, last_read_time = 9000 '
        'WHERE book_url = ?',
        ['book-1'],
      );
      await targetDb.customStatement(
        'UPDATE reading_progress SET chapter_index = 8, position = 888, '
        'updated_at = 9000 WHERE book_url = ?',
        ['book-1'],
      );
      fixture.db.execute(
        "UPDATE books SET name = 'newer-metadata', lastCheckTime = 7000, "
        'durChapterIndex = 2, durChapterPos = 20, durChapterTime = 2000',
      );

      await importer.import(LegacyDbImportOptions(sourcePath: fixture.path));

      final book = await _single(targetDb, 'books', 'book_url', 'book-1');
      expect(book.data['name'], 'newer-metadata');
      expect(book.data['last_check_time'], 7000);
      expect(book.data['dur_chapter_index'], 8);
      expect(book.data['dur_chapter_pos'], 888);
      expect(book.data['last_read_time'], 9000);
    });

    test('per-table merge preserves newer target data', () async {
      final fixture = buildLegacyFixture(
        tableData: {
          'book_sources': [_sourceRow()],
          'books': [
            _bookRow(
              lastReadTime: 1000,
              lastCheckTime: 1000,
              latestChapterTime: 1000,
            ),
          ],
          'chapters': [_chapterRow(title: 'legacy-title')],
          'cookies': [
            {'url': 'https://merge.example', 'cookie': 'legacy-cookie'},
          ],
          'searchBooks': [_searchBookRow(time: 1000)],
        },
      );
      addTearDown(fixture.dispose);
      final importer = LegacyDbImporter(targetDb);
      await importer.import(LegacyDbImportOptions(sourcePath: fixture.path));

      await targetDb.customStatement(
        "UPDATE book_sources SET name = 'target-source', "
        'last_update_time = 9000 WHERE source_url = ?',
        ['source-1'],
      );
      await targetDb.customStatement(
        "UPDATE books SET name = 'target-book', last_read_time = 9000, "
        'last_check_time = 9000, latest_chapter_time = 9000 '
        'WHERE book_url = ?',
        ['book-1'],
      );
      await targetDb.customStatement(
        "UPDATE book_chapters SET title = 'target-title' "
        'WHERE book_url = ? AND chapter_index = 0',
        ['book-1'],
      );
      await targetDb.customStatement(
        "UPDATE cookies SET cookie = 'target-cookie' WHERE url = ?",
        ['https://merge.example'],
      );
      await targetDb.customStatement(
        "UPDATE searchBooks SET name = 'target-search', time = 9000 "
        'WHERE book_url = ?',
        ['search-book-1'],
      );

      await importer.import(LegacyDbImportOptions(sourcePath: fixture.path));

      expect(
        (await _single(
          targetDb,
          'book_sources',
          'source_url',
          'source-1',
        )).data['name'],
        'target-source',
      );
      expect(
        (await _single(targetDb, 'books', 'book_url', 'book-1')).data['name'],
        'target-book',
      );
      expect(
        (await _single(
          targetDb,
          'book_chapters',
          'book_url',
          'book-1',
        )).data['title'],
        'target-title',
      );
      expect(
        (await _single(
          targetDb,
          'cookies',
          'url',
          'https://merge.example',
        )).data['cookie'],
        'target-cookie',
      );
      expect(
        (await _single(
          targetDb,
          'searchBooks',
          'book_url',
          'search-book-1',
        )).data['name'],
        'target-search',
      );
    });

    test('cache and readRecord use conservative conflict handling', () async {
      final fixture = buildLegacyFixture(
        tableData: {
          'caches': [
            {'key': 'cache-1', 'value': 'legacy-cache', 'deadline': 9000},
          ],
          'readRecord': [
            {
              'deviceId': 'device-1',
              'bookName': 'Legacy Book',
              'readTime': 9000,
              'lastRead': 9000,
            },
          ],
        },
      );
      addTearDown(fixture.dispose);
      final importer = LegacyDbImporter(targetDb);

      await importer.import(LegacyDbImportOptions(sourcePath: fixture.path));
      expect(
        (await _single(
          targetDb,
          'cache_entries',
          'key',
          'cache-1',
        )).data['value'],
        'legacy-cache',
      );
      expect(
        (await _single(
          targetDb,
          'readRecord',
          'device_id',
          'device-1',
        )).data['read_time'],
        9000,
      );

      await targetDb.customStatement(
        "UPDATE cache_entries SET value = 'target-cache', deadline = 1 "
        "WHERE key = 'cache-1'",
      );
      await targetDb.customStatement(
        'UPDATE readRecord SET read_time = 1, last_read = 1 '
        "WHERE device_id = 'device-1' AND book_name = 'Legacy Book'",
      );

      final conflictReport = await importer.import(
        LegacyDbImportOptions(sourcePath: fixture.path),
      );
      await importer.import(LegacyDbImportOptions(sourcePath: fixture.path));

      expect(await _count(targetDb, 'cache_entries'), 1);
      expect(await _count(targetDb, 'readRecord'), 1);
      expect(
        (await _single(
          targetDb,
          'cache_entries',
          'key',
          'cache-1',
        )).data['value'],
        'target-cache',
      );
      expect(
        (await _single(
          targetDb,
          'readRecord',
          'device_id',
          'device-1',
        )).data['read_time'],
        1,
      );
      for (final table in const ['caches', 'readRecord']) {
        final result = conflictReport.tableResults.singleWhere(
          (value) => value.legacyTable == table,
        );
        expect(result.rowsSkipped, 1);
        expect(
          result.fieldLosses.any(
            (warning) => warning.contains('target conflict preserved'),
          ),
          isTrue,
        );
      }
    });
  });
}

Future<int> _count(AppDatabase db, String table) async {
  final row = await db
      .customSelect('SELECT count(*) AS c FROM "$table"')
      .getSingle();
  return row.data['c']! as int;
}

List<String> _progressWarnings(LegacyDbImportReport report) => report
    .derivedResults
    .singleWhere((result) => result.stepName == 'derive_reading_progress')
    .warnings;

Future<QueryRow> _single(
  AppDatabase db,
  String table,
  String key,
  String value,
) {
  return db
      .customSelect(
        'SELECT * FROM "$table" WHERE "$key" = ?',
        variables: [Variable<String>(value)],
      )
      .getSingle();
}

Map<String, Object?> _bookRow({
  int lastReadTime = 0,
  int chapterIndex = 0,
  int chapterPosition = 0,
  int totalChapterNum = 0,
  int lastCheckTime = 0,
  int latestChapterTime = 0,
}) {
  return {
    'bookUrl': 'book-1',
    'tocUrl': '',
    'origin': 'source-1',
    'originName': 'Source',
    'name': 'Legacy Book',
    'author': 'Author',
    'kind': null,
    'coverUrl': null,
    'intro': null,
    'type': 0,
    'group': 0,
    'latestChapterTitle': 'Latest',
    'latestChapterTime': latestChapterTime,
    'lastCheckTime': lastCheckTime,
    'totalChapterNum': totalChapterNum,
    'durChapterTitle': 'Current',
    'durChapterIndex': chapterIndex,
    'durChapterPos': chapterPosition,
    'durChapterTime': lastReadTime,
    'canUpdate': 1,
    'order': 0,
  };
}

Map<String, Object?> _sourceRow() {
  return {
    'bookSourceUrl': 'source-1',
    'bookSourceName': 'Legacy Source',
    'bookSourceGroup': 'default',
    'bookSourceType': 0,
    'customOrder': 0,
    'enabled': 1,
    'enabledExplore': 1,
    'header': null,
    'loginUrl': null,
    'variableComment': null,
    'lastUpdateTime': 1000,
    'exploreUrl': null,
    'searchUrl': null,
    'ruleSearch': null,
    'ruleBookInfo': null,
    'ruleToc': null,
    'ruleContent': null,
  };
}

Map<String, Object?> _chapterRow({
  int index = 0,
  String url = 'chapter-0',
  String title = 'Chapter',
}) {
  return {
    'url': url,
    'bookUrl': 'book-1',
    'title': title,
    'isVolume': 0,
    'baseUrl': '',
    'index': index,
    'isVip': 0,
    'isPay': 0,
    'resourceUrl': null,
    'wordCount': '100',
  };
}

Map<String, Object?> _bookmarkRow({
  required int time,
  required String note,
  String preview = 'preview',
}) {
  return {
    'time': time,
    'bookName': 'Legacy Book',
    'bookAuthor': 'Author',
    'chapterIndex': 0,
    'chapterPos': 10,
    'chapterName': 'Chapter',
    'bookText': preview,
    'content': note,
  };
}

Map<String, Object?> _replaceRuleRow({required int id}) {
  return {
    'id': id,
    'name': 'legacy-rule',
    'group': null,
    'pattern': 'legacy-pattern',
    'replacement': 'legacy-replacement',
    'scope': null,
    'scopeTitle': 0,
    'scopeContent': 1,
    'excludeScope': null,
    'enabled': 1,
    'isRegex': 1,
    'timeoutMillisecond': 3000,
    'sortOrder': 0,
  };
}

Map<String, Object?> _realSourceRow() {
  return {..._sourceRow(), 'respondTime': 180000, 'weight': 0};
}

Map<String, Object?> _realReplaceRuleRow() {
  return {
    'name': 'room-rule',
    'group': null,
    'pattern': 'room-pattern',
    'replacement': 'room-replacement',
    'scope': null,
    'scopeTitle': 0,
    'scopeContent': 1,
    'excludeScope': null,
    'isEnabled': 1,
    'isRegex': 1,
    'timeoutMillisecond': 3000,
    'sortOrder': 0,
  };
}

Map<String, Object?> _searchBookRow({required int time}) {
  return {
    'bookUrl': 'search-book-1',
    'origin': 'source-1',
    'originName': 'Source',
    'type': 0,
    'name': 'Legacy Search',
    'author': 'Search Author',
    'kind': null,
    'coverUrl': null,
    'intro': null,
    'wordCount': null,
    'latestChapterTitle': null,
    'tocUrl': '',
    'time': time,
    'variable': null,
    'originOrder': 0,
  };
}

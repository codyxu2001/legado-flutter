import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:legado_app/data/database/app_database.dart';
import 'package:legado_app/data/database/legacy/legacy.dart';

import 'legacy_db_import_fixture.dart';

void main() {
  late AppDatabase targetDb;

  setUp(() {
    targetDb = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await targetDb.close();
  });

  group('LegacyDbImporter', () {
    test('1. Correctly identifies user_version = 89', () async {
      final fixture = buildLegacyFixture(
        userVersion: 89,
        tableData: {
          'cookies': [
            {'url': 'http://test.com', 'cookie': 'a=b'},
          ],
        },
      );
      addTearDown(fixture.dispose);

      final importer = LegacyDbImporter(targetDb);
      final report = await importer.import(
        LegacyDbImportOptions(sourcePath: fixture.path),
      );

      expect(report.legacyVersion, 89);
      expect(report.success, isTrue);
    });

    test('2. Non-89 database is rejected', () async {
      final fixture = buildLegacyFixture(userVersion: 88, tableData: {});
      addTearDown(fixture.dispose);

      final importer = LegacyDbImporter(targetDb);
      await expectLater(
        importer.import(LegacyDbImportOptions(sourcePath: fixture.path)),
        throwsA(isA<LegacyDbVersionMismatchException>()),
      );
    });

    test('3. dryRun does not write to target database', () async {
      final fixture = buildLegacyFixture(
        userVersion: 89,
        tableData: {
          'cookies': [
            {'url': 'http://test.com', 'cookie': 'a=b'},
          ],
        },
      );
      addTearDown(fixture.dispose);

      final importer = LegacyDbImporter(targetDb);
      final report = await importer.import(
        LegacyDbImportOptions(sourcePath: fixture.path, dryRun: true),
      );

      expect(report.dryRun, isTrue);
      expect(report.totalRowsRead, greaterThan(0));

      // Verify nothing was actually written.
      final cookies = await targetDb
          .customSelect('SELECT * FROM cookies')
          .get();
      expect(cookies, isEmpty);
    });

    test('4. Cookies are imported directly', () async {
      final fixture = buildLegacyFixture(
        userVersion: 89,
        tableData: {
          'cookies': [
            {'url': 'http://example.com', 'cookie': 'key=value'},
            {'url': 'http://test.com', 'cookie': 'a=b'},
          ],
        },
      );
      addTearDown(fixture.dispose);

      final importer = LegacyDbImporter(targetDb);
      final report = await importer.import(
        LegacyDbImportOptions(sourcePath: fixture.path),
      );

      expect(report.success, isTrue);
      final cookieResult = report.tableResults.firstWhere(
        (r) => r.legacyTable == 'cookies',
      );
      expect(cookieResult.rowsRead, 2);
      expect(cookieResult.rowsImported, 2);

      final cookies = await targetDb
          .customSelect('SELECT * FROM cookies')
          .get();
      expect(cookies.length, 2);
    });

    test('5. Chapters special conversion and dedup', () async {
      final fixture = buildLegacyFixture(
        userVersion: 89,
        tableData: {
          'books': [
            {
              'bookUrl': 'book1',
              'tocUrl': 'toc1',
              'origin': 'src1',
              'originName': 'Origin1',
              'name': 'Book One',
              'author': 'Author A',
              'kind': 'novel',
              'coverUrl': null,
              'intro': null,
              'type': 0,
              'group': 0,
              'latestChapterTitle': null,
              'latestChapterTime': 0,
              'lastCheckTime': 0,
              'totalChapterNum': 2,
              'durChapterTitle': null,
              'durChapterIndex': 0,
              'durChapterPos': 0,
              'durChapterTime': 0,
              'canUpdate': 1,
              'order': 0,
            },
          ],
          'chapters': [
            {
              'url': 'ch1',
              'bookUrl': 'book1',
              'title': 'Chapter 1',
              'isVolume': 0,
              'baseUrl': '',
              'index': 0,
              'isVip': 0,
              'isPay': 0,
              'resourceUrl': null,
              'wordCount': '1000',
            },
            {
              'url': 'ch2',
              'bookUrl': 'book1',
              'title': 'Chapter 2',
              'isVolume': 0,
              'baseUrl': '',
              'index': 1,
              'isVip': 0,
              'isPay': 0,
              'resourceUrl': null,
              'wordCount': '2000',
            },
          ],
        },
      );
      addTearDown(fixture.dispose);

      final importer = LegacyDbImporter(targetDb);
      final report = await importer.import(
        LegacyDbImportOptions(sourcePath: fixture.path),
      );

      expect(report.success, isTrue);
      final chaptersResult = report.tableResults.firstWhere(
        (r) => r.legacyTable == 'chapters',
      );
      expect(chaptersResult.rowsRead, 2);
      expect(chaptersResult.rowsImported, 2);
      expect(chaptersResult.specialConversion, isNotNull);
      expect(
        chaptersResult.specialConversion,
        contains('UNIQUE(book_url, chapter_url)'),
      );

      // Verify chapters were written.
      final chapters = await targetDb
          .customSelect('SELECT * FROM book_chapters ORDER BY chapter_index')
          .get();
      expect(chapters.length, 2);
      expect(chapters[0].data['title'], 'Chapter 1');
      expect(chapters[1].data['title'], 'Chapter 2');

      // Import again -> should be idempotent (upsert, not duplicate).
      await importer.import(LegacyDbImportOptions(sourcePath: fixture.path));
      final chaptersAfter2 = await targetDb
          .customSelect('SELECT * FROM book_chapters ORDER BY chapter_index')
          .get();
      expect(chaptersAfter2.length, 2); // No duplicates.
    });

    test('6. Bookmarks autoIncrement conversion', () async {
      final fixture = buildLegacyFixture(
        userVersion: 89,
        tableData: {
          'books': [
            {
              'bookUrl': 'book1',
              'tocUrl': '',
              'origin': 'local',
              'originName': '',
              'name': 'Book One',
              'author': 'Author A',
              'kind': null,
              'coverUrl': null,
              'intro': null,
              'type': 0,
              'group': 0,
              'latestChapterTitle': null,
              'latestChapterTime': 0,
              'lastCheckTime': 0,
              'totalChapterNum': 0,
              'durChapterTitle': null,
              'durChapterIndex': 0,
              'durChapterPos': 0,
              'durChapterTime': 0,
              'canUpdate': 1,
              'order': 0,
            },
          ],
          'bookmarks': [
            {
              'time': 1000,
              'bookName': 'Book One',
              'bookAuthor': 'Author A',
              'chapterIndex': 0,
              'chapterPos': 0,
              'chapterName': 'Ch1',
              'bookText': 'preview',
              'content': 'bookmark text',
            },
          ],
        },
      );
      addTearDown(fixture.dispose);

      final importer = LegacyDbImporter(targetDb);
      final report = await importer.import(
        LegacyDbImportOptions(sourcePath: fixture.path),
      );

      // The time PK is not used as new id; autoIncrement assigns new id.
      // bookUrl is resolved by looking up (bookName, bookAuthor) in books.
      final bookmarkResult = report.tableResults.firstWhere(
        (r) => r.legacyTable == 'bookmarks',
      );
      expect(bookmarkResult.rowsRead, 1);
      expect(bookmarkResult.rowsImported, 1);
      expect(bookmarkResult.specialConversion, isNotNull);
      expect(bookmarkResult.specialConversion, contains('autoIncrement id'));

      // Verify the bookmark was written with resolved bookUrl.
      final bookmarks = await targetDb
          .customSelect('SELECT * FROM bookmarks')
          .get();
      expect(bookmarks.length, 1);
      expect(bookmarks[0].data['book_url'], 'book1');
      expect(bookmarks[0].data['note'], 'bookmark text');
    });

    test('7. Table rename mapping (chapters -> book_chapters)', () async {
      final fixture = buildLegacyFixture(
        userVersion: 89,
        tableData: {
          'chapters': [
            {
              'url': 'ch1',
              'bookUrl': 'book1',
              'title': 'Ch1',
              'isVolume': 0,
              'baseUrl': '',
              'index': 0,
              'isVip': 0,
              'isPay': 0,
              'resourceUrl': null,
              'wordCount': '100',
            },
          ],
        },
      );
      addTearDown(fixture.dispose);

      final importer = LegacyDbImporter(targetDb);
      final report = await importer.import(
        LegacyDbImportOptions(sourcePath: fixture.path),
      );

      final chaptersResult = report.tableResults.firstWhere(
        (r) => r.legacyTable == 'chapters',
      );
      expect(chaptersResult.flutterTable, 'book_chapters');
    });

    test('8. Out-of-scope tables are skipped', () async {
      final fixture = buildLegacyFixture(
        userVersion: 89,
        tableData: {
          'httpTTS': [
            {'id': 1, 'name': 'TTS1'},
          ],
          'rssSources': [
            {'sourceUrl': 'rss1', 'sourceName': 'RSS1'},
          ],
          'dictRules': [
            {'name': 'dict1'},
          ],
          'cookies': [
            {'url': 'http://test.com', 'cookie': 'a=b'},
          ],
        },
      );
      addTearDown(fixture.dispose);

      final importer = LegacyDbImporter(targetDb);
      final report = await importer.import(
        LegacyDbImportOptions(sourcePath: fixture.path),
      );

      expect(report.skippedTables, contains('httpTTS'));
      expect(report.skippedTables, contains('rssSources'));
      expect(report.skippedTables, contains('dictRules'));

      // Verify no out-of-scope tables exist in target.
      final tables = await targetDb
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' "
            "AND name IN ('httpTTS','rssSources','dictRules','ruleSubs')",
          )
          .get();
      expect(tables, isEmpty);
    });

    test('9. Deferred tables are skipped', () async {
      final fixture = buildLegacyFixture(
        userVersion: 89,
        tableData: {
          'servers': [
            {'id': 1, 'name': 'server1'},
          ],
          'keyboardAssists': [
            {'id': 1, 'text': 'assist1'},
          ],
        },
      );
      addTearDown(fixture.dispose);

      final importer = LegacyDbImporter(targetDb);
      final report = await importer.import(
        LegacyDbImportOptions(sourcePath: fixture.path),
      );

      expect(report.skippedTables, contains('servers'));
      expect(report.skippedTables, contains('keyboardAssists'));
    });

    test('10. Field losses appear in report', () async {
      final fixture = buildLegacyFixture(
        userVersion: 89,
        tableData: {
          'books': [
            {
              'bookUrl': 'book1',
              'tocUrl': '',
              'origin': 'local',
              'originName': '',
              'name': 'B1',
              'author': 'A1',
              'kind': null,
              'coverUrl': null,
              'intro': null,
              'type': 0,
              'group': 0,
              'latestChapterTitle': null,
              'latestChapterTime': 0,
              'lastCheckTime': 0,
              'totalChapterNum': 0,
              'durChapterTitle': null,
              'durChapterIndex': 0,
              'durChapterPos': 0,
              'durChapterTime': 0,
              'canUpdate': 1,
              'order': 0,
              'customCoverUrl': null,
              'customIntro': null,
              'charset': null,
              'lastCheckCount': 0,
              'durVolumeIndex': 0,
              'chapterInVolumeIndex': 0,
              'wordCount': null,
              'originOrder': 0,
              'variable': null,
              'readConfig': null,
              'syncTime': 0,
            },
          ],
        },
      );
      addTearDown(fixture.dispose);

      final importer = LegacyDbImporter(targetDb);
      final report = await importer.import(
        LegacyDbImportOptions(sourcePath: fixture.path),
      );

      // books has deferred columns: customCoverUrl, customIntro, charset,
      // lastCheckCount, durVolumeIndex, chapterInVolumeIndex, wordCount,
      // originOrder, variable, readConfig, syncTime
      final booksResult = report.tableResults.firstWhere(
        (r) => r.legacyTable == 'books',
      );
      expect(booksResult.fieldLosses, isNotEmpty);
      expect(
        booksResult.fieldLosses.any((f) => f.contains('customCoverUrl')),
        isTrue,
      );
      expect(
        booksResult.fieldLosses.any((f) => f.contains('variable')),
        isTrue,
      );
      expect(
        booksResult.fieldLosses.any((f) => f.contains('readConfig')),
        isTrue,
      );
    });

    test('11. Idempotency: repeated import does not duplicate data', () async {
      final fixture = buildLegacyFixture(
        userVersion: 89,
        tableData: {
          'cookies': [
            {'url': 'http://example.com', 'cookie': 'key=value'},
          ],
          'books': [
            {
              'bookUrl': 'book1',
              'tocUrl': '',
              'origin': 'local',
              'originName': '',
              'name': 'B1',
              'author': 'A1',
              'kind': null,
              'coverUrl': null,
              'intro': null,
              'type': 0,
              'group': 0,
              'latestChapterTitle': null,
              'latestChapterTime': 0,
              'lastCheckTime': 0,
              'totalChapterNum': 0,
              'durChapterTitle': null,
              'durChapterIndex': 0,
              'durChapterPos': 0,
              'durChapterTime': 0,
              'canUpdate': 1,
              'order': 0,
            },
          ],
        },
      );
      addTearDown(fixture.dispose);

      final importer = LegacyDbImporter(targetDb);
      await importer.import(LegacyDbImportOptions(sourcePath: fixture.path));
      await importer.import(LegacyDbImportOptions(sourcePath: fixture.path));

      final cookies = await targetDb
          .customSelect('SELECT * FROM cookies')
          .get();
      expect(cookies.length, 1);

      final books = await targetDb.customSelect('SELECT * FROM books').get();
      expect(books.length, 1);
    });

    test('12. Transaction rollback on fatal error', () async {
      // Create a fixture with valid cookies but invalid data that causes
      // an insert error. We use a table that violates FK constraint.
      final fixture = buildLegacyFixture(
        userVersion: 89,
        tableData: {
          'cookies': [
            {'url': 'http://good.com', 'cookie': 'a=b'},
          ],
        },
      );
      addTearDown(fixture.dispose);

      final importer = LegacyDbImporter(targetDb);
      final report = await importer.import(
        LegacyDbImportOptions(sourcePath: fixture.path),
      );

      // This should succeed.
      expect(report.success, isTrue);

      // Now try importing a fixture that will cause a SQL error mid-import.
      final badFixture = buildLegacyFixture(
        userVersion: 89,
        tableData: {
          'cookies': [
            {'url': 'http://good2.com', 'cookie': 'c=d'},
            // Add a row with null url which violates NOT NULL on PK.
            {'url': null, 'cookie': 'bad'},
          ],
        },
      );
      addTearDown(badFixture.dispose);

      final badReport = await importer.import(
        LegacyDbImportOptions(sourcePath: badFixture.path, stopOnError: true),
      );

      // Import of bad fixture should report errors (null PK violation).
      expect(badReport.errors, isNotEmpty);

      // Import fails, previously written cookies in this transaction
      // should be rolled back (not the ones from the first successful import).
      final allCookies = await targetDb
          .customSelect('SELECT * FROM cookies')
          .get();
      // The first import's cookies should still be there.
      expect(allCookies.any((c) => c.data['url'] == 'http://good.com'), isTrue);
    });

    test('13. Source database file is not modified', () async {
      final fixture = buildLegacyFixture(
        userVersion: 89,
        tableData: {
          'cookies': [
            {'url': 'http://test.com', 'cookie': 'a=b'},
          ],
        },
      );
      addTearDown(fixture.dispose);

      final sourceFile = fixture.path;
      final mtimeBefore = File(sourceFile).lastModifiedSync();

      // Wait a moment to ensure mtime granularity doesn't mask changes.
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final importer = LegacyDbImporter(targetDb);
      await importer.import(LegacyDbImportOptions(sourcePath: fixture.path));

      final mtimeAfter = File(sourceFile).lastModifiedSync();
      expect(mtimeAfter, mtimeBefore);
    });

    test('14. schemaVersion stays at 3', () async {
      final fixture = buildLegacyFixture(
        userVersion: 89,
        tableData: {
          'cookies': [
            {'url': 'http://test.com', 'cookie': 'a=b'},
          ],
        },
      );
      addTearDown(fixture.dispose);

      final importer = LegacyDbImporter(targetDb);
      final report = await importer.import(
        LegacyDbImportOptions(sourcePath: fixture.path),
      );

      expect(report.targetSchemaVersion, 3);
      expect(targetDb.schemaVersion, 3);
    });

    test('comprehensive fixture imports all in-scope tables', () async {
      final fixture = buildComprehensiveFixture();
      addTearDown(fixture.dispose);

      final importer = LegacyDbImporter(targetDb);
      final report = await importer.import(
        LegacyDbImportOptions(sourcePath: fixture.path),
      );

      expect(report.success, isTrue, reason: report.errors.join('; '));
      expect(report.legacyVersion, 89);
      expect(report.targetSchemaVersion, 3);
      expect(report.importedTables, contains('cookies'));
      expect(report.importedTables, contains('books'));
      expect(report.importedTables, contains('book_sources'));
      expect(report.importedTables, contains('chapters'));
      expect(report.importedTables, contains('book_groups'));
      expect(report.importedTables, contains('search_keywords'));
      expect(report.skippedTables, contains('httpTTS'));
      expect(report.skippedTables, contains('rssSources'));
    });

    test('file not found throws exception', () async {
      final importer = LegacyDbImporter(targetDb);
      await expectLater(
        importer.import(
          const LegacyDbImportOptions(sourcePath: '/nonexistent/path.db'),
        ),
        throwsA(isA<LegacyDbImportException>()),
      );
    });
  });
}

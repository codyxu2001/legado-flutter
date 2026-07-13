/// Test fixture builder for LegacyDbImporter tests (C9).
///
/// Creates temporary SQLite database files that simulate the legacy Android
/// Room v89 schema with test data. The fixture is written to a temp file and
/// can be passed to [LegacyDbImporter.import].
library;

import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

/// A built legacy fixture database.
class LegacyDbFixture {
  LegacyDbFixture(this.path, this.db);

  /// Path to the temp file containing the fixture database.
  final String path;

  /// The open sqlite3 connection (for further manipulation in tests).
  final Database db;

  /// Close and delete the fixture file.
  void dispose() {
    db.close();
    final f = File(path);
    if (f.existsSync()) f.deleteSync();
    final dir = f.parent;
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }
}

/// Creates a legacy Room v89 fixture database with test data.
///
/// [tableData] maps legacy table names to lists of row maps.
/// Only the tables provided in [tableData] are created and populated.
/// Tables not in [tableData] are not created.
LegacyDbFixture buildLegacyFixture({
  Map<String, List<Map<String, Object?>>> tableData = const {},
  int userVersion = 89,
}) {
  final tempDir = Directory.systemTemp;
  final tempDirResult = tempDir.createTempSync('legado_legacy_fixture_');
  final dbPath = '${tempDirResult.path}/legacy.db';

  final db = sqlite3.open(dbPath);

  // Set user_version.
  db.execute('PRAGMA user_version = $userVersion');

  // Create and populate tables.
  for (final entry in tableData.entries) {
    final tableName = entry.key;
    final rows = entry.value;
    if (rows.isEmpty) {
      _createTableStub(db, tableName);
      continue;
    }
    // Create table based on first row's columns.
    final firstRow = rows.first;
    final cols = firstRow.keys.map((c) => '"$c" TEXT').join(', ');
    db.execute('CREATE TABLE "$tableName" ($cols)');

    // Insert data.
    for (final row in rows) {
      final colNames = row.keys.map((c) => '"$c"').join(', ');
      final placeholders = List.filled(row.length, '?').join(', ');
      final values = row.values.toList();
      db.execute(
        'INSERT INTO "$tableName" ($colNames) VALUES ($placeholders)',
        values,
      );
    }
  }

  return LegacyDbFixture(dbPath, db);
}

/// Creates an empty table stub (for testing "table exists but empty").
void _createTableStub(Database db, String tableName) {
  db.execute('CREATE TABLE "$tableName" (col1 TEXT)');
}

/// Builds a fixture with a comprehensive set of in-scope test data.
LegacyDbFixture buildComprehensiveFixture({int userVersion = 89}) {
  return buildLegacyFixture(
    userVersion: userVersion,
    tableData: {
      'books': [
        {
          'bookUrl': 'book1',
          'tocUrl': 'toc1',
          'origin': 'source1',
          'originName': 'Origin1',
          'name': 'Book One',
          'author': 'Author A',
          'kind': 'novel',
          'coverUrl': 'http://cover1.png',
          'intro': 'Intro 1',
          'type': 0,
          'group': 1,
          'latestChapterTitle': 'Ch1',
          'latestChapterTime': 1000,
          'lastCheckTime': 2000,
          'totalChapterNum': 10,
          'durChapterTitle': 'Ch1',
          'durChapterIndex': 0,
          'durChapterPos': 0,
          'durChapterTime': 1500,
          'canUpdate': 1,
          'order': 0,
          'customTag': 'tag1',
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
      'book_sources': [
        {
          'bookSourceUrl': 'src1',
          'bookSourceName': 'Source1',
          'bookSourceGroup': 'group1',
          'bookSourceType': 0,
          'customOrder': 0,
          'enabled': 1,
          'enabledExplore': 1,
          'header': '{}',
          'loginUrl': null,
          'variableComment': null,
          'lastUpdateTime': 1000,
          'exploreUrl': 'http://explore',
          'searchUrl': 'http://search',
          'ruleSearch': '{}',
          'ruleBookInfo': '{}',
          'ruleToc': '{}',
          'ruleContent': '{}',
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
      'bookmarks': [
        {
          'time': 1000,
          'bookName': 'Book One',
          'bookAuthor': 'Author A',
          'chapterIndex': 0,
          'chapterPos': 0,
          'chapterName': 'Ch1',
          'bookText': 'preview text',
          'content': 'bookmark content',
        },
      ],
      'cookies': [
        {'url': 'http://example.com', 'cookie': 'key=value'},
        {'url': 'http://test.com', 'cookie': 'a=b'},
      ],
      'book_groups': [
        {
          'groupId': 1,
          'groupName': 'Group1',
          'cover': null,
          'order': 0,
          'enableRefresh': 1,
          'show': 1,
          'bookSort': -1,
          'onlyUpdateRead': 0,
        },
      ],
      'search_keywords': [
        {'word': 'keyword1', 'lastSearchTime': 1000, 'count': 5},
      ],
      'replace_rules': [
        {
          'id': 1,
          'name': 'Rule1',
          'group': null,
          'pattern': 'old',
          'replacement': 'new',
          'scope': null,
          'scopeTitle': 0,
          'scopeContent': 1,
          'excludeScope': null,
          'enabled': 1,
          'isRegex': 1,
          'timeoutMillisecond': 3000,
          'sortOrder': 0,
        },
      ],
      'httpTTS': [
        {'id': 1, 'name': 'TTS1', 'url': 'http://tts'},
      ],
      'rssSources': [
        {'sourceUrl': 'rss1', 'sourceName': 'RSS1'},
      ],
    },
  );
}

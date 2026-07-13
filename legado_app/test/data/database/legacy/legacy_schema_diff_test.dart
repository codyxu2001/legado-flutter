import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/legacy/legacy.dart';

void main() {
  group('LegacySchemaDiffResult', () {
    final result = validateLegacySchema();

    test('legacy schema version is 89', () {
      expect(result.legacySchemaVersion, 89);
    });

    test('flutter schema version is NOT 89', () {
      expect(result.flutterSchemaVersion, isNot(89));
    });

    test('flutter schema version is current (3)', () {
      expect(result.flutterSchemaVersion, 3);
    });

    test('has diff for all 22 legacy relations', () {
      expect(result.tableDiffs.length, 22);
    });

    test('has no validation errors', () {
      expect(result.errors, isEmpty, reason: result.errors.join('\n'));
    });

    test('summary is non-empty', () {
      expect(result.summary, isNotEmpty);
    });
  });

  group('in-scope table diffs', () {
    final result = validateLegacySchema();
    final inScopeDiffs = result.tableDiffs
        .where(
          (d) =>
              d.kind != LegacyTableDiffKind.ignoredOutOfScope &&
              d.kind != LegacyTableDiffKind.deferred &&
              d.kind != LegacyTableDiffKind.ignored,
        )
        .toList();

    test('all 12 in-scope tables have a flutterTable target', () {
      for (final d in inScopeDiffs) {
        expect(
          d.flutterTable,
          isNotNull,
          reason: '${d.legacyTable} should have flutterTable',
        );
      }
    });

    test('renamed tables are identified', () {
      final renamed = result.tableDiffs
          .where((d) => d.kind == LegacyTableDiffKind.renamed)
          .map((d) => d.legacyTable)
          .toSet();
      expect(
        renamed,
        containsAll(<String>[
          'chapters', // -> book_chapters
          'search_keywords', // -> search_history
          'caches', // -> cache_entries
        ]),
      );
    });

    test('books table is matched (not renamed)', () {
      final books = result.tableDiffs.firstWhere(
        (d) => d.legacyTable == 'books',
      );
      expect(books.kind, LegacyTableDiffKind.matched);
      expect(books.flutterTable, 'books');
    });

    test('all in-scope tables have column diffs', () {
      for (final d in inScopeDiffs) {
        expect(
          d.columnDiffs,
          isNotEmpty,
          reason: '${d.legacyTable} should have column diffs',
        );
      }
    });
  });

  group('out-of-scope tables', () {
    final result = validateLegacySchema();
    final outOfScope = result.tableDiffs
        .where((d) => d.kind == LegacyTableDiffKind.ignoredOutOfScope)
        .toList();

    test('includes httpTTS, rssSources, dictRules, ruleSubs', () {
      final names = outOfScope.map((d) => d.legacyTable).toSet();
      expect(
        names,
        containsAll(<String>[
          'httpTTS',
          'rssSources',
          'rssArticles',
          'rssReadRecords',
          'rssStars',
          'dictRules',
          'ruleSubs',
        ]),
      );
    });

    test('all out-of-scope tables must be skipped', () {
      for (final d in outOfScope) {
        expect(
          d.readiness,
          ImporterReadiness.mustSkip,
          reason: '${d.legacyTable} must be skipped',
        );
      }
    });

    test('all out-of-scope columns are ignoredOutOfScope', () {
      for (final d in outOfScope) {
        for (final col in d.columnDiffs) {
          expect(
            col.kind,
            LegacyColumnDiffKind.ignoredOutOfScope,
            reason: '${d.legacyTable}.${col.legacyColumn.name}',
          );
        }
      }
    });

    test('out-of-scope tables do not produce missing schema errors', () {
      // TTS/RSS/dict/ruleSubs should NOT generate "missingFlutterTable" errors
      final ttsRelated = result.errors
          .where(
            (e) =>
                e.contains('httpTTS') ||
                e.contains('rss') ||
                e.contains('dictRules') ||
                e.contains('ruleSubs'),
          )
          .toList();
      expect(
        ttsRelated,
        isEmpty,
        reason: 'out-of-scope tables should not produce errors',
      );
    });
  });

  group('deferred tables', () {
    final result = validateLegacySchema();
    final deferred = result.tableDiffs
        .where((d) => d.kind == LegacyTableDiffKind.deferred)
        .toList();

    test('includes servers and keyboardAssists', () {
      final names = deferred.map((d) => d.legacyTable).toSet();
      expect(names, containsAll(<String>['servers', 'keyboardAssists']));
    });

    test('all deferred tables must be skipped', () {
      for (final d in deferred) {
        expect(d.readiness, ImporterReadiness.mustSkip);
      }
    });

    test('all deferred columns are deferred', () {
      for (final d in deferred) {
        for (final col in d.columnDiffs) {
          expect(
            col.kind,
            LegacyColumnDiffKind.deferred,
            reason: '${d.legacyTable}.${col.legacyColumn.name}',
          );
        }
      }
    });
  });

  group('column diff validation', () {
    final result = validateLegacySchema();

    test('books.bookUrl -> book_url is matched', () {
      final books = result.tableDiffs.firstWhere(
        (d) => d.legacyTable == 'books',
      );
      final bookUrlDiff = books.columnDiffs.firstWhere(
        (d) => d.legacyColumn.name == 'bookUrl',
      );
      expect(bookUrlDiff.kind, LegacyColumnDiffKind.matched);
      expect(bookUrlDiff.flutterColumn, 'book_url');
    });

    test('book_sources.bookSourceUrl -> source_url is renamed', () {
      final sources = result.tableDiffs.firstWhere(
        (d) => d.legacyTable == 'book_sources',
      );
      final urlDiff = sources.columnDiffs.firstWhere(
        (d) => d.legacyColumn.name == 'bookSourceUrl',
      );
      expect(urlDiff.kind, LegacyColumnDiffKind.renamed);
      expect(urlDiff.flutterColumn, 'source_url');
    });

    test('chapters.url -> chapter_url is renamed', () {
      final chapters = result.tableDiffs.firstWhere(
        (d) => d.legacyTable == 'chapters',
      );
      final urlDiff = chapters.columnDiffs.firstWhere(
        (d) => d.legacyColumn.name == 'url',
      );
      expect(urlDiff.kind, LegacyColumnDiffKind.renamed);
      expect(urlDiff.flutterColumn, 'chapter_url');
    });

    test('search_keywords.word -> keyword is renamed', () {
      final keywords = result.tableDiffs.firstWhere(
        (d) => d.legacyTable == 'search_keywords',
      );
      final wordDiff = keywords.columnDiffs.firstWhere(
        (d) => d.legacyColumn.name == 'word',
      );
      expect(wordDiff.kind, LegacyColumnDiffKind.renamed);
      expect(wordDiff.flutterColumn, 'keyword');
    });

    test('deferred columns are marked deferred', () {
      final books = result.tableDiffs.firstWhere(
        (d) => d.legacyTable == 'books',
      );
      final readConfig = books.columnDiffs
          .where((d) => d.kind == LegacyColumnDiffKind.deferred)
          .toList();
      expect(
        readConfig,
        isNotEmpty,
        reason: 'books should have deferred columns (readConfig/variable/etc)',
      );
    });

    test('out-of-scope columns are marked ignoredOutOfScope', () {
      final chapters = result.tableDiffs.firstWhere(
        (d) => d.legacyTable == 'chapters',
      );
      final imgUrl = chapters.columnDiffs
          .where((d) => d.kind == LegacyColumnDiffKind.ignoredOutOfScope)
          .toList();
      expect(
        imgUrl,
        isNotEmpty,
        reason: 'chapters should have ignoredOutOfScope columns (imgUrl)',
      );
    });
  });

  group('importer readiness', () {
    final result = validateLegacySchema();

    test('books is ready to import or has field loss', () {
      final books = result.tableDiffs.firstWhere(
        (d) => d.legacyTable == 'books',
      );
      expect(
        books.readiness == ImporterReadiness.readyToImport ||
            books.readiness == ImporterReadiness.importWithFieldLoss ||
            books.readiness == ImporterReadiness.needsSpecialConversion,
        isTrue,
        reason: 'books readiness: ${books.readiness}',
      );
    });

    test('book_sources is ready to import or has field loss', () {
      final sources = result.tableDiffs.firstWhere(
        (d) => d.legacyTable == 'book_sources',
      );
      expect(
        sources.readiness == ImporterReadiness.readyToImport ||
            sources.readiness == ImporterReadiness.importWithFieldLoss ||
            sources.readiness == ImporterReadiness.needsSpecialConversion,
        isTrue,
        reason: 'book_sources readiness: ${sources.readiness}',
      );
    });

    test('chapters needs special conversion (composite key -> unique)', () {
      final chapters = result.tableDiffs.firstWhere(
        (d) => d.legacyTable == 'chapters',
      );
      expect(
        chapters.readiness,
        ImporterReadiness.needsSpecialConversion,
        reason: 'chapters PK: composite -> autoIncrement id + UNIQUE',
      );
    });

    test(
      'bookmarks needs special conversion (time PK -> autoIncrement id)',
      () {
        final bookmarks = result.tableDiffs.firstWhere(
          (d) => d.legacyTable == 'bookmarks',
        );
        expect(
          bookmarks.readiness,
          ImporterReadiness.needsSpecialConversion,
          reason: 'bookmarks PK: time -> autoIncrement id',
        );
      },
    );

    test('httpTTS must be skipped', () {
      final tts = result.tableDiffs.firstWhere(
        (d) => d.legacyTable == 'httpTTS',
      );
      expect(tts.readiness, ImporterReadiness.mustSkip);
    });

    test('rssSources must be skipped', () {
      final rss = result.tableDiffs.firstWhere(
        (d) => d.legacyTable == 'rssSources',
      );
      expect(rss.readiness, ImporterReadiness.mustSkip);
    });

    test('cookies is ready to import', () {
      final cookies = result.tableDiffs.firstWhere(
        (d) => d.legacyTable == 'cookies',
      );
      expect(
        cookies.readiness,
        ImporterReadiness.readyToImport,
        reason: 'cookies readiness: ${cookies.readiness}',
      );
    });

    test('search_history (search_keywords) readiness is classified', () {
      final keywords = result.tableDiffs.firstWhere(
        (d) => d.legacyTable == 'search_keywords',
      );
      expect(
        keywords.readiness,
        isNot(ImporterReadiness.mustSkip),
        reason: 'search_keywords should be importable',
      );
    });
  });

  group('flutter schema metadata', () {
    test('has 16 tables', () {
      expect(flutterDriftSchema.length, 16);
    });

    test('all table names are unique', () {
      final names = flutterDriftSchema.map((t) => t.name).toList();
      expect(names.toSet().length, names.length);
    });

    test('includes readRecord (camelCase)', () {
      expect(flutterDriftSchema.any((t) => t.name == 'readRecord'), isTrue);
    });

    test('includes searchBooks (camelCase)', () {
      expect(flutterDriftSchema.any((t) => t.name == 'searchBooks'), isTrue);
    });

    test('includes txtTocRules (camelCase)', () {
      expect(flutterDriftSchema.any((t) => t.name == 'txtTocRules'), isTrue);
    });

    test('flutterTable lookup works', () {
      expect(flutterTable('books'), isNotNull);
      expect(flutterTable('nonexistent'), isNull);
    });

    test('books has book_url column', () {
      final books = flutterTable('books')!;
      expect(books.column('book_url'), isNotNull);
    });

    test('book_sources has source_url column', () {
      final sources = flutterTable('book_sources')!;
      expect(sources.column('source_url'), isNotNull);
    });
  });

  group('no unknown flutter targets', () {
    final result = validateLegacySchema();

    test('every mapped flutterTable exists in drift schema', () {
      for (final d in result.tableDiffs) {
        if (d.flutterTable != null) {
          expect(
            flutterTable(d.flutterTable!),
            isNotNull,
            reason:
                'Unknown flutter table: ${d.flutterTable} (from ${d.legacyTable})',
          );
        }
      }
    });
  });
}

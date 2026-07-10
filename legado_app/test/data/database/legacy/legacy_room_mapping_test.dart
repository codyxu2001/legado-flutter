import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/legacy/legacy.dart';

void main() {
  group('legacy_room_mapping', () {
    test('tablesWithFlutterCounterpart excludes out-of-scope and deferred', () {
      final names = tablesWithFlutterCounterpart().map((t) => t.name).toSet();
      expect(names, isNot(contains('httpTTS')));
      expect(names, isNot(contains('rssSources')));
      expect(names, isNot(contains('rssArticles')));
      expect(names, isNot(contains('rssReadRecords')));
      expect(names, isNot(contains('rssStars')));
      expect(names, isNot(contains('dictRules')));
      expect(names, isNot(contains('ruleSubs')));
      expect(names, isNot(contains('servers')));
      expect(names, isNot(contains('keyboardAssists')));
      expect(names, isNot(contains('book_sources_part')));
    });

    test('tablesWithFlutterCounterpart includes all MVP tables', () {
      final names = tablesWithFlutterCounterpart().map((t) => t.name).toSet();
      expect(
        names,
        containsAll(<String>[
          'books',
          'book_groups',
          'book_sources',
          'chapters',
          'replace_rules',
          'searchBooks',
          'search_keywords',
          'cookies',
          'bookmarks',
          'txtTocRules',
          'readRecord',
          'caches',
        ]),
      );
    });

    test('columnMappings returns at least one entry per in-scope table', () {
      final tablesWithMapping = columnMappings()
          .map((m) => m.legacyTable)
          .toSet();
      for (final t in inScopeLegacyTables) {
        expect(
          tablesWithMapping,
          contains(t.name),
          reason: '${t.name} should have at least one column mapping',
        );
      }
    });

    test('columnMappings count > 30 (substantial coverage)', () {
      expect(columnMappings().length, greaterThan(30));
    });

    test('no mapping references an unknown flutter table', () {
      for (final m in columnMappings()) {
        expect(
          isKnownFlutterTable(m.flutterTable),
          isTrue,
          reason: 'unknown flutter table ${m.flutterTable}',
        );
      }
    });

    test('flutterTargetTableNames matches tablesWithFlutterCounterpart', () {
      final fromTargets = flutterTargetTableNames().toSet();
      final fromTables = tablesWithFlutterCounterpart()
          .map((t) => t.flutterTable)
          .toSet();
      expect(fromTargets, equals(fromTables));
    });

    test('outOfScopeTableNames covers all out-of-scope tables', () {
      final names = outOfScopeTableNames().toSet();
      expect(names.length, outOfScopeLegacyTables.length);
    });

    test('deferredTableNames covers all deferred tables', () {
      final names = deferredTableNames().toSet();
      expect(names.length, deferredLegacyTables.length);
    });

    test('knownFlutterTables includes app_metadata', () {
      expect(knownFlutterTables, contains('app_metadata'));
    });

    test('isKnownFlutterTable returns true for known, false for unknown', () {
      expect(isKnownFlutterTable('books'), isTrue);
      expect(isKnownFlutterTable('app_metadata'), isTrue);
      expect(isKnownFlutterTable('nonexistent_table'), isFalse);
    });

    test('flutterTableFor returns null for view', () {
      expect(flutterTableFor('book_sources_part'), isNull);
    });

    test('flutterColumnFor handles legacy column name lookup', () {
      expect(flutterColumnFor('book_sources', 'bookSourceUrl'), 'source_url');
      expect(flutterColumnFor('book_sources', 'bookSourceName'), 'name');
      expect(flutterColumnFor('book_sources', 'enabled'), 'enabled');
    });

    test('flutterColumnFor returns null for deferred columns', () {
      // books.customCoverUrl is deferred
      expect(flutterColumnFor('books', 'customCoverUrl'), isNull);
      // books.readConfig is deferred
      expect(flutterColumnFor('books', 'readConfig'), isNull);
      // books.variable is deferred
      expect(flutterColumnFor('books', 'variable'), isNull);
    });

    test('flutterColumnFor returns null for out-of-scope columns', () {
      // chapters.imgUrl is out-of-scope (manga/image)
      expect(flutterColumnFor('chapters', 'imgUrl'), isNull);
      // book_sources.ruleReview is out-of-scope (segment review)
      expect(flutterColumnFor('book_sources', 'ruleReview'), isNull);
    });
  });

  group('LegacyRoomTable helpers', () {
    test('mappedColumns returns only mapped columns', () {
      final books = legacyTable('books')!;
      final mapped = books.mappedColumns;
      for (final c in mapped) {
        expect(c.isMapped, isTrue);
        expect(c.flutterColumn, isNotNull);
      }
    });

    test('unmappedColumns returns only ignored/deferred columns', () {
      final books = legacyTable('books')!;
      final unmapped = books.unmappedColumns;
      for (final c in unmapped) {
        expect(c.isMapped, isFalse);
      }
    });

    test('column lookup by name returns correct column or null', () {
      final books = legacyTable('books')!;
      expect(books.column('bookUrl'), isNotNull);
      expect(books.column('bookUrl')!.name, 'bookUrl');
      expect(books.column('nonexistent'), isNull);
    });
  });

  group('LegacyRoomColumn', () {
    test(
      'isMapped is true only when kind is mapsToFlutterColumn and flutterColumn set',
      () {
        const mapped = LegacyRoomColumn(
          name: 'a',
          type: LegacyColumnType.text,
          flutterColumn: 'b',
          mappingKind: LegacyColumnMappingKind.mapsToFlutterColumn,
        );
        expect(mapped.isMapped, isTrue);

        const noFlutter = LegacyRoomColumn(
          name: 'a',
          type: LegacyColumnType.text,
          mappingKind: LegacyColumnMappingKind.mapsToFlutterColumn,
        );
        expect(noFlutter.isMapped, isFalse);

        const ignored = LegacyRoomColumn(
          name: 'a',
          type: LegacyColumnType.text,
          flutterColumn: 'b',
          mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
        );
        expect(ignored.isMapped, isFalse);
      },
    );
  });
}

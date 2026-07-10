import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/database_constants.dart';
import 'package:legado_app/data/database/legacy/legacy.dart';

void main() {
  group('legacyRoomSchema', () {
    test('legacy schema version is 89', () {
      expect(legacyRoomSchemaVersion, 89);
    });

    test('legacy database file name is legado.db', () {
      expect(legacyRoomDatabaseFileName, 'legado.db');
    });

    test('Flutter drift schemaVersion is NOT 89', () {
      expect(DatabaseConstants.currentSchemaVersion, isNot(89));
    });

    test('Flutter drift schemaVersion stays at current value (3)', () {
      expect(DatabaseConstants.currentSchemaVersion, 3);
    });

    test('schema has 21 tables + 1 view = 22 relations', () {
      expect(legacyRoomSchema.length, 22);
      final tables = legacyRoomSchema
          .where((t) => t.kind == LegacyRelationKind.table)
          .toList();
      final views = legacyRoomSchema
          .where((t) => t.kind == LegacyRelationKind.view)
          .toList();
      expect(tables.length, 21);
      expect(views.length, 1);
    });

    test('all table names are unique', () {
      final names = legacyRoomSchema.map((t) => t.name).toList();
      expect(names.toSet().length, names.length);
    });

    test('view is book_sources_part and marked out-of-scope', () {
      final view = legacyRoomSchema.firstWhere(
        (t) => t.kind == LegacyRelationKind.view,
      );
      expect(view.name, 'book_sources_part');
      expect(view.scope, LegacyTableScope.outOfScope);
      expect(view.viewSql, isNotNull);
    });
  });

  group('inScope MVP tables', () {
    test('covers the full main chain', () {
      final names = inScopeLegacyTables.map((t) => t.name).toSet();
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

    test('every in-scope table has a flutterTable counterpart', () {
      for (final t in inScopeLegacyTables) {
        expect(
          t.flutterTable,
          isNotNull,
          reason: '${t.name} should have a flutterTable',
        );
        expect(
          t.hasFlutterCounterpart,
          isTrue,
          reason: '${t.name} should have flutter counterpart',
        );
      }
    });

    test('every in-scope table has at least one mapped column', () {
      for (final t in inScopeLegacyTables) {
        expect(
          t.mappedColumns,
          isNotEmpty,
          reason: '${t.name} should have at least one mapped column',
        );
      }
    });
  });

  group('out-of-scope tables', () {
    test('includes TTS / RSS / dict / ruleSub', () {
      final names = outOfScopeTableNames().toSet();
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
          'book_sources_part',
        ]),
      );
    });

    test('all out-of-scope table columns are ignored because out-of-scope', () {
      for (final t in outOfScopeLegacyTables) {
        if (t.kind == LegacyRelationKind.view) continue;
        for (final c in t.columns) {
          expect(
            c.mappingKind,
            LegacyColumnMappingKind.ignoredBecauseOutOfScope,
            reason: '${t.name}.${c.name} should be ignoredBecauseOutOfScope',
          );
        }
      }
    });

    test('out-of-scope tables have no flutterTable counterpart', () {
      for (final t in outOfScopeLegacyTables) {
        expect(
          t.flutterTable,
          isNull,
          reason: '${t.name} should NOT have a flutterTable',
        );
        expect(
          t.hasFlutterCounterpart,
          isFalse,
          reason: '${t.name} should NOT have flutter counterpart',
        );
      }
    });
  });

  group('deferred tables', () {
    test('includes servers and keyboardAssists', () {
      final names = deferredTableNames().toSet();
      expect(names, containsAll(<String>['servers', 'keyboardAssists']));
    });

    test('all deferred table columns are deferred to later batch', () {
      for (final t in deferredLegacyTables) {
        for (final c in t.columns) {
          expect(
            c.mappingKind,
            LegacyColumnMappingKind.deferredToLaterBatch,
            reason: '${t.name}.${c.name} should be deferredToLaterBatch',
          );
        }
      }
    });
  });

  group('columnMappings', () {
    test('is not empty', () {
      expect(columnMappings(), isNotEmpty);
    });

    test('every mapping has non-empty legacy and flutter names', () {
      for (final m in columnMappings()) {
        expect(m.legacyTable, isNotEmpty);
        expect(m.flutterTable, isNotEmpty);
        expect(m.legacyColumn, isNotEmpty);
        expect(m.flutterColumn, isNotEmpty);
      }
    });

    test('every flutter target table is a known Flutter table', () {
      for (final m in columnMappings()) {
        expect(
          isKnownFlutterTable(m.flutterTable),
          isTrue,
          reason:
              'Unknown flutter table: ${m.flutterTable} (from ${m.legacyTable})',
        );
      }
    });

    test('every flutter target table name is known', () {
      for (final name in flutterTargetTableNames()) {
        expect(
          isKnownFlutterTable(name),
          isTrue,
          reason: 'Unknown flutter table: $name',
        );
      }
    });
  });

  group('flutterTableFor / flutterColumnFor', () {
    test('books -> books', () {
      expect(flutterTableFor('books'), 'books');
    });

    test('chapters -> book_chapters', () {
      expect(flutterTableFor('chapters'), 'book_chapters');
    });

    test('search_keywords -> search_history', () {
      expect(flutterTableFor('search_keywords'), 'search_history');
    });

    test('caches -> cache_entries', () {
      expect(flutterTableFor('caches'), 'cache_entries');
    });

    test('httpTTS -> null (out-of-scope)', () {
      expect(flutterTableFor('httpTTS'), isNull);
    });

    test('rssSources -> null (out-of-scope)', () {
      expect(flutterTableFor('rssSources'), isNull);
    });

    test('books.bookUrl -> book_url', () {
      expect(flutterColumnFor('books', 'bookUrl'), 'book_url');
    });

    test('books.type -> type', () {
      expect(flutterColumnFor('books', 'type'), 'type');
    });

    test('books.imgUrl ignored (out-of-scope) -> null', () {
      expect(flutterColumnFor('chapters', 'imgUrl'), isNull);
    });

    test('book_sources.ruleReview ignored (out-of-scope) -> null', () {
      expect(flutterColumnFor('book_sources', 'ruleReview'), isNull);
    });

    test('unknown table -> null', () {
      expect(flutterTableFor('nonexistent'), isNull);
    });

    test('unknown column -> null', () {
      expect(flutterColumnFor('books', 'nonexistent'), isNull);
    });
  });

  group('out-of-scope area labels', () {
    test('TTS label', () {
      expect(outOfScopeAreaLabel(OutOfScopeArea.tts), contains('TTS'));
    });

    test('RSS label', () {
      expect(outOfScopeAreaLabel(OutOfScopeArea.rss), contains('RSS'));
    });

    test('dict label', () {
      expect(outOfScopeAreaLabel(OutOfScopeArea.dict), contains('字典'));
    });

    test('ruleSubscription label', () {
      expect(
        outOfScopeAreaLabel(OutOfScopeArea.ruleSubscription),
        contains('规则订阅'),
      );
    });
  });

  group('in-scope area labels', () {
    test('bookSource label', () {
      expect(inScopeAreaLabel(InScopeArea.bookSource), '书源');
    });

    test('bookChapter label', () {
      expect(inScopeAreaLabel(InScopeArea.bookChapter), '章节');
    });

    test('contentCache label', () {
      expect(inScopeAreaLabel(InScopeArea.contentCache), '正文缓存');
    });
  });
}

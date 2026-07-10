import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/app_database.dart';
import 'package:legado_app/data/database/converters/book_source_type.dart';
import 'package:legado_app/data/database/database_connection.dart';

/// C5 DAO batch 2 测试。
///
/// 覆盖 C5 新增的高级查询、分页、聚合、批量操作能力。
void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(openInMemoryDatabaseConnection());
  });

  tearDown(() async {
    await database.close();
  });

  DateTime getNow() => DateTime.utc(2026, 7, 10);

  group('BookDao C5', () {
    test('page returns paginated results', () async {
      final now = getNow();
      for (var i = 0; i < 5; i++) {
        await database.bookDao.insertBook(
          BooksCompanion.insert(
            bookUrl: 'url_$i',
            name: Value<String>('书$i'),
            createdAt: now,
            updatedAt: now,
            lastCheckTime: now,
            lastReadTime: now.add(Duration(minutes: i)),
            latestChapterTime: now,
          ),
        );
      }
      final page1 = await database.bookDao.page(limit: 2, offset: 0);
      expect(page1.length, 2);
      // lastReadTime 倒序，最后插入的阅读时间最晚
      expect(page1.first.bookUrl, 'url_4');

      final page2 = await database.bookDao.page(limit: 2, offset: 2);
      expect(page2.length, 2);
      expect(page2.first.bookUrl, 'url_2');

      final page3 = await database.bookDao.page(limit: 2, offset: 4);
      expect(page3.length, 1);
      expect(page3.first.bookUrl, 'url_0');
    });

    test('findByName batch query', () async {
      final now = getNow();
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'b1',
          name: const Value<String>('书A'),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'b2',
          name: const Value<String>('书B'),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      final results = await database.bookDao.findByName(['书A', '书C']);
      expect(results.length, 1);
      expect(results.first.name, '书A');
    });

    test('getBookByFileName', () async {
      final now = getNow();
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'b1',
          originName: const Value<String>('test.txt'),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      final book = await database.bookDao.getBookByFileName('test.txt');
      expect(book, isNotNull);
      expect(book!.bookUrl, 'b1');
      expect(await database.bookDao.getBookByFileName('not_exist'), isNull);
    });

    test('webBooks filters out local', () async {
      final now = getNow();
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'local1',
          origin: const Value<String>('local'),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'web1',
          origin: const Value<String>('http://source.com'),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      final webBooks = await database.bookDao.webBooks();
      expect(webBooks.length, 1);
      expect(webBooks.first.bookUrl, 'web1');
    });

    test('hasUpdateBooks filters local and canUpdate=false', () async {
      final now = getNow();
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'web1',
          name: const Value<String>('可更新书'),
          origin: const Value<String>('http://source.com'),
          canUpdate: const Value<bool>(true),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'web2',
          name: const Value<String>('不可更新书'),
          origin: const Value<String>('http://source2.com'),
          canUpdate: const Value<bool>(false),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      final books = await database.bookDao.hasUpdateBooks();
      expect(books.length, 1);
      expect(books.first.bookUrl, 'web1');
    });

    test('lastReadBook returns most recent text book', () async {
      final now = getNow();
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'b1',
          type: const Value<BookSourceType>(BookSourceType.text),
          lastReadTime: now.subtract(const Duration(hours: 1)),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          latestChapterTime: now,
        ),
      );
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'b2',
          type: const Value<BookSourceType>(BookSourceType.text),
          lastReadTime: now,
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          latestChapterTime: now,
        ),
      );
      final book = await database.bookDao.lastReadBook();
      expect(book, isNotNull);
      expect(book!.bookUrl, 'b2');
    });

    test('getByTypeOnLine filters by type and non-local', () async {
      final now = getNow();
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'local_text',
          origin: const Value<String>('local'),
          type: const Value<BookSourceType>(BookSourceType.text),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'web_text',
          origin: const Value<String>('http://source.com'),
          type: const Value<BookSourceType>(BookSourceType.text),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      final books = await database.bookDao.getByTypeOnLine(BookSourceType.text);
      expect(books.length, 1);
      expect(books.first.bookUrl, 'web_text');
    });

    test('getAllUseBookSource joins books with book_sources', () async {
      final now = getNow();
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'http://source1.com',
          name: '源1',
          customOrder: const Value<int>(1),
          enabled: const Value<bool>(true),
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'b1',
          name: const Value<String>('网络书'),
          origin: const Value<String>('http://source1.com'),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'b2',
          name: const Value<String>('本地书'),
          origin: const Value<String>('local'),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      final sources = await database.bookDao.getAllUseBookSource();
      expect(sources.length, 1);
      expect(sources.first.sourceUrl, 'http://source1.com');
    });

    test('replaceBook transaction deletes old and inserts new', () async {
      final now = getNow();
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'old',
          name: const Value<String>('旧书'),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      final oldBook = (await database.bookDao.getByBookUrl('old'))!;
      final newBook = oldBook.copyWith(bookUrl: 'new', name: '新书');
      await database.bookDao.replaceBook(oldBook, newBook);
      expect(await database.bookDao.getByBookUrl('old'), isNull);
      final result = await database.bookDao.getByBookUrl('new');
      expect(result, isNotNull);
      expect(result!.name, '新书');
    });

    test('hasFile checks originName and origin', () async {
      final now = getNow();
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'b1',
          originName: const Value<String>('myfile.txt'),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      expect(await database.bookDao.hasFile('myfile.txt'), isTrue);
      expect(await database.bookDao.hasFile('notexist.txt'), isFalse);
    });
  });

  group('BookSourceDao C5', () {
    test('page returns paginated results with onlyEnabled', () async {
      final now = getNow();
      for (var i = 0; i < 5; i++) {
        await database.bookSourceDao.insertSource(
          BookSourcesCompanion.insert(
            sourceUrl: 'url_$i',
            name: '源$i',
            customOrder: Value<int>(i),
            enabled: Value<bool>(i % 2 == 0),
            lastUpdateTime: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
      final allPage = await database.bookSourceDao.page(limit: 3, offset: 0);
      expect(allPage.length, 3);

      final enabledPage = await database.bookSourceDao.page(
        limit: 10,
        onlyEnabled: true,
      );
      expect(enabledPage.length, 3);
      expect(enabledPage.every((s) => s.enabled), isTrue);
    });

    test('hasDuplicateOrder detects duplicates', () async {
      final now = getNow();
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'url1',
          name: '源1',
          customOrder: const Value<int>(5),
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'url2',
          name: '源2',
          customOrder: const Value<int>(5),
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      expect(await database.bookSourceDao.hasDuplicateOrder(), isTrue);

      await database.bookSourceDao.upOrder('url2', 6);
      expect(await database.bookSourceDao.hasDuplicateOrder(), isFalse);
    });

    test('allGroups dedup and sort', () async {
      final now = getNow();
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'url1',
          name: '源1',
          sourceGroup: const Value<String>('精选,推荐'),
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'url2',
          name: '源2',
          sourceGroup: const Value<String>('推荐;默认'),
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      final groups = await database.bookSourceDao.allGroups();
      expect(groups.length, 3);
      expect(groups.toSet(), {'精选', '推荐', '默认'});
    });

    test('allLogin returns sources with loginUrl', () async {
      final now = getNow();
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'url1',
          name: '源1',
          loginUrl: const Value<String>('http://login.com'),
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'url2',
          name: '源2',
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      final loginSources = await database.bookSourceDao.allLogin();
      expect(loginSources.length, 1);
      expect(loginSources.first.sourceUrl, 'url1');
    });

    test('getEnabledByType filters by BookSourceType', () async {
      final now = getNow();
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'text_url',
          name: '文本源',
          sourceType: const Value<BookSourceType>(BookSourceType.text),
          enabled: const Value<bool>(true),
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'audio_url',
          name: '音频源',
          sourceType: const Value<BookSourceType>(BookSourceType.audio),
          enabled: const Value<bool>(true),
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      final textSources = await database.bookSourceDao.getEnabledByType(
        BookSourceType.text,
      );
      expect(textSources.length, 1);
      expect(textSources.first.sourceUrl, 'text_url');
    });

    test('enableList batch enable/disable', () async {
      final now = getNow();
      for (var i = 0; i < 3; i++) {
        await database.bookSourceDao.insertSource(
          BookSourcesCompanion.insert(
            sourceUrl: 'url_$i',
            name: '源$i',
            enabled: const Value<bool>(true),
            lastUpdateTime: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
      await database.bookSourceDao.enableList(['url_0', 'url_1'], false);
      final source0 = await database.bookSourceDao.getByUrl('url_0');
      expect(source0!.enabled, isFalse);
      final source1 = await database.bookSourceDao.getByUrl('url_1');
      expect(source1!.enabled, isFalse);
      final source2 = await database.bookSourceDao.getByUrl('url_2');
      expect(source2!.enabled, isTrue);
    });

    test('upOrderList batch update order', () async {
      final now = getNow();
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'url1',
          name: '源1',
          customOrder: const Value<int>(0),
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'url2',
          name: '源2',
          customOrder: const Value<int>(1),
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.bookSourceDao.upOrderList({'url1': 10, 'url2': 20});
      final s1 = await database.bookSourceDao.getByUrl('url1');
      expect(s1!.customOrder, 10);
      final s2 = await database.bookSourceDao.getByUrl('url2');
      expect(s2!.customOrder, 20);
    });

    test('upGroupList batch update group', () async {
      final now = getNow();
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'url1',
          name: '源1',
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.bookSourceDao.upGroupList({'url1': '新分组'});
      final s = await database.bookSourceDao.getByUrl('url1');
      expect(s!.sourceGroup, '新分组');
    });

    test('allNoGroup filters ungrouped sources', () async {
      final now = getNow();
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'url1',
          name: '源1',
          sourceGroup: const Value<String>('分组A'),
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'url2',
          name: '源2',
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      final noGroup = await database.bookSourceDao.allNoGroup();
      expect(noGroup.length, 1);
      expect(noGroup.first.sourceUrl, 'url2');
    });
  });

  group('SearchBookDao C5', () {
    Future<void> seedSearchData() async {
      final now = getNow();
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'http://src1',
          name: '源1',
          sourceGroup: const Value<String>('精选'),
          enabled: const Value<bool>(true),
          customOrder: const Value<int>(1),
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'http://src2',
          name: '源2',
          sourceGroup: const Value<String>('默认'),
          enabled: const Value<bool>(true),
          customOrder: const Value<int>(2),
          lastUpdateTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.searchBookDao.upsert(
        SearchBooksCompanion.insert(
          bookUrl: 'sb1',
          origin: 'http://src1',
          name: const Value<String>('搜书'),
          author: const Value<String>('作者'),
          coverUrl: const Value<String>('http://cover1.com'),
          time: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.searchBookDao.upsert(
        SearchBooksCompanion.insert(
          bookUrl: 'sb2',
          origin: 'http://src2',
          name: const Value<String>('搜书'),
          author: const Value<String>('作者'),
          time: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }

    test('changeSourceByGroup returns matching sources', () async {
      await seedSearchData();
      final results = await database.searchBookDao.changeSourceByGroup(
        '搜书',
        '作者',
        '精选',
      );
      expect(results.length, 1);
      expect(results.first.origin, 'http://src1');
      // originOrder 被 book_sources.customOrder 覆盖
      expect(results.first.originOrder, 1);
    });

    test('getEnableHasCover returns only sources with cover', () async {
      await seedSearchData();
      final results = await database.searchBookDao.getEnableHasCover(
        '搜书',
        '作者',
      );
      expect(results.length, 1);
      expect(results.first.bookUrl, 'sb1');
    });
  });

  group('ReadRecordDao C5', () {
    test('allShow aggregates by bookName', () async {
      await database.readRecordDao.upsert(
        ReadRecordsCompanion.insert(
          deviceId: 'dev1',
          bookName: '书A',
          readTime: Value<BigInt>(BigInt.from(100)),
          lastRead: Value<BigInt>(BigInt.from(1000)),
        ),
      );
      await database.readRecordDao.upsert(
        ReadRecordsCompanion.insert(
          deviceId: 'dev2',
          bookName: '书A',
          readTime: Value<BigInt>(BigInt.from(200)),
          lastRead: Value<BigInt>(BigInt.from(2000)),
        ),
      );
      await database.readRecordDao.upsert(
        ReadRecordsCompanion.insert(
          deviceId: 'dev1',
          bookName: '书B',
          readTime: Value<BigInt>(BigInt.from(50)),
          lastRead: Value<BigInt>(BigInt.from(500)),
        ),
      );
      final show = await database.readRecordDao.allShow();
      expect(show.length, 2);
      final bookA = show.firstWhere((r) => r.bookName == '书A');
      expect(bookA.readTime, BigInt.from(300));
      expect(bookA.lastRead, BigInt.from(2000));
    });

    test('search aggregates with keyword filter', () async {
      await database.readRecordDao.upsert(
        ReadRecordsCompanion.insert(
          deviceId: 'dev1',
          bookName: 'Python入门',
          readTime: Value<BigInt>(BigInt.from(100)),
          lastRead: Value<BigInt>(BigInt.from(1000)),
        ),
      );
      await database.readRecordDao.upsert(
        ReadRecordsCompanion.insert(
          deviceId: 'dev1',
          bookName: 'Dart进阶',
          readTime: Value<BigInt>(BigInt.from(50)),
          lastRead: Value<BigInt>(BigInt.from(500)),
        ),
      );
      final results = await database.readRecordDao.search('Python');
      expect(results.length, 1);
      expect(results.first.bookName, 'Python入门');
    });
  });

  group('CookieDao C5', () {
    test('getOkHttpCookies and deleteOkHttp', () async {
      await database.cookieDao.upsert(
        CookiesCompanion.insert(url: 'http://example.com'),
      );
      await database.cookieDao.upsert(
        CookiesCompanion.insert(url: 'http://okhttp|http://example.com'),
      );
      final okHttpCookies = await database.cookieDao.getOkHttpCookies();
      expect(okHttpCookies.length, 1);
      expect(okHttpCookies.first.url.contains('|'), isTrue);

      final deleted = await database.cookieDao.deleteOkHttp();
      expect(deleted, 1);
      expect((await database.cookieDao.getOkHttpCookies()).length, 0);
    });
  });

  group('CacheDao C5', () {
    test('deleteSourceVariables removes matching keys', () async {
      await database.cacheDao.upsert(
        CacheEntriesCompanion.insert(
          key: 'v_abc_test',
          value: const Value<String?>('val1'),
          deadline: const Value<int>(0),
        ),
      );
      await database.cacheDao.upsert(
        CacheEntriesCompanion.insert(
          key: 'userInfo_abc',
          value: const Value<String?>('val2'),
          deadline: const Value<int>(0),
        ),
      );
      await database.cacheDao.upsert(
        CacheEntriesCompanion.insert(
          key: 'other_key',
          value: const Value<String?>('val3'),
          deadline: const Value<int>(0),
        ),
      );
      final deleted = await database.cacheDao.deleteSourceVariables('abc');
      expect(deleted, 2);
      expect(await database.cacheDao.get('v_abc_test'), isNull);
      expect(await database.cacheDao.get('userInfo_abc'), isNull);
      expect(await database.cacheDao.get('other_key'), isNotNull);
    });
  });

  group('BookGroupDao C5', () {
    test('canAddGroup returns true when under limit', () async {
      expect(await database.bookGroupDao.canAddGroup(), isTrue);
    });

    test('getUnusedId returns smallest unused positive id', () async {
      final now = getNow();
      await database.bookGroupDao.insertGroup(
        BookGroupsCompanion.insert(
          id: Value<BigInt>(BigInt.one),
          name: '组1',
          groupOrder: const Value<int>(0),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.bookGroupDao.insertGroup(
        BookGroupsCompanion.insert(
          id: Value<BigInt>(BigInt.two),
          name: '组2',
          groupOrder: const Value<int>(1),
          createdAt: now,
          updatedAt: now,
        ),
      );
      final unused = await database.bookGroupDao.getUnusedId();
      expect(unused, BigInt.from(3));
    });

    test('getUnusedId returns 1 when no groups exist', () async {
      final unused = await database.bookGroupDao.getUnusedId();
      expect(unused, BigInt.one);
    });
  });

  group('ReplaceRuleDao C5', () {
    test('findByIds batch query', () async {
      await database.replaceRuleDao.insertRule(
        ReplaceRulesCompanion.insert(
          name: const Value<String>('规则1'),
          sortOrder: const Value<int>(0),
        ),
      );
      await database.replaceRuleDao.insertRule(
        ReplaceRulesCompanion.insert(
          name: const Value<String>('规则2'),
          sortOrder: const Value<int>(1),
        ),
      );
      final rules = await database.replaceRuleDao.findByIds([1, 2, 999]);
      expect(rules.length, 2);
    });

    test('summary returns disabled count', () async {
      await database.replaceRuleDao.insertRule(
        ReplaceRulesCompanion.insert(
          name: const Value<String>('规则1'),
          enabled: const Value<bool>(true),
          sortOrder: const Value<int>(0),
        ),
      );
      await database.replaceRuleDao.insertRule(
        ReplaceRulesCompanion.insert(
          name: const Value<String>('规则2'),
          enabled: const Value<bool>(false),
          sortOrder: const Value<int>(1),
        ),
      );
      final disabledCount = await database.replaceRuleDao.summary();
      expect(disabledCount, 1);
    });

    test('noGroup returns ungrouped rules snapshot', () async {
      await database.replaceRuleDao.insertRule(
        ReplaceRulesCompanion.insert(
          name: const Value<String>('规则1'),
          group: const Value<String>('分组A'),
          sortOrder: const Value<int>(0),
        ),
      );
      await database.replaceRuleDao.insertRule(
        ReplaceRulesCompanion.insert(
          name: const Value<String>('规则2'),
          sortOrder: const Value<int>(1),
        ),
      );
      final noGroup = await database.replaceRuleDao.noGroup();
      expect(noGroup.length, 1);
      expect(noGroup.first.name, '规则2');
    });
  });
}

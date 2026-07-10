import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/app_database.dart';
import 'package:legado_app/data/database/database_connection.dart';

/// C4 DAO batch 1 测试。
///
/// 覆盖 15 个 DAO（12 个对应 Android + 3 个 Flutter 扩展表访问器）的
/// CRUD、watch、分组关系、scope 查询等核心方法。
void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(openInMemoryDatabaseConnection());
  });

  tearDown(() async {
    await database.close();
  });

  group('BookDao', () {
    test('insert get update delete by bookUrl', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'url1',
          tocUrl: const Value<String>('toc1'),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      final fetched = await database.bookDao.getByBookUrl('url1');
      expect(fetched, isNotNull);
      expect(fetched!.name, '');

      final updated = await database.bookDao.updateBook(
        fetched.copyWith(name: '更新书名', author: '作者A'),
      );
      expect(updated, isTrue);
      final after = await database.bookDao.getByBookUrl('url1');
      expect(after!.name, '更新书名');
      expect(after.author, '作者A');

      final deleted = await database.bookDao.deleteByBookUrl('url1');
      expect(deleted, 1);
      expect(await database.bookDao.getByBookUrl('url1'), isNull);
    });

    test('getByNameAuthor and hasBookByNameAuthor', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'b1',
          name: const Value<String>('书名X'),
          author: const Value<String>('作者Y'),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );

      final book = await database.bookDao.getByNameAuthor('书名X', '作者Y');
      expect(book, isNotNull);
      expect(book!.bookUrl, 'b1');

      expect(await database.bookDao.hasBookByNameAuthor('书名X', '作者Y'), isTrue);
      expect(await database.bookDao.hasBookByNameAuthor('不存在', '无'), isFalse);
    });

    test('allBookUrls and allBookCount', () async {
      final now = DateTime.utc(2026, 7, 10);
      for (var i = 0; i < 3; i++) {
        await database.bookDao.insertBook(
          BooksCompanion.insert(
            bookUrl: 'url_$i',
            name: Value<String>('书$i'),
            createdAt: now,
            updatedAt: now,
            lastCheckTime: now,
            lastReadTime: now,
            latestChapterTime: now,
          ),
        );
      }
      final urls = await database.bookDao.allBookUrls();
      expect(urls, hasLength(3));
      expect(urls, containsAll(<String>['url_0', 'url_1', 'url_2']));
      expect(await database.bookDao.allBookCount(), 3);
    });

    test('upProgress updates durChapterPos', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'p1',
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      await database.bookDao.upProgress('p1', 12345);
      final book = await database.bookDao.getByBookUrl('p1');
      expect(book!.durChapterPos, 12345);
    });

    test('search matches name or author', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 's1',
          name: const Value<String>('三体'),
          author: const Value<String>('刘慈欣'),
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      final byName = await database.bookDao.search('三').first;
      expect(byName, hasLength(1));
      final byAuthor = await database.bookDao.search('刘').first;
      expect(byAuthor, hasLength(1));
    });
  });

  group('BookSourceDao', () {
    test('insert get enable disable delete', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'http://src1',
          name: '源1',
          createdAt: now,
          updatedAt: now,
          lastUpdateTime: now,
        ),
      );

      final source = await database.bookSourceDao.getByUrl('http://src1');
      expect(source, isNotNull);
      expect(source!.enabled, isTrue); // default enabled

      expect(await database.bookSourceDao.has('http://src1'), isTrue);
      expect(await database.bookSourceDao.allCount(), 1);

      await database.bookSourceDao.enable('http://src1', false);
      final disabled = await database.bookSourceDao.getByUrl('http://src1');
      expect(disabled!.enabled, isFalse);

      final enabledList = await database.bookSourceDao.allEnabled();
      expect(enabledList, isEmpty);

      await database.bookSourceDao.enable('http://src1', true);
      final reEnabled = await database.bookSourceDao.allEnabled();
      expect(reEnabled, hasLength(1));

      await database.bookSourceDao.deleteByUrl('http://src1');
      expect(await database.bookSourceDao.getByUrl('http://src1'), isNull);
    });

    test('upOrder and upGroup', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'http://src2',
          name: '源2',
          createdAt: now,
          updatedAt: now,
          lastUpdateTime: now,
        ),
      );
      await database.bookSourceDao.upOrder('http://src2', 42);
      await database.bookSourceDao.upGroup('http://src2', '默认');

      final source = await database.bookSourceDao.getByUrl('http://src2');
      expect(source!.customOrder, 42);
      expect(source.sourceGroup, '默认');
    });

    test('groupSearch matches comma-separated groups', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'g1',
          name: 'G1',
          sourceGroup: const Value<String>('A,B,C'),
          createdAt: now,
          updatedAt: now,
          lastUpdateTime: now,
        ),
      );
      final results = await database.bookSourceDao.groupSearch('B');
      expect(results, hasLength(1));
    });
  });

  group('BookGroupDao + BookGroupMemberDao', () {
    test('group CRUD and member relations', () async {
      final now = DateTime.utc(2026, 7, 10);
      // 创建书籍
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'gb1',
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      // 创建分组
      await database.bookGroupDao.insertGroup(
        BookGroupsCompanion.insert(
          id: Value<BigInt>(BigInt.one),
          name: '分组1',
          createdAt: now,
          updatedAt: now,
        ),
      );
      // 添加成员
      await database.bookGroupMemberDao.addMember(
        bookUrl: 'gb1',
        groupId: BigInt.one,
        createdAt: now,
      );

      // 查询分组的书籍
      final books = await database.bookDao.getByGroup(BigInt.one);
      expect(books, hasLength(1));
      expect(books.first.bookUrl, 'gb1');

      // 查询书籍的分组
      final groupIds = await database.bookGroupMemberDao.groupIdsByBook('gb1');
      expect(groupIds, contains(BigInt.one));

      // watchByGroup
      final watched = await database.bookDao.watchByGroup(BigInt.one).first;
      expect(watched, hasLength(1));

      // 移除成员
      await database.bookGroupMemberDao.removeMember('gb1', BigInt.one);
      expect(await database.bookDao.getByGroup(BigInt.one), isEmpty);

      // 删除分组
      await database.bookGroupDao.deleteById(BigInt.one);
      expect(await database.bookGroupDao.getById(BigInt.one), isNull);
    });

    test('enableGroup sets show to true', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.bookGroupDao.insertGroup(
        BookGroupsCompanion.insert(
          id: Value<BigInt>(BigInt.two),
          name: '分组2',
          show: const Value<bool>(false),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.bookGroupDao.enableGroup(BigInt.two);
      final group = await database.bookGroupDao.getById(BigInt.two);
      expect(group!.show, isTrue);
    });
  });

  group('BookChapterDao', () {
    test('insert getChapterList getByIndex count delete', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'cb1',
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      for (var i = 0; i < 5; i++) {
        await database.bookChapterDao.insertChapter(
          BookChaptersCompanion.insert(
            bookUrl: 'cb1',
            chapterUrl: 'ch_$i',
            title: '第${i + 1}章',
            chapterIndex: Value<int>(i),
            updatedAt: now,
          ),
        );
      }

      final list = await database.bookChapterDao.getChapterList('cb1');
      expect(list, hasLength(5));

      final ranged = await database.bookChapterDao.getChapterListInRange(
        'cb1',
        1,
        3,
      );
      expect(ranged, hasLength(3));

      final ch = await database.bookChapterDao.getByIndex('cb1', 2);
      expect(ch, isNotNull);
      expect(ch!.title, '第3章');

      expect(await database.bookChapterDao.getChapterCount('cb1'), 5);

      await database.bookChapterDao.deleteByBook('cb1');
      expect(await database.bookChapterDao.getChapterCount('cb1'), 0);
    });

    test('search by title keyword', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'cb2',
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      await database.bookChapterDao.insertChapter(
        BookChaptersCompanion.insert(
          bookUrl: 'cb2',
          chapterUrl: 'c1',
          title: '序章',
          updatedAt: now,
        ),
      );
      await database.bookChapterDao.insertChapter(
        BookChaptersCompanion.insert(
          bookUrl: 'cb2',
          chapterUrl: 'c2',
          title: '第一章',
          updatedAt: now,
        ),
      );
      final results = await database.bookChapterDao.search('cb2', '一');
      expect(results, hasLength(1));
      expect(results.first.title, '第一章');
    });

    test('upWordCount', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'cb3',
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      await database.bookChapterDao.insertChapter(
        BookChaptersCompanion.insert(
          bookUrl: 'cb3',
          chapterUrl: 'cw1',
          title: 'ch',
          updatedAt: now,
        ),
      );
      await database.bookChapterDao.upWordCount('cb3', 'cw1', '3000字');
      final ch = await database.bookChapterDao.getByTitle('cb3', 'ch');
      expect(ch!.wordCount, '3000字');
    });
  });

  group('BookChapterContentDao', () {
    test('upsert get delete', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'ccb1',
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      await database.bookChapterContentDao.upsert(
        BookChapterContentsCompanion.insert(
          bookUrl: 'ccb1',
          chapterUrl: 'cc1',
          content: '正文内容',
          updatedAt: now,
        ),
      );

      final content = await database.bookChapterContentDao.get('ccb1', 'cc1');
      expect(content, isNotNull);
      expect(content!.content, '正文内容');

      // upsert 替换
      await database.bookChapterContentDao.upsert(
        BookChapterContentsCompanion.insert(
          bookUrl: 'ccb1',
          chapterUrl: 'cc1',
          content: '更新正文',
          updatedAt: now,
        ),
      );
      final updated = await database.bookChapterContentDao.get('ccb1', 'cc1');
      expect(updated!.content, '更新正文');

      await database.bookChapterContentDao.deleteChapter('ccb1', 'cc1');
      expect(await database.bookChapterContentDao.get('ccb1', 'cc1'), isNull);
    });
  });

  group('BookmarkDao', () {
    test('insert getByBook search delete', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'bmb1',
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      await database.bookmarkDao.insertBookmark(
        BookmarksCompanion.insert(
          bookUrl: 'bmb1',
          chapterUrl: const Value<String>('ch1'),
          chapterTitle: const Value<String>('第一章'),
          note: const Value<String>('重要笔记'),
          createdAt: now,
          updatedAt: now,
        ),
      );

      final bookmarks = await database.bookmarkDao.getByBook('bmb1');
      expect(bookmarks, hasLength(1));

      final searched = await database.bookmarkDao.search('bmb1', '重要');
      expect(searched, hasLength(1));

      await database.bookmarkDao.deleteByBook('bmb1');
      expect(await database.bookmarkDao.getByBook('bmb1'), isEmpty);
    });
  });

  group('CacheDao', () {
    test('upsert get getValueIfFresh deleteByKey clearExpired', () async {
      await database.cacheDao.upsert(
        CacheEntriesCompanion.insert(
          key: 'k1',
          value: const Value<String>('v1'),
        ),
      );
      final entry = await database.cacheDao.get('k1');
      expect(entry, isNotNull);
      expect(entry!.value, 'v1');

      // deadline=0 永不过期
      final fresh = await database.cacheDao.getValueIfFresh('k1', 999999999);
      expect(fresh, 'v1');

      // 过期缓存
      await database.cacheDao.upsert(
        CacheEntriesCompanion.insert(
          key: 'k2',
          value: const Value<String>('v2'),
          deadline: const Value<int>(1000),
        ),
      );
      final expired = await database.cacheDao.getValueIfFresh('k2', 2000);
      expect(expired, isNull);

      // 清理过期
      final cleared = await database.cacheDao.clearExpired(2000);
      expect(cleared, 1);
      expect(await database.cacheDao.get('k2'), isNull);

      await database.cacheDao.deleteByKey('k1');
      expect(await database.cacheDao.get('k1'), isNull);
    });
  });

  group('CookieDao', () {
    test('upsert get deleteByUrl clearAll', () async {
      await database.cookieDao.upsert(
        CookiesCompanion.insert(
          url: 'http://example.com',
          cookie: const Value<String>('session=abc'),
        ),
      );
      final cookie = await database.cookieDao.get('http://example.com');
      expect(cookie, isNotNull);
      expect(cookie!.cookie, 'session=abc');

      await database.cookieDao.deleteByUrl('http://example.com');
      expect(await database.cookieDao.get('http://example.com'), isNull);

      await database.cookieDao.upsert(
        CookiesCompanion.insert(
          url: 'http://b.com',
          cookie: const Value<String>('x=1'),
        ),
      );
      await database.cookieDao.clearAll();
      expect(await database.cookieDao.all(), isEmpty);
    });
  });

  group('ReplaceRuleDao', () {
    test('insert watchEnabled findById delete', () async {
      await database.replaceRuleDao.insertRule(
        ReplaceRulesCompanion.insert(
          pattern: const Value<String>('old'),
          replacement: const Value<String>('new'),
          enabled: const Value<bool>(true),
        ),
      );
      await database.replaceRuleDao.insertRule(
        ReplaceRulesCompanion.insert(
          pattern: const Value<String>('foo'),
          replacement: const Value<String>('bar'),
          enabled: const Value<bool>(false),
        ),
      );

      final enabled = await database.replaceRuleDao.watchEnabled().first;
      expect(enabled, hasLength(1));
      expect(enabled.first.pattern, 'old');

      final all = await database.replaceRuleDao.all();
      expect(all, hasLength(2));

      final found = await database.replaceRuleDao.findById(all.first.id);
      expect(found, isNotNull);

      await database.replaceRuleDao.deleteRule(all.first);
      expect(await database.replaceRuleDao.all(), hasLength(1));
    });

    test('enableAll', () async {
      await database.replaceRuleDao.insertRule(
        ReplaceRulesCompanion.insert(
          pattern: const Value<String>('a'),
          enabled: const Value<bool>(false),
        ),
      );
      await database.replaceRuleDao.enableAll(true);
      final all = await database.replaceRuleDao.all();
      expect(all.first.enabled, isTrue);
    });

    test('findEnabledByContentScope', () async {
      await database.replaceRuleDao.insertRule(
        ReplaceRulesCompanion.insert(
          name: const Value<String>('规则1'),
          pattern: const Value<String>('测试'),
          enabled: const Value<bool>(true),
          scopeContent: const Value<bool>(true),
        ),
      );
      final results = await database.replaceRuleDao.findEnabledByContentScope(
        '书名',
        'http://origin',
      );
      expect(results, hasLength(1));
    });
  });

  group('TxtTocRuleDao', () {
    test('insert enabled disabled count delete', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.txtTocRuleDao.insertRule(
        TxtTocRulesCompanion.insert(
          id: Value<BigInt>(BigInt.one),
          enable: const Value<bool>(true),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.txtTocRuleDao.insertRule(
        TxtTocRulesCompanion.insert(
          id: Value<BigInt>(BigInt.two),
          enable: const Value<bool>(false),
          createdAt: now,
          updatedAt: now,
        ),
      );

      expect(await database.txtTocRuleDao.count(), 2);
      expect(await database.txtTocRuleDao.enabled(), hasLength(1));
      expect(await database.txtTocRuleDao.disabled(), hasLength(1));

      await database.txtTocRuleDao.deleteRule(
        (await database.txtTocRuleDao.all()).first,
      );
      expect(await database.txtTocRuleDao.count(), 1);
    });

    test('deleteDefault removes id < 0', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.txtTocRuleDao.insertRule(
        TxtTocRulesCompanion.insert(
          id: Value<BigInt>(BigInt.from(-1)),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.txtTocRuleDao.insertRule(
        TxtTocRulesCompanion.insert(
          id: Value<BigInt>(BigInt.one),
          createdAt: now,
          updatedAt: now,
        ),
      );
      final deleted = await database.txtTocRuleDao.deleteDefault();
      expect(deleted, 1);
      expect(await database.txtTocRuleDao.count(), 1);
    });
  });

  group('SearchBookDao', () {
    test('upsert getByBookUrl clear clearExpired', () async {
      final now = DateTime.utc(2026, 7, 10);
      // 先建书源（外键约束）
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'http://src',
          name: 'src',
          createdAt: now,
          updatedAt: now,
          lastUpdateTime: now,
        ),
      );
      await database.searchBookDao.upsert(
        SearchBooksCompanion.insert(
          bookUrl: 'sb1',
          origin: 'http://src',
          name: const Value<String>('搜索书'),
          time: now,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final book = await database.searchBookDao.getByBookUrl('sb1');
      expect(book, isNotNull);
      expect(book!.name, '搜索书');

      // clearExpired
      final expired = await database.searchBookDao.clearExpired(
        now.add(const Duration(hours: 1)).millisecondsSinceEpoch,
      );
      expect(expired, 1);
      expect(await database.searchBookDao.getByBookUrl('sb1'), isNull);
    });

    test('clear by name and author', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.bookSourceDao.insertSource(
        BookSourcesCompanion.insert(
          sourceUrl: 'http://src2',
          name: 'src2',
          createdAt: now,
          updatedAt: now,
          lastUpdateTime: now,
        ),
      );
      await database.searchBookDao.upsert(
        SearchBooksCompanion.insert(
          bookUrl: 'sb2',
          origin: 'http://src2',
          name: const Value<String>('书A'),
          author: const Value<String>('作者A'),
          time: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await database.searchBookDao.clear('书A', '作者A');
      expect(await database.searchBookDao.getByBookUrl('sb2'), isNull);
    });
  });

  group('SearchKeywordDao', () {
    test('upsert get watchByUsage deleteAll', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.searchKeywordDao.upsert(
        SearchHistoryCompanion.insert(
          keyword: '关键词1',
          lastSearchTime: now,
          count: const Value<int>(5),
        ),
      );
      await database.searchKeywordDao.upsert(
        SearchHistoryCompanion.insert(
          keyword: '关键词2',
          lastSearchTime: now,
          count: const Value<int>(3),
        ),
      );

      final byUsage = await database.searchKeywordDao.watchByUsage().first;
      expect(byUsage.first.keyword, '关键词1'); // count=5 排前

      final fetched = await database.searchKeywordDao.get('关键词1');
      expect(fetched, isNotNull);
      expect(fetched!.count, 5);

      await database.searchKeywordDao.deleteAll();
      expect(await database.searchKeywordDao.all(), isEmpty);
    });
  });

  group('ReadRecordDao', () {
    test('upsert allTime getReadTimeByBook deleteByName', () async {
      await database.readRecordDao.upsert(
        ReadRecordsCompanion.insert(
          deviceId: 'dev1',
          bookName: '书A',
          readTime: Value<BigInt>(BigInt.from(60000)),
        ),
      );
      await database.readRecordDao.upsert(
        ReadRecordsCompanion.insert(
          deviceId: 'dev2',
          bookName: '书A',
          readTime: Value<BigInt>(BigInt.from(30000)),
        ),
      );

      final total = await database.readRecordDao.allTime();
      expect(total, BigInt.from(90000));

      final byBook = await database.readRecordDao.getReadTimeByBook('书A');
      expect(byBook, BigInt.from(90000));

      await database.readRecordDao.deleteByName('书A');
      expect(await database.readRecordDao.all(), isEmpty);
    });

    test('getReadTimeByDevice', () async {
      await database.readRecordDao.upsert(
        ReadRecordsCompanion.insert(
          deviceId: 'dev1',
          bookName: '书B',
          readTime: Value<BigInt>(BigInt.from(12000)),
        ),
      );
      final time = await database.readRecordDao.getReadTimeByDevice(
        'dev1',
        '书B',
      );
      expect(time, BigInt.from(12000));
    });
  });

  group('ReadingProgressDao', () {
    test('upsert getByBookUrl watchByBookUrl delete', () async {
      final now = DateTime.utc(2026, 7, 10);
      await database.bookDao.insertBook(
        BooksCompanion.insert(
          bookUrl: 'rp1',
          createdAt: now,
          updatedAt: now,
          lastCheckTime: now,
          lastReadTime: now,
          latestChapterTime: now,
        ),
      );
      await database.readingProgressDao.upsert(
        ReadingProgressCompanion.insert(bookUrl: 'rp1', updatedAt: now),
      );

      final progress = await database.readingProgressDao.getByBookUrl('rp1');
      expect(progress, isNotNull);
      expect(progress!.chapterIndex, 0);

      final watched = await database.readingProgressDao
          .watchByBookUrl('rp1')
          .first;
      expect(watched, isNotNull);

      await database.readingProgressDao.deleteByBookUrl('rp1');
      expect(await database.readingProgressDao.getByBookUrl('rp1'), isNull);
    });
  });

  test('AppDatabase exposes all 16 DAOs', () {
    expect(database.appMetadataDao, isNotNull);
    expect(database.bookDao, isNotNull);
    expect(database.bookChapterDao, isNotNull);
    expect(database.bookChapterContentDao, isNotNull);
    expect(database.bookSourceDao, isNotNull);
    expect(database.bookGroupDao, isNotNull);
    expect(database.bookGroupMemberDao, isNotNull);
    expect(database.bookmarkDao, isNotNull);
    expect(database.cacheDao, isNotNull);
    expect(database.cookieDao, isNotNull);
    expect(database.replaceRuleDao, isNotNull);
    expect(database.txtTocRuleDao, isNotNull);
    expect(database.searchBookDao, isNotNull);
    expect(database.searchKeywordDao, isNotNull);
    expect(database.readRecordDao, isNotNull);
    expect(database.readingProgressDao, isNotNull);
  });
}

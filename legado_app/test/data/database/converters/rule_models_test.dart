import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/converters/read_config.dart';
import 'package:legado_app/data/database/converters/rule_models.dart';

void main() {
  group('SearchRule', () {
    test('fromJson / toJson round trip preserves all fields', () {
      const rule = SearchRule(
        checkKeyWord: 'keyword',
        bookList: '.bookList',
        name: '.name',
        author: '.author',
        intro: '.intro',
        kind: '.kind',
        lastChapter: '.lastChapter',
        updateTime: '.updateTime',
        bookUrl: '.bookUrl',
        coverUrl: '.coverUrl',
        wordCount: '.wordCount',
      );

      final json = rule.toJson();
      final restored = SearchRule.fromJson(json);

      expect(restored, rule);
    });

    test('toJson omits null fields (Gson-compatible)', () {
      const rule = SearchRule(name: 'only-name');
      final json = rule.toJson();

      expect(json, containsPair('name', 'only-name'));
      expect(json, isNot(contains('checkKeyWord')));
      expect(json, isNot(contains('bookList')));
      expect(json, isNot(contains('author')));
    });

    test('fromJson with empty map produces all-null rule', () {
      final rule = SearchRule.fromJson(const <String, Object?>{});

      expect(rule.checkKeyWord, isNull);
      expect(rule.name, isNull);
      expect(rule.bookList, isNull);
    });

    test('copyWith works correctly', () {
      const original = SearchRule(name: 'orig', author: 'auth');
      final copied = original.copyWith(name: 'new');

      expect(copied.name, 'new');
      expect(copied.author, 'auth');
    });

    test('equality works for identical rules', () {
      const a = SearchRule(name: 'x', author: 'y');
      const b = SearchRule(name: 'x', author: 'y');

      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });
  });

  group('ExploreRule', () {
    test('round trip preserves fields', () {
      const rule = ExploreRule(
        bookList: '.list',
        name: '.name',
        author: '.author',
        intro: '.intro',
        kind: '.kind',
        lastChapter: '.lastChapter',
        updateTime: '.updateTime',
        bookUrl: '.bookUrl',
        coverUrl: '.coverUrl',
        wordCount: '.wordCount',
      );

      final json = rule.toJson();
      final restored = ExploreRule.fromJson(json);

      expect(restored, rule);
    });

    test('toJson omits null fields', () {
      const rule = ExploreRule(bookList: 'only');
      final json = rule.toJson();

      expect(json.length, 1);
      expect(json, containsPair('bookList', 'only'));
    });
  });

  group('BookInfoRule', () {
    test('round trip preserves fields', () {
      const rule = BookInfoRule(
        init: 'init',
        name: '.name',
        author: '.author',
        intro: '.intro',
        kind: '.kind',
        lastChapter: '.lastChapter',
        updateTime: '.updateTime',
        coverUrl: '.coverUrl',
        tocUrl: '.tocUrl',
        wordCount: '.wordCount',
        canReName: '1',
        downloadUrls: '.downloadUrls',
      );

      final json = rule.toJson();
      final restored = BookInfoRule.fromJson(json);

      expect(restored, rule);
    });
  });

  group('TocRule', () {
    test('round trip preserves fields', () {
      const rule = TocRule(
        preUpdateJs: 'preUpdateJs',
        chapterList: '.chapterList',
        chapterName: '.chapterName',
        chapterUrl: '.chapterUrl',
        formatJs: 'formatJs',
        isVolume: '.isVolume',
        isVip: '.isVip',
        isPay: '.isPay',
        updateTime: '.updateTime',
        nextTocUrl: '.nextTocUrl',
      );

      final json = rule.toJson();
      final restored = TocRule.fromJson(json);

      expect(restored, rule);
    });
  });

  group('ContentRule', () {
    test('round trip preserves fields', () {
      const rule = ContentRule(
        content: '.content',
        subContent: '.subContent',
        title: '.title',
        nextContentUrl: '.nextContentUrl',
        webJs: 'webJs',
        sourceRegex: 'sourceRegex',
        replaceRegex: 'replaceRegex',
        imageStyle: 'FULL',
        imageDecode: 'decodeJs',
        payAction: 'payJs',
        callBackJs: 'callbackJs',
      );

      final json = rule.toJson();
      final restored = ContentRule.fromJson(json);

      expect(restored, rule);
    });

    test('subContent field is preserved (general sub-content, not lyrics)', () {
      const rule = ContentRule(content: 'main', subContent: 'sub');
      expect(rule.subContent, 'sub');
    });
  });

  group('ReviewRule', () {
    test('round trip preserves fields', () {
      const rule = ReviewRule(
        reviewUrl: '.reviewUrl',
        avatarRule: '.avatarRule',
        contentRule: '.contentRule',
        postTimeRule: '.postTimeRule',
        reviewQuoteUrl: '.reviewQuoteUrl',
        voteUpUrl: '.voteUpUrl',
        voteDownUrl: '.voteDownUrl',
        postReviewUrl: '.postReviewUrl',
        postQuoteUrl: '.postQuoteUrl',
        deleteUrl: '.deleteUrl',
      );

      final json = rule.toJson();
      final restored = ReviewRule.fromJson(json);

      expect(restored, rule);
    });
  });

  group('ReadConfig', () {
    test('round trip preserves fields', () {
      const config = ReadConfig(
        reverseToc: true,
        pageAnim: 2,
        reSegment: true,
        imageStyle: 'FULL',
        useReplaceRule: true,
        delTag: 1024,
        splitLongChapter: false,
        startDate: 1735689600000,
        startChapter: 5,
        dailyChapters: 10,
      );

      final json = config.toJson();
      final restored = ReadConfig.fromJson(json);

      expect(restored, config);
    });

    test('default values are applied', () {
      const config = ReadConfig();

      expect(config.reverseToc, isFalse);
      expect(config.reSegment, isFalse);
      expect(config.delTag, 0);
      expect(config.splitLongChapter, isTrue);
      expect(config.dailyChapters, 3);
    });

    test('does not contain TTS/audio fields', () {
      const config = ReadConfig();
      final json = config.toJson();

      // TTS/audio fields must not appear in the model or JSON.
      expect(json, isNot(contains('ttsEngine')));
      expect(json, isNot(contains('readSimulating')));
      expect(json, isNot(contains('openCredits')));
      expect(json, isNot(contains('closeCredits')));
      expect(json, isNot(contains('playMode')));
      expect(json, isNot(contains('playSpeed')));
    });

    test('toJson omits null fields', () {
      const config = ReadConfig(pageAnim: 1);
      final json = config.toJson();

      // pageAnim is non-null, should be present.
      expect(json, containsPair('pageAnim', 1));
      // imageStyle, useReplaceRule, startDate, startChapter are null — omitted.
      expect(json, isNot(contains('imageStyle')));
      expect(json, isNot(contains('useReplaceRule')));
      expect(json, isNot(contains('startDate')));
      expect(json, isNot(contains('startChapter')));
    });
  });
}

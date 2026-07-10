import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/converters/book_source_type.dart';
import 'package:legado_app/data/database/converters/read_config.dart';
import 'package:legado_app/data/database/converters/rule_models.dart';
import 'package:legado_app/data/database/converters/rule_type_converters.dart';

void main() {
  group('SearchRuleConverter', () {
    const converter = SearchRuleConverter();

    test('null round trips to null', () {
      expect(converter.toSql(null), isNull);
      expect(converter.fromSql(null), isNull);
    });

    test('empty string returns null', () {
      expect(converter.fromSql(''), isNull);
    });

    test('"null" string returns null (Android ReviewRule compatibility)', () {
      expect(converter.fromSql('null'), isNull);
    });

    test('non-null rule round trips', () {
      const rule = SearchRule(name: 'test', author: 'auth');
      final sql = converter.toSql(rule);
      final restored = converter.fromSql(sql);

      expect(restored, isNotNull);
      expect(restored!.name, 'test');
      expect(restored.author, 'auth');
    });

    test('invalid JSON returns null', () {
      expect(converter.fromSql('not-json'), isNull);
    });

    test('non-map JSON returns null', () {
      expect(converter.fromSql('[]'), isNull);
      expect(converter.fromSql('"string"'), isNull);
      expect(converter.fromSql('42'), isNull);
    });
  });

  group('ExploreRuleConverter', () {
    const converter = ExploreRuleConverter();

    test('round trip preserves fields', () {
      const rule = ExploreRule(bookList: '.list', name: '.name');
      final restored = converter.fromSql(converter.toSql(rule));

      expect(restored, isNotNull);
      expect(restored!.bookList, '.list');
      expect(restored.name, '.name');
    });

    test('null round trips', () {
      expect(converter.toSql(null), isNull);
      expect(converter.fromSql(null), isNull);
    });
  });

  group('BookInfoRuleConverter', () {
    const converter = BookInfoRuleConverter();

    test('round trip preserves fields', () {
      const rule = BookInfoRule(
        name: '.name',
        author: '.author',
        tocUrl: '.toc',
      );
      final restored = converter.fromSql(converter.toSql(rule));

      expect(restored, isNotNull);
      expect(restored!.name, '.name');
      expect(restored.author, '.author');
      expect(restored.tocUrl, '.toc');
    });
  });

  group('TocRuleConverter', () {
    const converter = TocRuleConverter();

    test('round trip preserves fields', () {
      const rule = TocRule(
        chapterList: '.chapterList',
        chapterName: '.chapterName',
        chapterUrl: '.chapterUrl',
        nextTocUrl: '.nextTocUrl',
      );
      final restored = converter.fromSql(converter.toSql(rule));

      expect(restored, isNotNull);
      expect(restored!.chapterList, '.chapterList');
      expect(restored.chapterName, '.chapterName');
      expect(restored.chapterUrl, '.chapterUrl');
      expect(restored.nextTocUrl, '.nextTocUrl');
    });
  });

  group('ContentRuleConverter', () {
    const converter = ContentRuleConverter();

    test('round trip preserves fields', () {
      const rule = ContentRule(
        content: '.content',
        nextContentUrl: '.nextContentUrl',
        replaceRegex: 'replaceRegex',
      );
      final restored = converter.fromSql(converter.toSql(rule));

      expect(restored, isNotNull);
      expect(restored!.content, '.content');
      expect(restored.nextContentUrl, '.nextContentUrl');
      expect(restored.replaceRegex, 'replaceRegex');
    });
  });

  group('ReviewRuleConverter', () {
    const converter = ReviewRuleConverter();

    test('round trip preserves fields', () {
      const rule = ReviewRule(
        reviewUrl: '.reviewUrl',
        contentRule: '.contentRule',
      );
      final restored = converter.fromSql(converter.toSql(rule));

      expect(restored, isNotNull);
      expect(restored!.reviewUrl, '.reviewUrl');
      expect(restored.contentRule, '.contentRule');
    });

    test('Android "null" string safely returns null', () {
      // Android ReviewRule converter always writes "null" and returns null.
      // Flutter converter must handle this gracefully.
      expect(converter.fromSql('null'), isNull);
    });
  });

  group('ReadConfigConverter', () {
    const converter = ReadConfigConverter();

    test('null round trips to null', () {
      expect(converter.toSql(null), isNull);
      expect(converter.fromSql(null), isNull);
    });

    test('round trip preserves fields', () {
      const config = ReadConfig(
        reverseToc: true,
        pageAnim: 3,
        reSegment: true,
        imageStyle: 'FULL',
        useReplaceRule: true,
        delTag: 512,
        splitLongChapter: false,
        startDate: 1735689600000,
        startChapter: 1,
        dailyChapters: 5,
      );
      final restored = converter.fromSql(converter.toSql(config));

      expect(restored, isNotNull);
      expect(restored!.reverseToc, isTrue);
      expect(restored.pageAnim, 3);
      expect(restored.reSegment, isTrue);
      expect(restored.imageStyle, 'FULL');
      expect(restored.useReplaceRule, isTrue);
      expect(restored.delTag, 512);
      expect(restored.splitLongChapter, isFalse);
      expect(restored.startDate, 1735689600000);
      expect(restored.startChapter, 1);
      expect(restored.dailyChapters, 5);
    });

    test('serialized JSON does not contain TTS/audio fields', () {
      const config = ReadConfig();
      final sql = converter.toSql(config);

      expect(sql, isNotNull);
      expect(sql, isNot(contains('ttsEngine')));
      expect(sql, isNot(contains('readSimulating')));
      expect(sql, isNot(contains('openCredits')));
      expect(sql, isNot(contains('closeCredits')));
      expect(sql, isNot(contains('playMode')));
      expect(sql, isNot(contains('playSpeed')));
    });
  });

  group('BookSourceType', () {
    test('intValue matches Android BookSourceType constants', () {
      expect(BookSourceType.text.intValue, 0);
      expect(BookSourceType.audio.intValue, 1);
      expect(BookSourceType.image.intValue, 2);
      expect(BookSourceType.file.intValue, 3);
      expect(BookSourceType.video.intValue, 4);
    });

    test('fromInt resolves correct type', () {
      expect(BookSourceType.fromInt(0), BookSourceType.text);
      expect(BookSourceType.fromInt(1), BookSourceType.audio);
      expect(BookSourceType.fromInt(2), BookSourceType.image);
      expect(BookSourceType.fromInt(3), BookSourceType.file);
      expect(BookSourceType.fromInt(4), BookSourceType.video);
    });

    test('fromInt falls back to text for unknown values', () {
      expect(BookSourceType.fromInt(99), BookSourceType.text);
      expect(BookSourceType.fromInt(-1), BookSourceType.text);
    });
  });

  group('BookSourceTypeConverter', () {
    const converter = BookSourceTypeConverter();

    test('toSql returns int value', () {
      expect(converter.toSql(BookSourceType.text), 0);
      expect(converter.toSql(BookSourceType.audio), 1);
      expect(converter.toSql(BookSourceType.image), 2);
      expect(converter.toSql(BookSourceType.file), 3);
      expect(converter.toSql(BookSourceType.video), 4);
    });

    test('fromSql resolves correct type', () {
      expect(converter.fromSql(0), BookSourceType.text);
      expect(converter.fromSql(1), BookSourceType.audio);
      expect(converter.fromSql(2), BookSourceType.image);
      expect(converter.fromSql(3), BookSourceType.file);
      expect(converter.fromSql(4), BookSourceType.video);
    });

    test('round trip is consistent', () {
      for (final type in BookSourceType.values) {
        final sql = converter.toSql(type);
        final restored = converter.fromSql(sql);
        expect(restored, type);
      }
    });

    test('fromSql with unknown value falls back to text', () {
      expect(converter.fromSql(99), BookSourceType.text);
    });
  });
}

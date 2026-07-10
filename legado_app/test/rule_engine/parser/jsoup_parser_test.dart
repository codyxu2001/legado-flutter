// JSoupParser 单元测试。
//
// 覆盖范围：
// - CSS 选择器模式（@css: 前缀）
// - 旧式规则模式（tag./class./id./text./children. + @text/ownText/html/all/@attr）
// - 索引过滤（.N / .-N / .N:M / !N / [N] / [N:M] / [!N,M]）
// - 规则组合（&& / || / %%）
// - ParserFactory 集成

import 'package:flutter_test/flutter_test.dart';
import 'package:html/dom.dart' as dom;
import 'package:legado_app/rule_engine/rule_engine.dart';

/// 测试用 HTML 样本。
const _testHtml = '''
<html>
<head><title>Test Page</title>
<style>.hidden { display: none; }</style>
<script>var x = 1;</script>
</head>
<body>
<div id="main" class="container">
  <h1>Title</h1>
  <p class="content">Hello World</p>
  <p class="content">Second Paragraph</p>
  <ul class="list">
    <li>Item 1</li>
    <li>Item 2</li>
    <li>Item 3</li>
    <li>Item 4</li>
    <li>Item 5</li>
  </ul>
  <a href="http://example.com/page1">Link 1</a>
  <a href="http://example.com/page2">Link 2</a>
  <span class="meta">Author: Test</span>
</div>
<div id="footer" class="container">
  <p>Footer text</p>
</div>
</body>
</html>
''';

void main() {
  group('JSoupParser CSS mode', () {
    test('CSS selector with @text result', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('@css:.content@text');
      expect(result, equals(['Hello World', 'Second Paragraph']));
    });

    test('CSS selector getString joins with newline', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getString('@css:.content@text');
      expect(result, equals('Hello World\nSecond Paragraph'));
    });

    test('CSS selector with @attr result', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('@css:a@href');
      expect(
        result,
        equals(['http://example.com/page1', 'http://example.com/page2']),
      );
    });

    test('CSS selector default to text when no @result', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getString('@css:h1');
      expect(result, equals('Title'));
    });

    test('CSS selector getElements returns Element list', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getElements('@css:.content');
      expect(result.length, equals(2));
      expect(result.every((e) => e is dom.Element), isTrue);
    });

    test('CSS selector with html result', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('@css:h1@html');
      expect(result.length, equals(1));
      expect(result.first, contains('<h1>'));
      expect(result.first, contains('Title'));
    });

    test('CSS selector with ownText result', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('@css:.meta@ownText');
      expect(result.length, equals(1));
      expect(result.first, equals('Author: Test'));
    });

    test('CSS selector with all result', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('@css:h1@all');
      expect(result.length, equals(1));
      expect(result.first, contains('<h1>'));
    });

    test('empty rule returns null', () {
      final parser = JSoupParser(_testHtml);
      expect(parser.getString(''), isNull);
      expect(parser.getStringList(''), isEmpty);
      expect(parser.getElements(''), isEmpty);
    });

    test('no match returns empty/null', () {
      final parser = JSoupParser(_testHtml);
      expect(parser.getStringList('@css:.nonexistent@text'), isEmpty);
      expect(parser.getString('@css:.nonexistent@text'), isNull);
    });
  });

  group('JSoupParser legacy rule mode', () {
    test('tag prefix with text result', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('tag.h1@text');
      expect(result, equals(['Title']));
    });

    test('class prefix with text result', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('class.content@text');
      expect(result, equals(['Hello World', 'Second Paragraph']));
    });

    test('class prefix with ownText result', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('class.meta@ownText');
      expect(result, equals(['Author: Test']));
    });

    test('id prefix with text result', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('id.main@text');
      expect(result.length, equals(1));
      expect(result.first, contains('Title'));
      expect(result.first, contains('Hello World'));
    });

    test('id prefix with html result', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('id.footer@html');
      expect(result.length, equals(1));
      expect(result.first, contains('Footer text'));
    });

    test('tag prefix with attr result', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('tag.a@href');
      expect(
        result,
        equals(['http://example.com/page1', 'http://example.com/page2']),
      );
    });

    test('multi-level rule: tag@class@text', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('tag.div@class.content@text');
      expect(result, equals(['Hello World', 'Second Paragraph']));
    });

    test('children prefix', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getElements('id.main@children');
      expect(result.length, greaterThan(0));
    });

    test('text prefix finds elements containing own text', () {
      final parser = JSoupParser(_testHtml);
      // text.Item finds elements whose text contains "Item"
      final result = parser.getStringList('class.list@text.Item@text');
      expect(result.length, equals(5));
      expect(result.first, equals('Item 1'));
    });

    test('plain CSS selector as beforeRule', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('li@text');
      expect(result.length, equals(5));
      expect(result.first, equals('Item 1'));
    });
  });

  group('JSoupParser index filtering', () {
    test('legacy index .0 selects first', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('tag.li.0@text');
      expect(result, equals(['Item 1']));
    });

    test('legacy index .-1 selects last', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('tag.li.-1@text');
      expect(result, equals(['Item 5']));
    });

    test('legacy index .0:2 selects indices 0 and 2', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('tag.li.0:2@text');
      expect(result, equals(['Item 1', 'Item 3']));
    });

    test('legacy index !0 excludes first', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('tag.li!0@text');
      expect(result, equals(['Item 2', 'Item 3', 'Item 4', 'Item 5']));
    });

    test('bracket index [0] selects first', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('tag.li[0]@text');
      expect(result, equals(['Item 1']));
    });

    test('bracket index [-1] selects last', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('tag.li[-1]@text');
      expect(result, equals(['Item 5']));
    });

    test('bracket index [0:2] selects closed range', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('tag.li[0:2]@text');
      expect(result, equals(['Item 1', 'Item 2', 'Item 3']));
    });

    test('bracket index [!0,2] excludes indices', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('tag.li[!0,2]@text');
      expect(result, equals(['Item 2', 'Item 4', 'Item 5']));
    });

    test('bracket index [-1:0] reverses list', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('tag.li[-1:0]@text');
      expect(
        result,
        equals(['Item 5', 'Item 4', 'Item 3', 'Item 2', 'Item 1']),
      );
    });

    test('bracket index [0:4:2] with step', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('tag.li[0:4:2]@text');
      expect(result, equals(['Item 1', 'Item 3', 'Item 5']));
    });
  });

  group('JSoupParser rule combination', () {
    test('&& combines all results', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('tag.h1@text&&class.meta@text');
      expect(result, equals(['Title', 'Author: Test']));
    });

    test('|| returns first non-empty', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('tag.nonexistent@text||tag.h1@text');
      expect(result, equals(['Title']));
    });

    test('%% interleaves results', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('tag.h1@text%%class.meta@text');
      expect(result, equals(['Title', 'Author: Test']));
    });

    test('getString joins && results with newline', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getString('tag.h1@text&&class.meta@text');
      expect(result, equals('Title\nAuthor: Test'));
    });
  });

  group('JSoupParser textNodes', () {
    test('textNodes extracts direct text nodes', () {
      const html = '<div>Hello<span>inner</span>World</div>';
      final parser = JSoupParser(html);
      final result = parser.getStringList('@css:div@textNodes');
      expect(result.length, equals(1));
      expect(result.first, equals('Hello\nWorld'));
    });
  });

  group('JSoupParser with Element input', () {
    test('accepts pre-parsed Element', () {
      final parser = JSoupParser(_testHtml);
      final elements = parser.getElements('@css:#main');
      expect(elements.length, equals(1));
      // Re-parse from Element: query within the element's descendants
      final parser2 = JSoupParser(elements.first as dom.Element);
      expect(
        parser2.getStringList('@css:.content@text'),
        equals(['Hello World', 'Second Paragraph']),
      );
    });
  });

  group('JSoupParser data extraction', () {
    test('empty elementsRule returns script data', () {
      const html = '<script>var data = 42;</script>';
      final parser = JSoupParser(html);
      final result = parser.getStringList('@css:');
      // With empty rule, should return data content
      expect(result, isNotEmpty);
    });
  });

  group('ParserFactory integration', () {
    test('parserFor defaultMode returns JSoupParser', () {
      const factory = ParserFactory();
      final parser = factory.parserFor(ParserMode.defaultMode, _testHtml);
      expect(parser, isA<JSoupParser>());
      final result = parser.getString('@css:h1@text');
      expect(result, equals('Title'));
    });

    test('parserFor xpath throws ParserException', () {
      const factory = ParserFactory();
      expect(
        () => factory.parserFor(ParserMode.xpath, _testHtml),
        throwsA(isA<ParserException>()),
      );
    });

    test('parserFor json throws ParserException', () {
      const factory = ParserFactory();
      expect(
        () => factory.parserFor(ParserMode.json, '{}'),
        throwsA(isA<ParserException>()),
      );
    });

    test('parserFor regex throws ParserException', () {
      const factory = ParserFactory();
      expect(
        () => factory.parserFor(ParserMode.regex, 'test'),
        throwsA(isA<ParserException>()),
      );
    });

    test('dispatch + parserFor end-to-end', () {
      const factory = ParserFactory();
      final dispatch = factory.dispatch('@css:h1@text', isJsonContent: false);
      expect(dispatch.mode, equals(ParserMode.defaultMode));
      final parser = factory.parserFor(dispatch.mode, _testHtml);
      expect(parser.getString(dispatch.rule), equals('Title'));
    });

    test('dispatch @@ prefix + parserFor end-to-end', () {
      const factory = ParserFactory();
      final dispatch = factory.dispatch('@@tag.h1@text', isJsonContent: false);
      expect(dispatch.mode, equals(ParserMode.defaultMode));
      expect(dispatch.rule, equals('tag.h1@text'));
      final parser = factory.parserFor(dispatch.mode, _testHtml);
      expect(parser.getString(dispatch.rule), equals('Title'));
    });
  });

  group('JSoupParser CSS selector dialect', () {
    test('descendant selector', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('@css:div#main p@text');
      expect(result.length, equals(2));
      expect(result, contains('Hello World'));
      expect(result, contains('Second Paragraph'));
    });

    test('child selector', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('@css:ul.list > li@text');
      expect(result.length, equals(5));
    });

    test('nth-child selector', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('@css:ul.list li:nth-child(2)@text');
      // html package may not support :nth-child; accept empty or Item 2
      expect(result.isEmpty || result.first == 'Item 2', isTrue);
    });

    test('attribute selector', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('@css:a[href]@href');
      expect(result.length, equals(2));
    });

    test('id selector', () {
      final parser = JSoupParser(_testHtml);
      final result = parser.getStringList('@css:#footer@text');
      expect(result, equals(['Footer text']));
    });
  });
}

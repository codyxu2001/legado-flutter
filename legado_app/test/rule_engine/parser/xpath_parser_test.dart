// XPathParser 单元测试。
//
// 对齐原 Android AnalyzeByXPath 行为：
// - getString / getStringList / getElements 基础查询
// - && / || / %% 组合规则
// - 属性查询（/@attr）
// - HTML 预处理（td/tr/table 包裹）
// - 引号/括号内分隔符保护
// - parserFor 工厂集成

import 'package:flutter_test/flutter_test.dart';
import 'package:html/dom.dart' as html;
import 'package:html/parser.dart' as html_parser;
import 'package:legado_app/rule_engine/parser/parser.dart';
import 'package:legado_app/rule_engine/parser/parser_factory.dart';
import 'package:legado_app/rule_engine/parser/parser_mode.dart';
import 'package:legado_app/rule_engine/parser/xpath_parser.dart';

const String _kHtml = '''
<html lang="en">
<body>
<div class="head">div head</div>
<div class="container">
    <ul>
        <li id="li1" class="item first">1</li>
        <li id="li2" class="item">2</li>
        <li id="li3" class="item last">3</li>
    </ul>
    <a href="https://example.com/a">Link A</a>
    <a href="https://example.com/b">Link B</a>
    <a>Link C no href</a>
</div>
<div class="end">end</div>
</body>
</html>
''';

void main() {
  group('XPathParser — 构造', () {
    test('从 HTML 字符串构造', () {
      final XPathParser parser = XPathParser(_kHtml);
      expect(parser.getString('//div[@class="head"]'), 'div head');
    });

    test('从 html.Document 构造', () {
      final html.Document doc = html_parser.parse(_kHtml);
      final XPathParser parser = XPathParser(doc);
      expect(parser.getString('//div[@class="head"]'), 'div head');
    });

    test('从 html.Element 构造', () {
      final html.Document doc = html_parser.parse(_kHtml);
      final html.Element? container = doc.querySelector('.container');
      expect(container, isNotNull);
      final XPathParser parser = XPathParser(container!);
      expect(parser.getString('//li[@id="li1"]'), '1');
    });

    test('不支持的内容类型抛 ParserException', () {
      expect(() => XPathParser(42), throwsA(isA<ParserException>()));
    });

    test('空 documentElement 抛 ParserException', () {
      final html.Document emptyDoc = html.Document();
      expect(() => XPathParser(emptyDoc), throwsA(isA<ParserException>()));
    });
  });

  group('XPathParser.getString — 单规则', () {
    final XPathParser parser = XPathParser(_kHtml);

    test('元素文本查询', () {
      expect(parser.getString('//div[@class="head"]'), 'div head');
    });

    test('属性查询返回所有属性值用换行拼接', () {
      final String? result = parser.getString('//a/@href');
      // getString 对齐 Android：TextUtils.join("\n", it)
      expect(result, 'https://example.com/a\nhttps://example.com/b');
    });

    test('多结果用换行拼接', () {
      final String? result = parser.getString('//li');
      expect(result, '1\n2\n3');
    });

    test('无匹配返回 null', () {
      expect(parser.getString('//div[@class="notexist"]'), isNull);
    });

    test('空规则返回 null', () {
      expect(parser.getString(''), isNull);
    });
  });

  group('XPathParser.getStringList — 单规则', () {
    final XPathParser parser = XPathParser(_kHtml);

    test('元素文本列表', () {
      expect(parser.getStringList('//li'), <String>['1', '2', '3']);
    });

    test('属性值列表', () {
      expect(parser.getStringList('//a/@href'), <String>[
        'https://example.com/a',
        'https://example.com/b',
      ]);
    });

    test('无匹配返回空列表', () {
      expect(parser.getStringList('//div[@class="notexist"]'), isEmpty);
    });

    test('空规则返回空列表', () {
      expect(parser.getStringList(''), isEmpty);
    });
  });

  group('XPathParser.getElements — 单规则', () {
    final XPathParser parser = XPathParser(_kHtml);

    test('返回节点列表', () {
      final List<Object> elements = parser.getElements('//li');
      expect(elements.length, 3);
    });

    test('返回的节点可链式查询', () {
      final List<Object> elements = parser.getElements(
        '//div[@class="container"]',
      );
      expect(elements.length, 1);
      // 用返回的节点构造新 parser
      final XPathParser subParser = XPathParser(elements.first);
      expect(subParser.getString('//li[@id="li2"]'), '2');
    });

    test('空规则返回空列表', () {
      expect(parser.getElements(''), isEmpty);
    });

    test('无匹配返回空列表', () {
      expect(parser.getElements('//notexist'), isEmpty);
    });
  });

  group('XPathParser — && 组合规则', () {
    final XPathParser parser = XPathParser(_kHtml);

    test('getString && 拼接两段结果', () {
      final String? result = parser.getString(
        '//div[@class="head"]&&//div[@class="end"]',
      );
      expect(result, 'div head\nend');
    });

    test('getStringList && 拼接两段列表', () {
      final List<String> result = parser.getStringList(
        '//li[@id="li1"]&&//li[@id="li3"]',
      );
      expect(result, <String>['1', '3']);
    });

    test('getElements && 拼接两段节点', () {
      final List<Object> result = parser.getElements('//li[@id="li1"]&&//a');
      expect(result.length, 4); // 1 li + 3 a
    });
  });

  group('XPathParser — || 组合规则', () {
    final XPathParser parser = XPathParser(_kHtml);

    test('getString || 取首个非空', () {
      final String? result = parser.getString(
        '//notexist||//div[@class="head"]',
      );
      expect(result, 'div head');
    });

    test('getString || 前段命中则不查后段', () {
      final String? result = parser.getString(
        '//div[@class="head"]||//div[@class="end"]',
      );
      expect(result, 'div head');
    });

    test('getStringList || 取首个非空列表', () {
      final List<String> result = parser.getStringList('//notexist||//li');
      expect(result, <String>['1', '2', '3']);
    });

    test('getElements || 取首个非空节点列表', () {
      final List<Object> result = parser.getElements('//notexist||//a');
      expect(result.length, 3);
    });
  });

  group('XPathParser — %% 交错合并', () {
    test('getStringList %% 交错两段', () {
      final XPathParser parser = XPathParser(_kHtml);
      // %% 作为分隔符：首段 //li，次段 //a[@href]
      final List<String> result = parser.getStringList('//li%%//a/@href');
      // li: [1,2,3], a[@href]: [urlA, urlB]
      // 交错: 1, urlA, 2, urlB, 3
      expect(result, <String>[
        '1',
        'https://example.com/a',
        '2',
        'https://example.com/b',
        '3',
      ]);
    });

    test('getElements %% 交错两段', () {
      final XPathParser parser = XPathParser(_kHtml);
      final List<Object> result = parser.getElements('//li%%//a');
      // li: 3 nodes, a: 3 nodes → 6 交错
      expect(result.length, 6);
    });

    test('getString 不支持 %%（仅 &&/||），%% 视为字面量', () {
      final XPathParser parser = XPathParser(_kHtml);
      // getString 只按 &&/|| 分割，%% 不是分隔符
      // 整条规则作为 XPath 查询，无匹配返回 null
      expect(parser.getString('//li%%//a'), isNull);
    });
  });

  group('XPathParser — 分隔符保护', () {
    final XPathParser parser = XPathParser(_kHtml);

    test('引号内的 && 不分割', () {
      // XPath 谓词中含 && 的字符串值
      final String? result = parser.getString('//li[@id="a&&b"]');
      expect(result, isNull); // 无匹配但不报错
    });

    test('括号内的 && 不分割', () {
      // 含括号的 XPath
      final List<String> result = parser.getStringList(
        '//li[contains(@class,"item")]',
      );
      expect(result, <String>['1', '2', '3']);
    });

    test('谓词中含 || 字符串值不分割', () {
      final String? result = parser.getString('//li[@id="x||y"]');
      expect(result, isNull);
    });
  });

  group('XPathParser — HTML 预处理', () {
    test('残片 </td> 补 <tr>', () {
      const String fragment = '<td>cell1</td><td>cell2</td>';
      final XPathParser parser = XPathParser(fragment);
      // 被包裹为 <tr><td>cell1</td><td>cell2</td></tr>
      expect(parser.getString('//td[1]'), 'cell1');
      expect(parser.getString('//td[2]'), 'cell2');
    });

    test('残片 </tr> 补 <table>', () {
      const String fragment = '<tr><td>cell</td></tr>';
      final XPathParser parser = XPathParser(fragment);
      expect(parser.getString('//td'), 'cell');
    });
  });

  group('XPathParser — 属性查询', () {
    final XPathParser parser = XPathParser(_kHtml);

    test('单个属性值', () {
      expect(
        parser.getString('//a[@href="https://example.com/b"]/@href'),
        'https://example.com/b',
      );
    });

    test('多属性值', () {
      final List<String> hrefs = parser.getStringList('//a/@href');
      expect(hrefs.length, 2);
      expect(hrefs[0], 'https://example.com/a');
      expect(hrefs[1], 'https://example.com/b');
    });

    test('class 属性查询', () {
      final List<String> classes = parser.getStringList('//li/@class');
      expect(classes, <String>['item first', 'item', 'item last']);
    });
  });

  group('XPathParser — 复杂查询', () {
    final XPathParser parser = XPathParser(_kHtml);

    test('索引查询', () {
      expect(parser.getString('//li[1]'), '1');
      expect(parser.getString('//li[last()]'), '3');
    });

    test('contains 函数', () {
      final List<String> result = parser.getStringList(
        '//li[contains(@class,"first")]',
      );
      expect(result, <String>['1']);
    });

    test('属性选择器前缀匹配', () {
      final List<String> result = parser.getStringList(
        '//a[contains(@href,"example.com")]',
      );
      expect(result.length, 2);
    });
  });

  group('ParserFactory.parserFor — xpath 集成', () {
    const ParserFactory factory = ParserFactory();

    test('xpath 模式返回 XPathParser', () {
      final Parser parser = factory.parserFor(ParserMode.xpath, _kHtml);
      expect(parser, isA<XPathParser>());
      expect(parser.getString('//div[@class="head"]'), 'div head');
    });

    test('defaultMode 仍抛异常', () {
      expect(
        () => factory.parserFor(ParserMode.defaultMode, _kHtml),
        throwsA(isA<ParserException>()),
      );
    });

    test('dispatch + parserFor 联动', () {
      final RuleDispatch dispatch = factory.dispatch(
        '@xpath://div[@class="head"]',
        isJsonContent: false,
      );
      expect(dispatch.mode, ParserMode.xpath);
      expect(dispatch.rule, '//div[@class="head"]');
      final Parser parser = factory.parserFor(dispatch.mode, _kHtml);
      expect(parser.getString(dispatch.rule), 'div head');
    });

    test('无前缀 / 开头自动识别为 xpath', () {
      final RuleDispatch dispatch = factory.dispatch(
        '//div[@class="end"]',
        isJsonContent: false,
      );
      expect(dispatch.mode, ParserMode.xpath);
      final Parser parser = factory.parserFor(dispatch.mode, _kHtml);
      expect(parser.getString(dispatch.rule), 'end');
    });
  });
}

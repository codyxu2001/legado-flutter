import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/rule_engine/parser/jsonpath_parser.dart';

void main() {
  // 测试数据：模拟书源搜索结果 JSON
  const String searchJson = '''
{
  "books": [
    {"title": "三体", "author": "刘慈欣", "price": 35},
    {"title": "球状闪电", "author": "刘慈欣", "price": 28},
    {"title": "沙丘", "author": "赫伯特", "price": 45}
  ],
  "total": 3,
  "source": "test"
}
''';

  // 嵌套 JSON（用于递归下降测试）
  const String nestedJson = '''
{
  "store": {
    "book": [
      {"category": "科幻", "title": "三体", "price": 35},
      {"category": "科幻", "title": "球状闪电", "price": 28},
      {"category": "魔幻", "title": "沙丘", "price": 45}
    ],
    "name": "书店"
  }
}
''';

  group('JsonPathParser — 构造与输入类型', () {
    test('接受 JSON 字符串', () {
      final JsonPathParser parser = JsonPathParser(searchJson);
      expect(parser.getString(r'$.total'), '3');
    });

    test('接受已解析的 Map', () {
      final Object data = jsonDecode(searchJson) as Object;
      final JsonPathParser parser = JsonPathParser(data);
      expect(parser.getString(r'$.source'), 'test');
    });

    test('空字符串内容返回 null', () {
      final JsonPathParser parser = JsonPathParser('');
      expect(parser.getString(r'$.x'), isNull);
    });

    test('非 JSON 字符串保留为原始字符串', () {
      final JsonPathParser parser = JsonPathParser('not json');
      expect(parser.getString(r'$.x'), isNull);
    });
  });

  group('JsonPathParser.getString — 基本路径', () {
    late JsonPathParser parser;

    setUp(() {
      parser = JsonPathParser(searchJson);
    });

    test(r'$.total 返回数字字符串', () {
      expect(parser.getString(r'$.total'), '3');
    });

    test(r'$.source 返回字符串', () {
      expect(parser.getString(r'$.source'), 'test');
    });

    test(r'$.books[0].title 返回嵌套字段', () {
      expect(parser.getString(r'$.books[0].title'), '三体');
    });

    test(r'$.books[1].author 返回数组索引', () {
      expect(parser.getString(r'$.books[1].author'), '刘慈欣');
    });

    test(r'$.books[-1].title 返回最后元素', () {
      expect(parser.getString(r'$.books[-1].title'), '沙丘');
    });

    test('空规则返回 null', () {
      expect(parser.getString(''), isNull);
    });

    test('不存在的路径返回 null', () {
      expect(parser.getString(r'$.nonexistent'), isNull);
    });

    test('无效 JsonPath 语法返回 null', () {
      expect(parser.getString(r'$.[invalid'), isNull);
    });
  });

  group('JsonPathParser.getString — 递归下降', () {
    late JsonPathParser parser;

    setUp(() {
      parser = JsonPathParser(nestedJson);
    });

    test(r'$..title 返回所有 title', () {
      final String? result = parser.getString(r'$..title');
      expect(result, isNotNull);
      // 三个 title 用 \n 连接
      final List<String> titles = result!.split('\n');
      expect(titles.length, 3);
      expect(titles, containsAll(<String>['三体', '球状闪电', '沙丘']));
    });

    test(r'$..price 返回所有 price', () {
      final String? result = parser.getString(r'$..price');
      expect(result, isNotNull);
      final List<String> prices = result!.split('\n');
      expect(prices.length, 3);
      expect(prices, containsAll(<String>['35', '28', '45']));
    });

    test(r'$.store..name 返回嵌套递归', () {
      expect(parser.getString(r'$.store..name'), '书店');
    });
  });

  group('JsonPathParser.getString — 过滤器', () {
    late JsonPathParser parser;

    setUp(() {
      parser = JsonPathParser(nestedJson);
    });

    test(r'过滤器 [?(@.price < 30)] 返回匹配项', () {
      final String? result = parser.getString(
        r'$.store.book[?(@.price < 30)].title',
      );
      expect(result, '球状闪电');
    });

    test(r'过滤器 [?(@.category == "科幻")] 返回多个匹配', () {
      final String? result = parser.getString(
        r'$.store.book[?(@.category == "科幻")].title',
      );
      expect(result, isNotNull);
      final List<String> titles = result!.split('\n');
      expect(titles.length, 2);
      expect(titles, containsAll(<String>['三体', '球状闪电']));
    });

    test(r'过滤器内 && 不被误分割为规则操作符', () {
      // JsonPath 过滤器内的 && 是逻辑运算符，不是规则分割符
      final String? result = parser.getString(
        r'$.store.book[?(@.price > 20 && @.price < 40)].title',
      );
      expect(result, isNotNull);
      final List<String> titles = result!.split('\n');
      expect(titles.length, 2);
      expect(titles, containsAll(<String>['三体', '球状闪电']));
    });
  });

  group('JsonPathParser.getString — && 操作符', () {
    late JsonPathParser parser;

    setUp(() {
      parser = JsonPathParser(searchJson);
    });

    test(r'&& 拼接两条规则结果', () {
      final String? result = parser.getString(r'$.total&&$.source');
      expect(result, isNotNull);
      // && 拼接，用 \n 连接
      final List<String> parts = result!.split('\n');
      expect(parts, containsAll(<String>['3', 'test']));
    });

    test(r'&& 拼接多条规则结果', () {
      final String? result = parser.getString(
        r'$.total&&$.source&&$.books[0].title',
      );
      expect(result, isNotNull);
      final List<String> parts = result!.split('\n');
      expect(parts.length, 3);
      expect(parts, containsAll(<String>['3', 'test', '三体']));
    });

    test('&& 跳过空结果继续拼接', () {
      final String? result = parser.getString(r'$.nonexistent&&$.source');
      expect(result, 'test');
    });
  });

  group('JsonPathParser.getString — || 操作符', () {
    late JsonPathParser parser;

    setUp(() {
      parser = JsonPathParser(searchJson);
    });

    test(r'|| 取第一个非空结果', () {
      final String? result = parser.getString(r'$.nonexistent||$.source');
      expect(result, 'test');
    });

    test(r'|| 第一个匹配即停止', () {
      final String? result = parser.getString(
        r'$.total||$.source||$.books[0].title',
      );
      expect(result, '3');
    });

    test(r'|| 全部为空时返回 null', () {
      final String? result = parser.getString(r'$.nonexistent||$.also_missing');
      expect(result, isNull);
    });
  });

  group('JsonPathParser.getStringList — 基本', () {
    late JsonPathParser parser;

    setUp(() {
      parser = JsonPathParser(searchJson);
    });

    test(r'$..title 返回所有标题列表', () {
      final List<String> result = parser.getStringList(r'$.books[*].title');
      expect(result.length, 3);
      expect(result, <String>['三体', '球状闪电', '沙丘']);
    });

    test(r'$.books[*].author 返回所有作者', () {
      final List<String> result = parser.getStringList(r'$.books[*].author');
      expect(result.length, 3);
      expect(result, <String>['刘慈欣', '刘慈欣', '赫伯特']);
    });

    test(r'$.total 返回单个元素列表', () {
      final List<String> result = parser.getStringList(r'$.total');
      expect(result, <String>['3']);
    });

    test('空规则返回空列表', () {
      expect(parser.getStringList(''), isEmpty);
    });

    test('不存在的路径返回空列表', () {
      expect(parser.getStringList(r'$.nonexistent'), isEmpty);
    });
  });

  group('JsonPathParser.getStringList — && 操作符', () {
    late JsonPathParser parser;

    setUp(() {
      parser = JsonPathParser(searchJson);
    });

    test(r'&& 拼接两个列表', () {
      final List<String> result = parser.getStringList(
        r'$.books[0].title&&$.books[1].title',
      );
      expect(result, <String>['三体', '球状闪电']);
    });

    test(r'&& 拼接多个列表', () {
      final List<String> result = parser.getStringList(
        r'$.books[0].title&&$.books[1].title&&$.books[2].title',
      );
      expect(result, <String>['三体', '球状闪电', '沙丘']);
    });
  });

  group('JsonPathParser.getStringList — %% 操作符', () {
    test('%% 交错合并两个列表', () {
      const String json = '''
{"a": ["a1", "a2", "a3"], "b": ["b1", "b2", "b3"]}
''';
      final JsonPathParser parser = JsonPathParser(json);
      final List<String> result = parser.getStringList(r'$.a[*]%%$.b[*]');
      // 交错：a1, b1, a2, b2, a3, b3
      expect(result, <String>['a1', 'b1', 'a2', 'b2', 'a3', 'b3']);
    });

    test('%% 不等长列表交错', () {
      const String json = '''
{"a": ["a1", "a2", "a3"], "b": ["b1"]}
''';
      final JsonPathParser parser = JsonPathParser(json);
      final List<String> result = parser.getStringList(r'$.a[*]%%$.b[*]');
      // 交错：a1, b1, a2, a3
      expect(result, <String>['a1', 'b1', 'a2', 'a3']);
    });
  });

  group('JsonPathParser.getStringList — || 操作符', () {
    late JsonPathParser parser;

    setUp(() {
      parser = JsonPathParser(searchJson);
    });

    test(r'|| 取第一个非空列表', () {
      final List<String> result = parser.getStringList(
        r'$.nonexistent||$.books[*].title',
      );
      expect(result, <String>['三体', '球状闪电', '沙丘']);
    });
  });

  group('JsonPathParser.getElements — 基本', () {
    late JsonPathParser parser;

    setUp(() {
      parser = JsonPathParser(searchJson);
    });

    test(r'$.books[*] 返回原始对象列表', () {
      final List<Object> result = parser.getElements(r'$.books[*]');
      expect(result.length, 3);
      // 每个元素应该是 Map
      for (final Object element in result) {
        expect(element, isA<Map<dynamic, dynamic>>());
      }
    });

    test(r'$.total 返回单个数字', () {
      final List<Object> result = parser.getElements(r'$.total');
      expect(result.length, 1);
      expect(result.first, 3);
    });

    test(r'$.books[0].title 返回单个字符串', () {
      final List<Object> result = parser.getElements(r'$.books[0].title');
      expect(result.length, 1);
      expect(result.first, '三体');
    });

    test('空规则返回空列表', () {
      expect(parser.getElements(''), isEmpty);
    });

    test('不存在的路径返回空列表', () {
      expect(parser.getElements(r'$.nonexistent'), isEmpty);
    });
  });

  group('JsonPathParser.getElements — && 操作符', () {
    late JsonPathParser parser;

    setUp(() {
      parser = JsonPathParser(searchJson);
    });

    test(r'&& 拼接两个结果列表', () {
      final List<Object> result = parser.getElements(r'$.books[0]&&$.books[1]');
      expect(result.length, 2);
      expect(result.every((Object e) => e is Map), isTrue);
    });
  });

  group(r'JsonPathParser — 内嵌规则 {$.rule}', () {
    test('内嵌规则替换为求值结果', () {
      const String json = '{"title": "三体", "author": "刘慈欣"}';
      final JsonPathParser parser = JsonPathParser(json);
      // {$.title} 应替换为 "三体"
      final String? result = parser.getString(r'{$.title}');
      expect(result, '三体');
    });

    test('内嵌规则带前缀文本', () {
      const String json = '{"title": "三体"}';
      final JsonPathParser parser = JsonPathParser(json);
      final String? result = parser.getString(r'书名: {$.title}');
      expect(result, '书名: 三体');
    });

    test('内嵌规则带后缀文本', () {
      const String json = '{"title": "三体"}';
      final JsonPathParser parser = JsonPathParser(json);
      final String? result = parser.getString(r'{$.title} (好书)');
      expect(result, '三体 (好书)');
    });

    test('多个内嵌规则', () {
      const String json = '{"title": "三体", "author": "刘慈欣"}';
      final JsonPathParser parser = JsonPathParser(json);
      final String? result = parser.getString(r'{$.title} - {$.author}');
      expect(result, '三体 - 刘慈欣');
    });

    test('内嵌规则结果用于 getStringList', () {
      const String json = '{"title": "三体"}';
      final JsonPathParser parser = JsonPathParser(json);
      final List<String> result = parser.getStringList(r'{$.title}');
      expect(result, <String>['三体']);
    });

    test('无内嵌规则时走直接 JsonPath', () {
      const String json = '{"title": "三体"}';
      final JsonPathParser parser = JsonPathParser(json);
      // 不含 {$. 的规则，直接走 JsonPath
      expect(parser.getString(r'$.title'), '三体');
    });
  });

  group('JsonPathParser — 边界情况', () {
    test('布尔值转为字符串', () {
      const String json = '{"active": true, "disabled": false}';
      final JsonPathParser parser = JsonPathParser(json);
      expect(parser.getString(r'$.active'), 'true');
      expect(parser.getString(r'$.disabled'), 'false');
    });

    test('null 值转为空字符串', () {
      const String json = '{"a": null}';
      final JsonPathParser parser = JsonPathParser(json);
      // json_path 可能返回 null 或不匹配
      // 核心是 getString 不崩溃
      expect(parser.getString(r'$.a'), anyOf(isNull, ''));
    });

    test('数组直接作为内容', () {
      const String json = '[{"a": 1}, {"a": 2}]';
      final JsonPathParser parser = JsonPathParser(json);
      final List<String> result = parser.getStringList(r'$[*].a');
      expect(result, <String>['1', '2']);
    });

    test('通配符 * 匹配所有字段', () {
      const String json = '{"a": "x", "b": "y"}';
      final JsonPathParser parser = JsonPathParser(json);
      final List<String> result = parser.getStringList(r'$.*');
      expect(result.length, 2);
      expect(result.toSet(), <String>{'x', 'y'});
    });

    test('数组切片 [1:3]', () {
      const String json = '{"arr": [10, 20, 30, 40, 50]}';
      final JsonPathParser parser = JsonPathParser(json);
      final List<String> result = parser.getStringList(r'$.arr[1:3]');
      expect(result, <String>['20', '30']);
    });
  });

  group('JsonPathParser — 复杂规则组合', () {
    test('|| + 内嵌规则组合', () {
      const String json = '{"a": "val_a", "b": "val_b"}';
      final JsonPathParser parser = JsonPathParser(json);
      // 先取 {$.a}，如果为空取 $.b
      final String? result = parser.getString(r'{$.a}||{$.b}');
      expect(result, 'val_a');
    });

    test('&& + 过滤器组合', () {
      const String json = '''
{"meta": {"count": 2}, "items": [{"name": "x"}, {"name": "y"}]}
''';
      final JsonPathParser parser = JsonPathParser(json);
      final String? result = parser.getString(
        r'$.meta.count&&$.items[?(@.name == "x")].name',
      );
      expect(result, isNotNull);
      final List<String> parts = result!.split('\n');
      expect(parts, contains('2'));
      expect(parts, contains('x'));
    });
  });
}

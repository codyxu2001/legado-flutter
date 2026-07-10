import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/rule_engine/parser/parser.dart';
import 'package:legado_app/rule_engine/parser/parser_mode.dart';
import 'package:legado_app/rule_engine/parser/regex_parser.dart';

void main() {
  group('RegexParser.getString — 单正则', () {
    test('无捕获组：返回首个整段匹配', () {
      final RegexParser parser = RegexParser('hello world, hello dart');
      expect(parser.getString(r'hello'), equals('hello'));
    });

    test('有捕获组：返回首个匹配的组 1', () {
      final RegexParser parser = RegexParser('title: 解析入门 title: 进阶');
      expect(parser.getString(r'title:\s*(\S+)'), equals('解析入门'));
    });

    test('多个匹配只返回首个', () {
      final RegexParser parser = RegexParser('a1 b2 c3');
      expect(parser.getString(r'([a-z])(\d)'), equals('a'));
    });

    test('无匹配返回 null', () {
      final RegexParser parser = RegexParser('hello world');
      expect(parser.getString(r'xyz'), isNull);
    });

    test('空规则返回 null', () {
      final RegexParser parser = RegexParser('hello world');
      expect(parser.getString(''), isNull);
    });

    test('纯空白规则返回 null', () {
      final RegexParser parser = RegexParser('hello world');
      expect(parser.getString('   '), isNull);
    });

    test('非 String 内容自动 toString', () {
      final RegexParser parser = RegexParser(12345);
      expect(parser.getString(r'\d{2}'), equals('12'));
    });
  });

  group('RegexParser.getString — 链式 && ', () {
    test('两段正则：非末尾拼接所有匹配后传入末尾', () {
      // 第一段匹配所有数字，拼接为 '123'，第二段取前两个
      final RegexParser parser = RegexParser('a1b2c3');
      expect(parser.getString(r'\d&&\d{2}'), equals('12'));
    });

    test('链式中第一段无匹配返回 null', () {
      final RegexParser parser = RegexParser('abc');
      expect(parser.getString(r'\d&&\w'), isNull);
    });

    test('链式末段无匹配返回 null', () {
      // 第一段匹配 'abc' 拼接，第二段无数字
      final RegexParser parser = RegexParser('abcabc');
      expect(parser.getString(r'[a-z]+&&\d'), isNull);
    });

    test('三段正则链式', () {
      // a1b2 → 匹配字母拼接 'ab' → 匹配任意字符取首个 'a'
      final RegexParser parser = RegexParser('a1b2');
      expect(parser.getString(r'[a-z]&&[a-z]&&.'), equals('a'));
    });

    test('&& 分隔的多段含空白段被过滤', () {
      // 'a&&&&' 拆分为 ['a', '', '']，过滤空白段后等价于 ['a']。
      // 若未过滤，空正则 '' 会匹配空串导致返回 ''；过滤后返回 'a'。
      final RegexParser parser = RegexParser('xa');
      expect(parser.getString(r'a&&&&'), equals('a'));
    });
  });

  group('RegexParser.getStringList — 单正则', () {
    test('无捕获组：返回所有整段匹配', () {
      final RegexParser parser = RegexParser('a1 b2 c3');
      expect(parser.getStringList(r'[a-z]\d'), equals(['a1', 'b2', 'c3']));
    });

    test('有捕获组：返回每条匹配的组 1', () {
      final RegexParser parser = RegexParser('k1 v2 k3');
      expect(parser.getStringList(r'([a-z])(\d)'), equals(['k', 'v', 'k']));
    });

    test('无匹配返回空列表', () {
      final RegexParser parser = RegexParser('hello');
      expect(parser.getStringList(r'xyz'), isEmpty);
    });

    test('空规则返回空列表', () {
      final RegexParser parser = RegexParser('hello');
      expect(parser.getStringList(''), isEmpty);
    });
  });

  group('RegexParser.getStringList — 链式 &&', () {
    test('两段正则：末段返回所有匹配', () {
      // 第一段匹配数字拼接 '123'，第二段匹配每个数字
      final RegexParser parser = RegexParser('a1b2c3');
      expect(parser.getStringList(r'\d&&\d'), equals(['1', '2', '3']));
    });

    test('链式中第一段无匹配返回空列表', () {
      final RegexParser parser = RegexParser('abc');
      expect(parser.getStringList(r'\d&&\w'), isEmpty);
    });
  });

  group('RegexParser.getElements — 单正则', () {
    test('返回每条匹配的全部捕获组 [0..groupCount]', () {
      // (a)(1) → 组0='a1', 组1='a', 组2='1'
      final RegexParser parser = RegexParser('a1 b2');
      final List<Object> result = parser.getElements(r'([a-z])(\d)');
      expect(result.length, equals(2));
      expect(result[0], isA<List<String>>());
      expect(result[0] as List<String>, equals(['a1', 'a', '1']));
      expect(result[1] as List<String>, equals(['b2', 'b', '2']));
    });

    test('无捕获组：每条返回单元素列表 [组0]', () {
      final RegexParser parser = RegexParser('a b c');
      final List<Object> result = parser.getElements(r'[a-z]');
      expect(result.length, equals(3));
      expect(result[0] as List<String>, equals(['a']));
      expect(result[1] as List<String>, equals(['b']));
      expect(result[2] as List<String>, equals(['c']));
    });

    test('无匹配返回空列表', () {
      final RegexParser parser = RegexParser('hello');
      expect(parser.getElements(r'xyz'), isEmpty);
    });

    test('空规则返回空列表', () {
      final RegexParser parser = RegexParser('hello');
      expect(parser.getElements(''), isEmpty);
    });

    test('可选组未参与匹配时为空字符串', () {
      // 'ab' 无数字，(c)? 不匹配 → 组为 ''
      final RegexParser parser = RegexParser('ab');
      final List<Object> result = parser.getElements(r'a(b)(c)?');
      expect(result.length, equals(1));
      expect(result[0] as List<String>, equals(['ab', 'b', '']));
    });
  });

  group('RegexParser.getElements — 链式 &&', () {
    test('两段正则：末段返回每条匹配的全部组', () {
      // 第一段匹配数字拼接 '12'，第二段 (.) 匹配每个字符
      final RegexParser parser = RegexParser('x1y2');
      final List<Object> result = parser.getElements(r'\d&&(.)');
      expect(result.length, equals(2));
      expect(result[0] as List<String>, equals(['1', '1']));
      expect(result[1] as List<String>, equals(['2', '2']));
    });

    test('链式中第一段无匹配返回空列表', () {
      final RegexParser parser = RegexParser('abc');
      expect(parser.getElements(r'\d&&.'), isEmpty);
    });
  });

  group('RegexParser 错误处理（D20 不兼容方言）', () {
    test('无效正则抛 ParserException', () {
      final RegexParser parser = RegexParser('hello');
      expect(
        () => parser.getString('('),
        throwsA(
          isA<ParserException>().having(
            (ParserException e) => e.mode,
            'mode',
            ParserMode.regex,
          ),
        ),
      );
    });

    test('无效正则在 getStringList 中抛 ParserException', () {
      final RegexParser parser = RegexParser('hello');
      expect(
        () => parser.getStringList('*invalid'),
        throwsA(isA<ParserException>()),
      );
    });

    test('无效正则在 getElements 中抛 ParserException', () {
      final RegexParser parser = RegexParser('hello');
      expect(
        () => parser.getElements('[unclosed'),
        throwsA(isA<ParserException>()),
      );
    });
  });

  group('RegexParser 实现 Parser 接口', () {
    test('实现 Parser 抽象', () {
      final Parser parser = RegexParser('hello');
      expect(parser, isA<Parser>());
    });
  });
}

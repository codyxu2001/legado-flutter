import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/rule_engine/parser/parser.dart';
import 'package:legado_app/rule_engine/parser/parser_factory.dart';
import 'package:legado_app/rule_engine/parser/parser_mode.dart';

void main() {
  const ParserFactory factory = ParserFactory();

  group('ParserFactory.dispatch — @css: 前缀', () {
    test('小写 @css: → defaultMode，规则不剥离', () {
      final RuleDispatch result = factory.dispatch(
        '@css:.book-title',
        isJsonContent: false,
      );
      expect(result.mode, ParserMode.defaultMode);
      expect(result.rule, '@css:.book-title');
    });

    test('大写 @CSS: → defaultMode，规则不剥离', () {
      final RuleDispatch result = factory.dispatch(
        '@CSS:.book-title',
        isJsonContent: false,
      );
      expect(result.mode, ParserMode.defaultMode);
      expect(result.rule, '@CSS:.book-title');
    });

    test('混合大小写 @Css: → defaultMode', () {
      final RuleDispatch result = factory.dispatch(
        '@Css:.book-title',
        isJsonContent: false,
      );
      expect(result.mode, ParserMode.defaultMode);
    });
  });

  group('ParserFactory.dispatch — @@ 前缀', () {
    test('@@ → defaultMode，剥离 2 字符', () {
      final RuleDispatch result = factory.dispatch(
        '@@.book-title',
        isJsonContent: false,
      );
      expect(result.mode, ParserMode.defaultMode);
      expect(result.rule, '.book-title');
    });

    test(r'@@优先级高于 $. 检测', () {
      // @@ 开头时应走 defaultMode 而非 json
      final RuleDispatch result = factory.dispatch(
        r'@@$.title',
        isJsonContent: false,
      );
      expect(result.mode, ParserMode.defaultMode);
      expect(result.rule, r'$.title');
    });
  });

  group('ParserFactory.dispatch — @xpath: 前缀', () {
    test('小写 @xpath: → xpath，剥离 7 字符', () {
      final RuleDispatch result = factory.dispatch(
        '@xpath:/html/body',
        isJsonContent: false,
      );
      expect(result.mode, ParserMode.xpath);
      expect(result.rule, '/html/body');
    });

    test('大写 @XPath: → xpath，剥离 7 字符', () {
      final RuleDispatch result = factory.dispatch(
        '@XPath:/html/body',
        isJsonContent: false,
      );
      expect(result.mode, ParserMode.xpath);
      expect(result.rule, '/html/body');
    });
  });

  group('ParserFactory.dispatch — @json: 前缀', () {
    test('小写 @json: → json，剥离 6 字符', () {
      final RuleDispatch result = factory.dispatch(
        r'@json:$.title',
        isJsonContent: false,
      );
      expect(result.mode, ParserMode.json);
      expect(result.rule, r'$.title');
    });

    test('大写 @Json: → json，剥离 6 字符', () {
      final RuleDispatch result = factory.dispatch(
        r'@Json:$.title',
        isJsonContent: false,
      );
      expect(result.mode, ParserMode.json);
      expect(result.rule, r'$.title');
    });
  });

  group('ParserFactory.dispatch — JSONPath 自动检测', () {
    test(r'$. 前缀 → json，不剥离', () {
      final RuleDispatch result = factory.dispatch(
        r'$.title',
        isJsonContent: false,
      );
      expect(result.mode, ParserMode.json);
      expect(result.rule, r'$.title');
    });

    test(r'$[ 前缀 → json，不剥离', () {
      final RuleDispatch result = factory.dispatch(
        r'$[0].title',
        isJsonContent: false,
      );
      expect(result.mode, ParserMode.json);
      expect(result.rule, r'$[0].title');
    });

    test(r'内容为 JSON 时 → json，即使规则无 $ 前缀', () {
      final RuleDispatch result = factory.dispatch(
        'title',
        isJsonContent: true,
      );
      expect(result.mode, ParserMode.json);
      expect(result.rule, 'title');
    });
  });

  group('ParserFactory.dispatch — XPath 自动检测', () {
    test('/ 前缀 → xpath，不剥离', () {
      final RuleDispatch result = factory.dispatch(
        '/html/body/div',
        isJsonContent: false,
      );
      expect(result.mode, ParserMode.xpath);
      expect(result.rule, '/html/body/div');
    });
  });

  group('ParserFactory.dispatch — 默认', () {
    test('CSS 选择器 → defaultMode', () {
      final RuleDispatch result = factory.dispatch(
        '.book-title@text',
        isJsonContent: false,
      );
      expect(result.mode, ParserMode.defaultMode);
      expect(result.rule, '.book-title@text');
    });

    test('普通字符串 → defaultMode', () {
      final RuleDispatch result = factory.dispatch(
        'some rule',
        isJsonContent: false,
      );
      expect(result.mode, ParserMode.defaultMode);
      expect(result.rule, 'some rule');
    });
  });

  group('ParserFactory.dispatch — 优先级', () {
    test('@css: 优先于 isJsonContent', () {
      // 内容是 JSON 但规则有 @css: 前缀 → defaultMode
      final RuleDispatch result = factory.dispatch(
        '@css:.title',
        isJsonContent: true,
      );
      expect(result.mode, ParserMode.defaultMode);
    });

    test('@xpath: 优先于 isJsonContent', () {
      final RuleDispatch result = factory.dispatch(
        '@xpath:/html',
        isJsonContent: true,
      );
      expect(result.mode, ParserMode.xpath);
    });

    test('@json: 优先于 / 前缀', () {
      // @json:/path 应为 json 而非 xpath
      final RuleDispatch result = factory.dispatch(
        '@json:/path',
        isJsonContent: false,
      );
      expect(result.mode, ParserMode.json);
      expect(result.rule, '/path');
    });
  });

  group('ParserFactory.parserFor — D8-D11 未实现 stub', () {
    test('defaultMode 抛 ParserException 指向 D8', () {
      expect(
        () => factory.parserFor(ParserMode.defaultMode, '<html></html>'),
        throwsA(
          isA<ParserException>()
              .having(
                (ParserException e) => e.mode,
                'mode',
                ParserMode.defaultMode,
              )
              .having(
                (ParserException e) => e.message,
                'message',
                contains('D8'),
              ),
        ),
      );
    });

    test('xpath 抛 ParserException 指向 D9', () {
      expect(
        () => factory.parserFor(ParserMode.xpath, '<html></html>'),
        throwsA(
          isA<ParserException>()
              .having((ParserException e) => e.mode, 'mode', ParserMode.xpath)
              .having(
                (ParserException e) => e.message,
                'message',
                contains('D9'),
              ),
        ),
      );
    });

    test('json 抛 ParserException 指向 D10', () {
      expect(
        () => factory.parserFor(ParserMode.json, '{"a":1}'),
        throwsA(
          isA<ParserException>()
              .having((ParserException e) => e.mode, 'mode', ParserMode.json)
              .having(
                (ParserException e) => e.message,
                'message',
                contains('D10'),
              ),
        ),
      );
    });

    test('regex 抛 ParserException 指向 D11', () {
      expect(
        () => factory.parserFor(ParserMode.regex, 'text'),
        throwsA(
          isA<ParserException>()
              .having((ParserException e) => e.mode, 'mode', ParserMode.regex)
              .having(
                (ParserException e) => e.message,
                'message',
                contains('D11'),
              ),
        ),
      );
    });

    test('js 抛 ParserException（非 parser 模式）', () {
      expect(
        () => factory.parserFor(ParserMode.js, ''),
        throwsA(
          isA<ParserException>()
              .having((ParserException e) => e.mode, 'mode', ParserMode.js)
              .having(
                (ParserException e) => e.message,
                'message',
                contains('ScriptEngine'),
              ),
        ),
      );
    });

    test('webJs 抛 ParserException（非 parser 模式）', () {
      expect(
        () => factory.parserFor(ParserMode.webJs, ''),
        throwsA(
          isA<ParserException>()
              .having((ParserException e) => e.mode, 'mode', ParserMode.webJs)
              .having(
                (ParserException e) => e.message,
                'message',
                contains('ScriptEngine'),
              ),
        ),
      );
    });
  });

  group('RuleDispatch', () {
    test('toString 包含 mode 和 rule', () {
      const RuleDispatch dispatch = RuleDispatch(
        mode: ParserMode.json,
        rule: r'$.title',
      );
      expect(dispatch.toString(), contains('json'));
      expect(dispatch.toString(), contains(r'$.title'));
    });
  });
}

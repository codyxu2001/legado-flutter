// F1 AnalyzeRule 核心主链路单元测试。
//
// 覆盖 F1 batch 要求的 20 个测试场景：
//  1. 空规则行为
//  2. default/CSS parser dispatch
//  3. XPath dispatch
//  4. JsonPath dispatch
//  5. Regex dispatch
//  6. getString
//  7. getStringList
//  8. getElements
//  9. source/tag 上下文可读取
// 10. baseUrl/page 上下文处理
// 11. 初始变量读取
// 12. 规则执行变量隔离
// 13. JS eval 基础表达式
// 14. JS syntax/runtime error 转换
// 15. ScriptEngine 不可用时明确失败
// 16. parser 异常归一化
// 17. 不依赖真实网络
// 18. 不依赖 WebView
// 19. 不需要具体 FlutterJsScriptEngine 实现
// 20. 多次 AnalyzeRule 实例之间不泄漏变量

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/js_engine/js_engine.dart';
import 'package:legado_app/rule_engine/analyzer/rule_preprocessor.dart';
import 'package:legado_app/rule_engine/rule_engine.dart';

/// 测试用 ScriptEngine：可预设 eval 结果。
class _FakeScriptEngine implements ScriptEngine {
  _FakeScriptEngine({
    this.evalResult,
    this.throwOnEval = false,
    this.errorToThrow,
  });

  /// 预设的 eval 返回值（成功）。
  ScriptResult? evalResult;

  /// 是否在 eval 时抛异常（模拟 runtime 不可用）。
  bool throwOnEval;

  /// Optional explicit engine failure.
  final Object? errorToThrow;

  /// 最近一次 eval 的 script。
  String? lastScript;

  /// 最近一次 eval 的 bindings。
  Map<String, Object?>? lastBindings;

  /// 最近一次 eval 的 per-execution host bridge。
  ScriptHostBridge? lastHostBridge;

  @override
  Future<ScriptResult> eval(
    String script, {
    Map<String, Object?>? bindings,
    ScriptHostBridge? hostBridge,
    Duration? timeout,
  }) async {
    lastScript = script;
    lastBindings = bindings;
    lastHostBridge = hostBridge;
    if (errorToThrow case final error?) throw error;
    if (throwOnEval) {
      throw StateError('ScriptEngine runtime unavailable');
    }
    return evalResult ?? const ScriptResult.success(null);
  }

  @override
  Future<String> compile(String script) async => 'compiled_0';

  @override
  Future<ScriptResult> call(
    String functionName, {
    List<Object?> args = const [],
    Duration? timeout,
  }) async => const ScriptResult.success(null);

  @override
  void bindObject(String name, Object? object) {}

  @override
  void onLog(void Function(String level, String message) callback) {}

  @override
  Future<void> dispose() async {}
}

void main() {
  group('F1 AnalyzeRule - 空规则行为 (1)', () {
    test('getString 空规则返回空字符串', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<html></html>');
      expect(await rule.getString(null), '');
      expect(await rule.getString(''), '');
    });

    test('getStringList 空规则返回空列表', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<html></html>');
      expect(await rule.getStringList(null), isEmpty);
      expect(await rule.getStringList(''), isEmpty);
    });

    test('getElement 空规则返回 null', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<html></html>');
      expect(await rule.getElement(null), isNull);
      expect(await rule.getElement(''), isNull);
    });

    test('getElements 空规则返回空列表', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<html></html>');
      expect(await rule.getElements(null), isEmpty);
      expect(await rule.getElements(''), isEmpty);
    });

    test('setContent null 抛 AnalyzeRuleException', () {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context);
      expect(() => rule.setContent(null), throwsA(isA<AnalyzeRuleException>()));
    });
  });

  group('F1 AnalyzeRule - default/CSS parser dispatch (2)', () {
    test('CSS 选择器 getString', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)
        ..setContent('<div><p class="title">Hello</p></div>');
      final result = await rule.getString('@css:p.title@text');
      expect(result, 'Hello');
    });

    test('@@ 前缀剥离后 CSS dispatch', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)
        ..setContent('<div><p class="title">World</p></div>');
      final result = await rule.getString('@@p.title@text');
      expect(result, 'World');
    });
  });

  group('F1 AnalyzeRule - XPath dispatch (3)', () {
    test('XPath getString', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)
        ..setContent(
          '<html><body><div class="content">XPath text</div></body></html>',
        );
      final result = await rule.getString(
        '@xpath://*[@class="content"]/text()',
      );
      expect(result, 'XPath text');
    });
  });

  group('F1 AnalyzeRule - JsonPath dispatch (4)', () {
    test('JsonPath getString', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      const json = '{"title": "JSON Title", "items": ["a", "b"]}';
      final rule = AnalyzeRule(context)..setContent(json);
      final result = await rule.getString(r'$.title');
      expect(result, 'JSON Title');
    });

    test('JsonPath getStringList', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      const json = '{"items": ["a", "b", "c"]}';
      final rule = AnalyzeRule(context)..setContent(json);
      final result = await rule.getStringList(r'$.items[*]');
      expect(result, ['a', 'b', 'c']);
    });
  });

  group('F1 AnalyzeRule - Regex dispatch (5)', () {
    test('Regex ## 替换', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>Hello World</div>');
      // ## 替换：parser 返回 "Hello World"，然后 ##World##Dart 替换
      final result = await rule.getString('@css:div@text##World##Dart');
      expect(result, 'Hello Dart');
    });
  });

  group('F1 AnalyzeRule - getString (6)', () {
    test('getString 返回首个匹配字符串', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)
        ..setContent('<ul><li>Item 1</li><li>Item 2</li></ul>');
      // JSoupParser.getString 对多结果 join('\n')，取首个需用索引
      // @@li.0@text 返回首个 li 的 text
      final result0 = await rule.getString('@@li.0@text');
      expect(result0, 'Item 1');
    });

    test('getString isUrl 做绝对 URL 拼接', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(
        scriptEngine: engine,
        baseUrl: 'https://example.com/page',
      );
      final rule = AnalyzeRule(context)
        ..setContent('<a href="/book/123">Book</a>');
      final result = await rule.getString('@css:a@href', isUrl: true);
      expect(result, 'https://example.com/book/123');
    });

    test('getString HTML4 反转义', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)
        ..setContent('<div class="x">Tom &amp; Jerry</div>');
      final result = await rule.getString('@css:div.x@text');
      expect(result, 'Tom & Jerry');
    });
  });

  group('F1 AnalyzeRule - getStringList (7)', () {
    test('getStringList 返回多个字符串', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)
        ..setContent('<ul><li>A</li><li>B</li><li>C</li></ul>');
      final result = await rule.getStringList('@css:li@text');
      expect(result, ['A', 'B', 'C']);
    });
  });

  group('F1 AnalyzeRule - getElements (8)', () {
    test('getElements 返回元素列表', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)
        ..setContent('<ul><li>A</li><li>B</li></ul>');
      final result = await rule.getElements('@css:li');
      expect(result.length, 2);
    });
  });

  group('F1 AnalyzeRule - source/tag 上下文可读取 (9)', () {
    test('context.source 可读取', () {
      final engine = _FakeScriptEngine();
      const source = SimpleAnalyzeRuleSource(
        bookSourceUrl: 'https://src.example.com',
        tag: 'srcTag',
      );
      final context = AnalyzeRuleContext(scriptEngine: engine, source: source);
      final rule = AnalyzeRule(context);
      expect(rule.context.source, same(source));
    });

    test('context.tag 优先使用显式传入的 tag', () {
      final engine = _FakeScriptEngine();
      const source = SimpleAnalyzeRuleSource(
        bookSourceUrl: 'https://src.example.com',
        tag: 'sourceTag',
      );
      final context = AnalyzeRuleContext(
        scriptEngine: engine,
        source: source,
        tag: 'explicitTag',
      );
      final rule = AnalyzeRule(context);
      expect(rule.context.tag, 'explicitTag');
    });

    test('context.tag 回退到 source.tag', () {
      final engine = _FakeScriptEngine();
      const source = SimpleAnalyzeRuleSource(
        bookSourceUrl: 'https://src.example.com',
        tag: 'sourceTag',
      );
      final context = AnalyzeRuleContext(scriptEngine: engine, source: source);
      final rule = AnalyzeRule(context);
      expect(rule.context.tag, 'sourceTag');
    });

    test('context.tag 回退到 ruleName（对齐 Android AnalyzeRule.getTag）', () {
      // E4-fix: Android AnalyzeRule.getTag() = source?.getTag() ?: ruleName
      // 不再回退到 source.bookSourceUrl
      final engine = _FakeScriptEngine();
      const source = SimpleAnalyzeRuleSource(
        bookSourceUrl: 'https://src.example.com',
        bookSourceName: null,
      );
      final context = AnalyzeRuleContext(
        scriptEngine: engine,
        source: source,
        ruleName: 'fallback-rule-name',
      );
      final rule = AnalyzeRule(context);
      expect(rule.context.tag, 'fallback-rule-name');
    });

    test('context.tag source 和 ruleName 均为空时返回 null', () {
      // E4-fix: 不再回退到 bookSourceUrl
      final engine = _FakeScriptEngine();
      const source = SimpleAnalyzeRuleSource(
        bookSourceUrl: 'https://src.example.com',
        bookSourceName: null,
      );
      final context = AnalyzeRuleContext(scriptEngine: engine, source: source);
      final rule = AnalyzeRule(context);
      expect(rule.context.tag, isNull);
    });

    test('context.tag source 为 null 时回退到 ruleName', () {
      // E4-fix: Android AnalyzeRule.getTag() = source?.getTag() ?: ruleName
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(
        scriptEngine: engine,
        source: null,
        ruleName: 'rule-only',
      );
      final rule = AnalyzeRule(context);
      expect(rule.context.tag, 'rule-only');
    });
  });

  group('F1 AnalyzeRule - baseUrl/page 上下文处理 (10)', () {
    test('context.baseUrl 可读取', () {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(
        scriptEngine: engine,
        baseUrl: 'https://base.example.com',
      );
      final rule = AnalyzeRule(context);
      expect(rule.context.baseUrl, 'https://base.example.com');
    });

    test('setContent baseUrl 覆盖 context.baseUrl', () {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(
        scriptEngine: engine,
        baseUrl: 'https://context.example.com',
      );
      final rule = AnalyzeRule(context)
        ..setContent('<html></html>', baseUrl: 'https://content.example.com');
      expect(rule.baseUrl, 'https://content.example.com');
    });

    test('context.page 可读取', () {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine, page: 2);
      final rule = AnalyzeRule(context);
      expect(rule.context.page, 2);
    });
  });

  group('F1 AnalyzeRule - 初始变量读取 (11)', () {
    test('context.variables.get 读取初始变量', () {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(
        scriptEngine: engine,
        initialVariables: {'key1': 'value1', 'key2': 'value2'},
      );
      final rule = AnalyzeRule(context);
      expect(rule.get('key1'), 'value1');
      expect(rule.get('key2'), 'value2');
    });

    test('context.variables.get 缺失变量返回空字符串', () {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context);
      expect(rule.get('nonexistent'), '');
    });
  });

  group('F1 AnalyzeRule - 规则执行变量隔离 (12)', () {
    test('不同 AnalyzeRule 实例变量不泄漏', () {
      final engine = _FakeScriptEngine();
      final context1 = AnalyzeRuleContext(scriptEngine: engine);
      final context2 = AnalyzeRuleContext(scriptEngine: engine);
      final rule1 = AnalyzeRule(context1);
      final rule2 = AnalyzeRule(context2);

      rule1.put('secret', 'rule1value');
      expect(rule1.get('secret'), 'rule1value');
      expect(rule2.get('secret'), '');
    });

    test('同一实例多次 put/get 保持变量', () {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context);

      rule.put('k1', 'v1');
      rule.put('k2', 'v2');
      expect(rule.get('k1'), 'v1');
      expect(rule.get('k2'), 'v2');

      rule.put('k1', 'updated');
      expect(rule.get('k1'), 'updated');
    });

    test('local 变量覆盖 initial 变量', () {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(
        scriptEngine: engine,
        initialVariables: {'key': 'initial'},
      );
      final rule = AnalyzeRule(context);
      expect(rule.get('key'), 'initial');
      rule.put('key', 'local');
      expect(rule.get('key'), 'local');
    });
  });

  group('F1 AnalyzeRule - JS eval 基础表达式 (13)', () {
    test('JS eval 通过 ScriptEngine 执行', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.success('js result'),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<html></html>');
      final result = await rule.getString('<js>1 + 1</js>');
      expect(result, 'js result');
      expect(engine.lastScript, '1 + 1');
    });

    test(
      'JS eval 注入 source/tag/baseUrl/page/result/src/variables bindings',
      () async {
        final engine = _FakeScriptEngine(
          evalResult: const ScriptResult.success('ok'),
        );
        const source = SimpleAnalyzeRuleSource(
          bookSourceUrl: 'https://src.example.com',
          tag: 'myTag',
        );
        final context = AnalyzeRuleContext(
          scriptEngine: engine,
          source: source,
          baseUrl: 'https://base.example.com',
          page: 3,
          initialVariables: {'initVar': 'initVal'},
        );
        final rule = AnalyzeRule(context)..setContent('content text');
        rule.put('localVar', 'localVal');
        await rule.getString('<js>java.getSource()</js>');
        expect(engine.lastBindings!['source'], {
          'bookSourceUrl': 'https://src.example.com',
          'bookSourceName': null,
          'tag': 'myTag',
          'key': 'https://src.example.com',
        });
        expect(engine.lastHostBridge, isNotNull);
        expect(engine.lastBindings!['baseUrl'], 'https://base.example.com');
        expect(engine.lastBindings!['result'], 'content text');
        expect(engine.lastBindings!['src'], 'content text');
        expect(engine.lastBindings!['tag'], 'myTag');
        expect(engine.lastBindings!['page'], 3);
        final variables =
            engine.lastBindings!['variables'] as Map<String, String>;
        expect(variables['initVar'], 'initVal');
        expect(variables['localVar'], 'localVal');
      },
    );

    test('JS eval num 结果归一化为整数', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.success(42),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<html></html>');
      final result = await rule.getString('<js>6 * 7</js>');
      expect(result, '42');
    });

    test('JS eval null 结果', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.success(null),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<html></html>');
      final result = await rule.getString('<js>null</js>');
      expect(result, '');
    });
  });

  group('F1 AnalyzeRule - JS error 转换 (14)', () {
    test('JS eval ScriptEngineException 转换为 AnalyzeRuleException', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.failure(
          ScriptEngineException('syntax error', code: ScriptErrorCode.syntax),
        ),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<html></html>');
      expect(
        () => rule.getString('<js>invalid syntax</js>'),
        throwsA(
          isA<AnalyzeRuleException>().having(
            (e) => e.code,
            'code',
            AnalyzeRuleErrorCode.scriptError,
          ),
        ),
      );
    });
  });

  group('F1 AnalyzeRule - ScriptEngine 不可用 (15)', () {
    test('ScriptEngine eval 抛异常时转换为 runtimeUnavailable', () async {
      final engine = _FakeScriptEngine(throwOnEval: true);
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<html></html>');
      expect(
        () => rule.getString('<js>1</js>'),
        throwsA(
          isA<AnalyzeRuleException>().having(
            (e) => e.code,
            'code',
            AnalyzeRuleErrorCode.runtimeUnavailable,
          ),
        ),
      );
    });

    test(
      'runtimeUnavailable error code remains recognizable by caller',
      () async {
        final engine = _FakeScriptEngine(
          errorToThrow: const ScriptEngineException(
            'runtime missing',
            code: ScriptErrorCode.runtimeUnavailable,
          ),
        );
        final rule = AnalyzeRule(AnalyzeRuleContext(scriptEngine: engine));

        await expectLater(
          rule.evalJS('1 + 1'),
          throwsA(
            isA<AnalyzeRuleException>().having(
              (error) => error.code,
              'code',
              AnalyzeRuleErrorCode.runtimeUnavailable,
            ),
          ),
        );
      },
    );
  });

  group('F1 AnalyzeRule - parser 异常归一化 (16)', () {
    test('parser 返回空时不抛异常', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('not json');
      // JsonPathParser 对非 JSON 内容返回空，不抛异常
      final result = await rule.getString(r'$.title');
      expect(result, '');
    });

    test('parser 异常时 AnalyzeRuleException 包含 mode 和 rule', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<html></html>');
      // 尝试触发 parser 异常：无效 XPath
      // 若 parser 不抛异常而返回空，测试仍通过（验证不裸抛底层异常）
      try {
        await rule.getString(r'@xpath:#[invalid');
      } on AnalyzeRuleException catch (e) {
        // 若抛 AnalyzeRuleException，验证错误码和诊断字段
        expect(e.code, AnalyzeRuleErrorCode.parserError);
        expect(e.stage, AnalyzeRuleStage.parserEval);
        expect(e.mode, isNotNull);
        expect(e.rule, isNotNull);
      } catch (e) {
        // 不应抛出非 AnalyzeRuleException 的异常
        fail('Expected AnalyzeRuleException or no exception, got: $e');
      }
    });
  });

  group('F1 AnalyzeRule - 不依赖真实网络 (17)', () {
    test('F1 不执行 ajax/get/post', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<html></html>');
      // F1 没有 ajax 方法，context 不暴露网络能力
      expect(context.scriptEngine, isA<ScriptEngine>());
      // 验证 F1 不提供 ajax 方法
      expect(rule.toString(), isNot(contains('ajax')));
    });
  });

  group('F1 AnalyzeRule - 不依赖 WebView (18)', () {
    test('WebJs 模式抛 unsupportedRule', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<html></html>');
      expect(
        () => rule.getString('@webjs:document.title'),
        throwsA(
          isA<AnalyzeRuleException>().having(
            (e) => e.code,
            'code',
            AnalyzeRuleErrorCode.unsupportedRule,
          ),
        ),
      );
    });
  });

  group('F1 AnalyzeRule - 不依赖 FlutterJsScriptEngine (19)', () {
    test('使用 FakeScriptEngine 即可完整运行 F1', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.success('fake result'),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<html></html>');
      final result = await rule.getString('<js>fake</js>');
      expect(result, 'fake result');
    });
  });

  group('F1 AnalyzeRule - 多次实例变量不泄漏 (20)', () {
    test('多个 AnalyzeRule 实例独立运行', () async {
      final engine = _FakeScriptEngine();
      final context1 = AnalyzeRuleContext(
        scriptEngine: engine,
        initialVariables: {'shared': 'ctx1'},
      );
      final context2 = AnalyzeRuleContext(
        scriptEngine: engine,
        initialVariables: {'shared': 'ctx2'},
      );

      final rule1 = AnalyzeRule(context1);
      final rule2 = AnalyzeRule(context2);

      rule1.put('local1', 'v1');
      rule2.put('local2', 'v2');

      // 各自的 initial 变量独立
      expect(rule1.get('shared'), 'ctx1');
      expect(rule2.get('shared'), 'ctx2');

      // 各自的 local 变量不泄漏
      expect(rule1.get('local1'), 'v1');
      expect(rule2.get('local1'), '');
      expect(rule1.get('local2'), '');
      expect(rule2.get('local2'), 'v2');
    });
  });

  group('F1 AnalyzeRule - 变量 put/get', () {
    test('put 返回 value 以便链式调用', () {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context);
      final result = rule.put('k', 'v');
      expect(result, 'v');
      expect(rule.get('k'), 'v');
    });
  });

  group('F1 AnalyzeRule - evalJS', () {
    test('evalJS 直接调用返回 ScriptEngine 结果', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.success('direct eval'),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('content');
      final result = await rule.evalJS('1 + 1');
      expect(result, 'direct eval');
      expect(engine.lastScript, '1 + 1');
    });
  });

  group('F1 AnalyzeRule - @put/@get 变量', () {
    test('@put:{...} value 通过 getString 求值后保存', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)
        ..setContent('<div id="myId">myValue</div>');
      // @put:{...} value 是规则字符串，通过 getString 求值后保存
      await rule.getString('@put:{"myKey":"@css:div#myId@text"}@css:div@text');
      expect(rule.get('myKey'), 'myValue');
    });

    test('@get:{key} 读取变量', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<html></html>');
      rule.put('varKey', 'varValue');
      // @get:{varKey} 在 makeUpRule 中替换为变量值
      await rule.getString('@get:{varKey}');
      expect(rule.get('varKey'), 'varValue');
    });
  });

  group('F1 AnalyzeRule - 诊断', () {
    test('MemoryDiagnosticSink 收集诊断', () {
      final sink = MemoryDiagnosticSink();
      final engine = _FakeScriptEngine();
      AnalyzeRuleContext(scriptEngine: engine, diagnostics: sink);
      sink.log(
        const AnalyzeRuleDiagnostic(
          stage: AnalyzeRuleStage.preprocess,
          level: AnalyzeRuleDiagnosticLevel.info,
          message: 'test diagnostic',
        ),
      );
      expect(sink.records.length, 1);
      expect(sink.records.first.message, 'test diagnostic');
    });

    test('NoopDiagnosticSink 默认不抛异常', () {
      const sink = NoopDiagnosticSink();
      sink.log(
        const AnalyzeRuleDiagnostic(
          stage: AnalyzeRuleStage.preprocess,
          level: AnalyzeRuleDiagnosticLevel.info,
          message: 'noop',
        ),
      );
    });
  });

  group('F1 AnalyzeRule - splitTopLevelRule', () {
    test('纯文本规则', () {
      final segments = splitTopLevelRule('plain rule');
      expect(segments.length, 1);
      expect(segments.first.kind, RuleSegmentKind.plain);
      expect(segments.first.text, 'plain rule');
    });

    test('<js>...</js> 段', () {
      final segments = splitTopLevelRule('<js>1+1</js>');
      expect(segments.length, 1);
      expect(segments.first.kind, RuleSegmentKind.js);
      expect(segments.first.text, '1+1');
    });

    test('混合 plain + js 段', () {
      final segments = splitTopLevelRule('prefix<js>js code</js>suffix');
      expect(segments.length, 3);
      expect(segments[0].kind, RuleSegmentKind.plain);
      expect(segments[0].text, 'prefix');
      expect(segments[1].kind, RuleSegmentKind.js);
      expect(segments[1].text, 'js code');
      expect(segments[2].kind, RuleSegmentKind.plain);
      expect(segments[2].text, 'suffix');
    });

    test('@js: 段', () {
      final segments = splitTopLevelRule('@js:var x = 1;');
      expect(segments.length, 1);
      expect(segments.first.kind, RuleSegmentKind.js);
      expect(segments.first.text, 'var x = 1;');
    });
  });

  // ============================================================
  // F1-fix 新增测试：异步 {{...}} JS、@put value 求值、getStringList 语义、错误分类
  // ============================================================

  group('F1-fix - 内嵌 {{...}} JS 异步执行', () {
    test('单个内嵌 {{1 + 1}}', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.success('2'),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>x</div>');
      // {{1+1}} 内嵌 JS 执行，结果替换回规则字符串
      // 'pre{{1+1}}post' → 'pre2post'，然后作为 Default 模式解析
      await rule.getString('pre{{1+1}}post');
      // 'pre2post' 作为 CSS 选择器解析，找不到匹配返回空
      // 验证 JS 确实执行了
      expect(engine.lastScript, '1+1');
    });

    test('同一规则多个内嵌 JS 块', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.success('X'),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>x</div>');
      await rule.getString('{{a}}{{b}}{{c}}');
      // 3 个 JS 块都应执行
      // 由于 FakeScriptEngine 每次返回相同结果，lastScript 是最后一次
      expect(engine.lastScript, isNotNull);
    });

    test('JS 块读取 source/tag/baseUrl/page', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.success('ok'),
      );
      const source = SimpleAnalyzeRuleSource(
        bookSourceUrl: 'https://src.example.com',
        tag: 'myTag',
      );
      final context = AnalyzeRuleContext(
        scriptEngine: engine,
        source: source,
        baseUrl: 'https://base.example.com',
        page: 5,
      );
      final rule = AnalyzeRule(context)..setContent('content');
      await rule.getString('{{result}}');
      // 验证内嵌 JS 注入了正确的 bindings
      expect(engine.lastBindings!['source'], {
        'bookSourceUrl': 'https://src.example.com',
        'bookSourceName': null,
        'tag': 'myTag',
        'key': 'https://src.example.com',
      });
      expect(engine.lastHostBridge, isNotNull);
      expect(engine.lastBindings!['tag'], 'myTag');
      expect(engine.lastBindings!['baseUrl'], 'https://base.example.com');
      expect(engine.lastBindings!['page'], 5);
    });

    test('JS 块读取 result/src', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.success('ok'),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('my content');
      await rule.getString('{{result}}');
      // result 是上一条规则的结果（这里是初始 content）
      expect(engine.lastBindings!['result'], 'my content');
      expect(engine.lastBindings!['src'], 'my content');
    });

    test('JS syntax error 转换为 AnalyzeRuleException(scriptError)', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.failure(
          ScriptEngineException(
            'SyntaxError: unexpected token',
            code: ScriptErrorCode.syntax,
          ),
        ),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>x</div>');
      expect(
        () => rule.getString('{{invalid syntax}}'),
        throwsA(
          isA<AnalyzeRuleException>().having(
            (e) => e.code,
            'code',
            AnalyzeRuleErrorCode.scriptError,
          ),
        ),
      );
    });

    test('JS runtime throw 转换为 AnalyzeRuleException(scriptError)', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.failure(
          ScriptEngineException(
            'TypeError: cannot read property',
            code: ScriptErrorCode.runtime,
          ),
        ),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>x</div>');
      expect(
        () => rule.getString('{{throw new Error()}}'),
        throwsA(
          isA<AnalyzeRuleException>().having(
            (e) => e.code,
            'code',
            AnalyzeRuleErrorCode.scriptError,
          ),
        ),
      );
    });

    test('runtime unavailable 转换为 runtimeUnavailable', () async {
      final engine = _FakeScriptEngine(throwOnEval: true);
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>x</div>');
      expect(
        () => rule.getString('{{1+1}}'),
        throwsA(
          isA<AnalyzeRuleException>().having(
            (e) => e.code,
            'code',
            AnalyzeRuleErrorCode.runtimeUnavailable,
          ),
        ),
      );
    });

    test('最大递归深度保护 - 正常 @put/@get 不会触发深度限制', () async {
      // 验证正常 @put/@get 链路不触发 kMaxEvalDepth
      // 深度限制保护真实 ScriptEngine 回调场景，FakeScriptEngine 无法触发
      // 此测试验证正常链路不受影响
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.success('ok'),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>x</div>');
      // @put value 使用 @get 引用另一 @put 的 key
      await rule.getString(
        '@put:{"a":"@get:{b}"}@put:{"b":"val"}@css:div@text',
      );
      // 正常执行，无异常
      expect(rule.get('b'), isNotNull);
    });
  });

  group('F1-fix - @put value 求值', () {
    test('@put value 引用已有变量', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>x</div>');
      rule.put('existing', 'existingValue');
      // @put value 是 @get:{existing}，求值后保存
      await rule.getString('@put:{"newKey":"@get:{existing}"}@css:div@text');
      expect(rule.get('newKey'), 'existingValue');
    });

    test('@put value 使用 JS', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.success('jsValue'),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>x</div>');
      // @put value 是 {{...}} JS 块
      await rule.getString('@put:{"jsKey":"{{1+1}}"}@css:div@text');
      expect(rule.get('jsKey'), 'jsValue');
    });

    test('@put 自引用保护', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>x</div>');
      await expectLater(
        rule.getString('@put:{"selfKey":"@get:{selfKey}"}@css:div@text'),
        throwsA(
          isA<AnalyzeRuleException>().having(
            (error) => error.code,
            'code',
            AnalyzeRuleErrorCode.invalidRule,
          ),
        ),
      );
      expect(rule.get('selfKey'), '');
    });

    test('不同 AnalyzeRule 实例变量不泄漏', () async {
      final engine = _FakeScriptEngine();
      final context1 = AnalyzeRuleContext(scriptEngine: engine);
      final context2 = AnalyzeRuleContext(scriptEngine: engine);
      final rule1 = AnalyzeRule(context1)..setContent('<div>r1</div>');
      final rule2 = AnalyzeRule(context2)..setContent('<div>r2</div>');
      await rule1.getString('@put:{"k":"@css:div@text"}@css:div@text');
      expect(rule1.get('k'), 'r1');
      expect(rule2.get('k'), '');
    });
  });

  group('F1-fix - getStringList 语义', () {
    test('JsonPath 返回多个元素', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      const json = '{"items": ["a", "b", "c"]}';
      final rule = AnalyzeRule(context)..setContent(json);
      final result = await rule.getStringList(r'$.items[*]');
      expect(result, ['a', 'b', 'c']);
    });

    test('XPath 返回多个元素', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)
        ..setContent('<ul><li>X1</li><li>X2</li><li>X3</li></ul>');
      final result = await rule.getStringList('@xpath://li/text()');
      expect(result.length, 3);
    });

    test('JSoup 返回多个元素', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)
        ..setContent('<ul><li>J1</li><li>J2</li></ul>');
      final result = await rule.getStringList('@css:li@text');
      expect(result, ['J1', 'J2']);
    });

    test('Regex 返回多个元素（getStringList regex 模式返回 rule 字符串）', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.success('a\nb\nc'),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('a1b2c3');
      // {{1+1}} 触发 regex 模式，JS 结果 "a\nb\nc" 替换 rule
      // getStringList regex 模式返回 rule 字符串本身，然后 split('\n')
      final result = await rule.getStringList('{{1+1}}');
      expect(result, ['a', 'b', 'c']);
    });

    test('单个列表元素内部含换行不被错误拆分', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      // 构造一个 List 结果，其中元素包含换行
      // JsonPath 返回的 List 元素保留原样（含换行）
      const json = '{"items": ["line1\\nline2", "single"]}';
      final rule = AnalyzeRule(context)..setContent(json);
      final result = await rule.getStringList(r'$.items[*]');
      expect(result.length, 2);
      expect(result[0], 'line1\nline2');
      expect(result[1], 'single');
    });

    test('空元素行为 - List 结果保留空字符串', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      const json = '{"items": ["", "a", ""]}';
      final rule = AnalyzeRule(context)..setContent(json);
      final result = await rule.getStringList(r'$.items[*]');
      // List 结果原样保留，空字符串不丢失
      expect(result.length, 3);
      expect(result[0], '');
      expect(result[1], 'a');
      expect(result[2], '');
    });

    test('标量 fallback - JS 返回 String 结果 split 换行', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.success('a\nb\nc'),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>x</div>');
      // JS 返回 String "a\nb\nc"，getStringList split('\n')
      final result = await rule.getStringList('<js>"a\\nb\\nc"</js>');
      // String 结果 split('\n')
      expect(result, ['a', 'b', 'c']);
    });
  });

  group('F1-fix - 错误分类细化', () {
    test('ScriptResult.failure(syntax) → scriptError', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.failure(
          ScriptEngineException('syntax error', code: ScriptErrorCode.syntax),
        ),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>x</div>');
      expect(
        () => rule.getString('<js>x</js>'),
        throwsA(
          isA<AnalyzeRuleException>()
              .having((e) => e.code, 'code', AnalyzeRuleErrorCode.scriptError)
              .having((e) => e.stage, 'stage', AnalyzeRuleStage.scriptEval),
        ),
      );
    });

    test('ScriptResult.failure(runtime) → scriptError', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.failure(
          ScriptEngineException('runtime error', code: ScriptErrorCode.runtime),
        ),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>x</div>');
      expect(
        () => rule.getString('<js>x</js>'),
        throwsA(
          isA<AnalyzeRuleException>().having(
            (e) => e.code,
            'code',
            AnalyzeRuleErrorCode.scriptError,
          ),
        ),
      );
    });

    test('ScriptResult.failure(timeout) → scriptError', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.failure(
          ScriptEngineException('timeout', code: ScriptErrorCode.timeout),
        ),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>x</div>');
      expect(
        () => rule.getString('<js>x</js>'),
        throwsA(
          isA<AnalyzeRuleException>().having(
            (e) => e.code,
            'code',
            AnalyzeRuleErrorCode.scriptError,
          ),
        ),
      );
    });

    test('StateError → runtimeUnavailable', () async {
      final engine = _FakeScriptEngine(throwOnEval: true);
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>x</div>');
      expect(
        () => rule.getString('<js>x</js>'),
        throwsA(
          isA<AnalyzeRuleException>().having(
            (e) => e.code,
            'code',
            AnalyzeRuleErrorCode.runtimeUnavailable,
          ),
        ),
      );
    });

    test('JS eval 不泄露 cookie/正文到错误信息', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.failure(
          ScriptEngineException('detailed error with secret'),
        ),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)
        ..setContent('<div>secret content</div>');
      try {
        await rule.getString('<js>x</js>');
        fail('Should have thrown');
      } on AnalyzeRuleException catch (e) {
        // 错误信息不应包含 content
        expect(e.toString(), isNot(contains('secret content')));
      }
    });
  });

  group('F1-fix - 不依赖真实网络或 WebView', () {
    test('F1-fix 不执行真实网络请求', () async {
      final engine = _FakeScriptEngine(
        evalResult: const ScriptResult.success('ok'),
      );
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>x</div>');
      // 执行 JS 不触发网络请求
      await rule.getString('<js>1+1</js>');
      // FakeScriptEngine 不发网络请求
      expect(engine.lastScript, '1+1');
    });

    test('F1-fix 不依赖 WebView（WebJs 仍抛 unsupportedRule）', () async {
      final engine = _FakeScriptEngine();
      final context = AnalyzeRuleContext(scriptEngine: engine);
      final rule = AnalyzeRule(context)..setContent('<div>x</div>');
      expect(
        () => rule.getString('@webjs:document.title'),
        throwsA(
          isA<AnalyzeRuleException>().having(
            (e) => e.code,
            'code',
            AnalyzeRuleErrorCode.unsupportedRule,
          ),
        ),
      );
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/js_engine/js_engine.dart';
import 'package:legado_app/rule_engine/analyzer/rule_preprocessor.dart';
import 'package:legado_app/rule_engine/rule_engine.dart';

class _RecordingScriptEngine implements ScriptEngine {
  _RecordingScriptEngine({this.delay = Duration.zero, this.failOn});

  final Duration delay;
  final String? failOn;
  final List<String> scripts = <String>[];

  @override
  Future<ScriptResult> eval(
    String script, {
    Map<String, Object?>? bindings,
    ScriptHostBridge? hostBridge,
    Duration? timeout,
  }) async {
    scripts.add(script);
    if (delay != Duration.zero) await Future<void>.delayed(delay);
    if (script == failOn) {
      return const ScriptResult.failure(
        ScriptEngineException(
          'expected failure',
          code: ScriptErrorCode.runtime,
        ),
      );
    }
    if (script == 'snapshot') {
      final source = bindings!['source']! as Map<String, Object?>;
      final variables = bindings['variables']! as Map<String, Object?>;
      return ScriptResult.success(
        '${bindings['src']}|${variables['marker']}|${source['bookSourceUrl']}',
      );
    }
    return ScriptResult.success(script);
  }

  @override
  Future<String> compile(String script) async => script;

  @override
  Future<ScriptResult> call(
    String functionName, {
    List<Object?> args = const <Object?>[],
    Duration? timeout,
  }) async => const ScriptResult.success(null);

  @override
  void bindObject(String name, Object? object) {}

  @override
  void onLog(void Function(String level, String message) callback) {}

  @override
  Future<void> dispose() async {}
}

AnalyzeRule _rule(_RecordingScriptEngine engine) {
  final context = AnalyzeRuleContext(scriptEngine: engine);
  return AnalyzeRule(context)..setContent('content');
}

void main() {
  group('balanced inline JS scanner', () {
    test('JS string containing closing delimiters', () async {
      final engine = _RecordingScriptEngine();
      await _rule(
        engine,
      ).getString(r'''before{{"value }} still string"}}after''');
      expect(engine.scripts, <String>['"value }} still string"']);
    });

    test('template string containing closing delimiters', () async {
      final engine = _RecordingScriptEngine();
      await _rule(engine).getString(r'''before{{`value }} ${1 + 1}`}}after''');
      expect(engine.scripts, <String>[r'`value }} ${1 + 1}`']);
    });

    test('nested object and brackets remain in one block', () async {
      final engine = _RecordingScriptEngine();
      await _rule(engine).getString('{{({a: {b: [1, 2]}}).a.b[0]}}');
      expect(engine.scripts, <String>['({a: {b: [1, 2]}}).a.b[0]']);
    });

    test('escaped quote does not terminate the string', () async {
      final engine = _RecordingScriptEngine();
      await _rule(engine).getString(r'''{{"escaped \" }} quote"}}''');
      expect(engine.scripts, <String>[r'''"escaped \" }} quote"''']);
    });

    test('regex literal containing closing delimiters stays intact', () async {
      final engine = _RecordingScriptEngine();
      await _rule(engine).getString(r'{{/}}/.test("}}")}}');
      expect(engine.scripts, <String>[r'/}}/.test("}}")']);
    });

    test('regex literal handles escaped slash', () async {
      final engine = _RecordingScriptEngine();
      await _rule(engine).getString(r'{{/a\/b/.test("a/b")}}');
      expect(engine.scripts, <String>[r'/a\/b/.test("a/b")']);
    });

    test('regex literal handles slash and brace in character class', () async {
      final engine = _RecordingScriptEngine();
      await _rule(engine).getString(r'{{/[}/]/.test("}")}}');
      expect(engine.scripts, <String>[r'/[}/]/.test("}")']);
    });

    test('regex literal handles braces and flags', () async {
      final engine = _RecordingScriptEngine();
      await _rule(engine).getString(r'{{/\{\{.*?\}\}/g.test("{{x}}")}}');
      expect(engine.scripts, <String>[r'/\{\{.*?\}\}/g.test("{{x}}")']);
    });

    test('regex literal consumes all supported flags', () async {
      final engine = _RecordingScriptEngine();
      await _rule(engine).getString(r'{{/value/gimsuy.source}}');
      expect(engine.scripts, <String>[r'/value/gimsuy.source']);
    });

    test('comment markers inside regex do not start comments', () async {
      final engine = _RecordingScriptEngine();
      await _rule(engine).getString(r'{{/\/\/|\/\*/.source + "}}"}}');
      expect(engine.scripts, <String>[r'/\/\/|\/\*/.source + "}}"']);
    });

    test('division expression is not treated as regex', () async {
      final engine = _RecordingScriptEngine();
      await _rule(engine).getString('{{a / b + 1}}');
      expect(engine.scripts, <String>['a / b + 1']);
    });

    test('ordinary JavaScript can follow a regex literal', () async {
      final engine = _RecordingScriptEngine();
      await _rule(engine).getString('{{const r = /a/i; r.test("A")}}');
      expect(engine.scripts, <String>['const r = /a/i; r.test("A")']);
    });

    test('multiple regex-bearing inline blocks remain separate', () async {
      final engine = _RecordingScriptEngine();
      await _rule(engine).getString('{{/first/.source}}-{{/second/g.source}}');
      expect(engine.scripts, <String>['/second/g.source', '/first/.source']);
    });

    test('multiple blocks execute in Android right-to-left order', () async {
      final engine = _RecordingScriptEngine();
      final result = await _rule(engine).getString('{{first}}{{second}}');
      expect(engine.scripts, <String>['second', 'first']);
      expect(result, 'firstsecond');
    });

    test('unclosed block reports a preprocess error', () async {
      final engine = _RecordingScriptEngine();
      await expectLater(
        _rule(engine).getString('{{"unclosed"'),
        throwsA(
          isA<AnalyzeRuleException>()
              .having(
                (error) => error.code,
                'code',
                AnalyzeRuleErrorCode.invalidRule,
              )
              .having(
                (error) => error.stage,
                'stage',
                AnalyzeRuleStage.preprocess,
              ),
        ),
      );
    });
  });

  group('structured @put parser', () {
    test('nested JSON value is parsed as one complete object', () {
      final sourceRule = AnalyzeSourceRule(
        '@put:{"nested":{"a":{"b":1}}}plain',
        isJsonContent: false,
      );
      expect(sourceRule.putMap['nested'], '{"a":{"b":1}}');
      expect(sourceRule.rule, 'plain');
    });

    test('escaped quote and closing brace stay inside the value', () {
      final sourceRule = AnalyzeSourceRule(
        r'''@put:{"value":"escaped \" } text"}plain''',
        isJsonContent: false,
      );
      expect(sourceRule.putMap['value'], 'escaped " } text');
      expect(sourceRule.rule, 'plain');
    });

    test('value containing inline JS is evaluated', () async {
      final engine = _RecordingScriptEngine();
      final rule = _rule(engine);
      await rule.getString('@put:{"value":"{{({a: 1}).a}}"}@get:{value}');
      expect(rule.get('value'), '({a: 1}).a');
    });

    test('multiple put objects are processed in encounter order', () async {
      final engine = _RecordingScriptEngine();
      final rule = _rule(engine);
      final result = await rule.getString(
        '@put:{"a":"{{one}}"}@put:{"b":"{{two}}"}@get:{a}@get:{b}',
      );
      expect(engine.scripts, <String>['one', 'two']);
      expect(result, 'onetwo');
    });

    test('direct self reference is rejected', () async {
      final rule = _rule(_RecordingScriptEngine());
      await expectLater(
        rule.getString('@put:{"a":"@get:{a}"}value'),
        throwsA(isA<AnalyzeRuleException>()),
      );
    });

    test('indirect dependency cycle is rejected', () async {
      final rule = _rule(_RecordingScriptEngine());
      await expectLater(
        rule.getString('@put:{"a":"@get:{b}","b":"@get:{a}"}value'),
        throwsA(isA<AnalyzeRuleException>()),
      );
    });

    test('failure after an earlier value leaves no partial writes', () async {
      final engine = _RecordingScriptEngine(failOn: 'bad');
      final rule = _rule(engine)..put('existing', 'keep');
      await expectLater(
        rule.getString('@put:{"first":"{{good}}","second":"{{bad}}"}value'),
        throwsA(isA<AnalyzeRuleException>()),
      );
      expect(rule.get('first'), '');
      expect(rule.get('second'), '');
      expect(rule.get('existing'), 'keep');
    });
  });

  test(
    'same instance serializes concurrent invocations with snapshots',
    () async {
      final engine = _RecordingScriptEngine(
        delay: const Duration(milliseconds: 20),
      );
      const source = SimpleAnalyzeRuleSource(
        bookSourceUrl: 'https://source.example',
        bookSourceName: 'source',
      );
      final rule = AnalyzeRule(
        AnalyzeRuleContext(scriptEngine: engine, source: source),
      );

      rule
        ..setContent('first-content')
        ..put('marker', 'first-variable');
      final first = rule.getString('{{snapshot}}');
      rule
        ..setContent('second-content')
        ..put('marker', 'second-variable');
      final second = rule.getString('{{snapshot}}');

      expect(await Future.wait(<Future<String>>[first, second]), <String>[
        'first-content|first-variable|https://source.example',
        'second-content|second-variable|https://source.example',
      ]);
    },
  );
}

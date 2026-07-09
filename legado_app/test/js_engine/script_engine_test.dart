import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/js_engine/impl/mock_script_engine.dart';
import 'package:legado_app/js_engine/script_engine.dart';

void main() {
  late MockScriptEngine engine;

  setUp(() => engine = MockScriptEngine());
  tearDown(() => engine.dispose());

  group('ScriptEngine 抽象', () {
    test('MockScriptEngine 实现 ScriptEngine', () {
      expect(engine, isA<ScriptEngine>());
    });
  });

  group('eval', () {
    test('返回预设成功结果', () async {
      engine.evalResults.add(const ScriptResult.success(42));
      final result = await engine.eval('1 + 1');
      expect(result.isSuccess, isTrue);
      expect(result.value, 42);
    });

    test('返回预设失败结果', () async {
      engine.evalResults.add(
        const ScriptResult.failure(
          ScriptEngineException('syntax error', code: ScriptErrorCode.syntax),
        ),
      );
      final result = await engine.eval('bad code');
      expect(result.isFailure, isTrue);
      expect(result.error!.code, ScriptErrorCode.syntax);
    });

    test('无预设时返回 null 成功', () async {
      final result = await engine.eval('any');
      expect(result.isSuccess, isTrue);
      expect(result.value, isNull);
    });

    test('多次 eval 按顺序消费预设', () async {
      engine.evalResults.add(const ScriptResult.success(1));
      engine.evalResults.add(const ScriptResult.success(2));
      expect((await engine.eval('a')).value, 1);
      expect((await engine.eval('b')).value, 2);
    });
  });

  group('compile', () {
    test('返回编译句柄', () async {
      final handle = await engine.compile('function foo() {}');
      expect(handle, 'compiled_0');
    });

    test('多次编译返回不同句柄', () async {
      final h1 = await engine.compile('function a() {}');
      final h2 = await engine.compile('function b() {}');
      expect(h1, isNot(h2));
    });

    test('记录已编译脚本', () async {
      await engine.compile('script1');
      await engine.compile('script2');
      expect(engine.compiledScripts, ['script1', 'script2']);
    });
  });

  group('call', () {
    test('返回预设成功结果', () async {
      engine.callResults.add(const ScriptResult.success('hello'));
      final result = await engine.call('myFunc', args: [1, 2]);
      expect(result.isSuccess, isTrue);
      expect(result.value, 'hello');
    });

    test('返回预设失败结果', () async {
      engine.callResults.add(
        const ScriptResult.failure(
          ScriptEngineException('timeout', code: ScriptErrorCode.timeout),
        ),
      );
      final result = await engine.call('slowFunc');
      expect(result.isFailure, isTrue);
      expect(result.error!.code, ScriptErrorCode.timeout);
    });

    test('多次 call 按顺序消费预设', () async {
      engine.callResults.add(const ScriptResult.success('a'));
      engine.callResults.add(const ScriptResult.success('b'));
      expect((await engine.call('f1')).value, 'a');
      expect((await engine.call('f2')).value, 'b');
    });
  });

  group('bindObject', () {
    test('记录绑定名称', () {
      engine.bindObject('host', {'key': 'value'});
      engine.bindObject('config', null);
      expect(engine.boundNames, ['host', 'config']);
    });
  });

  group('onLog', () {
    test('日志回调被调用', () {
      final collected = <({String level, String message})>[];
      engine.onLog(
        (level, message) => collected.add((level: level, message: message)),
      );
      engine.simulateLog('info', 'hello');
      engine.simulateLog('error', 'fail');
      expect(collected, hasLength(2));
      expect(collected[0].level, 'info');
      expect(collected[0].message, 'hello');
      expect(collected[1].level, 'error');
    });

    test('未设置回调时日志仍可收集', () {
      engine.simulateLog('debug', 'test');
      expect(engine.logs, hasLength(1));
    });
  });

  group('ScriptResult', () {
    test('success 构造', () {
      const r = ScriptResult.success('ok');
      expect(r.isSuccess, isTrue);
      expect(r.isFailure, isFalse);
      expect(r.value, 'ok');
      expect(r.error, isNull);
    });

    test('failure 构造', () {
      const r = ScriptResult.failure(ScriptEngineException('err'));
      expect(r.isFailure, isTrue);
      expect(r.isSuccess, isFalse);
      expect(r.value, isNull);
      expect(r.error, isNotNull);
    });
  });

  group('ScriptEngineException', () {
    test('toString 包含 code 和 message', () {
      const e = ScriptEngineException('bad', code: ScriptErrorCode.runtime);
      expect(e.toString(), 'ScriptEngineException(runtime): bad');
    });

    test('默认 code 为 unknown', () {
      const e = ScriptEngineException('x');
      expect(e.code, ScriptErrorCode.unknown);
    });
  });
}

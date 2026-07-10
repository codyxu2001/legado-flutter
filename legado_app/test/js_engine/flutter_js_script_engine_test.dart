import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/js_engine/impl/flutter_js_script_engine.dart';
import 'package:legado_app/js_engine/script_engine_capability.dart';

void main() {
  // 探测当前环境 flutter_js 是否可用。
  // 不可用时（FFI 库缺失 / 构建产物缺失）跳过真实 JS 执行测试。
  final ScriptEngineCapability capability = FlutterJsScriptEngine.probe();
  final bool flutterJsAvailable = capability.available;

  group('FlutterJsScriptEngine capability', () {
    test('probe 返回 capability', () {
      expect(capability, isA<ScriptEngineCapability>());
      expect(capability.platform, Platform.operatingSystem);
      // 不夸大：available/unavailable 都需明确
      expect(capability.available, isA<bool>());
    });

    test(
      '不可用时有 unavailableReason',
      () {
        if (!flutterJsAvailable) {
          expect(
            capability.unavailableReason,
            isNotEmpty,
            reason: '不可用时必须提供原因',
          );
        }
      },
      skip: flutterJsAvailable ? 'runtime 可用，跳过不可用分支' : null,
    );

    test('可用时有 probeResult', () {
      if (flutterJsAvailable) {
        expect(capability.probeResult, '2');
        expect(capability.runtimeName, isNotEmpty);
      }
    }, skip: flutterJsAvailable ? null : 'runtime 不可用，跳过真实执行');
  });

  group('FlutterJsScriptEngine 基础 eval', () {
    late FlutterJsScriptEngine engine;

    setUp(() {
      if (!flutterJsAvailable) {
        throw StateError(
          'flutter_js runtime 不可用：${capability.unavailableReason}',
        );
      }
      engine = FlutterJsScriptEngine();
    });

    tearDown(() => engine.dispose());

    test('1 + 1 = 2', () async {
      final result = await engine.eval('1 + 1');
      expect(result.isSuccess, isTrue);
      expect(result.value, 2);
    }, skip: flutterJsAvailable ? null : 'flutter_js 不可用');

    test('字符串拼接', () async {
      final result = await engine.eval("'hello' + ' ' + 'world'");
      expect(result.isSuccess, isTrue);
      expect(result.value, 'hello world');
    }, skip: flutterJsAvailable ? null : 'flutter_js 不可用');

    test('JSON parse/stringify', () async {
      final result = await engine.eval('JSON.stringify({a: 1, b: "x"})');
      expect(result.isSuccess, isTrue);
      expect(result.value, isA<Map<dynamic, dynamic>>());
      expect((result.value as Map)['a'], 1);
    }, skip: flutterJsAvailable ? null : 'flutter_js 不可用');

    test('function 调用', () async {
      await engine.eval('function add(a, b) { return a + b; }');
      final result = await engine.call('add', args: [3, 4]);
      expect(result.isSuccess, isTrue);
      expect(result.value, 7);
    }, skip: flutterJsAvailable ? null : 'flutter_js 不可用');
  });

  group('FlutterJsScriptEngine error handling', () {
    late FlutterJsScriptEngine engine;

    setUp(() {
      if (!flutterJsAvailable) {
        throw StateError(
          'flutter_js runtime 不可用：${capability.unavailableReason}',
        );
      }
      engine = FlutterJsScriptEngine();
    });

    tearDown(() => engine.dispose());

    test('JS 语法错误返回 failure', () async {
      final result = await engine.eval('function { invalid syntax }');
      expect(result.isFailure, isTrue);
      expect(result.error, isNotNull);
    }, skip: flutterJsAvailable ? null : 'flutter_js 不可用');

    test('JS throw 返回 failure', () async {
      final result = await engine.eval('throw new Error("test error")');
      expect(result.isFailure, isTrue);
      expect(result.error!.message, contains('test error'));
    }, skip: flutterJsAvailable ? null : 'flutter_js 不可用');

    test(
      'ReferenceError 返回 runtime code',
      () async {
        final result = await engine.eval('undefinedVar.method()');
        expect(result.isFailure, isTrue);
      },
      skip: flutterJsAvailable ? null : 'flutter_js 不可用',
    );
  });

  group('FlutterJsScriptEngine bindObject', () {
    late FlutterJsScriptEngine engine;

    setUp(() {
      if (!flutterJsAvailable) {
        throw StateError(
          'flutter_js runtime 不可用：${capability.unavailableReason}',
        );
      }
      engine = FlutterJsScriptEngine();
    });

    tearDown(() => engine.dispose());

    test('绑定字符串后在 JS 中可访问', () async {
      engine.bindObject('myVar', 'hello');
      final result = await engine.eval('myVar');
      expect(result.isSuccess, isTrue);
      expect(result.value, 'hello');
    }, skip: flutterJsAvailable ? null : 'flutter_js 不可用');

    test('绑定数字后在 JS 中可访问', () async {
      engine.bindObject('myNum', 42);
      final result = await engine.eval('myNum + 8');
      expect(result.isSuccess, isTrue);
      expect(result.value, 50);
    }, skip: flutterJsAvailable ? null : 'flutter_js 不可用');
  });

  group('FlutterJsScriptEngine tryCreate', () {
    test('tryCreate 返回 engine 或 null（不抛异常）', () {
      final engine = FlutterJsScriptEngine.tryCreate();
      if (flutterJsAvailable) {
        expect(engine, isNotNull);
        engine!.dispose();
      } else {
        expect(engine, isNull);
      }
    });
  });
}

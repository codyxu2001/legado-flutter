import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/js_engine/impl/flutter_js_script_engine.dart';
import 'package:legado_app/js_engine/impl/mock_script_engine.dart';
import 'package:legado_app/js_engine/script_engine.dart';
import 'package:legado_app/js_engine/script_engine_capability.dart';
import 'package:legado_app/js_engine/script_engine_factory.dart';

void main() {
  const ScriptEngineFactory factory = ScriptEngineFactory();

  // 探测当前环境
  final ScriptEngineCapability capability = FlutterJsScriptEngine.probe();
  final bool flutterJsAvailable = capability.available;

  group('ScriptEngineFactory', () {
    test('create(mode: mock) 返回 MockScriptEngine', () {
      final engine = factory.create(mode: ScriptEngineMode.mock);
      expect(engine, isA<MockScriptEngine>());
      engine.dispose();
    });

    test('create(mode: flutterJs) runtime 可用时返回 FlutterJsScriptEngine', () {
      final engine = factory.create(mode: ScriptEngineMode.flutterJs);
      if (flutterJsAvailable) {
        expect(engine, isA<FlutterJsScriptEngine>());
      } else {
        expect(engine, isA<MockScriptEngine>());
      }
      engine.dispose();
    });

    test('create(mode: flutterJs, forceFlutterJs: true) runtime 不可用时抛异常', () {
      if (flutterJsAvailable) {
        final engine = factory.create(
          mode: ScriptEngineMode.flutterJs,
          forceFlutterJs: true,
        );
        expect(engine, isA<FlutterJsScriptEngine>());
        engine.dispose();
      } else {
        expect(
          () => factory.create(
            mode: ScriptEngineMode.flutterJs,
            forceFlutterJs: true,
          ),
          throwsA(isA<ScriptEngineException>()),
        );
      }
    });

    test('create(mode: auto) 返回可用实现', () {
      final engine = factory.create(mode: ScriptEngineMode.auto);
      if (flutterJsAvailable) {
        expect(engine, isA<FlutterJsScriptEngine>());
      } else {
        expect(engine, isA<MockScriptEngine>());
      }
      engine.dispose();
    });

    test('probeCapability 返回当前平台 capability', () {
      final cap = factory.probeCapability();
      expect(cap, isA<ScriptEngineCapability>());
      expect(cap.platform, Platform.operatingSystem);
      expect(cap.available, flutterJsAvailable);
    });

    test(
      'runtime 不可用时 capability 有 unavailableReason',
      () {
        if (!flutterJsAvailable) {
          final cap = factory.probeCapability();
          expect(cap.unavailableReason, isNotEmpty);
        }
      },
      skip: flutterJsAvailable ? 'runtime 可用' : null,
    );
  });

  group('ScriptEngineMode', () {
    test('包含 auto / flutterJs / mock 三个值', () {
      expect(ScriptEngineMode.values, hasLength(3));
      expect(ScriptEngineMode.values, contains(ScriptEngineMode.auto));
      expect(ScriptEngineMode.values, contains(ScriptEngineMode.flutterJs));
      expect(ScriptEngineMode.values, contains(ScriptEngineMode.mock));
    });
  });
}

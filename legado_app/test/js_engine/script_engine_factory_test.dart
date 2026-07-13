import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/js_engine/impl/flutter_js_script_engine.dart';
import 'package:legado_app/js_engine/impl/mock_script_engine.dart';
import 'package:legado_app/js_engine/script_engine.dart';
import 'package:legado_app/js_engine/script_engine_capability.dart';
import 'package:legado_app/js_engine/script_engine_factory.dart';

void main() {
  const factory = ScriptEngineFactory();
  final capability = FlutterJsScriptEngine.probe();

  group('ScriptEngineFactory', () {
    test('test mode can explicitly create MockScriptEngine', () async {
      final engine = factory.create(mode: ScriptEngineMode.mock);
      expect(engine, isA<MockScriptEngine>());
      await engine.dispose();
    });

    test('auto mode never falls back to MockScriptEngine', () {
      const unavailable = ScriptEngineFactory(_noRuntime);

      expect(
        () => unavailable.create(mode: ScriptEngineMode.auto),
        throwsA(
          isA<ScriptEngineException>()
              .having(
                (error) => error.code,
                'code',
                ScriptErrorCode.runtimeUnavailable,
              )
              .having((error) => error.message, 'message', isNotEmpty),
        ),
      );
    });

    test('flutterJs mode never returns a successful null fake result', () {
      const unavailable = ScriptEngineFactory(_noRuntime);

      expect(
        () => unavailable.create(mode: ScriptEngineMode.flutterJs),
        throwsA(
          isA<ScriptEngineException>().having(
            (error) => error.code,
            'code',
            ScriptErrorCode.runtimeUnavailable,
          ),
        ),
      );
    });

    test('runtime initialization errors are preserved as the cause', () {
      const unavailable = ScriptEngineFactory(_throwRuntimeInitialization);

      expect(
        () => unavailable.create(mode: ScriptEngineMode.auto),
        throwsA(
          isA<ScriptEngineException>()
              .having(
                (error) => error.code,
                'code',
                ScriptErrorCode.runtimeUnavailable,
              )
              .having((error) => error.cause, 'cause', isA<StateError>()),
        ),
      );
    });

    test(
      'production mode returns FlutterJsScriptEngine when available',
      () async {
        if (!capability.available) return;

        final engine = factory.create(mode: ScriptEngineMode.auto);
        expect(engine, isA<FlutterJsScriptEngine>());
        expect(engine, isNot(isA<MockScriptEngine>()));
        await engine.dispose();
      },
    );

    test('probeCapability returns current platform capability', () {
      final probed = factory.probeCapability();
      expect(probed, isA<ScriptEngineCapability>());
      expect(probed.platform, Platform.operatingSystem);
      expect(probed.available, capability.available);
    });
  });

  group('ScriptEngineMode', () {
    test('contains auto / flutterJs / mock', () {
      expect(ScriptEngineMode.values, hasLength(3));
      expect(ScriptEngineMode.values, contains(ScriptEngineMode.auto));
      expect(ScriptEngineMode.values, contains(ScriptEngineMode.flutterJs));
      expect(ScriptEngineMode.values, contains(ScriptEngineMode.mock));
    });
  });
}

ScriptEngine? _noRuntime() => null;

ScriptEngine? _throwRuntimeInitialization() =>
    throw StateError('native runtime missing');

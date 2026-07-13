import 'impl/flutter_js_script_engine.dart';
import 'impl/mock_script_engine.dart';
import 'script_engine.dart';
import 'script_engine_capability.dart';

/// ScriptEngine 工厂。
///
/// 根据 [mode] 和平台 capability 选择实现：
/// - [ScriptEngineMode.flutterJs]：使用 flutter_js，不可用时明确失败。
/// - [ScriptEngineMode.mock]：强制使用 MockScriptEngine（测试用）。
/// - [ScriptEngineMode.auto]：使用生产 runtime，不可用时明确失败。
class ScriptEngineFactory {
  const ScriptEngineFactory([this._runtimeCreator]);

  final ScriptEngine? Function()? _runtimeCreator;

  /// 创建 ScriptEngine。
  ///
  /// [mode] 默认 [ScriptEngineMode.auto]。
  ScriptEngine create({ScriptEngineMode mode = ScriptEngineMode.auto}) {
    switch (mode) {
      case ScriptEngineMode.mock:
        return MockScriptEngine();
      case ScriptEngineMode.flutterJs:
      case ScriptEngineMode.auto:
        return _createProductionRuntime();
    }
  }

  ScriptEngine _createProductionRuntime() {
    try {
      final creator = _runtimeCreator;
      if (creator == null) return FlutterJsScriptEngine();

      final engine = creator();
      if (engine != null) return engine;
    } catch (error, stackTrace) {
      throw ScriptEngineException(
        'flutter_js runtime initialization failed (${error.runtimeType})',
        code: ScriptErrorCode.runtimeUnavailable,
        cause: error,
        stackTrace: stackTrace,
      );
    }

    throw const ScriptEngineException(
      'flutter_js runtime is unavailable',
      code: ScriptErrorCode.runtimeUnavailable,
    );
  }

  /// 探测当前平台 flutter_js capability。
  ScriptEngineCapability probeCapability() {
    return FlutterJsScriptEngine.probe();
  }
}

/// ScriptEngine 模式。
enum ScriptEngineMode {
  /// 自动选择生产 runtime；不可用时明确失败。
  auto,

  /// 强制 flutter_js；不可用时明确失败。
  flutterJs,

  /// 强制 mock（测试用）。
  mock,
}

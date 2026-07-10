import 'impl/flutter_js_script_engine.dart';
import 'impl/mock_script_engine.dart';
import 'script_engine.dart';
import 'script_engine_capability.dart';

/// ScriptEngine 工厂。
///
/// 根据 [mode] 和平台 capability 选择实现：
/// - [ScriptEngineMode.flutterJs]：优先 flutter_js，不可用回退 mock。
/// - [ScriptEngineMode.mock]：强制使用 MockScriptEngine（测试用）。
/// - [ScriptEngineMode.auto]：探测 flutter_js 可用性，可用则用，不可用回退 mock。
///
/// E2 范围：factory + capability 探测；不实现 JsExtensions 注入。
class ScriptEngineFactory {
  const ScriptEngineFactory();

  /// 创建 ScriptEngine。
  ///
  /// [mode] 默认 [ScriptEngineMode.auto]。
  /// [forceFlutterJs] 为 true 时强制 flutter_js，不可用抛异常。
  ScriptEngine create({
    ScriptEngineMode mode = ScriptEngineMode.auto,
    bool forceFlutterJs = false,
  }) {
    switch (mode) {
      case ScriptEngineMode.mock:
        return MockScriptEngine();
      case ScriptEngineMode.flutterJs:
        final engine = FlutterJsScriptEngine.tryCreate();
        if (engine != null) return engine;
        if (forceFlutterJs) {
          throw const ScriptEngineException(
            'flutter_js runtime 不可用，且 forceFlutterJs=true',
            code: ScriptErrorCode.runtime,
          );
        }
        return MockScriptEngine();
      case ScriptEngineMode.auto:
        final engine = FlutterJsScriptEngine.tryCreate();
        return engine ?? MockScriptEngine();
    }
  }

  /// 探测当前平台 flutter_js capability。
  ScriptEngineCapability probeCapability() {
    return FlutterJsScriptEngine.probe();
  }
}

/// ScriptEngine 模式。
enum ScriptEngineMode {
  /// 自动：flutter_js 可用则用，不可用回退 mock。
  auto,

  /// 强制 flutter_js（不可用抛异常或回退 mock）。
  flutterJs,

  /// 强制 mock（测试用）。
  mock,
}

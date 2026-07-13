import '../script_engine.dart';

/// 测试用 mock ScriptEngine（内存存储）。
///
/// 仅用于单测；不执行真实 JS。
/// 支持预设 eval 结果、call 结果、bindObject 记录、日志收集。
class MockScriptEngine implements ScriptEngine {
  final List<String> _compiled = [];
  final Map<String, Object?> _bindings = {};
  final List<String> _boundNames = [];
  final List<({String level, String message})> _logs = [];
  void Function(String level, String message)? _logCallback;

  /// 预设的 eval 结果（按调用顺序消费）。
  final List<ScriptResult> evalResults = [];

  /// 预设的 call 结果（按调用顺序消费）。
  final List<ScriptResult> callResults = [];

  int _evalIndex = 0;
  int _callIndex = 0;

  /// 已绑定的对象名称列表（测试断言用）。
  List<String> get boundNames => List.unmodifiable(_boundNames);

  /// 收集到的日志条目（测试断言用）。
  List<({String level, String message})> get logs => List.unmodifiable(_logs);

  /// 已编译的脚本列表（测试断用）。
  List<String> get compiledScripts => List.unmodifiable(_compiled);

  @override
  Future<ScriptResult> eval(
    String script, {
    Map<String, Object?>? bindings,
    ScriptHostBridge? hostBridge,
    Duration? timeout,
  }) async {
    if (bindings != null) {
      _bindings.addAll(bindings);
    }
    if (_evalIndex < evalResults.length) {
      return evalResults[_evalIndex++];
    }
    return const ScriptResult.success(null);
  }

  @override
  Future<String> compile(String script) async {
    final handle = 'compiled_${_compiled.length}';
    _compiled.add(script);
    return handle;
  }

  @override
  Future<ScriptResult> call(
    String functionName, {
    List<Object?> args = const [],
    Duration? timeout,
  }) async {
    if (_callIndex < callResults.length) {
      return callResults[_callIndex++];
    }
    return const ScriptResult.success(null);
  }

  @override
  void bindObject(String name, Object? object) {
    _boundNames.add(name);
    _bindings[name] = object;
  }

  @override
  void onLog(void Function(String level, String message) callback) {
    _logCallback = callback;
  }

  /// 测试辅助：向日志回调写入一条记录。
  void simulateLog(String level, String message) {
    _logs.add((level: level, message: message));
    _logCallback?.call(level, message);
  }

  @override
  Future<void> dispose() async {}
}

/// ScriptEngine 抽象接口。
///
/// 纯 Dart 接口，不依赖任何平台（不 import package:flutter）。
/// 后续 batch 由 flutter_js / 原生 bridge 实现；当前仅 mock 用于单测。
abstract class ScriptEngine {
  /// 执行 JavaScript 代码并返回结果。
  ///
  /// [script] JS 源码。
  /// [bindings] 可选的全局变量绑定（key→value 注入到 JS 上下文）。
  /// [timeout] 可选超时，超时抛 [ScriptEngineException]。
  Future<ScriptResult> eval(
    String script, {
    Map<String, Object?>? bindings,
    ScriptHostBridge? hostBridge,
    Duration? timeout,
  });

  /// 预编译 JS 脚本，返回可多次 [call] 的句柄。
  ///
  /// [script] JS 源码（通常包含函数定义）。
  /// 返回编译后的句柄标识。
  Future<String> compile(String script);

  /// 调用 JS 函数。
  ///
  /// [functionName] 已定义的 JS 函数名（或 eval 后的顶层函数）。
  /// [args] 传入参数列表。
  /// [timeout] 可选超时。
  Future<ScriptResult> call(
    String functionName, {
    List<Object?> args = const [],
    Duration? timeout,
  });

  /// 将 Dart 对象绑定到 JS 全局上下文。
  ///
  /// [name] JS 全局变量名。
  /// [object] Dart 对象（需可序列化或为宿主方法 Map）。
  void bindObject(String name, Object? object);

  /// 设置日志回调，JS 侧 console.log / 宿主日志由此输出。
  void onLog(void Function(String level, String message) callback);

  /// 释放引擎资源。
  Future<void> dispose();
}

/// A per-execution bridge for host methods exposed to JavaScript.
///
/// Implementations must return JSON-serializable values and must not retain
/// rule context globally. The engine only exposes [methodNames].
///
/// E5: methods listed in [asyncMethodNames] are executed via
/// [invokeForJsAsync] and wrapped in Promises on the JS side.
abstract interface class ScriptHostBridge {
  Set<String> get methodNames;

  /// Methods whose execution is asynchronous (network/IO).
  ///
  /// These are wrapped in JS Promises; the engine resolves them
  /// when [invokeForJsAsync] completes. Default: empty (all sync).
  Set<String> get asyncMethodNames => const <String>{};

  /// Synchronous invocation for methods NOT in [asyncMethodNames].
  Object? invokeForJs(String method, List<Object?> args);

  /// Asynchronous invocation for methods in [asyncMethodNames].
  ///
  /// Default delegates to [invokeForJs] for backward compatibility.
  Future<Object?> invokeForJsAsync(String method, List<Object?> args) async =>
      invokeForJs(method, args);

  /// Cancels in-flight asynchronous host work owned by this execution bridge.
  ///
  /// The engine calls this when an evaluation times out, its runtime is
  /// disposed, or the per-evaluation message channel is removed.
  void cancelAsyncInvocations(String reason) {}
}

/// ScriptResult: eval/call 返回值封装。
///
/// 成功时 [value] 有值；失败时 [error] 有值。
class ScriptResult {
  const ScriptResult.success(this.value) : error = null;
  const ScriptResult.failure(this.error) : value = null;

  final Object? value;
  final ScriptEngineException? error;

  bool get isSuccess => error == null;
  bool get isFailure => error != null;

  @override
  String toString() => isSuccess
      ? 'ScriptResult.success($value)'
      : 'ScriptResult.failure($error)';
}

/// ScriptEngine 操作异常。
///
/// 覆盖 JS 语法错误、运行时错误、超时、编译失败等场景。
class ScriptEngineException implements Exception {
  const ScriptEngineException(
    this.message, {
    this.code = ScriptErrorCode.unknown,
    this.cause,
    this.stackTrace,
  });

  final String message;
  final ScriptErrorCode code;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => 'ScriptEngineException(${code.name}): $message';
}

/// ScriptEngine 错误码。
enum ScriptErrorCode {
  syntax,
  unsupportedSyntax,
  runtime,
  runtimeUnavailable,
  timeout,
  compilation,
  unknown,
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_js/flutter_js.dart';

import '../script_engine.dart';
import '../script_engine_capability.dart';

/// 基于 flutter_js 的 ScriptEngine 实现。
///
/// 通过 flutter_js 的 [JavascriptRuntime]（QuickJS on Android/Windows/Linux，
/// JavaScriptCore on iOS/macOS）执行 JS 代码。
///
/// runtime 不可用时（FFI 库缺失 / 构建产物缺失）构造抛
/// [ScriptEngineException]（code = runtime），由 factory 捕获并回退 mock。
///
/// E2 范围：基础 eval / call / error handling / capability 探测。
/// 不实现 JsExtensions 102 方法、不实现 AnalyzeRule、不实现网络/WebView。
class FlutterJsScriptEngine implements ScriptEngine {
  FlutterJsScriptEngine({JavascriptRuntime? runtime, bool xhr = false})
    : _runtime = runtime ?? getJavascriptRuntime(xhr: xhr) {
    _setupConsoleLog();
  }

  final JavascriptRuntime _runtime;
  void Function(String level, String message)? _logCallback;

  final Map<String, String> _compiledHandles = {};
  int _compileCounter = 0;

  void _setupConsoleLog() {
    // flutter_js 已内置 console.log/warn/error → onMessage('ConsoleLog')。
    _runtime.onMessage('ConsoleLog', (dynamic args) {
      if (args is List) {
        final level = args.isNotEmpty ? args[0].toString() : 'log';
        final rest = args.length > 1
            ? args.sublist(1).map((e) => e.toString()).join(' ')
            : '';
        _logs.add((level: level, message: rest));
        _logCallback?.call(level, rest);
      }
    });
  }

  final List<({String level, String message})> _logs = [];

  /// 收集到的日志条目（测试断言用）。
  List<({String level, String message})> get logs => List.unmodifiable(_logs);

  @override
  Future<ScriptResult> eval(
    String script, {
    Map<String, Object?>? bindings,
    Duration? timeout,
  }) async {
    if (bindings != null) {
      for (final entry in bindings.entries) {
        _bindToContext(entry.key, entry.value);
      }
    }
    try {
      final JsEvalResult result;
      if (timeout != null) {
        result = await _runtime
            .evaluateAsync(script)
            .timeout(
              timeout,
              onTimeout: () {
                throw TimeoutException('JS eval timeout', timeout);
              },
            );
      } else {
        result = await _runtime.evaluateAsync(script);
      }

      // 检测 promise
      if (result.isPromise) {
        final promiseResult = await _runtime.handlePromise(result);
        return _toScriptResult(promiseResult);
      }
      return _toScriptResult(result);
    } on TimeoutException catch (e) {
      return ScriptResult.failure(
        ScriptEngineException(
          e.message ?? 'timeout',
          code: ScriptErrorCode.timeout,
        ),
      );
    } on ScriptEngineException {
      rethrow;
    } catch (e) {
      // 区分语法错误与运行时错误
      final msg = e.toString();
      final code = _classifyError(msg, script);
      return ScriptResult.failure(
        ScriptEngineException(msg, code: code, cause: e),
      );
    }
  }

  ScriptResult _toScriptResult(JsEvalResult result) {
    if (result.isError) {
      return ScriptResult.failure(
        ScriptEngineException(
          result.stringResult,
          code: ScriptErrorCode.runtime,
        ),
      );
    }
    // 尝试解析 JSON / number / bool，否则返回字符串
    final raw = result.stringResult;
    if (raw == 'undefined' || raw == 'null') {
      return const ScriptResult.success(null);
    }
    // 尝试 JSON
    if (raw.startsWith('{') || raw.startsWith('[')) {
      try {
        final decoded = jsonDecode(raw);
        return ScriptResult.success(decoded);
      } catch (_) {
        // 非 JSON，按字符串返回
      }
    }
    // 尝试 number
    final numVal = num.tryParse(raw);
    if (numVal != null) {
      return ScriptResult.success(numVal);
    }
    // 尝试 bool
    if (raw == 'true') return const ScriptResult.success(true);
    if (raw == 'false') return const ScriptResult.success(false);
    return ScriptResult.success(raw);
  }

  ScriptErrorCode _classifyError(String msg, String script) {
    final lower = msg.toLowerCase();
    if (lower.contains('syntaxerror') ||
        lower.contains('unexpected token') ||
        lower.contains('unexpected end')) {
      return ScriptErrorCode.syntax;
    }
    if (lower.contains('referenceerror') || lower.contains('typeerror')) {
      return ScriptErrorCode.runtime;
    }
    return ScriptErrorCode.runtime;
  }

  @override
  Future<String> compile(String script) async {
    final handle = 'flutter_js_compiled_${_compileCounter++}';
    _compiledHandles[handle] = script;
    // flutter_js 无独立编译步骤，直接 eval 注册到全局
    _runtime.evaluate(script);
    return handle;
  }

  @override
  Future<ScriptResult> call(
    String functionName, {
    List<Object?> args = const [],
    Duration? timeout,
  }) async {
    final argsJson = jsonEncode(args);
    final script = '$functionName(...$argsJson)';
    return eval(script, timeout: timeout);
  }

  @override
  void bindObject(String name, Object? object) {
    _bindToContext(name, object);
  }

  void _bindToContext(String name, Object? value) {
    if (value == null) {
      _runtime.evaluate('$name = null;');
      return;
    }
    if (value is String || value is num || value is bool) {
      final encoded = jsonEncode(value);
      _runtime.evaluate('$name = $encoded;');
    } else if (value is Map || value is List) {
      final encoded = jsonEncode(value);
      _runtime.evaluate('$name = JSON.parse(${jsonEncode(encoded)});');
    } else {
      // 非可序列化对象：绑定 JSON 表示或空
      _runtime.evaluate('$name = ${jsonEncode(value.toString())};');
    }
  }

  @override
  void onLog(void Function(String level, String message) callback) {
    _logCallback = callback;
  }

  @override
  Future<void> dispose() async {
    _runtime.dispose();
  }

  /// 探测当前 runtime 能力：执行 1+1 并返回 [ScriptEngineCapability]。
  ///
  /// 若 FFI 库不可用 / 构建产物缺失，返回 unavailable capability。
  static ScriptEngineCapability probe() {
    final platform = Platform.operatingSystem;
    JavascriptRuntime? runtime;
    try {
      runtime = getJavascriptRuntime(xhr: false);
      final result = runtime.evaluate('1 + 1');
      final probeValue = result.stringResult;
      runtime.dispose();
      return ScriptEngineCapability.available(
        platform: platform,
        runtimeName: runtime.runtimeType.toString(),
        probeResult: probeValue,
      );
    } catch (e) {
      runtime?.dispose();
      return ScriptEngineCapability.unavailable(
        platform: platform,
        runtimeName: 'flutter_js',
        reason: e.toString(),
      );
    }
  }

  /// 尝试创建 [FlutterJsScriptEngine]，失败时返回 null。
  ///
  /// 供 factory 使用：runtime 不可用时不抛异常，返回 null 以触发 mock 回退。
  static FlutterJsScriptEngine? tryCreate({bool xhr = false}) {
    try {
      return FlutterJsScriptEngine(xhr: xhr);
    } catch (_) {
      return null;
    }
  }
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_js/flutter_js.dart';

import '../script_engine.dart';
import '../script_engine_capability.dart';
import 'android_sync_network_compat.dart';

/// 基于 flutter_js 的 ScriptEngine 实现。
///
/// 通过 flutter_js 的 [JavascriptRuntime]（QuickJS on Android/Windows/Linux，
/// JavaScriptCore on iOS/macOS）执行 JS 代码。
///
/// runtime 不可用时（FFI 库缺失 / 构建产物缺失），factory 抛出
/// code 为 runtimeUnavailable 的 [ScriptEngineException]，不会回退 mock。
///
/// E4 host bridge 仅暴露调用方显式提供的同步方法；网络/WebView 方法
/// 未实现，也不会注册。
class FlutterJsScriptEngine implements ScriptEngine {
  FlutterJsScriptEngine({JavascriptRuntime? runtime, bool xhr = false})
    : _runtime = runtime ?? getJavascriptRuntime(xhr: xhr) {
    _setupConsoleLog();
  }

  final JavascriptRuntime _runtime;
  void Function(String level, String message)? _logCallback;

  final Map<String, String> _compiledHandles = {};
  int _compileCounter = 0;
  int _hostBridgeCounter = 0;
  int _asyncRequestId = 0;
  final Map<int, String> _pendingAsyncRequests = {};
  final Map<String, ScriptHostBridge> _hostBridges = {};
  final Set<Future<ScriptResult>> _activeEvaluations = {};
  Future<void> _evalTail = Future<void>.value();
  bool _disposing = false;
  bool _disposed = false;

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
    ScriptHostBridge? hostBridge,
    Duration? timeout,
  }) {
    if (_disposed || _disposing) {
      return Future<ScriptResult>.value(
        const ScriptResult.failure(
          ScriptEngineException(
            'ScriptEngine runtime is disposed',
            code: ScriptErrorCode.runtimeUnavailable,
          ),
        ),
      );
    }
    final operation = _serializeEval(
      () => _evalInternal(
        script,
        bindings: bindings,
        hostBridge: hostBridge,
        timeout: timeout,
      ),
    );
    _activeEvaluations.add(operation);
    operation.then<void>(
      (_) => _activeEvaluations.remove(operation),
      onError: (_) => _activeEvaluations.remove(operation),
    );
    return operation;
  }

  Future<T> _serializeEval<T>(Future<T> Function() action) async {
    final previous = _evalTail;
    final release = Completer<void>();
    _evalTail = release.future;
    await previous;
    try {
      return await action();
    } finally {
      release.complete();
    }
  }

  Future<ScriptResult> _evalInternal(
    String script, {
    Map<String, Object?>? bindings,
    ScriptHostBridge? hostBridge,
    Duration? timeout,
  }) async {
    String? hostChannel;
    try {
      if (hostBridge != null) {
        hostChannel = _installHostBridge(hostBridge);
      }
      if (bindings != null) {
        for (final entry in bindings.entries) {
          _bindToContext(entry.key, entry.value);
        }
      }
      if (hostBridge != null &&
          bindings?['source'] is Map &&
          hostBridge.methodNames.contains('getTag')) {
        _installSafeSourceWrapper();
      }

      Future<JsEvalResult> evaluateToCompletion() async {
        final compatibleScript = AndroidSyncNetworkCompat.transform(
          script,
          asyncMethods: hostBridge?.asyncMethodNames ?? const <String>{},
        );
        final result = await _runtime.evaluateAsync(compatibleScript);
        // QuickJsRuntime2 converts a JavaScript Promise to a Dart Future and
        // does not set JsEvalResult.isPromise. handlePromise supports both
        // representations, so detect the raw Future as well.
        return result.isPromise || result.rawResult is Future
            ? _runtime.handlePromise(result)
            : result;
      }

      final result = timeout == null
          ? await evaluateToCompletion()
          : await evaluateToCompletion().timeout(
              timeout,
              onTimeout: () {
                throw TimeoutException('JS eval timeout', timeout);
              },
            );
      return _toScriptResult(result);
    } on TimeoutException catch (error) {
      return ScriptResult.failure(
        ScriptEngineException(
          error.message ?? 'timeout',
          code: ScriptErrorCode.timeout,
        ),
      );
    } on ScriptEngineException {
      rethrow;
    } catch (error) {
      final message = error.toString();
      return ScriptResult.failure(
        ScriptEngineException(
          message,
          code: _classifyError(message, script),
          cause: error,
        ),
      );
    } finally {
      if (hostChannel != null) {
        _rejectChannelRequests(
          hostChannel,
          'Host bridge evaluation completed before request resolution',
        );
        _removeHostBridge(hostChannel);
      }
    }
  }

  String _installHostBridge(ScriptHostBridge bridge) {
    final channelName = 'legado_host_${_hostBridgeCounter++}';
    _hostBridges[channelName] = bridge;
    final asyncMethods = bridge.asyncMethodNames;
    final asyncSet = asyncMethods.toSet();

    _runtime.onMessage(channelName, (dynamic message) {
      if (message is! Map) {
        return <String, Object?>{
          'ok': false,
          'error': 'Invalid host bridge request',
        };
      }

      final method = message['method'];
      final rawArgs = message['args'];
      if (method is! String || rawArgs is! List) {
        return <String, Object?>{
          'ok': false,
          'error': 'Invalid host bridge request',
        };
      }

      // Async methods: return a pending marker and resolve later.
      if (asyncSet.contains(method)) {
        final requestId = _asyncRequestId++;
        _pendingAsyncRequests[requestId] = channelName;
        bridge
            .invokeForJsAsync(method, rawArgs.cast<Object?>())
            .then((value) => _resolveAsyncRequest(requestId, value, null))
            .catchError((Object error) {
              _resolveAsyncRequest(requestId, null, _safeHostError(error));
            });
        return <String, Object?>{'async': true, 'id': requestId};
      }

      // Sync methods
      try {
        return <String, Object?>{
          'ok': true,
          'value': bridge.invokeForJs(method, rawArgs.cast<Object?>()),
        };
      } catch (error) {
        return <String, Object?>{
          'ok': false,
          'error': 'java.$method failed (${error.runtimeType})',
        };
      }
    });

    final methods = bridge.methodNames
        .map((method) {
          if (asyncSet.contains(method)) {
            return '${jsonEncode(method)}: (...args) => '
                'callHostAsync(${jsonEncode(method)}, args)';
          }
          return '${jsonEncode(method)}: (...args) => '
              'callHost(${jsonEncode(method)}, args)';
        })
        .join(', ');
    final bootstrap =
        '''
(() => {
  const _pending = {};
  globalThis.__legadoPending = _pending;
  const callHost = (method, args) => {
    const response = sendMessage(
      ${jsonEncode(channelName)},
      JSON.stringify({ method, args }),
    );
    if (!response || response.ok !== true) {
      const message = response && response.error
        ? response.error
        : `java.\${method} failed`;
      throw new Error(message);
    }
    return response.value;
  };
  const scalarMethod = (value) => {
    const callable = () => value;
    if (value && typeof value === 'object') {
      Object.assign(callable, value);
    }
    callable.toJSON = () => value;
    callable.toString = () => value == null ? '' : String(value);
    callable.valueOf = () => value;
    return callable;
  };
  const responseMethods = Object.freeze({
    raw: 'raw',
    callTime: 'callTime',
    url: 'url',
    body: 'body',
    code: 'code',
    statusCode: 'statusCode',
    message: 'message',
    headers: 'headers',
    isSuccessful: 'isSuccessful',
    errorBody: 'errorBody',
  });
  const adaptResponse = (value) => {
    if (!value || typeof value !== 'object') return value;
    return new Proxy(value, {
      get(target, property, receiver) {
        if (property === 'putCallTime') {
          return (value) => { target.callTime = Number(value); };
        }
        if (Object.prototype.hasOwnProperty.call(responseMethods, property)) {
          const key = responseMethods[property];
          const fallback = property === 'code' ? target.statusCode
            : property === 'statusCode' ? target.code
            : undefined;
          return scalarMethod(target[key] ?? fallback);
        }
        return Reflect.get(target, property, receiver);
      },
    });
  };
  const adaptHostValue = (method, value) => {
    if (method === 'connect' || method === 'get' ||
        method === 'post' || method === 'head') {
      return adaptResponse(value);
    }
    if (method === 'ajaxAll' || method === 'ajaxTestAll') {
      return Array.isArray(value) ? value.map(adaptResponse) : value;
    }
    return value;
  };
  const callHostAsync = (method, args) => {
    const response = sendMessage(
      ${jsonEncode(channelName)},
      JSON.stringify({ method, args }),
    );
    if (!response) {
      return Promise.reject(new Error(`java.\${method} failed`));
    }
    if (response.ok === false) {
      return Promise.reject(new Error(response.error || `java.\${method} failed`));
    }
    if (response.async !== true) {
      return Promise.resolve(response.value);
    }
    const id = response.id;
    const promise = new Promise((resolve, reject) => {
      _pending[id] = {
        resolve: (value) => resolve(adaptHostValue(method, value)),
        reject,
      };
    });
    promise.catch(() => {});
    return promise;
  };
  const implemented = Object.freeze({ $methods });
  globalThis.java = new Proxy(implemented, {
    get(target, property, receiver) {
      if (Reflect.has(target, property)) {
        return Reflect.get(target, property, receiver);
      }
      if (typeof property !== 'string') return undefined;
      return () => {
        throw new Error(`java.\${property} is not implemented`);
      };
    },
  });
})();
''';
    final result = _runtime.evaluate(bootstrap);
    if (result.isError) {
      _removeHostBridge(channelName);
      throw ScriptEngineException(
        'Failed to install JavaScript host bridge: ${result.stringResult}',
        code: ScriptErrorCode.runtime,
      );
    }
    return channelName;
  }

  void _installSafeSourceWrapper() {
    const bootstrap = r'''
(() => {
  const snapshot = globalThis.source;
  if (!snapshot || typeof snapshot !== 'object') return;
  const capturedGetTag = globalThis.java.getTag;
  const safeSnapshot = Object.freeze({ ...snapshot });
  const methods = Object.freeze({
    getTag: (...args) => capturedGetTag(...args),
  });
  globalThis.source = new Proxy(safeSnapshot, {
    get(target, property, receiver) {
      if (Reflect.has(target, property)) {
        return Reflect.get(target, property, receiver);
      }
      if (Object.prototype.hasOwnProperty.call(methods, property)) {
        return methods[property];
      }
      if (typeof property !== 'string' ||
          property === 'then' || property === 'toJSON') {
        return undefined;
      }
      return () => {
        throw new Error(`source.${property} is not implemented`);
      };
    },
  });
})();
''';
    final result = _runtime.evaluate(bootstrap);
    if (result.isError) {
      throw ScriptEngineException(
        'Failed to install safe source wrapper: ${result.stringResult}',
        code: ScriptErrorCode.runtime,
      );
    }
  }

  void _removeHostBridge(String channelName) {
    _hostBridges.remove(channelName);
    JavascriptRuntime.channelFunctionsRegistered[_runtime.getEngineInstanceId()]
        ?.remove(channelName);
  }

  /// Resolve a pending async host bridge request.
  ///
  /// Called when [invokeForJsAsync] completes. Evaluates JS to
  /// resolve/reject the Promise stored in `globalThis.__legadoPending[id]`.
  void _resolveAsyncRequest(int id, Object? value, String? error) {
    if (_pendingAsyncRequests.remove(id) == null || _disposed) return;
    try {
      final guard =
          'globalThis.__legadoPending && globalThis.__legadoPending[$id]';
      if (error != null) {
        final safeError = jsonEncode(error);
        _runtime.evaluate(
          'if ($guard) { globalThis.__legadoPending[$id]'
          '.reject(new Error($safeError));'
          'delete globalThis.__legadoPending[$id]; }',
        );
      } else {
        final jsonValue = jsonEncode(value);
        _runtime.evaluate(
          'if ($guard) { globalThis.__legadoPending[$id].resolve($jsonValue);'
          'delete globalThis.__legadoPending[$id]; }',
        );
      }
    } catch (_) {
      // dispose() rejects pending promises before closing the runtime.
    }
  }

  void _rejectChannelRequests(String channel, String reason) {
    _hostBridges[channel]?.cancelAsyncInvocations(reason);
    final ids = _pendingAsyncRequests.entries
        .where((entry) => entry.value == channel)
        .map((entry) => entry.key)
        .toList();
    for (final id in ids) {
      _rejectPendingRequest(id, reason);
    }
  }

  void _rejectPendingRequest(int id, String reason) {
    if (_pendingAsyncRequests.remove(id) == null || _disposed) return;
    try {
      final safeReason = jsonEncode(reason);
      _runtime.evaluate(
        '(() => { const pending = globalThis.__legadoPending && '
        'globalThis.__legadoPending[$id];'
        'if (pending) { pending.reject(new Error($safeReason));'
        'delete globalThis.__legadoPending[$id]; } })();',
      );
    } catch (_) {
      // Platform teardown may make the runtime unavailable.
    }
  }

  String _safeHostError(Object error) {
    if (error is ScriptEngineException) return error.message;
    return error.toString();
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
    if (_disposed || _disposing) return;
    _disposing = true;
    for (final bridge in _hostBridges.values.toSet()) {
      bridge.cancelAsyncInvocations(
        'runtimeUnavailable: ScriptEngine disposed during async host call',
      );
    }
    for (final id in _pendingAsyncRequests.keys.toList()) {
      _rejectPendingRequest(
        id,
        'runtimeUnavailable: ScriptEngine disposed during async host call',
      );
    }
    _runtime.executePendingJob();
    final active = _activeEvaluations.toList();
    if (active.isNotEmpty) {
      await Future.wait(
        active.map((evaluation) async {
          try {
            await evaluation;
          } catch (_) {
            // The caller receives the original evaluation error.
          }
        }),
      );
    }
    _disposed = true;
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
  /// 供 factory 使用：runtime 不可用时返回 null，由 factory 抛出明确异常。
  static FlutterJsScriptEngine? tryCreate({bool xhr = false}) {
    try {
      return FlutterJsScriptEngine(xhr: xhr);
    } catch (_) {
      return null;
    }
  }
}

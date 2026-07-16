import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_js/flutter_js.dart';

import '../script_engine.dart';
import '../script_engine_capability.dart';
import 'js_ast_runtime_sources.dart';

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
  final Set<String> _cancelledHostChannels = {};
  final Set<Future<ScriptResult>> _activeEvaluations = {};
  Future<void> _evalTail = Future<void>.value();
  bool _disposing = false;
  bool _disposed = false;
  bool _astTransformerInstalled = false;
  final Set<_QueuedEvaluation> _queuedEvaluations = {};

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
    final node = _QueuedEvaluation();
    _queuedEvaluations.add(node);
    final operation = _serializeEval(
      node,
      () => _evalInternal(
        script,
        bindings: bindings,
        hostBridge: hostBridge,
        timeout: timeout,
      ),
    );
    _activeEvaluations.add(operation);
    operation.then<void>(
      (_) {
        _activeEvaluations.remove(operation);
        _queuedEvaluations.remove(node);
      },
      onError: (_) {
        _activeEvaluations.remove(operation);
        _queuedEvaluations.remove(node);
      },
    );
    return operation;
  }

  Future<ScriptResult> _serializeEval(
    _QueuedEvaluation node,
    Future<ScriptResult> Function() action,
  ) async {
    final previous = _evalTail;
    final release = Completer<void>();
    _evalTail = release.future;
    final canStart = await Future.any<bool>([
      previous.then((_) => true),
      node.cancelled.future.then((_) => false),
    ]);
    if (!canStart || _disposing || _disposed) {
      if (!release.isCompleted) release.complete();
      return _disposedResult(node.reason);
    }
    node.started = true;
    try {
      return await action();
    } finally {
      if (!release.isCompleted) release.complete();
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
      if (_disposing || _disposed) return _disposedResult(null);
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
        final compatibleScript = await _transformAsyncHostCalls(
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
          code: _disposing || message.contains('runtimeUnavailable')
              ? ScriptErrorCode.runtimeUnavailable
              : _classifyError(message, script),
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

  Future<String> _transformAsyncHostCalls(
    String script, {
    required Set<String> asyncMethods,
  }) async {
    if (asyncMethods.isEmpty) return script;
    await _installAstTransformer();
    final result = _runtime.evaluate(
      '__legadoTransformE5(${jsonEncode(script)}, '
      '${jsonEncode(asyncMethods.toList())})',
    );
    if (result.isError) {
      throw ScriptEngineException(
        'E5 AST transformation failed: ${result.stringResult}',
        code: ScriptErrorCode.unsupportedSyntax,
      );
    }
    final decoded = jsonDecode(result.stringResult) as Map<String, dynamic>;
    if (decoded['ok'] != true) {
      throw ScriptEngineException(
        decoded['error']?.toString() ?? 'unsupportedSyntax',
        code: ScriptErrorCode.unsupportedSyntax,
      );
    }
    return decoded['code'] as String;
  }

  Future<void> _installAstTransformer() async {
    if (_astTransformerInstalled) return;
    const sources = <(String, String)>[
      ('acorn', acornRuntimeBase64),
      ('astring', astringRuntimeBase64),
      ('transformer', e5AstTransformerBase64),
    ];
    for (final (name, encoded) in sources) {
      final source = utf8.decode(base64Decode(encoded));
      final result = _runtime.evaluate(source);
      if (result.isError) {
        throw ScriptEngineException(
          'Failed to install E5 AST transformer ($name): '
          '${result.stringResult}',
          code: ScriptErrorCode.runtime,
        );
      }
    }
    _astTransformerInstalled = true;
  }

  ScriptResult _disposedResult(String? reason) => ScriptResult.failure(
    ScriptEngineException(
      reason ?? 'ScriptEngine runtime is unavailable',
      code: ScriptErrorCode.runtimeUnavailable,
    ),
  );

  String _installHostBridge(ScriptHostBridge bridge) {
    if (_disposing || _disposed) {
      throw const ScriptEngineException(
        'ScriptEngine runtime is unavailable',
        code: ScriptErrorCode.runtimeUnavailable,
      );
    }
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
  const findHeader = (headers, name) => {
    if (!headers || typeof headers !== 'object') return null;
    const wanted = String(name).toLowerCase();
    return Object.keys(headers).find(key => key.toLowerCase() === wanted) || null;
  };
  const adaptHeaders = (headers) => {
    const snapshot = {};
    for (const [key, values] of Object.entries(headers || {})) {
      snapshot[key] = Object.freeze(Array.isArray(values) ? [...values] : [String(values)]);
    }
    Object.freeze(snapshot);
    return Object.freeze({
      get: (name) => {
        const key = findHeader(snapshot, name);
        return key ? (snapshot[key][0] ?? null) : null;
      },
      values: (name) => {
        const key = findHeader(snapshot, name);
        return key ? [...snapshot[key]] : [];
      },
      names: () => new Set(Object.keys(snapshot)),
      size: () => Object.keys(snapshot).length,
      toMultimap: () => Object.fromEntries(
        Object.entries(snapshot).map(([key, values]) => [key, [...values]]),
      ),
      toString: () => Object.entries(snapshot)
        .flatMap(([key, values]) => values.map(value => `\${key}: \${value}`))
        .join('\\n'),
      toJSON: () => snapshot,
    });
  };
  const adaptRaw = (raw) => {
    if (!raw || typeof raw !== 'object') return null;
    const headers = adaptHeaders(raw.headers);
    const request = Object.freeze({
      url: scalarMethod(raw.url),
      toString: () => String(raw.url || ''),
    });
    return Object.freeze({
      url: raw.url,
      code: raw.code,
      message: raw.message,
      headers: () => headers,
      isSuccessful: raw.isSuccessful,
      request: () => request,
      toJSON: () => raw,
      toString: () => `Response{code=\${raw.code}, message=\${raw.message}, url=\${raw.url}}`,
    });
  };
  const adaptErrorBody = (value) => value == null ? null : Object.freeze({
    string: () => String(value),
    contentLength: () => String(value).length,
    toString: () => String(value),
  });
  const responseMethods = Object.freeze({
    callTime: 'callTime',
    url: 'url',
    body: 'body',
    code: 'code',
    statusCode: 'statusCode',
    message: 'message',
    isSuccessful: 'isSuccessful',
  });
  const adaptResponse = (value) => {
    if (!value || typeof value !== 'object') return value;
    const headers = adaptHeaders(value.headers);
    const raw = adaptRaw(value.raw);
    const errorBody = adaptErrorBody(value.errorBody);
    return new Proxy(value, {
      get(target, property, receiver) {
        if (property === 'putCallTime') {
          return (value) => { target.callTime = Number(value); };
        }
        if (property === 'headers') return () => headers;
        if (property === 'raw') return scalarMethod(raw);
        if (property === 'errorBody') return () => errorBody;
        if (Object.prototype.hasOwnProperty.call(responseMethods, property)) {
          const key = responseMethods[property];
          const value = Object.prototype.hasOwnProperty.call(target, key)
            ? target[key]
            : property === 'code' ? target.statusCode
            : property === 'statusCode' ? target.code
            : undefined;
          return scalarMethod(value);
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
    _cancelledHostChannels.remove(channelName);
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
    _cancelHostBridge(channel, reason);
    final ids = _pendingAsyncRequests.entries
        .where((entry) => entry.value == channel)
        .map((entry) => entry.key)
        .toList();
    for (final id in ids) {
      _rejectPendingRequest(id, reason);
    }
  }

  void _cancelHostBridge(String channel, String reason) {
    if (!_cancelledHostChannels.add(channel)) return;
    _hostBridges[channel]?.cancelAsyncInvocations(reason);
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
    const reason =
        'runtimeUnavailable: ScriptEngine disposed during async host call';
    for (final node in _queuedEvaluations.toList()) {
      node.cancel(reason);
    }
    for (final channel in _hostBridges.keys.toList()) {
      _cancelHostBridge(channel, reason);
    }
    for (final id in _pendingAsyncRequests.keys.toList()) {
      _rejectPendingRequest(id, reason);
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
      ).timeout(const Duration(seconds: 5), onTimeout: () => <Null>[]);
    }
    for (final channel in _hostBridges.keys.toList()) {
      _removeHostBridge(channel);
    }
    _pendingAsyncRequests.clear();
    _queuedEvaluations.clear();
    _activeEvaluations.clear();
    _cancelledHostChannels.clear();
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

final class _QueuedEvaluation {
  final Completer<void> cancelled = Completer<void>();
  bool started = false;
  String? reason;

  void cancel(String value) {
    reason ??= value;
    if (!started && !cancelled.isCompleted) cancelled.complete();
  }
}

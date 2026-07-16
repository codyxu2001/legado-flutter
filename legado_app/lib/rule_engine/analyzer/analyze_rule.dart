// AnalyzeRule 主入口。
//
// 对应原 Android `model/analyzeRule/AnalyzeRule.kt`。
//
// F1-fix 实现的核心主链路：
//   - setContent / setBaseUrl
//   - getString / getStringList / getElement / getElements
//   - put / get（变量存取）
//   - evalJS（{{...}} / <js>...</js> / @js:...）
//   - 规则预处理（splitTopLevelRule + AnalyzeSourceRule + makeUpRule，异步）
//   - parser 分发（ParserFactory）
//   - 结果归一化 + 错误归一化
//
// F1-fix 已补齐：
//   - {{...}} 内嵌 JS 异步执行（makeUpRule 异步化）
//   - @put:{...} value 通过 getString 求值后保存
//   - getStringList 保留 parser 原始列表（仅 String 结果 split('\n')）
//   - JS bindings 注入 variables 快照
//   - 错误分类细化（scriptError vs runtimeUnavailable）
//   - 最大递归深度保护（_evalDepth，对齐 Android evalJSCallCount > 16）
//
// F1 明确不实现（见 known_differences.md [D84]）：
//   - WebJs 模式（BackstageWebView，F1 抛 unsupportedRule）
//   - getSource/getTag 作为 JsExtensions 方法（E4 实现）
//   - ajax/connect/get/head/post/getCookie（E5 实现）
//   - reGetBook / refreshTocUrl（需 WebBook，F2+ 范围）
//   - chapter / book / ruleData / rssArticle / nextChapterUrl
//   - 规则缓存（stringRuleCache / scriptCache / regexCache）
//   - 协程上下文（coroutineContext）
//   - topScopeRef / 源共享作用域（getShareScope）
//   - redirectUrl（跨域重定向）
//
// E4 协议：
//   E4 通过 `context.source` / `context.tag` 读取书源与 tag，
//   通过 `context.variables.get(key)` / `variables.put(key, value)`
//   读写变量。E4 的 getSource/getTag 作为 JsExtensions 方法实现时，
//   委托到 context。

import 'dart:async';
import 'dart:convert';

import '../../js_engine/extensions/composite_script_host_bridge.dart';
import '../../js_engine/extensions/js_core_extensions.dart';
import '../../js_engine/extensions/js_extension_context.dart';
import '../../js_engine/extensions/js_extension_error.dart';
import '../../js_engine/extensions/js_network_extensions.dart';
import '../../js_engine/script_engine.dart';
import '../../js_engine/script_engine_factory.dart';
import '../parser/parser_mode.dart';
import '../parser/rule_prefix.dart';
import '../url_utils.dart';
import 'analyze_rule_context.dart';
import 'analyze_rule_exception.dart';
import 'rule_preprocessor.dart';

/// 最大 JS 递归深度（对齐 Android `evalJSCallCount > 16`）。
const int kMaxEvalDepth = 16;

/// AnalyzeRule 主类。
///
/// 一个 [AnalyzeRule] 实例绑定一个 [AnalyzeRuleContext]，
/// 可多次调用 [setContent] 解析不同内容；变量在多次调用间保持。
///
/// 不同 [AnalyzeRule] 实例之间的变量互不泄漏（对齐 Android 设计）。
class AnalyzeRule {
  AnalyzeRule(this._context);

  final AnalyzeRuleContext _context;

  Object? _configuredContent;
  String? _configuredBaseUrl;
  bool _configuredIsJsonContent = false;
  bool _configuredIsRegex = false;

  static final Object _invocationZoneKey = Object();
  Future<void> _operationTail = Future<void>.value();

  _AnalyzeRuleInvocation? get _invocation =>
      Zone.current[_invocationZoneKey] as _AnalyzeRuleInvocation?;

  Object? get _content => _invocation?.content ?? _configuredContent;
  set _content(Object? value) => _configuredContent = value;

  String? get _baseUrl => _invocation?.baseUrl ?? _configuredBaseUrl;
  set _baseUrl(String? value) => _configuredBaseUrl = value;

  bool get _isJsonContent =>
      _invocation?.isJsonContent ?? _configuredIsJsonContent;
  set _isJsonContent(bool value) => _configuredIsJsonContent = value;

  bool get _isRegex => _invocation?.isRegex ?? _configuredIsRegex;
  set _isRegex(bool value) => _configuredIsRegex = value;

  int get _evalDepth => _invocation?.evalDepth ?? 0;
  set _evalDepth(int value) {
    final invocation = _invocation;
    if (invocation != null) invocation.evalDepth = value;
  }

  Set<String> get _putEvaluating =>
      _invocation?.putEvaluating ?? const <String>{};

  /// 获取当前上下文（E4 协议：E4 通过 context 读取 source/tag）。
  AnalyzeRuleContext get context => _context;

  /// 获取当前内容（测试/诊断用）。
  Object? get content => _content;

  /// 获取当前 baseUrl。
  String? get baseUrl => _baseUrl ?? _context.baseUrl;

  /// 设置内容。
  ///
  /// 对齐 Android `setContent(content, baseUrl)`。
  /// [content] 不可为 null（对齐 Android AssertionError）。
  AnalyzeRule setContent(Object? content, {String? baseUrl}) {
    if (content == null) {
      throw const AnalyzeRuleException(
        '内容不可空（Content cannot be null）',
        code: AnalyzeRuleErrorCode.invalidRule,
        stage: AnalyzeRuleStage.preprocess,
      );
    }
    _content = content;
    _isJsonContent = _detectJsonContent(content);
    _isRegex = false;
    if (baseUrl != null) {
      _baseUrl = baseUrl;
    }
    return this;
  }

  /// 设置 baseUrl。
  AnalyzeRule setBaseUrl(String? baseUrl) {
    if (baseUrl != null) {
      _baseUrl = baseUrl;
    }
    return this;
  }

  /// 判断内容是否为 JSON（对齐 Android `String.isJson()`）。
  bool _detectJsonContent(Object? content) {
    if (content is! String) return false;
    return isJsonContent(content); // 顶层函数，来自 rule_prefix.dart
  }

  /// 获取字符串结果。
  ///
  /// 对齐 Android `getString(ruleStr, mContent, isUrl)`。
  ///
  /// - [ruleStr]：规则字符串。
  /// - [mContent]：可选内容（覆盖 this._content）。
  /// - [isUrl]：是否为 URL 规则（true 时做绝对 URL 拼接）。
  /// - [unescape]：是否 HTML4 反转义（对齐 Android `StringEscapeUtils.unescapeHtml4`）。
  Future<String> getString(
    String? ruleStr, {
    Object? mContent,
    bool isUrl = false,
    bool unescape = true,
  }) async {
    if (_invocation == null) {
      return _runSerialized(
        () => getString(
          ruleStr,
          mContent: mContent,
          isUrl: isUrl,
          unescape: unescape,
        ),
      );
    }
    if (ruleStr == null || ruleStr.isEmpty) return '';

    final segments = splitTopLevelRule(ruleStr);
    if (segments.isEmpty) return '';

    var result = mContent ?? _content;
    if (result == null) return '';

    final isTopLevel = _evalDepth == 0;
    if (isTopLevel) _evalDepth = 0;

    try {
      for (final seg in segments) {
        final sourceRule = AnalyzeSourceRule(
          seg.text,
          isJsonContent: _isJsonContent,
          isRegex: _isRegex,
          forceMode: seg.kind == RuleSegmentKind.js
              ? ParserMode.js
              : seg.kind == RuleSegmentKind.webJs
              ? ParserMode.webJs
              : ParserMode.defaultMode,
        );

        // @put:{...} 保存变量（value 通过 getString 求值）
        await _applyPutMap(sourceRule);

        // makeUpRule：替换 @get/{{}}/$N（异步，{{...}} JS 通过 ScriptEngine 执行）
        await sourceRule.makeUpRule(
          result,
          evalJs: (jsExpr) => _evalJsAsyncForInline(jsExpr, result),
          getVariable: get,
          evalInnerRule: (innerRule) => _evalInnerRuleAsync(innerRule, result),
        );

        final rule = sourceRule.rule;
        if (rule.isNotEmpty || sourceRule.replaceRegex.isEmpty) {
          result = await _dispatchRule(sourceRule, result, isUrl: isUrl);
        }

        if (result != null && sourceRule.replaceRegex.isNotEmpty) {
          result = applyReplaceRegex(result.toString(), sourceRule);
        }
      }
    } finally {
      if (isTopLevel) _evalDepth = 0;
    }

    if (result == null) return '';

    var resultStr = result.toString();
    if (unescape && resultStr.contains('&')) {
      resultStr = _unescapeHtml4(resultStr);
    }

    if (isUrl) {
      if (resultStr.trim().isEmpty) {
        return baseUrl ?? '';
      }
      return getAbsoluteURL(baseUrl, resultStr);
    }
    return resultStr;
  }

  /// 获取字符串列表。
  ///
  /// 对齐 Android `getStringList(ruleStr, mContent, isUrl)`：
  /// - parser 返回的 List 原样保留（包括含换行的元素）
  /// - 仅当结果为 String 时 split('\n')（不过滤空字符串，对齐 Android）
  /// - isUrl 时过滤空 URL + 去重
  Future<List<String>> getStringList(
    String? ruleStr, {
    Object? mContent,
    bool isUrl = false,
  }) async {
    if (_invocation == null) {
      return _runSerialized(
        () => getStringList(ruleStr, mContent: mContent, isUrl: isUrl),
      );
    }
    if (ruleStr == null || ruleStr.isEmpty) return const <String>[];

    final segments = splitTopLevelRule(ruleStr);
    if (segments.isEmpty) return const <String>[];

    var result = mContent ?? _content;
    if (result == null) return const <String>[];

    final isTopLevel = _evalDepth == 0;
    if (isTopLevel) _evalDepth = 0;

    try {
      for (final seg in segments) {
        final sourceRule = AnalyzeSourceRule(
          seg.text,
          isJsonContent: _isJsonContent,
          isRegex: _isRegex,
          forceMode: seg.kind == RuleSegmentKind.js
              ? ParserMode.js
              : seg.kind == RuleSegmentKind.webJs
              ? ParserMode.webJs
              : ParserMode.defaultMode,
        );

        await _applyPutMap(sourceRule);
        await sourceRule.makeUpRule(
          result,
          evalJs: (jsExpr) => _evalJsAsyncForInline(jsExpr, result),
          getVariable: get,
          evalInnerRule: (innerRule) => _evalInnerRuleAsync(innerRule, result),
        );

        final rule = sourceRule.rule;
        if (rule.isNotEmpty || sourceRule.replaceRegex.isEmpty) {
          result = await _dispatchRuleForList(sourceRule, result, isUrl: isUrl);
        }

        if (result is List && sourceRule.replaceRegex.isNotEmpty) {
          result = (result)
              .map((o) => applyReplaceRegex(o.toString(), sourceRule))
              .toList();
        } else if (sourceRule.replaceRegex.isNotEmpty && result != null) {
          result = applyReplaceRegex(result.toString(), sourceRule);
        }
      }
    } finally {
      if (isTopLevel) _evalDepth = 0;
    }

    if (result == null) return const <String>[];

    // 对齐 Android：仅 String 结果 split('\n')，List 结果原样保留
    if (result is String) {
      // Android: result = result.split("\n")  （不过滤空字符串）
      final list = result.split('\n');
      if (isUrl) {
        return _toAbsoluteUrls(list);
      }
      return list;
    }
    if (result is List) {
      // List 结果原样保留（元素中的换行不被拆分）
      final list = result.map((e) => e?.toString() ?? '').toList();
      if (isUrl) {
        return _toAbsoluteUrls(list);
      }
      return list;
    }
    return [result.toString()];
  }

  /// 获取单个 element。
  ///
  /// 对齐 Android `getElement(ruleStr)`。
  Future<Object?> getElement(String? ruleStr) async {
    if (_invocation == null) {
      return _runSerialized(() => getElement(ruleStr));
    }
    if (ruleStr == null || ruleStr.isEmpty) return null;

    final segments = splitTopLevelRule(ruleStr);
    if (segments.isEmpty) return null;

    var result = _content;
    if (result == null) return null;

    final isTopLevel = _evalDepth == 0;
    if (isTopLevel) _evalDepth = 0;

    try {
      for (final seg in segments) {
        final sourceRule = AnalyzeSourceRule(
          seg.text,
          isJsonContent: _isJsonContent,
          isRegex: _isRegex,
          forceMode: seg.kind == RuleSegmentKind.js
              ? ParserMode.js
              : seg.kind == RuleSegmentKind.webJs
              ? ParserMode.webJs
              : ParserMode.defaultMode,
        );

        await _applyPutMap(sourceRule);
        await sourceRule.makeUpRule(
          result,
          evalJs: (jsExpr) => _evalJsAsyncForInline(jsExpr, result),
          getVariable: get,
          evalInnerRule: (innerRule) => _evalInnerRuleAsync(innerRule, result),
        );

        result = await _dispatchRuleForElement(sourceRule, result);

        if (sourceRule.replaceRegex.isNotEmpty && result != null) {
          result = applyReplaceRegex(result.toString(), sourceRule);
        }
      }
    } finally {
      if (isTopLevel) _evalDepth = 0;
    }
    return result;
  }

  /// 获取 element 列表。
  ///
  /// 对齐 Android `getElements(ruleStr)`。
  Future<List<Object>> getElements(String? ruleStr) async {
    if (_invocation == null) {
      return _runSerialized(() => getElements(ruleStr));
    }
    if (ruleStr == null || ruleStr.isEmpty) return const <Object>[];

    final segments = splitTopLevelRule(ruleStr);
    if (segments.isEmpty) return const <Object>[];

    var result = _content;
    if (result == null) return const <Object>[];

    final isTopLevel = _evalDepth == 0;
    if (isTopLevel) _evalDepth = 0;

    try {
      for (final seg in segments) {
        final sourceRule = AnalyzeSourceRule(
          seg.text,
          isJsonContent: _isJsonContent,
          isRegex: _isRegex,
          forceMode: seg.kind == RuleSegmentKind.js
              ? ParserMode.js
              : seg.kind == RuleSegmentKind.webJs
              ? ParserMode.webJs
              : ParserMode.defaultMode,
        );

        await _applyPutMap(sourceRule);
        await sourceRule.makeUpRule(
          result,
          evalJs: (jsExpr) => _evalJsAsyncForInline(jsExpr, result),
          getVariable: get,
          evalInnerRule: (innerRule) => _evalInnerRuleAsync(innerRule, result),
        );

        result = await _dispatchRuleForElements(sourceRule, result);
      }
    } finally {
      if (isTopLevel) _evalDepth = 0;
    }

    if (result is List) {
      return List<Object>.from(result);
    }
    return const <Object>[];
  }

  /// 保存变量（对齐 Android `put(key, value)`）。
  ///
  /// F1 仅写入 context.variables 局部存储，不写入 chapter/book/source。
  String put(String key, String value) {
    final invocation = _invocation;
    if (invocation == null) return _context.variables.put(key, value);
    invocation.modifiedVariables.add(key);
    invocation.variables[key] = value;
    return value;
  }

  /// 读取变量（对齐 Android `get(key)`）。
  String get(String key) {
    final invocation = _invocation;
    if (invocation == null) return _context.variables.get(key);
    if (invocation.putEvaluating.contains(key)) {
      throw AnalyzeRuleException(
        '@put 变量存在循环依赖: $key',
        code: AnalyzeRuleErrorCode.invalidRule,
        stage: AnalyzeRuleStage.variableSubstitution,
      );
    }
    return _context.variables.getWithLocal(key, invocation.variables);
  }

  /// 执行 JS（对齐 Android `evalJS(jsStr, result)`）。
  ///
  /// F1-fix 注入的 bindings（安全上下文）：
  /// - source：context.source（AnalyzeRuleSource）
  /// - tag：context.tag
  /// - baseUrl：当前 baseUrl
  /// - page：context.page
  /// - result：上一条规则结果
  /// - src：当前 content
  /// - variables：当前变量快照（local + initial，只读 Map）
  ///
  /// F1 不注入：java/cookie/cache/book/chapter/title/nextChapterUrl/rssArticle
  /// （这些需 E4-E7 JsExtensions 实现，F1 不实现）。
  Future<Object?> evalJS(String jsStr, {Object? result}) async {
    if (_invocation == null) {
      return _runSerialized(() => evalJS(jsStr, result: result));
    }
    final isTopLevel = _evalDepth == 0;
    try {
      return await _evalJsAsync(jsStr, result ?? _content);
    } finally {
      if (isTopLevel) _evalDepth = 0;
    }
  }

  Future<T> _runSerialized<T>(Future<T> Function() operation) {
    final invocation = _AnalyzeRuleInvocation(
      content: _configuredContent,
      baseUrl: _configuredBaseUrl,
      isJsonContent: _configuredIsJsonContent,
      isRegex: _configuredIsRegex,
      variables: _context.variables.localSnapshot,
    );
    final previous = _operationTail;
    final completed = Completer<void>();
    _operationTail = completed.future;

    return () async {
      await previous;
      try {
        return await runZoned(
          operation,
          zoneValues: <Object, Object>{_invocationZoneKey: invocation},
        );
      } finally {
        _context.variables.commitLocalUpdates(
          invocation.variables,
          invocation.modifiedVariables,
        );
        completed.complete();
      }
    }();
  }

  // ============== 内部实现 ==============

  /// @put:{...} 保存变量（对齐 Android `putRule`）。
  ///
  /// 对每个 (key, value)：通过 `getString(value)` 求值后保存到 local variables。
  /// - value 可以是规则字符串（@css:... / $.title / {{...}} JS 等）
  /// - 循环保护：依赖图和 `_putEvaluating` 同时阻止直接或间接自引用
  /// - 递归深度保护：通过 `_evalDepth` 限制
  /// - 不写入全局单例，不修改 source.variableMap
  Future<void> _applyPutMap(AnalyzeSourceRule sourceRule) async {
    if (sourceRule.putMap.isEmpty) return;
    _validatePutDependencies(sourceRule.putMap);
    final variablesBefore = Map<String, String>.from(_invocation!.variables);
    try {
      for (final entry in sourceRule.putMap.entries) {
        final key = entry.key;
        final rawValue = entry.value;
        if (_evalDepth >= kMaxEvalDepth) {
          throw AnalyzeRuleException(
            '@put 求值递归深度超限（>$kMaxEvalDepth）',
            code: AnalyzeRuleErrorCode.invalidRule,
            stage: AnalyzeRuleStage.variableSubstitution,
            rule: rawValue,
          );
        }

        _putEvaluating.add(key);
        _evalDepth++;
        try {
          final evaluatedValue = await getString(rawValue);
          put(key, evaluatedValue);
        } catch (error, stackTrace) {
          if (error is AnalyzeRuleException) {
            throw AnalyzeRuleException(
              '@put:{$key:...} value 求值失败: ${error.message}',
              code: error.code,
              stage: AnalyzeRuleStage.variableSubstitution,
              cause: error.cause ?? error,
              stackTrace: stackTrace,
            );
          }
          throw AnalyzeRuleException(
            '@put:{$key:...} value 求值失败: $error',
            code: AnalyzeRuleErrorCode.invalidRule,
            stage: AnalyzeRuleStage.variableSubstitution,
            rule: rawValue,
            cause: error,
            stackTrace: stackTrace,
          );
        } finally {
          _evalDepth--;
          _putEvaluating.remove(key);
        }
      }
    } catch (_) {
      _invocation!.variables
        ..clear()
        ..addAll(variablesBefore);
      rethrow;
    }
  }

  void _validatePutDependencies(Map<String, String> putMap) {
    final dependencies = <String, Set<String>>{};
    final getPattern = RegExp(r'@get:\{([^}]+)\}', caseSensitive: false);
    for (final entry in putMap.entries) {
      dependencies[entry.key] = getPattern
          .allMatches(entry.value)
          .map((match) => match.group(1)!)
          .where(putMap.containsKey)
          .toSet();
    }

    final visited = <String>{};
    final visiting = <String>{};
    void visit(String key) {
      if (visiting.contains(key)) {
        throw AnalyzeRuleException(
          '@put 变量存在循环依赖: $key',
          code: AnalyzeRuleErrorCode.invalidRule,
          stage: AnalyzeRuleStage.variableSubstitution,
          rule: putMap[key],
        );
      }
      if (!visited.add(key)) return;
      visiting.add(key);
      for (final dependency in dependencies[key] ?? const <String>{}) {
        visit(dependency);
      }
      visiting.remove(key);
    }

    for (final key in putMap.keys) {
      visit(key);
    }
  }

  /// 分发规则到 parser 或 ScriptEngine（getString 路径）。
  ///
  /// 对齐 Android `getString` 的 when 分支：
  /// - WebJs → unsupportedRule
  /// - Js → ScriptEngine.eval
  /// - Json/XPath/Default → 对应 Parser
  /// - Regex → 返回 rule 字符串本身（Android `else -> rule`）
  ///
  /// 空规则处理（对齐 Android `if (rule.isNotBlank() || replaceRegex.isEmpty())`）：
  /// - rule 为空且 replaceRegex 非空 → 跳过 dispatch，返回 result（后续 replaceRegex 处理）
  /// - 否则 → dispatch
  Future<Object?> _dispatchRule(
    AnalyzeSourceRule sourceRule,
    Object? result, {
    required bool isUrl,
  }) async {
    final rule = sourceRule.rule;
    // 对齐 Android: if (rule.isNotBlank() || sourceRule.replaceRegex.isEmpty())
    if (rule.isEmpty && sourceRule.replaceRegex.isNotEmpty) {
      return result;
    }

    switch (sourceRule.mode) {
      case ParserMode.webJs:
        throw AnalyzeRuleException(
          'WebJs 模式需要 BackstageWebView，F1 不支持',
          code: AnalyzeRuleErrorCode.unsupportedRule,
          stage: AnalyzeRuleStage.dispatch,
          mode: sourceRule.mode.name,
          rule: rule,
        );
      case ParserMode.js:
        return _evalJsAsync(rule, result);
      case ParserMode.regex:
        // 对齐 Android: else -> rule（Regex 模式返回 rule 字符串本身）
        return rule;
      case ParserMode.json:
      case ParserMode.xpath:
      case ParserMode.defaultMode:
        return _evalParserGetString(
          sourceRule.mode,
          rule,
          result,
          isUrl: isUrl,
        );
    }
  }

  /// 分发规则到 parser 或 ScriptEngine（getStringList 路径）。
  ///
  /// 对齐 Android `getStringList` 的 when 分支：
  /// - Regex 模式返回 rule 字符串本身（后续 split('\n') 处理）
  Future<Object?> _dispatchRuleForList(
    AnalyzeSourceRule sourceRule,
    Object? result, {
    required bool isUrl,
  }) async {
    final rule = sourceRule.rule;
    if (rule.isEmpty && sourceRule.replaceRegex.isNotEmpty) {
      return result;
    }

    switch (sourceRule.mode) {
      case ParserMode.webJs:
        throw AnalyzeRuleException(
          'WebJs 模式需要 BackstageWebView，F1 不支持',
          code: AnalyzeRuleErrorCode.unsupportedRule,
          stage: AnalyzeRuleStage.dispatch,
          mode: sourceRule.mode.name,
          rule: rule,
        );
      case ParserMode.js:
        return _evalJsAsync(rule, result);
      case ParserMode.regex:
        // 对齐 Android: else -> rule（Regex 模式返回 rule 字符串本身）
        return rule;
      case ParserMode.json:
      case ParserMode.xpath:
      case ParserMode.defaultMode:
        return _evalParserGetStringList(sourceRule.mode, rule, result);
    }
  }

  /// 分发规则到 parser 或 ScriptEngine（getElement 路径）。
  Future<Object?> _dispatchRuleForElement(
    AnalyzeSourceRule sourceRule,
    Object? result,
  ) async {
    final rule = sourceRule.rule;
    if (rule.isEmpty && sourceRule.replaceRegex.isNotEmpty) {
      return result;
    }

    switch (sourceRule.mode) {
      case ParserMode.webJs:
        throw AnalyzeRuleException(
          'WebJs 模式需要 BackstageWebView，F1 不支持',
          code: AnalyzeRuleErrorCode.unsupportedRule,
          stage: AnalyzeRuleStage.dispatch,
          mode: sourceRule.mode.name,
          rule: rule,
        );
      case ParserMode.js:
        return _evalJsAsync(rule, result);
      case ParserMode.regex:
        // Android getElement 的 Regex 模式：AnalyzeByRegex.getElement(result, rule.split("&&"))
        // F1 使用 RegexParser
        return _evalParserGetElement(ParserMode.regex, rule, result);
      case ParserMode.json:
      case ParserMode.xpath:
      case ParserMode.defaultMode:
        return _evalParserGetElement(sourceRule.mode, rule, result);
    }
  }

  /// 分发规则到 parser 或 ScriptEngine（getElements 路径）。
  Future<Object?> _dispatchRuleForElements(
    AnalyzeSourceRule sourceRule,
    Object? result,
  ) async {
    final rule = sourceRule.rule;
    if (rule.isEmpty && sourceRule.replaceRegex.isNotEmpty) {
      return result;
    }

    switch (sourceRule.mode) {
      case ParserMode.webJs:
        throw AnalyzeRuleException(
          'WebJs 模式需要 BackstageWebView，F1 不支持',
          code: AnalyzeRuleErrorCode.unsupportedRule,
          stage: AnalyzeRuleStage.dispatch,
          mode: sourceRule.mode.name,
          rule: rule,
        );
      case ParserMode.js:
        return _evalJsAsync(rule, result);
      case ParserMode.regex:
      case ParserMode.json:
      case ParserMode.xpath:
      case ParserMode.defaultMode:
        return _evalParserGetElements(sourceRule.mode, rule, result);
    }
  }

  /// 调用 parser.getString（同步包装）。
  String _evalParserGetString(
    ParserMode mode,
    String rule,
    Object? result, {
    required bool isUrl,
  }) {
    try {
      final dispatch = _context.parserFactory.dispatch(
        rule,
        isJsonContent: _isJsonContent,
      );
      // dispatch 可能覆盖 mode（如 $. → json）；但 AnalyzeSourceRule 已确定 mode，
      // F1 简化：使用 AnalyzeSourceRule.mode 创建 parser。
      final parser = _context.parserFactory.parserFor(mode, result ?? '');
      final value = parser.getString(_ruleForParser(mode, dispatch.rule, rule));
      return value ?? '';
    } catch (e, st) {
      throw AnalyzeRuleException(
        'parser.getString 失败: ${e.toString()}',
        code: AnalyzeRuleErrorCode.parserError,
        stage: AnalyzeRuleStage.parserEval,
        mode: mode.name,
        rule: rule,
        cause: e,
        stackTrace: st,
      );
    }
  }

  /// 调用 parser.getStringList。
  List<String> _evalParserGetStringList(
    ParserMode mode,
    String rule,
    Object? result,
  ) {
    try {
      final parser = _context.parserFactory.parserFor(mode, result ?? '');
      return parser.getStringList(rule);
    } catch (e, st) {
      throw AnalyzeRuleException(
        'parser.getStringList 失败: ${e.toString()}',
        code: AnalyzeRuleErrorCode.parserError,
        stage: AnalyzeRuleStage.parserEval,
        mode: mode.name,
        rule: rule,
        cause: e,
        stackTrace: st,
      );
    }
  }

  /// 调用 parser.getElements（单个）。
  Object? _evalParserGetElement(ParserMode mode, String rule, Object? result) {
    try {
      final parser = _context.parserFactory.parserFor(mode, result ?? '');
      final elements = parser.getElements(rule);
      return elements.isEmpty ? null : elements.first;
    } catch (e, st) {
      throw AnalyzeRuleException(
        'parser.getElement 失败: ${e.toString()}',
        code: AnalyzeRuleErrorCode.parserError,
        stage: AnalyzeRuleStage.parserEval,
        mode: mode.name,
        rule: rule,
        cause: e,
        stackTrace: st,
      );
    }
  }

  /// 调用 parser.getElements（列表）。
  List<Object> _evalParserGetElements(
    ParserMode mode,
    String rule,
    Object? result,
  ) {
    try {
      final parser = _context.parserFactory.parserFor(mode, result ?? '');
      return parser.getElements(rule);
    } catch (e, st) {
      throw AnalyzeRuleException(
        'parser.getElements 失败: ${e.toString()}',
        code: AnalyzeRuleErrorCode.parserError,
        stage: AnalyzeRuleStage.parserEval,
        mode: mode.name,
        rule: rule,
        cause: e,
        stackTrace: st,
      );
    }
  }

  /// 根据 mode 决定传给 parser 的规则字符串。
  ///
  /// AnalyzeSourceRule 已剥离前缀（@css:/@@/@xpath:/@json:），但 ParserFactory.dispatch
  /// 需要原样规则。F1 简化：AnalyzeSourceRule.rule 已是剥离后的规则，
  /// 直接传给 parser。
  String _ruleForParser(ParserMode mode, String dispatchRule, String original) {
    // F1 简化：使用 AnalyzeSourceRule.rule（已剥离前缀）
    return original;
  }

  /// 异步 JS 求值（用于 makeUpRule 中 {{...}} 替换），返回字符串。
  ///
  /// 对齐 Android `makeUpRule` 中 `evalJS(ruleParam[index], result)` 路径。
  /// 结果归一化为字符串后替换回规则文本。
  ///
  /// 递归深度保护：超过 [kMaxEvalDepth] 抛 AnalyzeRuleException。
  Future<String> _evalJsAsyncForInline(String jsExpr, Object? result) async {
    if (_evalDepth >= kMaxEvalDepth) {
      throw AnalyzeRuleException(
        'JS 递归深度超限（>$kMaxEvalDepth）',
        code: AnalyzeRuleErrorCode.invalidRule,
        stage: AnalyzeRuleStage.scriptEval,
        mode: ParserMode.js.name,
        rule: jsExpr,
      );
    }
    _evalDepth++;
    try {
      final value = await _evalJsAsync(jsExpr, result);
      return value?.toString() ?? '';
    } finally {
      _evalDepth--;
    }
  }

  /// 异步递归求值内部规则（{{@css:...}} / {{$.title}} / {{//div}} 形式）。
  ///
  /// 对齐 Android `makeUpRule` 中 `isRule(ruleParam[index])` 为 true 时
  /// 调用 `getString(getOrCreateSingleSourceRule(ruleParam[index]))` 路径。
  ///
  /// 递归深度保护：超过 [kMaxEvalDepth] 抛 AnalyzeRuleException。
  Future<String> _evalInnerRuleAsync(String innerRule, Object? result) async {
    if (_evalDepth >= kMaxEvalDepth) {
      throw AnalyzeRuleException(
        '内嵌规则递归深度超限（>$kMaxEvalDepth）',
        code: AnalyzeRuleErrorCode.invalidRule,
        stage: AnalyzeRuleStage.preprocess,
        rule: innerRule,
      );
    }
    _evalDepth++;
    try {
      // 对齐 Android: getString(getOrCreateSingleSourceRule(ruleParam[index]))
      // 内嵌规则使用当前 result 作为内容
      return await getString(innerRule, mContent: result);
    } finally {
      _evalDepth--;
    }
  }

  /// 异步 JS 求值（用于 AnalyzeSourceRule.mode == js 的顶层求值 + {{...}} 内嵌）。
  ///
  /// 注入安全 bindings（不注入 java/cookie/cache/book/chapter 等）：
  /// - source / tag / baseUrl / page / result / src / variables
  ///
  /// 错误分类：
  /// - ScriptResult.isFailure → scriptError（JS syntax/runtime/timeout/compilation）
  /// - catch (e) 引擎不可用（StateError/MissingPluginException/NotImplementedError）→ runtimeUnavailable
  /// - catch (e) 其他 → scriptError（保守归类为 JS 执行失败）
  Future<Object?> _evalJsAsync(String jsStr, Object? result) async {
    final extensionContext = JsExtensionContext.fromAnalyzeRuleContext(
      _context,
    );
    final coreExtensions = JsCoreExtensions(extensionContext);
    final extensions = _buildHostBridge(extensionContext);
    final bindings = <String, Object?>{
      'source': coreExtensions.getSource(),
      'tag': _context.tag,
      'baseUrl': baseUrl,
      'page': _context.page,
      'result': result,
      'src': _content,
      'variables': _context.variables.snapshotWithLocal(
        _invocation?.variables ?? _context.variables.localSnapshot,
      ),
    };

    try {
      final scriptResult = await _context.scriptEngine.eval(
        jsStr,
        bindings: bindings,
        hostBridge: extensions,
      );
      if (scriptResult.isFailure) {
        // JS 执行失败（syntax/runtime/timeout/compilation）→ scriptError
        throw AnalyzeRuleException(
          'JS 执行失败: ${scriptResult.error?.message ?? "unknown"}',
          code: AnalyzeRuleErrorCode.scriptError,
          stage: AnalyzeRuleStage.scriptEval,
          mode: ParserMode.js.name,
          rule: jsStr,
          cause: scriptResult.error,
        );
      }
      return _normalizeJsResult(scriptResult.value);
    } on AnalyzeRuleException {
      rethrow;
    } catch (e, st) {
      // 引擎不可用 vs JS 执行失败
      // StateError: 引擎未初始化（"Bad state: ..."）
      // UnimplementedError: 引擎 API 未实现
      // 其他异常：保守归类为 JS 执行失败（scriptError）
      final isRuntimeUnavailable =
          e is StateError ||
          e is UnimplementedError ||
          (e is ScriptEngineException &&
              e.code == ScriptErrorCode.runtimeUnavailable);
      throw AnalyzeRuleException(
        isRuntimeUnavailable
            ? 'ScriptEngine runtime 不可用: ${e.toString()}'
            : 'ScriptEngine 执行异常: ${e.toString()}',
        code: isRuntimeUnavailable
            ? AnalyzeRuleErrorCode.runtimeUnavailable
            : AnalyzeRuleErrorCode.scriptError,
        stage: AnalyzeRuleStage.scriptEval,
        mode: ParserMode.js.name,
        rule: jsStr,
        cause: e,
        stackTrace: st,
      );
    }
  }

  ScriptHostBridge _buildHostBridge(JsExtensionContext extensionContext) {
    return CompositeScriptHostBridge([
      JsCoreExtensions(extensionContext),
      JsNetworkExtensions(
        context: extensionContext,
        networkClient: _context.networkClient,
        cookieStore: _context.cookieStore,
        evaluateJs: _evaluateAnalyzeUrlJs,
        maxConcurrency: _context.networkConcurrency,
      ),
    ]);
  }

  Future<Object?> _evaluateAnalyzeUrlJs(String script, Object? result) async {
    final engine = const ScriptEngineFactory().create();
    final extensionContext = JsExtensionContext.fromAnalyzeRuleContext(
      _context,
    );
    final coreExtensions = JsCoreExtensions(extensionContext);
    final bindings = <String, Object?>{
      'source': coreExtensions.getSource(),
      'tag': _context.tag,
      'baseUrl': baseUrl,
      'page': _context.page,
      'result': result,
      'src': _content,
      'variables': _context.variables.snapshotWithLocal(
        _invocation?.variables ?? _context.variables.localSnapshot,
      ),
    };
    try {
      final evaluated = await engine.eval(
        script,
        bindings: bindings,
        hostBridge: _buildHostBridge(extensionContext),
      );
      if (evaluated.isFailure) {
        final error = evaluated.error!;
        throw JsExtensionError(
          error.code == ScriptErrorCode.runtimeUnavailable
              ? JsExtensionErrorKind.runtimeUnavailable
              : JsExtensionErrorKind.conversionError,
          'AnalyzeUrl JavaScript failed (${error.code.name})',
          methodName: 'AnalyzeUrl',
          cause: error,
        );
      }
      return evaluated.value;
    } finally {
      await engine.dispose();
    }
  }

  /// 归一化 JS 结果（对齐 Android evalJS 返回值处理）。
  ///
  /// - null → null
  /// - String → 原样
  /// - num → 整数去小数（对齐 Android `jsEval % 1.0 == 0.0` 路径）
  /// - 其他 → toString()
  Object? _normalizeJsResult(Object? value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is num) {
      if (value == value.toInt().toDouble()) {
        return value.toInt().toString();
      }
      return value.toString();
    }
    if (value is bool) return value.toString();
    if (value is List || value is Map) {
      try {
        return jsonEncode(value);
      } catch (_) {
        return value.toString();
      }
    }
    return value.toString();
  }

  /// URL 列表转绝对 URL（对齐 Android getStringList isUrl 路径）。
  List<String> _toAbsoluteUrls(List<String> urls) {
    final result = <String>[];
    for (final url in urls) {
      final abs = getAbsoluteURL(baseUrl, url);
      if (abs.isNotEmpty && !result.contains(abs)) {
        result.add(abs);
      }
    }
    return result;
  }

  /// HTML4 反转义（对齐 Android `StringEscapeUtils.unescapeHtml4`）。
  ///
  /// F1 简化实现：仅处理常见实体（&amp; &lt; &gt; &quot; &#39; &nbsp;）。
  /// 完整 HTML4 实体表见 known_differences.md [D84]。
  String _unescapeHtml4(String str) {
    return str
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ');
  }
}

class _AnalyzeRuleInvocation {
  _AnalyzeRuleInvocation({
    required this.content,
    required this.baseUrl,
    required this.isJsonContent,
    required this.isRegex,
    required Map<String, String> variables,
  }) : variables = Map<String, String>.from(variables);

  final Object? content;
  final String? baseUrl;
  final bool isJsonContent;
  final bool isRegex;
  int evalDepth = 0;
  final Set<String> putEvaluating = <String>{};
  final Map<String, String> variables;
  final Set<String> modifiedVariables = <String>{};
}

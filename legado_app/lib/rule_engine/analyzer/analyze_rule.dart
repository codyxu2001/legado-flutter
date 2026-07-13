// AnalyzeRule 主入口。
//
// 对应原 Android `model/analyzeRule/AnalyzeRule.kt`。
//
// F1 实现的核心主链路：
//   - setContent / setBaseUrl
//   - getString / getStringList / getElement / getElements
//   - put / get（变量存取）
//   - evalJS（{{...}} / <js>...</js> / @js:...）
//   - 规则预处理（splitTopLevelRule + AnalyzeAnalyzeSourceRule + makeUpRule）
//   - parser 分发（ParserFactory）
//   - 结果归一化 + 错误归一化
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

import 'dart:convert';

import '../parser/parser_mode.dart';
import '../parser/rule_prefix.dart';
import '../url_utils.dart';
import 'analyze_rule_context.dart';
import 'analyze_rule_exception.dart';
import 'rule_preprocessor.dart';

/// AnalyzeRule 主类。
///
/// 一个 [AnalyzeRule] 实例绑定一个 [AnalyzeRuleContext]，
/// 可多次调用 [setContent] 解析不同内容；变量在多次调用间保持。
///
/// 不同 [AnalyzeRule] 实例之间的变量互不泄漏（对齐 Android 设计）。
class AnalyzeRule {
  AnalyzeRule(this._context);

  final AnalyzeRuleContext _context;

  /// 当前内容（setContent 设置）。
  Object? _content;

  /// 当前 baseUrl（setBaseUrl / setContent 设置）。
  String? _baseUrl;

  /// 当前内容是否为 JSON（setContent 时检测）。
  bool _isJsonContent = false;

  /// 是否强制 regex 模式（splitAnalyzeSourceRule allInOne=true 且规则以 : 开头时）。
  bool _isRegex = false;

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
    if (ruleStr == null || ruleStr.isEmpty) return '';

    final segments = splitTopLevelRule(ruleStr);
    if (segments.isEmpty) return '';

    var result = mContent ?? _content;
    if (result == null) return '';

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

      // @put:{...} 保存变量
      _applyPutMap(sourceRule);

      // makeUpRule：替换 @get/{{}}/$N
      sourceRule.makeUpRule(
        result,
        evalJs: (jsExpr) => _evalJsSync(jsExpr, result),
        getVariable: (key) => _context.variables.get(key),
        evalInnerRule: (innerRule) => _evalInnerRuleSync(innerRule, result),
      );

      final rule = sourceRule.rule;
      if (rule.isNotEmpty || sourceRule.replaceRegex.isEmpty) {
        result = await _dispatchRule(sourceRule, result, isUrl: isUrl);
      }

      if (result != null && sourceRule.replaceRegex.isNotEmpty) {
        result = applyReplaceRegex(result.toString(), sourceRule);
      }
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
  /// 对齐 Android `getStringList(ruleStr, mContent, isUrl)`。
  Future<List<String>> getStringList(
    String? ruleStr, {
    Object? mContent,
    bool isUrl = false,
  }) async {
    if (ruleStr == null || ruleStr.isEmpty) return const <String>[];

    final segments = splitTopLevelRule(ruleStr);
    if (segments.isEmpty) return const <String>[];

    var result = mContent ?? _content;
    if (result == null) return const <String>[];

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

      _applyPutMap(sourceRule);
      sourceRule.makeUpRule(
        result,
        evalJs: (jsExpr) => _evalJsSync(jsExpr, result),
        getVariable: (key) => _context.variables.get(key),
        evalInnerRule: (innerRule) => _evalInnerRuleSync(innerRule, result),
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

    if (result == null) return const <String>[];

    // 字符串按 \n 切分（对齐 Android `result.split("\n")`）
    if (result is String) {
      final list = result.split('\n').where((s) => s.isNotEmpty).toList();
      if (isUrl) {
        return _toAbsoluteUrls(list);
      }
      return list;
    }
    if (result is List) {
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
    if (ruleStr == null || ruleStr.isEmpty) return null;

    final segments = splitTopLevelRule(ruleStr);
    if (segments.isEmpty) return null;

    var result = _content;
    if (result == null) return null;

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

      _applyPutMap(sourceRule);
      sourceRule.makeUpRule(
        result,
        evalJs: (jsExpr) => _evalJsSync(jsExpr, result),
        getVariable: (key) => _context.variables.get(key),
        evalInnerRule: (innerRule) => _evalInnerRuleSync(innerRule, result),
      );

      result = await _dispatchRuleForElement(sourceRule, result);

      if (sourceRule.replaceRegex.isNotEmpty && result != null) {
        result = applyReplaceRegex(result.toString(), sourceRule);
      }
    }
    return result;
  }

  /// 获取 element 列表。
  ///
  /// 对齐 Android `getElements(ruleStr)`。
  Future<List<Object>> getElements(String? ruleStr) async {
    if (ruleStr == null || ruleStr.isEmpty) return const <Object>[];

    final segments = splitTopLevelRule(ruleStr);
    if (segments.isEmpty) return const <Object>[];

    var result = _content;
    if (result == null) return const <Object>[];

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

      _applyPutMap(sourceRule);
      sourceRule.makeUpRule(
        result,
        evalJs: (jsExpr) => _evalJsSync(jsExpr, result),
        getVariable: (key) => _context.variables.get(key),
        evalInnerRule: (innerRule) => _evalInnerRuleSync(innerRule, result),
      );

      result = await _dispatchRuleForElements(sourceRule, result);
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
    return _context.variables.put(key, value);
  }

  /// 读取变量（对齐 Android `get(key)`）。
  String get(String key) {
    return _context.variables.get(key);
  }

  /// 执行 JS（对齐 Android `evalJS(jsStr, result)`）。
  ///
  /// F1 注入的 bindings（最小集）：
  /// - source：context.source（AnalyzeRuleSource）
  /// - baseUrl：当前 baseUrl
  /// - result：上一条规则结果
  /// - src：当前 content
  /// - tag：context.tag
  ///
  /// F1 不注入：java/cookie/cache/book/chapter/title/nextChapterUrl/rssArticle
  /// （这些需 E4-E7 JsExtensions 实现，F1 不实现）。
  Future<Object?> evalJS(String jsStr, {Object? result}) async {
    return _evalJsAsync(jsStr, result ?? _content);
  }

  // ============== 内部实现 ==============

  /// @put:{...} 保存变量（对齐 Android `putRule`）。
  ///
  /// putMap 的 value 是规则字符串，需通过 getString 求值后保存。
  void _applyPutMap(AnalyzeSourceRule sourceRule) {
    for (final entry in sourceRule.putMap.entries) {
      // 简化：直接保存规则字符串值（Android 会 getString 求值）
      // F1 简化：若 value 不含规则前缀，直接保存；否则保存原值。
      // 详见 known_differences.md [D84]。
      _context.variables.put(entry.key, entry.value);
    }
  }

  /// 分发规则到 parser 或 ScriptEngine（getString 路径）。
  Future<Object?> _dispatchRule(
    AnalyzeSourceRule sourceRule,
    Object? result, {
    required bool isUrl,
  }) async {
    final rule = sourceRule.rule;
    if (rule.isEmpty) return result;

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
      case ParserMode.json:
      case ParserMode.xpath:
      case ParserMode.defaultMode:
      case ParserMode.regex:
        return _evalParserGetString(
          sourceRule.mode,
          rule,
          result,
          isUrl: isUrl,
        );
    }
  }

  /// 分发规则到 parser 或 ScriptEngine（getStringList 路径）。
  Future<Object?> _dispatchRuleForList(
    AnalyzeSourceRule sourceRule,
    Object? result, {
    required bool isUrl,
  }) async {
    final rule = sourceRule.rule;
    if (rule.isEmpty) return result;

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
      case ParserMode.json:
      case ParserMode.xpath:
      case ParserMode.defaultMode:
      case ParserMode.regex:
        return _evalParserGetStringList(sourceRule.mode, rule, result);
    }
  }

  /// 分发规则到 parser 或 ScriptEngine（getElement 路径）。
  Future<Object?> _dispatchRuleForElement(
    AnalyzeSourceRule sourceRule,
    Object? result,
  ) async {
    final rule = sourceRule.rule;
    if (rule.isEmpty) return result;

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
        // Android getElement 的 Regex 模式：splitNotBlank("&&")
        // F1 简化：返回 regex 首个匹配
        return _evalParserGetString(
          ParserMode.regex,
          rule,
          result,
          isUrl: false,
        );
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
    if (rule.isEmpty) return result;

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

  /// 同步 JS 求值（用于 makeUpRule 中的 {{...}} 替换）。
  ///
  /// F1 的 ScriptEngine.eval 是 async，但 makeUpRule 是同步调用。
  /// 为保持 makeUpRule 同步语义，F1 简化：
  /// - 若 ScriptEngine 不可用或返回非字符串，返回空字符串。
  /// - 完整异步 JS 求值由 getString/getElements 顶层 await 处理。
  ///
  /// 详见 known_differences.md [D84]：makeUpRule 中的 {{...}} 不支持
  /// 异步 JS（Android Rhino eval 是同步的，flutter_js eval 是 async）。
  String _evalJsSync(String jsExpr, Object? result) {
    // F1 简化：makeUpRule 中的 {{...}} 不执行真实 JS，仅返回空字符串。
    // 真实 JS 求值由 getString/getElements 顶层的 AnalyzeSourceRule(mode=js) 处理。
    // 这意味着 {{...}} 内嵌在规则字符串中时，F1 不会执行 JS。
    // 详见 known_differences.md [D84]。
    return '';
  }

  /// 同步递归求值内部规则（{{@css:...}} 形式）。
  String _evalInnerRuleSync(String innerRule, Object? result) {
    // F1 简化：makeUpRule 中的内嵌规则不递归求值，返回原字符串。
    // 详见 known_differences.md [D84]。
    return innerRule;
  }

  /// 异步 JS 求值（用于 AnalyzeSourceRule.mode == js 的顶层求值）。
  Future<Object?> _evalJsAsync(String jsStr, Object? result) async {
    final bindings = <String, Object?>{
      'source': _context.source,
      'baseUrl': baseUrl,
      'result': result,
      'src': _content,
      'tag': _context.tag,
    };

    try {
      final scriptResult = await _context.scriptEngine.eval(
        jsStr,
        bindings: bindings,
      );
      if (scriptResult.isFailure) {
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
      throw AnalyzeRuleException(
        'ScriptEngine 调用异常: ${e.toString()}',
        code: AnalyzeRuleErrorCode.runtimeUnavailable,
        stage: AnalyzeRuleStage.scriptEval,
        mode: ParserMode.js.name,
        rule: jsStr,
        cause: e,
        stackTrace: st,
      );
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

// AnalyzeRule 执行上下文。
//
// 对应原 Android `AnalyzeRule` 构造参数 + `source`/`ruleData`/`chapter`/
// `book`/`baseUrl`/`coroutineContext` 等运行时上下文。
//
// F1 范围：
// - 提供稳定的上下文接口，供 E4 getSource/getTag 使用。
// - 持有 source/tag/baseUrl/page/variables/scriptEngine/parserFactory/diagnostics。
// - 区分初始变量（只读）与执行期变量（可写，由 RuleVariableStore 管理）。
//
// F1 明确不实现：
// - chapter / book / ruleData / rssArticle（需完整实体，F1 不持有）
// - nextChapterUrl（需 BookChapter，F1 不持有）
// - coroutineContext（Dart 异步模型不同）
// - preUpdateJs / isFromBookInfo（需 BookSource + WebBook，F2+ 范围）

import 'package:dio/dio.dart';

import '../../js_engine/script_engine.dart';
import '../../network/cookie/cookie_store.dart';
import '../parser/parser_factory.dart';
import 'analyze_rule_diagnostics.dart';
import 'analyze_rule_source.dart';
import 'rule_variable_store.dart';

/// AnalyzeRule 执行上下文。
///
/// 不可变（[variables] 的可变状态由 [RuleVariableStore] 封装，
/// context 本身不重新赋值）。
///
/// E4 协议：
/// - E4 通过 `context.source` 读取书源对象。
/// - E4 通过 `context.tag` 读取当前 tag。
/// - E4 通过 `context.variables.get(key)` / `variables.put(key, value)`
///   读写变量。
///
/// E4-fix（getTag Android 兼容性）：
/// - 新增 [ruleName] 字段，对应 Android `AnalyzeRule.ruleName`（setRuleName 设置）。
/// - [tag] 的 fallback 顺序对齐 Android `AnalyzeRule.getTag()`：
///   `source?.getTag() ?: ruleName`，不再回退到 bookSourceUrl。
/// - 详见 known_differences.md D109（已修复）。
class AnalyzeRuleContext {
  AnalyzeRuleContext({
    AnalyzeRuleSource? source,
    this._tag,
    this._baseUrl,
    this._page,
    Map<String, String>? initialVariables,
    required this._scriptEngine,
    ParserFactory? parserFactory,
    AnalyzeRuleDiagnosticSink? diagnostics,
    this._ruleName,
    this.networkClient,
    this.cookieStore,
    this.networkConcurrency = 32,
  }) : _source = source,
       _variables = RuleVariableStore(
         initial: initialVariables,
         source: source,
       ),
       _parserFactory = parserFactory ?? const ParserFactory(),
       _diagnostics = diagnostics ?? const NoopDiagnosticSink();

  final AnalyzeRuleSource? _source;
  final String? _tag;
  final String? _ruleName;
  final String? _baseUrl;
  final int? _page;
  final RuleVariableStore _variables;
  final ScriptEngine _scriptEngine;
  final ParserFactory _parserFactory;
  final AnalyzeRuleDiagnosticSink _diagnostics;

  final Dio? networkClient;
  final CookieStore? cookieStore;
  final int networkConcurrency;

  /// 书源对象（可能为 null，如本地书籍解析）。
  ///
  /// E4 getSource() 返回此对象。
  AnalyzeRuleSource? get source => _source;

  /// 规则名称（对应 Android `AnalyzeRule.ruleName`，由 setRuleName 设置）。
  ///
  /// 当 source 为 null 或 source.tag 为空时，tag 回退到此值。
  /// 仅在非空且非空白时生效（对齐 Android `setRuleName` 的 isNotBlank 检查）。
  String? get ruleName => _ruleName;

  /// 当前 tag。
  ///
  /// 优先级（对齐 Android `AnalyzeRule.getTag()`）：
  /// 1. 显式传入的 tag（context 构造参数）
  /// 2. source.getTag()（即 source.tag，默认 = bookSourceName）
  /// 3. ruleName（对应 Android `?: ruleName`）
  /// 4. null
  ///
  /// E4-fix：不再回退到 source.bookSourceUrl。
  /// E4 getTag() 返回此值。
  String? get tag {
    if (_tag != null && _tag.isNotEmpty) return _tag;
    final sourceTag = _source?.tag;
    if (sourceTag != null && sourceTag.isNotEmpty) return sourceTag;
    if (_ruleName != null && _ruleName.isNotEmpty) return _ruleName;
    return null;
  }

  /// 基础 URL（当前页面的 URL，用于相对 URL 拼接）。
  String? get baseUrl => _baseUrl;

  /// 当前页码（搜索/发现分页用，F1 不主动使用，保留扩展点）。
  int? get page => _page;

  /// 变量存取（local + initial + source.variableMap）。
  ///
  /// E4 / 规则 `@get:{key}` / `{{key}}` 通过此对象读写变量。
  RuleVariableStore get variables => _variables;

  /// ScriptEngine 实例（用于 `{{...}}` / `@js:` / `<js>...</js>` 执行）。
  ///
  /// F1 不直接依赖 FlutterJsScriptEngine，由调用方注入（通常经
  /// ScriptEngineFactory.create()）。
  ScriptEngine get scriptEngine => _scriptEngine;

  /// Parser 工厂（D7-D11 实现），用于 default/css/xpath/json/regex 分发。
  ParserFactory get parserFactory => _parserFactory;

  /// 诊断 sink（默认 no-op）。
  AnalyzeRuleDiagnosticSink get diagnostics => _diagnostics;
}

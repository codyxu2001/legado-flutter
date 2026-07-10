/// 规则解析模式枚举。
///
/// 对应原 Android `AnalyzeRule.kt` 的 `enum class Mode`（第 787 行）。
///
/// 其中 `js` / `webJs` 模式不走 [Parser]，由 AnalyzeRule（F1）
/// 委托 [ScriptEngine] 执行；仅 [defaultMode] / [xpath] / [json] / [regex]
/// 四种模式由 Parser 实现。
enum ParserMode {
  /// JSoup CSS 选择器模式（Kotlin `Mode.Default`）。
  ///
  /// 由 D8 JSoupParser 实现。
  defaultMode,

  /// XPath 模式。
  ///
  /// 由 D9 XPathParser 实现。
  xpath,

  /// JSONPath 模式。
  ///
  /// 由 D10 JsonPathParser 实现。
  json,

  /// 正则表达式模式。
  ///
  /// 由 D11 RegexParser 实现。
  regex,

  /// JavaScript 模式（非 Parser，由 ScriptEngine 处理）。
  js,

  /// WebView JavaScript 模式（非 Parser，由 ScriptEngine + WebView 处理）。
  webJs,
}

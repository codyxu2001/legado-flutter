import 'parser_mode.dart';

/// 规则解析异常。
///
/// 覆盖 parser 未实现、规则语法错误、内容类型不匹配等场景。
class ParserException implements Exception {
  const ParserException(
    this.message, {
    required this.mode,
    this.cause,
    this.stackTrace,
  });

  final String message;
  final ParserMode mode;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => 'ParserException(${mode.name}): $message';
}

/// 规则解析器抽象接口。
///
/// 纯 Dart 接口，不依赖任何平台（不 import package:flutter）。
/// 对应原 Android 的 `AnalyzeByJSoup` / `AnalyzeByXPath` /
/// `AnalyzeByJSonPath` / `AnalyzeByRegex` 四个解析器。
///
/// 覆盖 4 种解析模式：
/// - [ParserMode.defaultMode] — JSoup CSS 选择器
/// - [ParserMode.xpath] — XPath
/// - [ParserMode.json] — JSONPath
/// - [ParserMode.regex] — 正则表达式
///
/// `js` / `webJs` 模式不走 Parser，由 AnalyzeRule（F1）委托
/// ScriptEngine 执行。
///
/// 具体实现见后续 batch：
/// - D8: JSoupParser（defaultMode）
/// - D9: XPathParser
/// - D10: JsonPathParser
/// - D11: RegexParser
abstract class Parser {
  /// 解析规则，返回首个匹配字符串。
  ///
  /// 对应 Kotlin `getString(rule): String?`。
  /// 无匹配时返回 null。
  String? getString(String rule);

  /// 解析规则，返回所有匹配字符串列表。
  ///
  /// 对应 Kotlin `getStringList(rule): List<String>`。
  /// 无匹配时返回空列表。
  List<String> getStringList(String rule);

  /// 解析规则，返回元素列表。
  ///
  /// 元素类型由具体 parser 定义（如 JSoup 返回 Element、
  /// XPath 返回 JXNode、JsonPath 返回 Object）。
  /// 对应 Kotlin `getElements(rule): List<*>`。
  List<Object> getElements(String rule);
}

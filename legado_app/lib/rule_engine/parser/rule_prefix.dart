// 规则前缀常量与检测工具。
//
// 对应原 Android `AnalyzeRule.SourceRule.init` 的前缀识别逻辑
// （`AnalyzeRule.kt` 第 600-630 行）。
// 不 import package:flutter（模块边界：rule_engine 禁 Flutter）。

/// `@css:` 前缀（大小写不敏感），显式指定 JSoup CSS 选择器模式。
///
/// Kotlin: `ruleStr.startsWith("@CSS:", true)` → `Mode.Default`。
/// 注意：此前缀**不剥离**，规则保持原样传给 JSoup parser。
const String kPrefixCss = '@css:';

/// `@xpath:` 前缀（大小写不敏感），显式指定 XPath 模式。
///
/// Kotlin: `ruleStr.startsWith("@XPath:", true)` → `Mode.XPath`，
/// 剥离 7 字符前缀。
const String kPrefixXpath = '@xpath:';

/// `@json:` 前缀（大小写不敏感），显式指定 JSONPath 模式。
///
/// Kotlin: `ruleStr.startsWith("@Json:", true)` → `Mode.Json`，
/// 剥离 6 字符前缀。
const String kPrefixJson = '@json:';

/// `@@` 前缀，显式指定 Default（JSoup）模式并剥离前缀。
///
/// Kotlin: `ruleStr.startsWith("@@")` → `Mode.Default`，
/// 剥离 2 字符前缀。
const String kPrefixForceDefault = '@@';

/// JSONPath 自动检测前缀：`$.`
// 使用 raw string 避免 $ 插值。
const String kJsonPathPrefix1 = r'$.';

/// JSONPath 自动检测前缀：`$[`
const String kJsonPathPrefix2 = r'$[';

/// XPath 自动检测前缀：`/`
const String kXPathPrefix = '/';

/// `@css:` 前缀长度（不剥离）。
const int kPrefixCssLength = 5;

/// `@xpath:` 前缀长度（剥离）。
const int kPrefixXpathLength = 7;

/// `@json:` 前缀长度（剥离）。
const int kPrefixJsonLength = 6;

/// `@@` 前缀长度（剥离）。
const int kPrefixForceDefaultLength = 2;

/// 判断规则字符串是否以指定前缀开头（大小写不敏感）。
///
/// 对应 Kotlin `String.startsWith(prefix, ignoreCase = true)`。
bool startsWithIgnoreCase(String str, String prefix) {
  if (str.length < prefix.length) return false;
  return str.substring(0, prefix.length).toLowerCase() == prefix.toLowerCase();
}

/// 判断字符串内容是否为 JSON（基础检测）。
///
/// 对应 Kotlin `String.isJson()`（简化版）：首尾为 `{}` 或 `[]`。
/// 完整 JSON 语法校验由各 parser 自行处理。
bool isJsonContent(String content) {
  final String trimmed = content.trim();
  if (trimmed.isEmpty) return false;
  return (trimmed.startsWith('{') && trimmed.endsWith('}')) ||
      (trimmed.startsWith('[') && trimmed.endsWith(']'));
}

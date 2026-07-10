import 'parser.dart';
import 'parser_mode.dart';
import 'regex_parser.dart';
import 'rule_prefix.dart';

/// 规则分发结果。
///
/// 包含检测到的 [mode] 和剥离前缀后的 [rule]。
/// 对于 `@css:` 前缀，[rule] 保持原样（JSoup parser 自行处理）。
class RuleDispatch {
  const RuleDispatch({required this.mode, required this.rule});

  /// 检测到的解析模式。
  final ParserMode mode;

  /// 剥离前缀后的规则字符串（若前缀被去除）。
  ///
  /// - `@css:selector` → `@css:selector`（不剥离）
  /// - `@@selector` → `selector`
  /// - `@xpath:/html` → `/html`
  /// - `@json:$.title` → `$.title`
  /// - 其他 → 原样
  final String rule;

  @override
  String toString() => 'RuleDispatch(mode: ${mode.name}, rule: $rule)';
}

/// 规则解析器工厂：按规则前缀分发到对应 [Parser]。
///
/// 对应原 Android `AnalyzeRule.SourceRule.init` 的前缀识别逻辑
/// （`AnalyzeRule.kt` 第 600-630 行）。
///
/// 分发规则（优先级从上到下）：
/// 1. `@css:` / `@CSS:` → [ParserMode.defaultMode]，规则不剥离
/// 2. `@@` → [ParserMode.defaultMode]，剥离前缀
/// 3. `@xpath:` / `@XPath:` → [ParserMode.xpath]，剥离前缀
/// 4. `@json:` / `@Json:` → [ParserMode.json]，剥离前缀
/// 5. `$.` / `$[` 或内容为 JSON → [ParserMode.json]，规则不剥离
/// 6. `/` → [ParserMode.xpath]，规则不剥离
/// 7. 其他 → [ParserMode.defaultMode]，规则不剥离
///
/// 注意：`js` / `webJs` 模式由 AnalyzeRule（F1）在更高层判定，
/// 不经过此工厂分发。`{{...}}` eval 块触发的 Regex 模式
/// 也由 F1 处理，本工厂仅负责前缀分发。
class ParserFactory {
  const ParserFactory();

  /// 检测规则模式并返回分发结果。
  ///
  /// [ruleStr] 原始规则字符串。
  /// [isJsonContent] 内容是否为 JSON（对应 Kotlin `isJSON`，
  ///   由 AnalyzeRule.setContent 根据内容类型判定）。
  ///
  /// 返回 [RuleDispatch] 包含检测到的模式和剥离前缀后的规则。
  RuleDispatch dispatch(String ruleStr, {required bool isJsonContent}) {
    // 1. @css: → Default，不剥离
    if (startsWithIgnoreCase(ruleStr, kPrefixCss)) {
      return RuleDispatch(mode: ParserMode.defaultMode, rule: ruleStr);
    }

    // 2. @@ → Default，剥离 2 字符
    if (ruleStr.startsWith(kPrefixForceDefault)) {
      return RuleDispatch(
        mode: ParserMode.defaultMode,
        rule: ruleStr.substring(kPrefixForceDefaultLength),
      );
    }

    // 3. @xpath: → XPath，剥离 7 字符
    if (startsWithIgnoreCase(ruleStr, kPrefixXpath)) {
      return RuleDispatch(
        mode: ParserMode.xpath,
        rule: ruleStr.substring(kPrefixXpathLength),
      );
    }

    // 4. @json: → Json，剥离 6 字符
    if (startsWithIgnoreCase(ruleStr, kPrefixJson)) {
      return RuleDispatch(
        mode: ParserMode.json,
        rule: ruleStr.substring(kPrefixJsonLength),
      );
    }

    // 5. $. / $[ 或内容为 JSON → Json，不剥离
    if (ruleStr.startsWith(kJsonPathPrefix1) ||
        ruleStr.startsWith(kJsonPathPrefix2) ||
        isJsonContent) {
      return RuleDispatch(mode: ParserMode.json, rule: ruleStr);
    }

    // 6. / → XPath，不剥离
    if (ruleStr.startsWith(kXPathPrefix)) {
      return RuleDispatch(mode: ParserMode.xpath, rule: ruleStr);
    }

    // 7. 其他 → Default，不剥离
    return RuleDispatch(mode: ParserMode.defaultMode, rule: ruleStr);
  }

  /// 根据模式创建 [Parser] 实例。
  ///
  /// [mode] 解析模式（仅接受 4 种 parser 模式）。
  /// [content] 待解析内容（HTML/JSON/文本等，类型由具体 parser 定义）。
  ///
  /// 已实现：
  /// - D11: RegexParser（regex）
  ///
  /// 待实现：
  /// - D8: JSoupParser（defaultMode）
  /// - D9: XPathParser
  /// - D10: JsonPathParser
  ///
  /// `js` / `webJs` 模式不走 Parser，调用时抛 [ParserException]。
  Parser parserFor(ParserMode mode, Object content) {
    switch (mode) {
      case ParserMode.defaultMode:
        throw ParserException('JSoupParser 未实现，见 D8 batch', mode: mode);
      case ParserMode.xpath:
        throw ParserException('XPathParser 未实现，见 D9 batch', mode: mode);
      case ParserMode.json:
        throw ParserException('JsonPathParser 未实现，见 D10 batch', mode: mode);
      case ParserMode.regex:
        return RegexParser(content);
      case ParserMode.js:
        throw ParserException(
          'js 模式不走 Parser，应由 AnalyzeRule 委托 ScriptEngine 执行',
          mode: mode,
        );
      case ParserMode.webJs:
        throw ParserException(
          'webJs 模式不走 Parser，应由 AnalyzeRule 委托 ScriptEngine 执行',
          mode: mode,
        );
    }
  }
}

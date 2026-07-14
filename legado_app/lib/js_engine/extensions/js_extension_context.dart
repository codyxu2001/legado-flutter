// JsExtensionContext：JsExtensions 调用所需的运行时上下文。
//
// E4 范围：
// - 提供 source / tag / baseUrl / variables 给 getSource/getTag/toURL/toNumChapter
// - 不复制 AnalyzeRuleContext，而是依赖其公开协议
// - 不同 AnalyzeRule 实例、并发调用之间不共享可变状态
//
// 与 F1 AnalyzeRuleContext 的关系：
// - AnalyzeRuleContext 是 rule_engine 模块的上下文
// - JsExtensionContext 是 js_engine 模块的适配视图
// - 通过 [fromAnalyzeRuleContext] 适配，避免 js_engine 反向依赖 rule_engine 内部
//   之外的私有字段
//
// 注意：js_engine 模块边界允许依赖 rule_engine 的公开 API（analyze_rule_context.dart
// 是公开 barrel），但不允许依赖 analyzer/impl 私有辅助。
//
// E4-fix（getTag Android 兼容性）：
// - 新增 [ruleName] 字段，对应 Android `AnalyzeRule.ruleName`。
// - [tag] 的 fallback 顺序对齐 Android `AnalyzeRule.getTag()`：
//   `source?.getTag() ?: ruleName`，不再回退到 bookSourceUrl。
// - 详见 known_differences.md D109（已修复）。

import '../../rule_engine/analyzer/analyze_rule_context.dart';
import '../../rule_engine/analyzer/analyze_rule_source.dart';

/// JsExtensions 调用所需的运行时上下文。
///
/// 不可变。E4 的 4 个方法通过此上下文读取 source/tag/baseUrl/variables。
/// E5 的网络方法通过此上下文读取 enabledCookieJar 控制 cookie 行为。
class JsExtensionContext {
  JsExtensionContext({
    this.source,
    String? tag,
    this.baseUrl,
    Map<String, String>? variables,
    this.ruleName,
    this.enabledCookieJar = false,
  }) : _explicitTag = tag,
       variables = variables ?? const <String, String>{};

  /// 从 AnalyzeRuleContext 适配构造。
  ///
  /// 使用 AnalyzeRuleContext 的公开 getter：
  /// - context.source → JsExtensionContext.source
  /// - context.ruleName → JsExtensionContext.ruleName
  /// - context.tag → JsExtensionContext._explicitTag（已是 fallback 后的最终值）
  /// - context.baseUrl → JsExtensionContext.baseUrl
  /// - context.variables.snapshot() → JsExtensionContext.variables
  ///
  /// 注意：传入的是 `context.tag`（已经过 AnalyzeRuleContext.tag fallback），
  /// 此处作为 _explicitTag 直接使用，不再二次 fallback。
  factory JsExtensionContext.fromAnalyzeRuleContext(
    AnalyzeRuleContext context,
  ) {
    return JsExtensionContext(
      source: context.source,
      tag: context.tag,
      baseUrl: context.baseUrl,
      variables: context.variables.snapshot(),
      ruleName: context.ruleName,
      enabledCookieJar: context.source?.enabledCookieJar ?? false,
    );
  }

  /// 书源对象（可能为 null，如本地书籍解析）。
  ///
  /// 对应 Android `AnalyzeRule.getSource()` 返回的 `BaseSource?`。
  final AnalyzeRuleSource? source;

  /// 规则名称（对应 Android `AnalyzeRule.ruleName`，由 setRuleName 设置）。
  ///
  /// 当 source 为 null 或 source.tag 为空时，tag 回退到此值。
  final String? ruleName;

  final String? _explicitTag;

  /// 当前 tag。
  ///
  /// 优先级（对齐 Android `AnalyzeRule.getTag()`）：
  /// 1. 显式传入的 tag（context 构造参数）
  /// 2. source.getTag()（即 source.tag，默认 = bookSourceName）
  /// 3. ruleName（对应 Android `?: ruleName`）
  /// 4. null
  ///
  /// E4-fix：不再回退到 source.bookSourceUrl。
  String? get tag {
    final explicit = _explicitTag;
    if (explicit != null && explicit.isNotEmpty) return explicit;
    final sourceTag = source?.tag;
    if (sourceTag != null && sourceTag.isNotEmpty) return sourceTag;
    final name = ruleName;
    if (name != null && name.isNotEmpty) return name;
    return null;
  }

  /// 基础 URL（当前页面的 URL，用于相对 URL 拼接）。
  final String? baseUrl;

  /// 变量快照（只读视图）。
  ///
  /// 对应 Android `AnalyzeRule.getVariableMap()` 返回的快照。
  /// 此处的快照在构造时一次性拷贝，不影响 AnalyzeRule 的内部变量存储。
  final Map<String, String> variables;

  /// 是否启用 cookie jar（对齐 Android `source.enabledCookieJar`）。
  ///
  /// E5: 控制 get/post/head 是否注入 cookie。
  /// 当为 true 时，请求头添加 `CookieJar: 1` 标记，
  /// CookieInterceptor 自动注入/保存 cookie。
  final bool enabledCookieJar;
}

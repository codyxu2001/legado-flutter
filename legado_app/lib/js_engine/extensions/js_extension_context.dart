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

import '../../rule_engine/analyzer/analyze_rule_context.dart';
import '../../rule_engine/analyzer/analyze_rule_source.dart';

/// JsExtensions 调用所需的运行时上下文。
///
/// 不可变。E4 的 4 个方法通过此上下文读取 source/tag/baseUrl/variables。
class JsExtensionContext {
  JsExtensionContext({
    this.source,
    String? tag,
    this.baseUrl,
    Map<String, String>? variables,
  }) : _explicitTag = tag,
       variables = variables ?? const <String, String>{};

  /// 从 AnalyzeRuleContext 适配构造。
  ///
  /// 使用 AnalyzeRuleContext 的公开 getter：
  /// - context.source → JsExtensionContext.source
  /// - context.tag → JsExtensionContext.tag（含 source.tag fallback）
  /// - context.baseUrl → JsExtensionContext.baseUrl
  /// - context.variables.snapshot() → JsExtensionContext.variables
  factory JsExtensionContext.fromAnalyzeRuleContext(
    AnalyzeRuleContext context,
  ) {
    return JsExtensionContext(
      source: context.source,
      tag: context.tag,
      baseUrl: context.baseUrl,
      variables: context.variables.snapshot(),
    );
  }

  /// 书源对象（可能为 null，如本地书籍解析）。
  ///
  /// 对应 Android `AnalyzeRule.getSource()` 返回的 `BaseSource?`。
  final AnalyzeRuleSource? source;

  final String? _explicitTag;

  /// 当前 tag。
  ///
  /// 优先级（对齐 AnalyzeRuleContext.tag）：
  /// 显式 tag > source.tag > source.bookSourceUrl > null
  String? get tag {
    if (_explicitTag != null && _explicitTag.isNotEmpty) return _explicitTag;
    final sourceTag = source?.tag;
    if (sourceTag != null && sourceTag.isNotEmpty) return sourceTag;
    final url = source?.bookSourceUrl;
    if (url != null && url.isNotEmpty) return url;
    return null;
  }

  /// 基础 URL（当前页面的 URL，用于相对 URL 拼接）。
  final String? baseUrl;

  /// 变量快照（只读视图）。
  ///
  /// 对应 Android `AnalyzeRule.getVariableMap()` 返回的快照。
  /// 此处的快照在构造时一次性拷贝，不影响 AnalyzeRule 的内部变量存储。
  final Map<String, String> variables;
}

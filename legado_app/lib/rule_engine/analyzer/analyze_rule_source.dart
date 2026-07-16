// AnalyzeRule 上下文中的书源抽象。
//
// 对应原 Android `data/entities/BaseSource.kt` 接口（最小子集）。
//
// F1 不依赖 domain 层（domain 当前为空骨架），也不依赖 drift 生成的
// BookSource 实体（rule_engine 模块边界禁止直接依赖 data/database）。
// 因此在 rule_engine 内定义最小抽象，供 AnalyzeRuleContext 持有。
//
// E4 实现 JsExtensions.getSource/getTag 时，可通过 context.source 读取。
// 后续 batch 可在 domain 层定义完整的 BaseSource 抽象并替换此处定义。
//
// E4-fix（getTag Android 兼容性）：
// - 增加 [bookSourceName] 字段，对应 Android `BookSource.bookSourceName`
//   或 `RssSource.sourceName`。
// - [tag] 现在明确表示 Android `BaseSource.getTag()` 的返回值，
//   即书源名称（bookSourceName / sourceName），而不是 bookSourceUrl。
// - AnalyzeRuleContext.tag 的 fallback 顺序对齐 Android AnalyzeRule.getTag()：
//   `source?.getTag() ?: ruleName`，不再回退到 bookSourceUrl。
// - 详见 known_differences.md D109（已修复）。

/// AnalyzeRule 上下文所需的最小书源抽象。
///
/// 仅暴露 F1/E4 主链路需要的字段：
/// - [bookSourceUrl]：书源 URL（对应 Android `BaseSource.getBookSourceUrl`）。
/// - [bookSourceName]：书源名称（对应 Android `BookSource.bookSourceName`
///   或 `RssSource.sourceName`）。
/// - [tag]：书源 tag（对应 Android `BaseSource.getTag()`，默认返回 bookSourceName）。
/// - [key]：书源 key（对应 Android `BaseSource.getKey`，通常等于 bookSourceUrl）。
/// - [variableMap]：可选的源级变量映射（对应 Android `source.getVariableMap`）。
///
/// F1 不读取/写入 variableMap；仅作为 E4+ 的扩展点保留。
abstract class AnalyzeRuleSource {
  /// 书源 URL（如 `https://www.example.com`）。
  String? get bookSourceUrl;

  /// 书源名称（如 "示例书源"）。
  ///
  /// 对应 Android `BookSource.bookSourceName` 或 `RssSource.sourceName`。
  /// E4-fix 新增：getSource 快照包含此字段；getTag 默认使用此值。
  String? get bookSourceName;

  /// 书源 tag（规则 `source.getTag()` 的返回值）。
  ///
  /// Android 中 `BaseSource.getTag()` 默认返回书源名称：
  /// - `BookSource.getTag()` → `bookSourceName`
  /// - `RssSource.getTag()` → `sourceName`
  ///
  /// 因此 [tag] 在 Flutter 中默认应等于 [bookSourceName]。
  /// 仅在书源实现需要覆盖时才返回不同值。
  ///
  /// AnalyzeRuleContext.tag 的 fallback 顺序对齐 Android AnalyzeRule.getTag()：
  /// `source?.getTag() ?: ruleName`，不再回退到 bookSourceUrl。
  String? get tag;

  /// 书源 key（用于 cookie/cache 作用域，F1 不使用，保留扩展点）。
  String? get key;

  /// 源级变量映射（F1 不使用，保留扩展点）。
  ///
  /// 返回 null 或空 Map 表示无源级变量。
  Map<String, String>? get variableMap;

  bool get enabledCookieJar => false;

  String? get concurrentRate => null;

  Map<String, String>? get headerMap => null;
}

/// 简单的不可变 [AnalyzeRuleSource] 实现，用于测试和默认场景。
class SimpleAnalyzeRuleSource implements AnalyzeRuleSource {
  const SimpleAnalyzeRuleSource({
    this.bookSourceUrl,
    this.bookSourceName,
    this._tag,
    this.key,
    this.variableMap,
    this.enabledCookieJar = false,
    this.concurrentRate,
    this.headerMap,
  });

  @override
  final String? bookSourceUrl;

  @override
  final String? bookSourceName;

  final String? _tag;

  @override
  String? get tag {
    // 对齐 Android BaseSource.getTag()：
    // BookSource.getTag() 返回 bookSourceName
    // 仅当显式传入 _tag 时才覆盖（用于测试或特殊场景）
    if (_tag != null) return _tag;
    return bookSourceName;
  }

  @override
  final String? key;

  @override
  final Map<String, String>? variableMap;

  @override
  final bool enabledCookieJar;

  @override
  final String? concurrentRate;

  @override
  final Map<String, String>? headerMap;
}

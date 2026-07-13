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

/// AnalyzeRule 上下文所需的最小书源抽象。
///
/// 仅暴露 F1/E4 主链路需要的字段：
/// - [bookSourceUrl]：书源 URL（对应 Android `BaseSource.getBookSourceUrl`）。
/// - [tag]：书源 tag（对应 Android `BaseSource.getTag`，规则中 `source.getTag()`）。
/// - [key]：书源 key（对应 Android `BaseSource.getKey`，通常等于 bookSourceUrl）。
/// - [variableMap]：可选的源级变量映射（对应 Android `source.getVariableMap`）。
///
/// F1 不读取/写入 variableMap；仅作为 E4+ 的扩展点保留。
abstract class AnalyzeRuleSource {
  /// 书源 URL（如 `https://www.example.com`）。
  String? get bookSourceUrl;

  /// 书源 tag（规则 `source.getTag()` 的返回值）。
  ///
  /// Android 中 tag 默认等于 bookSourceUrl，但可被 ruleName 覆盖。
  /// F1 AnalyzeRuleContext.tag 优先使用 context 显式传入的 tag，
  /// 否则回退到 source.tag，再回退到 source.bookSourceUrl。
  String? get tag;

  /// 书源 key（用于 cookie/cache 作用域，F1 不使用，保留扩展点）。
  String? get key;

  /// 源级变量映射（F1 不使用，保留扩展点）。
  ///
  /// 返回 null 或空 Map 表示无源级变量。
  Map<String, String>? get variableMap;
}

/// 简单的不可变 [AnalyzeRuleSource] 实现，用于测试和默认场景。
class SimpleAnalyzeRuleSource implements AnalyzeRuleSource {
  const SimpleAnalyzeRuleSource({
    this.bookSourceUrl,
    this.tag,
    this.key,
    this.variableMap,
  });

  @override
  final String? bookSourceUrl;

  @override
  final String? tag;

  @override
  final String? key;

  @override
  final Map<String, String>? variableMap;
}

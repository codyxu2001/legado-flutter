// AnalyzeRule 错误模型。
//
// 对应原 Android `AnalyzeRule.kt` 中各处 throw NoStackTraceException/error
// 的归一化封装。F1 不把底层 ParserException / ScriptEngineException 裸抛。
//
// 范围 v2：仅文本阅读链路；不实现 WebView/网络/cookie 相关错误。

/// AnalyzeRule 错误码。
///
/// 对齐 F1 设计要求：
/// - invalidRule：规则本身非法（空、语法错）
/// - unsupportedRule：F1 不支持的规则（WebJs / 需要 WebView）
/// - parserError：底层 parser 抛异常
/// - scriptError：ScriptEngine 执行抛异常
/// - missingContext：缺少 source/content/baseUrl 等上下文
/// - runtimeUnavailable：ScriptEngine runtime 不可用
enum AnalyzeRuleErrorCode {
  invalidRule,
  unsupportedRule,
  parserError,
  scriptError,
  missingContext,
  runtimeUnavailable,
  unknown,
}

/// 规则执行阶段。
///
/// 用于诊断：错误发生在哪个阶段。
enum AnalyzeRuleStage {
  splitRule,
  preprocess,
  dispatch,
  parserEval,
  scriptEval,
  variableSubstitution,
  resultNormalize,
}

/// AnalyzeRule 异常。
///
/// 所有 F1 主链路抛出的异常都归一化为本类型；
/// 底层 ParserException / ScriptEngineException 通过 [cause] 携带。
class AnalyzeRuleException implements Exception {
  const AnalyzeRuleException(
    this.message, {
    this.code = AnalyzeRuleErrorCode.unknown,
    this.stage,
    this.mode,
    this.rule,
    this.cause,
    this.stackTrace,
  });

  final String message;
  final AnalyzeRuleErrorCode code;
  final AnalyzeRuleStage? stage;
  final String? mode;
  final String? rule;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() {
    final parts = <String>['AnalyzeRuleException(${code.name})'];
    if (stage != null) parts.add('stage=${stage!.name}');
    if (mode != null) parts.add('mode=$mode');
    parts.add(':: $message');
    if (rule != null) {
      // 仅保留规则前 60 字符，避免日志泄漏正文。
      final r = rule!.length > 60 ? '${rule!.substring(0, 60)}...' : rule!;
      parts.add('rule=$r');
    }
    return parts.join(' ');
  }
}

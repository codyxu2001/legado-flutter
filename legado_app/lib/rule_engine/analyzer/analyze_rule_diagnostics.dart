// AnalyzeRule 诊断信息。
//
// 对应原 Android `Debug.log` + `AnalyzeRule.log` 的诊断输出。
//
// F1 范围：
// - 收集规则执行过程中的诊断信息（阶段、规则、警告）。
// - 不收集敏感数据（cookie/正文/完整 header）。
// - 可选 sink，默认 no-op。

import 'analyze_rule_exception.dart';

/// 单条诊断记录。
class AnalyzeRuleDiagnostic {
  const AnalyzeRuleDiagnostic({
    required this.stage,
    required this.level,
    required this.message,
    this.rule,
    this.mode,
  });

  final AnalyzeRuleStage stage;
  final AnalyzeRuleDiagnosticLevel level;
  final String message;
  final String? rule;
  final String? mode;

  @override
  String toString() {
    final parts = <String>['[${level.name}] stage=${stage.name}'];
    if (mode != null) parts.add('mode=$mode');
    parts.add(':: $message');
    if (rule != null) {
      final r = rule!.length > 60 ? '${rule!.substring(0, 60)}...' : rule!;
      parts.add('rule=$r');
    }
    return parts.join(' ');
  }
}

/// 诊断级别。
enum AnalyzeRuleDiagnosticLevel { info, warning, error }

/// 诊断 sink 接口。
///
/// 实现方可以是 PrintLogger / DebugStream / 内存收集器。
/// F1 默认使用 [NoopDiagnosticSink]。
abstract class AnalyzeRuleDiagnosticSink {
  void log(AnalyzeRuleDiagnostic diagnostic);
}

/// 默认 no-op sink。
class NoopDiagnosticSink implements AnalyzeRuleDiagnosticSink {
  const NoopDiagnosticSink();
  @override
  void log(AnalyzeRuleDiagnostic diagnostic) {}
}

/// 内存收集 sink（测试用）。
class MemoryDiagnosticSink implements AnalyzeRuleDiagnosticSink {
  final List<AnalyzeRuleDiagnostic> records = [];

  @override
  void log(AnalyzeRuleDiagnostic diagnostic) {
    records.add(diagnostic);
  }

  void clear() => records.clear();
}

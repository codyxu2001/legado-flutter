// AnalyzeRule 变量存取。
//
// 对应原 Android `AnalyzeRule.put/get` + `RuleDataInterface.putVariable/getVariable`
// + `BaseSource.put/get` 的变量存取模型。
//
// F1 范围：仅实现 instance-scoped 变量存取，不使用全局单例。
//
// 变量分层（从高优先级到低优先级）：
//   1. local：当前 AnalyzeRule 实例的局部变量（规则执行中 put 写入）
//   2. initial：context 初始变量（构造时传入，只读）
//   3. source：source.variableMap（只读，F1 不使用）
//
// 特殊键名（对齐 Android `AnalyzeRule.get`）：
//   - `bookName`：Android 中返回 book.name；F1 不持有 book，返回空字符串
//   - `title`：Android 中返回 chapter.title；F1 不持有 chapter，返回空字符串
//
// F1 明确不实现：
//   - chapter 变量（需 BookChapter，F1 不持有）
//   - book 变量（需 BaseBook，F1 不持有）
//   - ruleData 变量（需 RuleDataInterface，F1 不持有）
//   - 源级 put（source.put，需 BaseSource 可变接口）

import 'analyze_rule_source.dart';

/// AnalyzeRule 变量存取模型。
///
/// 一个 [AnalyzeRule] 实例持有一个 [RuleVariableStore]；
/// 不同实例之间的变量互不泄漏。
class RuleVariableStore {
  RuleVariableStore({Map<String, String>? initial, this._source})
    : _local = <String, String>{},
      _initial = Map<String, String>.unmodifiable(initial ?? const {});

  final Map<String, String> _local;
  final Map<String, String> _initial;
  final AnalyzeRuleSource? _source;

  /// 写入局部变量（对齐 Android `put(key, value)`）。
  ///
  /// 返回 [value] 以便链式调用（对齐 Android `put` 返回值）。
  String put(String key, String value) {
    _local[key] = value;
    return value;
  }

  /// 读取变量（对齐 Android `get(key)`）。
  ///
  /// 优先级：local > initial > source.variableMap > 特殊键 > 空字符串。
  String get(String key) {
    // 特殊键（F1 不持有 book/chapter，返回空字符串）
    if (key == 'bookName' || key == 'title') {
      // F1 不持有 Book/BookChapter，无法返回 name/title。
      // 优先从 local/initial 读取（规则可能已 put 覆盖）。
      final local = _local[key];
      if (local != null && local.isNotEmpty) return local;
      final initial = _initial[key];
      if (initial != null && initial.isNotEmpty) return initial;
      return '';
    }
    final local = _local[key];
    if (local != null && local.isNotEmpty) return local;
    final initial = _initial[key];
    if (initial != null && initial.isNotEmpty) return initial;
    final sourceVar = _source?.variableMap?[key];
    if (sourceVar != null && sourceVar.isNotEmpty) return sourceVar;
    return '';
  }

  /// 使用调用级局部变量读取，优先级与 [get] 保持一致。
  String getWithLocal(String key, Map<String, String> local) {
    final localValue = local[key];
    if (localValue != null && localValue.isNotEmpty) return localValue;
    final initialValue = _initial[key];
    if (initialValue != null && initialValue.isNotEmpty) return initialValue;
    if (key == 'bookName' || key == 'title') return '';
    final sourceValue = _source?.variableMap?[key];
    if (sourceValue != null && sourceValue.isNotEmpty) return sourceValue;
    return '';
  }

  Map<String, String> snapshotWithLocal(Map<String, String> local) {
    return <String, String>{..._initial, ...local};
  }

  void commitLocalUpdates(Map<String, String> local, Set<String> keys) {
    for (final key in keys) {
      final value = local[key];
      if (value != null) _local[key] = value;
    }
  }

  /// 读取所有局部变量（测试/诊断用）。
  Map<String, String> get localSnapshot =>
      Map<String, String>.unmodifiable(_local);

  /// 读取所有初始变量（测试/诊断用）。
  Map<String, String> get initialSnapshot => _initial;

  /// 当前局部变量数量（测试用）。
  int get localCount => _local.length;

  /// 合并快照（local 覆盖 initial），用于 JS bindings 注入。
  ///
  /// 返回新的可变 Map，调用方可安全修改。
  Map<String, String> snapshot() {
    final result = Map<String, String>.from(_initial);
    result.addAll(_local);
    return result;
  }
}

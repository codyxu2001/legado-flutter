// JsonPath 解析器。
//
// 对应原 Android `model/analyzeRule/AnalyzeByJSonPath.kt`。
// 基于 D7 [Parser] 抽象实现，使用 `json_path` 纯 Dart 包。
//
// 支持：
// - 标准 JsonPath 语法（$.xxx、$..xxx、$[n]、[?(@.filter)]）
// - `&&`（拼接）、`||`（取首）、`%%`（交错）规则组合
// - `{$.rule}` 内嵌规则替换
//
// 不实现：JSoup/CSS、XPath、Regex、JS 执行、WebView、网络请求。

import 'dart:convert';

import 'package:json_path/json_path.dart';

import 'parser.dart';

/// 规则组合操作符。
const String kOpAnd = '&&';

/// 规则组合操作符。
const String kOpOr = '||';

/// 规则组合操作符（交错/zip）。
const String kOpZip = '%%';

/// 内嵌规则起始标记 `{$.`。
// ignore: prefer_single_quotes
const String kNestedRuleMarker = r'{$.';

/// 规则分割结果。
class RuleSplitResult {
  const RuleSplitResult(this.rules, this.operator);

  /// 分割后的规则列表。
  final List<String> rules;

  /// 使用的分割操作符（`&&`/`||`/`%%`），单条规则时为空字符串。
  final String operator;

  /// 是否为单条规则（无分割）。
  bool get isSingle => operator.isEmpty;
}

/// JsonPath 解析器。
///
/// 对应原 Android `AnalyzeByJSonPath`。
/// 接受 JSON 字符串或已解析的 JSON 对象（Map/List/基本类型）。
class JsonPathParser implements Parser {
  /// 创建解析器实例。
  ///
  /// [content] 可以是：
  /// - JSON 字符串（会自动 `jsonDecode`）
  /// - 已解析的 Map / List / String / num / bool / null
  JsonPathParser(Object content) : _data = _normalizeContent(content);

  final Object? _data;

  /// 将输入内容标准化为 JSON 对象。
  static Object? _normalizeContent(Object content) {
    if (content is String) {
      final String trimmed = content.trim();
      if (trimmed.isEmpty) return null;
      try {
        return jsonDecode(trimmed);
      } catch (_) {
        // 非合法 JSON，保留原始字符串
        return content;
      }
    }
    return content;
  }

  @override
  String? getString(String rule) {
    if (rule.isEmpty) return null;

    final RuleSplitResult split = _splitRule(rule, <String>[kOpAnd, kOpOr]);
    if (split.isSingle) {
      return _evalSingleGetString(rule);
    }

    // 多规则组合
    final List<String> results = <String>[];
    for (final String r in split.rules) {
      final String? val = _evalSingleGetString(r);
      if (val != null && val.isNotEmpty) {
        results.add(val);
        if (split.operator == kOpOr) break;
      }
    }
    return results.isEmpty ? null : results.join('\n');
  }

  @override
  List<String> getStringList(String rule) {
    if (rule.isEmpty) return <String>[];

    final RuleSplitResult split = _splitRule(rule, <String>[
      kOpAnd,
      kOpOr,
      kOpZip,
    ]);
    if (split.isSingle) {
      return _evalSingleGetStringList(rule);
    }

    // 多规则组合
    final List<List<String>> results = <List<String>>[];
    for (final String r in split.rules) {
      final List<String> val = _evalSingleGetStringList(r);
      if (val.isNotEmpty) {
        results.add(val);
        if (split.operator == kOpOr) break;
      }
    }
    if (results.isEmpty) return <String>[];

    if (split.operator == kOpZip) {
      return _interleave<String>(results);
    }
    // && 或 || : 拼接
    return results.expand((List<String> l) => l).toList();
  }

  @override
  List<Object> getElements(String rule) {
    if (rule.isEmpty) return <Object>[];

    final RuleSplitResult split = _splitRule(rule, <String>[
      kOpAnd,
      kOpOr,
      kOpZip,
    ]);
    if (split.isSingle) {
      return _evalSingleGetElements(rule);
    }

    // 多规则组合
    final List<List<Object>> results = <List<Object>>[];
    for (final String r in split.rules) {
      final List<Object> val = _evalSingleGetElements(r);
      if (val.isNotEmpty) {
        results.add(val);
        if (split.operator == kOpOr) break;
      }
    }
    if (results.isEmpty) return <Object>[];

    if (split.operator == kOpZip) {
      return _interleave<Object>(results);
    }
    return results.expand((List<Object> l) => l).toList();
  }

  // ---- 单条规则求值 ----

  /// 单条规则 getString：先尝试 `{$.rule}` 内嵌替换，再直接 JsonPath 读取。
  String? _evalSingleGetString(String rule) {
    // 1. 尝试内嵌规则替换
    final String substituted = _substituteNestedRules(
      rule,
      (String r) => getString(r),
    );
    if (substituted.isNotEmpty) {
      return substituted;
    }
    // 2. 直接 JsonPath 读取
    final List<Object?> values = _readJsonPath(rule);
    if (values.isEmpty) return null;
    return values.map((Object? v) => _toString(v)).join('\n');
  }

  /// 单条规则 getStringList。
  List<String> _evalSingleGetStringList(String rule) {
    // 1. 尝试内嵌规则替换
    final String substituted = _substituteNestedRules(
      rule,
      (String r) => getString(r),
    );
    if (substituted.isNotEmpty) {
      return <String>[substituted];
    }
    // 2. 直接 JsonPath 读取
    final List<Object?> values = _readJsonPath(rule);
    return values.map((Object? v) => _toString(v)).toList();
  }

  /// 单条规则 getElements：直接 JsonPath 读取原始对象。
  List<Object> _evalSingleGetElements(String rule) {
    final List<Object?> values = _readJsonPath(rule);
    return values.whereType<Object>().toList();
  }

  // ---- JsonPath 读取 ----

  /// 执行 JsonPath 查询，返回所有匹配值。
  List<Object?> _readJsonPath(String rule) {
    if (_data == null) return <Object?>[];
    try {
      final JsonPath path = JsonPath(rule);
      return path.readValues(_data).toList();
    } catch (_) {
      // 解析失败或读取异常，返回空
      return <Object?>[];
    }
  }

  // ---- 内嵌规则替换 ----

  /// 替换 `{$.rule}` 形式的内嵌规则。
  ///
  /// 对应原 Android `RuleAnalyzer.innerRule("{$.") { getString(it) }`。
  /// 使用 code-balanced 匹配（尊重 `[]` 嵌套和引号）。
  /// 无内嵌规则时返回空字符串。
  String _substituteNestedRules(
    String rule,
    String? Function(String) evaluator,
  ) {
    final StringBuffer buf = StringBuffer();
    int start = 0;
    int i = 0;
    bool found = false;

    while (i < rule.length) {
      // 查找 {$. 标记
      if (i + kNestedRuleMarker.length <= rule.length &&
          rule.substring(i, i + kNestedRuleMarker.length) ==
              kNestedRuleMarker) {
        // 尝试 code-balanced 匹配 { ... }
        final int? closePos = _chompCodeBalanced(rule, i);
        if (closePos != null) {
          // closePos 是闭合 } 的后一位
          // 内嵌规则：从 { 后到 } 前，包含 $. 前缀
          final String innerRule = rule.substring(i + 1, closePos - 1);
          final String? innerResult = evaluator(innerRule);
          if (innerResult != null && innerResult.isNotEmpty) {
            buf.write(rule.substring(start, i));
            buf.write(innerResult);
            start = closePos;
            i = closePos;
            found = true;
            continue;
          }
        }
        // 不平衡或结果为空：跳过标记
        i += kNestedRuleMarker.length;
        continue;
      }
      i++;
    }

    if (!found) return '';
    buf.write(rule.substring(start));
    return buf.toString();
  }

  /// 从 [startPos] 开始匹配 code-balanced `{ ... }`。
  ///
  /// 对应原 Android `chompCodeBalanced`。
  /// 尊重 `[]` 嵌套和引号内的 `{`/`}`。
  /// 返回闭合 `}` 的后一位，不平衡时返回 null。
  static int? _chompCodeBalanced(String queue, int startPos) {
    int pos = startPos;
    int bracketDepth = 0; // [] 嵌套
    int braceDepth = 0; // {} 嵌套
    bool inSingleQuote = false;
    bool inDoubleQuote = false;

    while (pos < queue.length) {
      final String c = queue[pos];
      pos++;

      if (c == r'\') {
        // 转义字符，跳过下一个
        pos++;
        continue;
      }

      if (c == "'" && !inDoubleQuote) {
        inSingleQuote = !inSingleQuote;
        continue;
      }
      if (c == '"' && !inSingleQuote) {
        inDoubleQuote = !inDoubleQuote;
        continue;
      }
      if (inSingleQuote || inDoubleQuote) continue;

      if (c == '[') {
        bracketDepth++;
      } else if (c == ']') {
        bracketDepth--;
      } else if (bracketDepth == 0) {
        if (c == '{') {
          braceDepth++;
        } else if (c == '}') {
          braceDepth--;
        }
      }

      if (bracketDepth == 0 && braceDepth == 0) {
        return pos; // 闭合 } 的后一位
      }
    }

    return null; // 不平衡
  }

  // ---- 规则分割 ----

  /// 按操作符分割规则，尊重 `[]`/`()` 嵌套和引号。
  ///
  /// 对应原 Android `RuleAnalyzer.splitRule`。
  /// 找到第一个操作符后，用该操作符分割整条规则。
  /// 无操作符时返回单条规则。
  static RuleSplitResult _splitRule(String rule, List<String> operators) {
    // 第一遍：找到第一个操作符（在顶层，非嵌套/引号内）
    final _OperatorMatch? first = _findFirstOperator(rule, operators);
    if (first == null) {
      return RuleSplitResult(<String>[rule], '');
    }

    // 第二遍：用找到的操作符分割
    final List<String> rules = _splitByOperator(rule, first.operator);
    return RuleSplitResult(rules, first.operator);
  }

  /// 在顶层（非 `[]`/`()`/引号内）查找第一个匹配的操作符。
  static _OperatorMatch? _findFirstOperator(
    String rule,
    List<String> operators,
  ) {
    int i = 0;
    int bracketDepth = 0;
    int parenDepth = 0;
    bool inSingleQuote = false;
    bool inDoubleQuote = false;

    while (i < rule.length) {
      final String c = rule[i];

      // 引号处理
      if (c == "'" && !inDoubleQuote) {
        inSingleQuote = !inSingleQuote;
        i++;
        continue;
      }
      if (c == '"' && !inSingleQuote) {
        inDoubleQuote = !inDoubleQuote;
        i++;
        continue;
      }
      if (inSingleQuote || inDoubleQuote) {
        i++;
        continue;
      }

      // 转义
      if (c == r'\') {
        i += 2;
        continue;
      }

      // 嵌套深度
      if (c == '[') {
        bracketDepth++;
        i++;
        continue;
      }
      if (c == ']') {
        bracketDepth--;
        i++;
        continue;
      }
      if (c == '(') {
        parenDepth++;
        i++;
        continue;
      }
      if (c == ')') {
        parenDepth--;
        i++;
        continue;
      }

      // 顶层检查操作符
      if (bracketDepth == 0 && parenDepth == 0) {
        for (final String op in operators) {
          if (i + op.length <= rule.length &&
              rule.substring(i, i + op.length) == op) {
            return _OperatorMatch(op, i);
          }
        }
      }
      i++;
    }
    return null;
  }

  /// 用指定操作符在顶层分割规则。
  static List<String> _splitByOperator(String rule, String operator) {
    final List<String> parts = <String>[];
    int start = 0;
    int i = 0;
    int bracketDepth = 0;
    int parenDepth = 0;
    bool inSingleQuote = false;
    bool inDoubleQuote = false;

    while (i < rule.length) {
      final String c = rule[i];

      if (c == "'" && !inDoubleQuote) {
        inSingleQuote = !inSingleQuote;
        i++;
        continue;
      }
      if (c == '"' && !inSingleQuote) {
        inDoubleQuote = !inDoubleQuote;
        i++;
        continue;
      }
      if (inSingleQuote || inDoubleQuote) {
        i++;
        continue;
      }

      if (c == r'\') {
        i += 2;
        continue;
      }

      if (c == '[') {
        bracketDepth++;
        i++;
        continue;
      }
      if (c == ']') {
        bracketDepth--;
        i++;
        continue;
      }
      if (c == '(') {
        parenDepth++;
        i++;
        continue;
      }
      if (c == ')') {
        parenDepth--;
        i++;
        continue;
      }

      if (bracketDepth == 0 &&
          parenDepth == 0 &&
          i + operator.length <= rule.length &&
          rule.substring(i, i + operator.length) == operator) {
        parts.add(rule.substring(start, i));
        start = i + operator.length;
        i = start;
        continue;
      }
      i++;
    }
    parts.add(rule.substring(start));
    return parts;
  }

  // ---- 工具方法 ----

  /// 交错合并多个列表（round-robin zip）。
  ///
  /// 对应原 Android `%%` 操作符：
  /// 依次从每个列表取第 0、1、2... 个元素。
  static List<T> _interleave<T>(List<List<T>> lists) {
    final List<T> result = <T>[];
    if (lists.isEmpty) return result;
    int maxLen = 0;
    for (final List<T> l in lists) {
      if (l.length > maxLen) maxLen = l.length;
    }
    for (int i = 0; i < maxLen; i++) {
      for (final List<T> l in lists) {
        if (i < l.length) result.add(l[i]);
      }
    }
    return result;
  }

  /// 将值转为字符串，null 转为空字符串。
  static String _toString(Object? value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is num || value is bool) return value.toString();
    // Map / List → JSON 字符串
    try {
      return jsonEncode(value);
    } catch (_) {
      return value.toString();
    }
  }
}

/// 操作符匹配结果（内部使用）。
class _OperatorMatch {
  const _OperatorMatch(this.operator, this.position);
  final String operator;
  final int position;
}

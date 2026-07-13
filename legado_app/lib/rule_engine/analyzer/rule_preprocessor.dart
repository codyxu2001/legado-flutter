// AnalyzeRule 规则预处理。
//
// 对应原 Android `AnalyzeRule.SourceRule` 内部类 + `splitSourceRule` +
// `splitPutRule` + `splitRegex` + `makeUpRule` + `replaceRegex`。
//
// F1 实现的预处理流程（对齐 Android，部分简化）：
//   1. 顶层 splitSourceRule：按 JS_PATTERN / WebJS_PATTERN 切分规则段。
//   2. 每个 SourceRule 构造：
//      a. 前缀识别（@css:/@@/@xpath:/@json:/$./$[/）→ mode
//      b. @put:{...} 提取（保存到 putMap）
//      c. @get:{key} / {{...}} 切分（evalPattern）
//      d. $1/$2 占位符切分（regexPattern）
//      e. ##regex##replacement### 切分
//   3. makeUpRule(result)：按 result（可能是 List）替换 $N，执行 {{...}} JS，
//      读取 @get:{key}，拼接成最终规则字符串。
//   4. replaceRegex：按 ## 替换正则。
//
// F1 简化（见 known_differences.md [D84]）：
//   - JS_PATTERN/WebJS_PATTERN 切分使用 RegExp（非 RuleAnalyzer code-balanced）。
//   - @put:{...} 内部 JSON 解析使用 dart:convert（非 GSON）。
//   - {{...}} 内 JS 通过 ScriptEngine.eval 执行。
//   - $N 占位符仅支持 $1-$99（Android regexPattern: \$\d{1,2}）。
//
// F1 不实现：
//   - WebJs 模式（需 BackstageWebView，F1 抛 unsupportedRule）
//   - NativeObject / LinkedTreeMap 特殊路径（Android JSON 库特有）
//   - 规则缓存（stringRuleCache，F1 不缓存）

import 'dart:convert';

import '../parser/parser_mode.dart';
import '../parser/rule_prefix.dart';

/// 顶层规则段（splitSourceRule 输出）。
///
/// 一条完整规则字符串按 JS_PATTERN / WebJS_PATTERN 切分成多个段。
class RuleSegment {
  const RuleSegment({required this.text, required this.kind});

  /// 段文本。
  final String text;

  /// 段类型。
  final RuleSegmentKind kind;
}

/// 顶层规则段类型。
enum RuleSegmentKind {
  /// 普通规则段（非 JS）。
  plain,

  /// `<js>...</js>` 或 `@js:...` 段。
  js,

  /// `@webjs:...` 段（F1 不支持，抛 unsupportedRule）。
  webJs,
}

/// JS 块正则（对齐 Android `AppPattern.JS_PATTERN`）。
///
/// 匹配 `<js>...</js>` 或 `@js:...`，DOTALL + case-insensitive。
final RegExp _jsPattern = RegExp(
  r'<js>([\s\S]*?)</js>|@js:([\s\S]*)',
  caseSensitive: false,
);

/// WebJS 块正则（对齐 Android `AppPattern.WebJS_PATTERN`）。
///
/// 匹配 `@webjs:...`（至少 5 字符），DOTALL + case-insensitive。
final RegExp _webJsPattern = RegExp(
  r'@webjs:([\s\S]{5,})',
  caseSensitive: false,
);

/// @get:{key} / {{...}} 正则（对齐 Android `AnalyzeRule.evalPattern`）。
final RegExp _evalPattern = RegExp(
  r'@get:\{[^}]+?\}|\{\{[\s\S]*?\}\}',
  caseSensitive: false,
);

/// @put:{...} 正则（对齐 Android `AnalyzeRule.putPattern`）。
///
/// 使用 `.*?"\}` 匹配，支持 value 中包含 `}`（如 `{{1+1}}`）。
/// Android 使用 `[^}]+?` 但实际书源 @put value 常含 {{...}} JS 块，
/// F1 修正此限制。
final RegExp _putPattern = RegExp(r'@put:(\{.*?"\})', caseSensitive: false);

/// $1/$2 占位符正则（对齐 Android `AnalyzeRule.regexPattern`）。
final RegExp _regexPattern = RegExp(r'\$\d{1,2}');

/// 切分顶层规则段（按 JS / WebJS）。
///
/// 对齐 Android `AnalyzeRule.splitSourceRule`。
/// 返回的列表保留段顺序。
List<RuleSegment> splitTopLevelRule(String ruleStr) {
  if (ruleStr.isEmpty) return const <RuleSegment>[];

  final segments = <RuleSegment>[];
  var start = 0;

  // 先按 JS_PATTERN 切分
  for (final match in _jsPattern.allMatches(ruleStr)) {
    if (match.start > start) {
      final tmp = ruleStr.substring(start, match.start).trim();
      if (tmp.isNotEmpty) {
        segments.add(RuleSegment(text: tmp, kind: RuleSegmentKind.plain));
      }
    }
    // group(1) 是 <js>...</js> 内容，group(2) 是 @js:... 内容
    final jsContent = match.group(1) ?? match.group(2) ?? '';
    segments.add(RuleSegment(text: jsContent, kind: RuleSegmentKind.js));
    start = match.end;
  }

  // 再按 WebJS_PATTERN 切分（注意：Android 是顺序扫描两个 matcher，
  // 这里简化为：先切 JS，再在剩余 plain 段中切 WebJS）
  // 实际 Android 的 splitSourceRule 是按位置先后混合扫描，
  // F1 简化：先全切 JS，再对每个 plain 段切 WebJS。
  // 对于规则中同时出现 JS 和 WebJS 的混合场景，此简化可能切分顺序不同，
  // 但实际书源规则很少同时使用两种 JS 块。
  // 详见 known_differences.md [D84]。
  final interimSegments = <RuleSegment>[];
  for (final seg in segments) {
    if (seg.kind != RuleSegmentKind.plain) {
      interimSegments.add(seg);
      continue;
    }
    var segStart = 0;
    for (final match in _webJsPattern.allMatches(seg.text)) {
      if (match.start > segStart) {
        final tmp = seg.text.substring(segStart, match.start).trim();
        if (tmp.isNotEmpty) {
          interimSegments.add(
            RuleSegment(text: tmp, kind: RuleSegmentKind.plain),
          );
        }
      }
      final webJsContent = match.group(1) ?? '';
      interimSegments.add(
        RuleSegment(text: webJsContent, kind: RuleSegmentKind.webJs),
      );
      segStart = match.end;
    }
    if (seg.text.length > segStart) {
      final tmp = seg.text.substring(segStart).trim();
      if (tmp.isNotEmpty) {
        interimSegments.add(
          RuleSegment(text: tmp, kind: RuleSegmentKind.plain),
        );
      }
    }
  }

  // 处理 JS 切分后的尾部
  if (ruleStr.length > start) {
    final tmp = ruleStr.substring(start).trim();
    if (tmp.isNotEmpty) {
      // 此 tmp 可能仍含 WebJS，递归处理
      var tmpStart = 0;
      for (final match in _webJsPattern.allMatches(tmp)) {
        if (match.start > tmpStart) {
          final t = tmp.substring(tmpStart, match.start).trim();
          if (t.isNotEmpty) {
            interimSegments.add(
              RuleSegment(text: t, kind: RuleSegmentKind.plain),
            );
          }
        }
        final webJsContent = match.group(1) ?? '';
        interimSegments.add(
          RuleSegment(text: webJsContent, kind: RuleSegmentKind.webJs),
        );
        tmpStart = match.end;
      }
      if (tmp.length > tmpStart) {
        final t = tmp.substring(tmpStart).trim();
        if (t.isNotEmpty) {
          interimSegments.add(
            RuleSegment(text: t, kind: RuleSegmentKind.plain),
          );
        }
      }
    }
  }

  return interimSegments;
}

/// 解析后的单条规则（AnalyzeSourceRule）。
///
/// 对齐 Android `AnalyzeRule.SourceRule`（内部类）。
/// 命名为 AnalyzeSourceRule 以避免与 `parser/jsoup_parser.dart` 中的
/// `SourceRule`（JSoup 内部 @css: 前缀解析结果）冲突。
class AnalyzeSourceRule {
  AnalyzeSourceRule(
    String ruleStr, {
    required bool isJsonContent,
    ParserMode forceMode = ParserMode.defaultMode,
    bool isRegex = false,
  }) : mode = forceMode {
    _build(ruleStr, isJsonContent: isJsonContent, isRegex: isRegex);
  }

  /// 当前规则模式。
  late ParserMode mode;

  /// 最终规则体（经 makeUpRule 替换后的实际规则）。
  ///
  /// makeUpRule 调用前为预处理后的规则模板；调用后为最终规则。
  String rule = '';

  /// ## 替换正则。
  String replaceRegex = '';

  /// ## 替换字符串。
  String replacement = '';

  /// 是否仅替换首个匹配（### 标记）。
  bool replaceFirst = false;

  /// @put:{...} 提取的键值对（key → 规则字符串，需进一步 getString 求值）。
  final Map<String, String> putMap = <String, String>{};

  /// @get:{key} / {{...}} / $N 切分后的参数列表。
  final List<String> ruleParam = <String>[];

  /// ruleParam 对应的类型标记。
  ///
  /// -2 = @get:{key}
  /// -1 = {{...}} JS
  /// 0 = 普通字符串
  /// >0 = $N 占位符
  final List<int> ruleType = <int>[];

  static const int _getRuleType = -2;
  static const int _jsRuleType = -1;
  static const int _defaultRuleType = 0;

  void _build(
    String ruleStr, {
    required bool isJsonContent,
    required bool isRegex,
  }) {
    // 步骤 1：前缀识别 + mode 设定（对齐 Android SourceRule.init）
    if (mode == ParserMode.js || mode == ParserMode.regex) {
      rule = ruleStr;
    } else if (startsWithIgnoreCase(ruleStr, kPrefixCss)) {
      mode = ParserMode.defaultMode;
      rule = ruleStr; // @css: 不剥离
    } else if (ruleStr.startsWith(kPrefixForceDefault)) {
      mode = ParserMode.defaultMode;
      rule = ruleStr.substring(kPrefixForceDefaultLength);
    } else if (startsWithIgnoreCase(ruleStr, kPrefixXpath)) {
      mode = ParserMode.xpath;
      rule = ruleStr.substring(kPrefixXpathLength);
    } else if (startsWithIgnoreCase(ruleStr, kPrefixJson)) {
      mode = ParserMode.json;
      rule = ruleStr.substring(kPrefixJsonLength);
    } else if (isJsonContent ||
        ruleStr.startsWith(kJsonPathPrefix1) ||
        ruleStr.startsWith(kJsonPathPrefix2)) {
      mode = ParserMode.json;
      rule = ruleStr;
    } else if (ruleStr.startsWith(kXPathPrefix)) {
      mode = ParserMode.xpath;
      rule = ruleStr;
    } else {
      rule = ruleStr;
    }

    // 步骤 2：分离 @put:{...}（对齐 Android splitPutRule）
    rule = _splitPutRule(rule, putMap);

    // 步骤 3：切分 @get:{key} / {{...}}（对齐 Android evalPattern）
    var start = 0;
    final evalMatcher = _evalPattern.allMatches(rule).toList();
    if (evalMatcher.isNotEmpty) {
      // 如果首个 eval 块不在开头，且前面有 ##，则不切换到 regex
      final firstStart = evalMatcher.first.start;
      final prefix = rule.substring(0, firstStart);
      if (mode != ParserMode.js &&
          mode != ParserMode.regex &&
          (firstStart == 0 || !prefix.contains('##'))) {
        mode = ParserMode.regex;
      }
      for (final match in evalMatcher) {
        if (match.start > start) {
          final tmp = rule.substring(start, match.start);
          _splitRegex(tmp);
        }
        final tmp = match.group(0)!;
        if (tmp.toLowerCase().startsWith('@get:')) {
          // @get:{key}
          ruleType.add(_getRuleType);
          // 去掉 @get:{ 和 }
          ruleParam.add(tmp.substring(6, tmp.length - 1));
        } else if (tmp.startsWith('{{')) {
          // {{...}}
          ruleType.add(_jsRuleType);
          ruleParam.add(tmp.substring(2, tmp.length - 2));
        } else {
          _splitRegex(tmp);
        }
        start = match.end;
      }
    }
    if (rule.length > start) {
      _splitRegex(rule.substring(start));
    }
  }

  /// 分离 @put:{...}（对齐 Android splitPutRule）。
  String _splitPutRule(String ruleStr, Map<String, String> putMap) {
    var result = ruleStr;
    for (final match in _putPattern.allMatches(ruleStr)) {
      result = result.replaceAll(match.group(0)!, '');
      final putJsonStr = match.group(1)!;
      try {
        final putJson = jsonDecode(putJsonStr);
        if (putJson is Map<String, dynamic>) {
          for (final entry in putJson.entries) {
            putMap[entry.key] = entry.value.toString();
          }
        }
      } catch (_) {
        // JSON 解析失败，跳过（Android 会 fallback 到 GSON，F1 简化为跳过）
        // 详见 known_differences.md [D84]
      }
    }
    return result;
  }

  /// 拆分 $1/$2 占位符 + ##regex##replacement###（对齐 Android splitRegex）。
  void _splitRegex(String ruleStr) {
    // 先按 ## 切分（对齐 Android splitRegex 中的 ruleStrS = ruleStr.split("##")）
    // Android 的 splitRegex 先匹配 $N，再在 makeUpRule 后按 ## 切分；
    // F1 简化为：先按 ## 切分，前半部分再按 $N 切分。
    // 实际差异见 known_differences.md [D84]。
    final parts = ruleStr.split('##');
    final mainPart = parts[0];

    var start = 0;
    final regexMatcher = _regexPattern.allMatches(mainPart).toList();
    if (regexMatcher.isNotEmpty) {
      if (mode != ParserMode.js && mode != ParserMode.regex) {
        mode = ParserMode.regex;
      }
      for (final match in regexMatcher) {
        if (match.start > start) {
          final tmp = mainPart.substring(start, match.start);
          ruleType.add(_defaultRuleType);
          ruleParam.add(tmp);
        }
        final tmp = match.group(0)!;
        ruleType.add(int.parse(tmp.substring(1)));
        ruleParam.add(tmp);
        start = match.end;
      }
    }
    if (mainPart.length > start) {
      ruleType.add(_defaultRuleType);
      ruleParam.add(mainPart.substring(start));
    }

    // ## 后续部分：replaceRegex / replacement / replaceFirst
    if (parts.length > 1) {
      replaceRegex = parts[1];
    }
    if (parts.length > 2) {
      replacement = parts[2];
    }
    if (parts.length > 3) {
      replaceFirst = true;
    }
  }

  /// 替换 @get:{key} / {{...}} / $N（对齐 Android makeUpRule）。
  ///
  /// 异步执行：`{{...}}` JS 块通过 [evalJs] 异步求值；
  /// `{{@css:...}}` 内嵌规则通过 [evalInnerRule] 异步递归求值。
  ///
  /// [result]：上一条规则的结果（可能是 `List<String>`，用于 $N 替换）。
  /// [evalJs]：{{...}} JS 块的求值回调，返回字符串。
  /// [getVariable]：@get:{key} 的变量读取回调。
  /// [evalInnerRule]：{{...}} 内部为规则（非纯 JS）时的递归求值回调。
  ///
  /// 调用后 [rule] 为最终规则字符串。
  Future<void> makeUpRule(
    Object? result, {
    required Future<String> Function(String jsExpr) evalJs,
    required String Function(String key) getVariable,
    required Future<String> Function(String innerRule) evalInnerRule,
  }) async {
    if (ruleParam.isEmpty) {
      // 无参数，直接按 ## 切分（_splitRegex 已处理）
      // rule 已是最终值
      return;
    }

    // 逆序收集片段（对齐 Android infoVal.insert(0, ...)）。
    // Dart 的 StringBuffer 无 insert(0, ...) 方法，使用 List + 反转 join。
    final parts = <String>[];
    for (var i = ruleParam.length - 1; i >= 0; i--) {
      final regType = ruleType[i];
      if (regType > _defaultRuleType) {
        // $N 占位符
        if (result is List<String?> && result.length > regType) {
          final item = result[regType];
          if (item != null) {
            parts.add(item);
          }
        } else {
          // 无匹配项，保留占位符原文
          parts.add(ruleParam[i]);
        }
      } else if (regType == _jsRuleType) {
        // {{...}} JS 块（异步执行）
        if (_isRule(ruleParam[i])) {
          // 内部为规则，递归求值
          parts.add(await evalInnerRule(ruleParam[i]));
        } else {
          // 纯 JS 表达式
          parts.add(await evalJs(ruleParam[i]));
        }
      } else if (regType == _getRuleType) {
        // @get:{key}
        parts.add(getVariable(ruleParam[i]));
      } else {
        // 普通字符串
        parts.add(ruleParam[i]);
      }
    }
    // parts 是逆序收集的，需要反转后拼接
    final builder = StringBuffer();
    for (var i = parts.length - 1; i >= 0; i--) {
      builder.write(parts[i]);
    }
    rule = builder.toString();
  }

  /// 判断 {{...}} 内部是否为规则（对齐 Android isRule）。
  ///
  /// Android: `ruleStr.startsWith('@') || startsWith('$.') || startsWith('$[') || startsWith('//')`
  static bool _isRule(String ruleStr) {
    return ruleStr.startsWith('@') ||
        ruleStr.startsWith(kJsonPathPrefix1) ||
        ruleStr.startsWith(kJsonPathPrefix2) ||
        ruleStr.startsWith('//');
  }

  /// 参数数量（对齐 Android getParamSize）。
  int get paramSize => ruleParam.length;
}

/// 执行 ## 替换正则（对齐 Android replaceRegex）。
///
/// [result] 待替换字符串。
/// [sourceRule] 提供 replaceRegex / replacement / replaceFirst。
///
/// 返回替换后的字符串；若 replaceRegex 为空则原样返回。
String applyReplaceRegex(String result, AnalyzeSourceRule sourceRule) {
  if (sourceRule.replaceRegex.isEmpty) return result;

  final replaceRegex = sourceRule.replaceRegex;
  final replacement = sourceRule.replacement;

  try {
    final regex = RegExp(replaceRegex);
    if (sourceRule.replaceFirst) {
      final match = regex.firstMatch(result);
      if (match == null) return '';
      return result.replaceFirst(match.group(0)!, replacement);
    }
    return result.replaceAll(regex, replacement);
  } catch (e) {
    // 正则编译失败，退化为字符串替换（对齐 Android fallback）
    return result.replaceAll(replaceRegex, replacement);
  }
}

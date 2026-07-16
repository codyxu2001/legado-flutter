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
import 'analyze_rule_exception.dart';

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

/// @get:{key} token. Its payload cannot contain a closing brace on Android.
final RegExp _getPattern = RegExp(r'@get:\{[^}]+?\}', caseSensitive: false);

/// $1/$2 占位符正则（对齐 Android `AnalyzeRule.regexPattern`）。
final RegExp _regexPattern = RegExp(r'\$\d{1,2}');

enum _EvalTokenKind { get, js }

class _EvalToken {
  const _EvalToken(this.start, this.end, this.kind);

  final int start;
  final int end;
  final _EvalTokenKind kind;
}

class _BracketFrame {
  const _BracketFrame(this.closing, {this.resumeTemplate = false});

  final int closing;
  final bool resumeTemplate;
}

List<_EvalToken> _scanEvalTokens(String input) {
  final tokens = <_EvalToken>[];
  var cursor = 0;
  while (cursor < input.length) {
    final getMatch = _getPattern.matchAsPrefix(input, cursor);
    if (getMatch != null) {
      tokens.add(_EvalToken(getMatch.start, getMatch.end, _EvalTokenKind.get));
      cursor = getMatch.end;
      continue;
    }
    if (cursor + 1 < input.length &&
        input.codeUnitAt(cursor) == 0x7b &&
        input.codeUnitAt(cursor + 1) == 0x7b) {
      final end = _scanInlineJsEnd(input, cursor);
      tokens.add(_EvalToken(cursor, end, _EvalTokenKind.js));
      cursor = end;
      continue;
    }
    cursor++;
  }
  return tokens;
}

Future<String> replaceInlineJsBlocks(
  String input,
  Future<String> Function(String expression) evaluate,
) async {
  final tokens = _scanEvalTokens(
    input,
  ).where((token) => token.kind == _EvalTokenKind.js).toList();
  if (tokens.isEmpty) return input;
  final output = StringBuffer();
  var cursor = 0;
  for (final token in tokens) {
    output.write(input.substring(cursor, token.start));
    output.write(
      await evaluate(input.substring(token.start + 2, token.end - 2)),
    );
    cursor = token.end;
  }
  output.write(input.substring(cursor));
  return output.toString();
}

int _scanInlineJsEnd(String input, int start) {
  final brackets = <_BracketFrame>[];
  var quote = 0;
  var comment = 0;
  var expectsOperand = true;
  var i = start + 2;
  while (i < input.length) {
    final current = input.codeUnitAt(i);
    final next = i + 1 < input.length ? input.codeUnitAt(i + 1) : -1;

    if (comment == 1) {
      if (current == 0x0a || current == 0x0d) comment = 0;
      i++;
      continue;
    }
    if (comment == 2) {
      if (current == 0x2a && next == 0x2f) {
        comment = 0;
        i += 2;
      } else {
        i++;
      }
      continue;
    }
    if (quote == 0x27 || quote == 0x22) {
      if (current == 0x5c) {
        i += 2;
      } else {
        if (current == quote) {
          quote = 0;
          expectsOperand = false;
        }
        i++;
      }
      continue;
    }
    if (quote == 0x60) {
      if (current == 0x5c) {
        i += 2;
      } else if (current == 0x60) {
        quote = 0;
        expectsOperand = false;
        i++;
      } else if (current == 0x24 && next == 0x7b) {
        brackets.add(const _BracketFrame(0x7d, resumeTemplate: true));
        quote = 0;
        expectsOperand = true;
        i += 2;
      } else {
        i++;
      }
      continue;
    }

    if (current == 0x2f && next == 0x2f) {
      comment = 1;
      i += 2;
      continue;
    }
    if (current == 0x2f && next == 0x2a) {
      comment = 2;
      i += 2;
      continue;
    }
    if (current == 0x2f && expectsOperand) {
      i = _scanRegexLiteralEnd(input, i);
      expectsOperand = false;
      continue;
    }
    if (current == 0x27 || current == 0x22 || current == 0x60) {
      quote = current;
      i++;
      continue;
    }
    if (brackets.isEmpty && current == 0x7d && next == 0x7d) {
      return i + 2;
    }
    if (current == 0x28) {
      brackets.add(const _BracketFrame(0x29));
      expectsOperand = true;
    } else if (current == 0x5b) {
      brackets.add(const _BracketFrame(0x5d));
      expectsOperand = true;
    } else if (current == 0x7b) {
      brackets.add(const _BracketFrame(0x7d));
      expectsOperand = true;
    } else if (brackets.isNotEmpty && current == brackets.last.closing) {
      final frame = brackets.removeLast();
      if (frame.resumeTemplate) {
        quote = 0x60;
      } else {
        expectsOperand = false;
      }
    } else if (_isJsWhitespace(current)) {
      // Whitespace does not change whether slash starts a regex or division.
    } else if (_isJsIdentifierStart(current)) {
      final identifierStart = i;
      i++;
      while (i < input.length && _isJsIdentifierPart(input.codeUnitAt(i))) {
        i++;
      }
      final identifier = input.substring(identifierStart, i);
      expectsOperand = _regexCanFollowKeyword(identifier);
      continue;
    } else if (_isJsDigit(current)) {
      i++;
      while (i < input.length) {
        final unit = input.codeUnitAt(i);
        if (!_isJsIdentifierPart(unit) && unit != 0x2e) break;
        i++;
      }
      expectsOperand = false;
      continue;
    } else if (current == 0x2b && next == 0x2b ||
        current == 0x2d && next == 0x2d) {
      expectsOperand = false;
      i += 2;
      continue;
    } else if (_jsOperatorOrSeparator(current)) {
      expectsOperand = true;
    } else {
      expectsOperand = false;
    }
    i++;
  }
  throw AnalyzeRuleException(
    '未闭合的内嵌 JS 块',
    code: AnalyzeRuleErrorCode.invalidRule,
    stage: AnalyzeRuleStage.preprocess,
    rule: input.substring(start),
  );
}

int _scanRegexLiteralEnd(String input, int start) {
  var escaped = false;
  var inCharacterClass = false;
  var i = start + 1;
  while (i < input.length) {
    final current = input.codeUnitAt(i);
    if (escaped) {
      escaped = false;
    } else if (current == 0x5c) {
      escaped = true;
    } else if (current == 0x5b) {
      inCharacterClass = true;
    } else if (current == 0x5d && inCharacterClass) {
      inCharacterClass = false;
    } else if (current == 0x2f && !inCharacterClass) {
      i++;
      while (i < input.length && _isJsRegexFlag(input.codeUnitAt(i))) {
        i++;
      }
      return i;
    } else if (current == 0x0a || current == 0x0d) {
      break;
    }
    i++;
  }
  throw AnalyzeRuleException(
    '未闭合的 JavaScript 正则字面量',
    code: AnalyzeRuleErrorCode.invalidRule,
    stage: AnalyzeRuleStage.preprocess,
    rule: input.substring(start),
  );
}

bool _regexCanFollowKeyword(String identifier) => const <String>{
  'await',
  'case',
  'delete',
  'else',
  'in',
  'instanceof',
  'new',
  'return',
  'throw',
  'typeof',
  'void',
  'yield',
}.contains(identifier);

bool _isJsWhitespace(int unit) =>
    unit == 0x20 || unit == 0x09 || unit == 0x0a || unit == 0x0d;

bool _isJsDigit(int unit) => unit >= 0x30 && unit <= 0x39;

bool _isJsIdentifierStart(int unit) =>
    unit == 0x24 ||
    unit == 0x5f ||
    unit >= 0x41 && unit <= 0x5a ||
    unit >= 0x61 && unit <= 0x7a;

bool _isJsIdentifierPart(int unit) =>
    _isJsIdentifierStart(unit) || _isJsDigit(unit);

bool _isJsRegexFlag(int unit) =>
    const <int>{0x64, 0x67, 0x69, 0x6d, 0x73, 0x75, 0x76, 0x79}.contains(unit);

bool _jsOperatorOrSeparator(int unit) => const <int>{
  0x21,
  0x25,
  0x26,
  0x2a,
  0x2b,
  0x2c,
  0x2d,
  0x2f,
  0x3a,
  0x3b,
  0x3c,
  0x3d,
  0x3e,
  0x3f,
  0x5e,
  0x7c,
  0x7e,
}.contains(unit);

int _scanBalancedJsonObject(String input, int start) {
  var depth = 0;
  var inString = false;
  var escaped = false;
  for (var i = start; i < input.length; i++) {
    final current = input.codeUnitAt(i);
    if (inString) {
      if (escaped) {
        escaped = false;
      } else if (current == 0x5c) {
        escaped = true;
      } else if (current == 0x22) {
        inString = false;
      }
      continue;
    }
    if (current == 0x22) {
      inString = true;
    } else if (current == 0x7b) {
      depth++;
    } else if (current == 0x7d) {
      depth--;
      if (depth == 0) return i + 1;
    }
  }
  throw AnalyzeRuleException(
    '未闭合的 @put JSON 对象',
    code: AnalyzeRuleErrorCode.invalidRule,
    stage: AnalyzeRuleStage.preprocess,
    rule: input.substring(start),
  );
}

int _indexOfIgnoreCase(String input, String pattern, int start) {
  return input.toLowerCase().indexOf(pattern.toLowerCase(), start);
}

String _putValueToRule(Object? value) {
  return value is String ? value : jsonEncode(value);
}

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
    final evalTokens = _scanEvalTokens(rule);
    if (evalTokens.isNotEmpty) {
      // 如果首个 eval 块不在开头，且前面有 ##，则不切换到 regex
      final firstStart = evalTokens.first.start;
      final prefix = rule.substring(0, firstStart);
      if (mode != ParserMode.js &&
          mode != ParserMode.regex &&
          (firstStart == 0 || !prefix.contains('##'))) {
        mode = ParserMode.regex;
      }
      for (final token in evalTokens) {
        if (token.start > start) {
          final tmp = rule.substring(start, token.start);
          _splitRegex(tmp);
        }
        final tmp = rule.substring(token.start, token.end);
        if (token.kind == _EvalTokenKind.get) {
          // @get:{key}
          ruleType.add(_getRuleType);
          // 去掉 @get:{ 和 }
          ruleParam.add(tmp.substring(6, tmp.length - 1));
        } else {
          // {{...}}
          ruleType.add(_jsRuleType);
          ruleParam.add(tmp.substring(2, tmp.length - 2));
        }
        start = token.end;
      }
    }
    if (rule.length > start) {
      _splitRegex(rule.substring(start));
    }
  }

  /// 分离 @put:{...}（对齐 Android splitPutRule）。
  String _splitPutRule(String ruleStr, Map<String, String> putMap) {
    final result = StringBuffer();
    var cursor = 0;
    while (cursor < ruleStr.length) {
      final putStart = _indexOfIgnoreCase(ruleStr, '@put:', cursor);
      if (putStart < 0) {
        result.write(ruleStr.substring(cursor));
        break;
      }
      result.write(ruleStr.substring(cursor, putStart));
      final jsonStart = putStart + 5;
      if (jsonStart >= ruleStr.length ||
          ruleStr.codeUnitAt(jsonStart) != 0x7b) {
        result.write(ruleStr.substring(putStart, jsonStart));
        cursor = jsonStart;
        continue;
      }
      final jsonEnd = _scanBalancedJsonObject(ruleStr, jsonStart);
      final putJsonStr = ruleStr.substring(jsonStart, jsonEnd);
      try {
        final putJson = jsonDecode(putJsonStr);
        if (putJson is Map<String, dynamic>) {
          for (final entry in putJson.entries) {
            putMap[entry.key] = _putValueToRule(entry.value);
          }
        } else {
          throw const FormatException('@put payload must be a JSON object');
        }
      } on FormatException catch (error, stackTrace) {
        throw AnalyzeRuleException(
          '@put JSON 解析失败: ${error.message}',
          code: AnalyzeRuleErrorCode.invalidRule,
          stage: AnalyzeRuleStage.preprocess,
          rule: putJsonStr,
          cause: error,
          stackTrace: stackTrace,
        );
      }
      cursor = jsonEnd;
    }
    return result.toString();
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

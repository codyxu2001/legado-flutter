import 'parser.dart';
import 'parser_mode.dart';

/// 正则表达式解析器。
///
/// 对应原 Android `AnalyzeByRegex.kt`（`object AnalyzeByRegex`）。
/// 基于 Dart `RegExp` 对齐 Java `java.util.regex.Pattern`。
///
/// 规则语法：
/// - 单个正则：`<regex>`
/// - 多个正则链式：`<regex1>&&<regex2>&&...<regexN>`，对应 Kotlin
///   `rule.splitNotBlank("&&")`。非末尾正则的所有匹配拼接后作为下一条
///   正则的输入；末尾正则按方法语义返回结果（对齐 AnalyzeByRegex 的
///   递归 `getElement` / `getElements` 行为）。
///
/// 方法语义：
/// - [getString] — 末尾正则首个匹配；有捕获组返回组 1，否则返回组 0（整段匹配）。
/// - [getStringList] — 末尾正则所有匹配；有捕获组返回每条匹配的组 1，
///   否则返回组 0。
/// - [getElements] — 对齐 `AnalyzeByRegex.getElements`：末尾正则每条匹配
///   返回其全部捕获组 `[0..groupCount]`（组 0 = 整段匹配）。
///
/// 已知差异（D20）：Java 正则命名组等少数方言在 Dart `RegExp` 中可能不兼容，
/// 编译失败时抛 [ParserException]（mode = [ParserMode.regex]），
/// 由上层（AnalyzeRule / F1）决定是否走 JS 引擎兜底。
class RegexParser implements Parser {
  /// 构造 RegexParser。
  ///
  /// [content] 待解析的文本内容。对应 Kotlin `AnalyzeByRegex` 的 `res` 参数。
  RegexParser(Object content) : _content = content.toString();

  final String _content;

  /// 正则规则分隔符，对应 Kotlin `rule.splitNotBlank("&&")`。
  static const String _ruleSeparator = '&&';

  /// 按分隔符拆分规则，过滤空白段（对齐 `splitNotBlank`）。
  List<String> _splitRules(String rule) {
    return rule
        .split(_ruleSeparator)
        .where((String s) => s.trim().isNotEmpty)
        .toList();
  }

  /// 编译正则，失败抛 [ParserException]。
  RegExp _compile(String pattern) {
    try {
      return RegExp(pattern);
    } catch (e) {
      throw ParserException(
        '正则编译失败：$pattern（${e.toString()}）',
        mode: ParserMode.regex,
        cause: e,
      );
    }
  }

  @override
  String? getString(String rule) {
    final List<String> regs = _splitRules(rule);
    if (regs.isEmpty) return null;

    String current = _content;
    for (int i = 0; i < regs.length; i++) {
      final bool isLast = i + 1 == regs.length;
      final RegExp regex = _compile(regs[i]);
      final List<RegExpMatch> matches = regex.allMatches(current).toList();
      if (matches.isEmpty) return null;

      if (isLast) {
        final RegExpMatch m = matches.first;
        // 有捕获组返回组 1，否则返回组 0（整段匹配）。
        final int groupIndex = m.groupCount > 0 ? 1 : 0;
        return m.group(groupIndex);
      } else {
        // 非末尾：拼接所有整段匹配，作为下一条正则的输入。
        current = matches.map((RegExpMatch m) => m.group(0) ?? '').join();
      }
    }
    return null;
  }

  @override
  List<String> getStringList(String rule) {
    final List<String> regs = _splitRules(rule);
    if (regs.isEmpty) return <String>[];

    String current = _content;
    for (int i = 0; i < regs.length; i++) {
      final bool isLast = i + 1 == regs.length;
      final RegExp regex = _compile(regs[i]);
      final List<RegExpMatch> matches = regex.allMatches(current).toList();
      if (matches.isEmpty) return <String>[];

      if (isLast) {
        final int groupIndex = matches.first.groupCount > 0 ? 1 : 0;
        return matches
            .map((RegExpMatch m) => m.group(groupIndex) ?? '')
            .toList();
      } else {
        current = matches.map((RegExpMatch m) => m.group(0) ?? '').join();
      }
    }
    return <String>[];
  }

  @override
  List<Object> getElements(String rule) {
    final List<String> regs = _splitRules(rule);
    if (regs.isEmpty) return <Object>[];

    String current = _content;
    for (int i = 0; i < regs.length; i++) {
      final bool isLast = i + 1 == regs.length;
      final RegExp regex = _compile(regs[i]);
      final List<RegExpMatch> matches = regex.allMatches(current).toList();
      if (matches.isEmpty) return <Object>[];

      if (isLast) {
        // 对齐 AnalyzeByRegex.getElements：每条匹配返回全部捕获组 [0..groupCount]。
        return matches
            .map(
              (RegExpMatch m) => <String>[
                for (int g = 0; g <= m.groupCount; g++) m.group(g) ?? '',
              ],
            )
            .toList();
      } else {
        current = matches.map((RegExpMatch m) => m.group(0) ?? '').join();
      }
    }
    return <Object>[];
  }
}

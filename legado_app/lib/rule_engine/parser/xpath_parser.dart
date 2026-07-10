// XPath 规则解析器。
//
// 对应原 Android `model/analyzeRule/AnalyzeByXPath.kt`。
// 基于 `xpath_selector_html_parser`（纯 Dart，六平台支持）实现，
// 对齐 JsoupXpath 方言的常用子集；不兼容项走 JS 引擎兜底（见 known_differences D20）。
//
// 模块边界：rule_engine 禁 package:flutter，本文件仅依赖纯 Dart 包
//（html / xpath_selector_html_parser），不 import dart:io。

import 'package:html/dom.dart' as html;
import 'package:html/parser.dart' as html_parser;
import 'package:legado_app/rule_engine/parser/parser.dart';
import 'package:legado_app/rule_engine/parser/parser_mode.dart';
import 'package:xpath_selector/xpath_selector.dart';
import 'package:xpath_selector_html_parser/xpath_selector_html_parser.dart';

/// 规则分隔符常量。
const String _kSplitAnd = '&&';
const String _kSplitOr = '||';
const String _kSplitZip = '%%';

/// XPath 规则解析器。
///
/// 构造时接收 HTML/XML 内容并构建可查询的 XPath 树。
/// 支持 `&&`（拼接）/ `||`（取首个非空）/ `%%`（交错合并）组合规则，
/// 对齐原 Android `AnalyzeByXPath` 的 `getString` / `getStringList` / `getElements`。
///
/// 内容类型支持：
/// - [String]：HTML 文本（自动预处理：补全 td/tr/table 包裹、识别 `<?xml`）
/// - [html.Document]：已解析的 HTML 文档
/// - [html.Element]：HTML 元素
/// - [html.Node]：HTML 节点
/// - [HtmlXPath]：已构建的 XPath 查询器（直接复用）
/// - [XPathNode]：上一次查询返回的节点（可链式查询）
class XPathParser implements Parser {
  /// 构建可查询的 XPath 树。
  XPathParser(Object content) : _htmlXPath = _buildXPath(content);

  final HtmlXPath _htmlXPath;

  /// 从内容构建 [HtmlXPath]。
  ///
  /// 对齐 `AnalyzeByXPath.parse` + `strToJXDocument` 的内容归一化逻辑。
  static HtmlXPath _buildXPath(Object content) {
    if (content is HtmlXPath) return content;
    if (content is XPathNode<html.Node>) {
      return HtmlXPath.node(content.node);
    }
    if (content is html.Element) return HtmlXPath.node(content);
    if (content is html.Document) {
      final html.Element? root = content.documentElement;
      if (root == null) {
        throw const ParserException(
          'HTML Document 无 documentElement，无法构建 XPath 树',
          mode: ParserMode.xpath,
        );
      }
      return HtmlXPath.node(root);
    }
    if (content is html.Node) return HtmlXPath.node(content);
    if (content is String) {
      return HtmlXPath.html(_preprocessHtml(content));
    }
    throw ParserException(
      'XPathParser 不支持的内容类型：${content.runtimeType}',
      mode: ParserMode.xpath,
    );
  }

  /// HTML 预处理，对齐 `strToJXDocument` 的包裹逻辑。
  ///
  /// Android 对残片 HTML 做最小补全：`</td>` 补 `<tr>`、`</tr>`/`</tbody>`
  /// 补 `<table>`，避免 Jsoup 解析后结构丢失。Dart `html` 包行为类似。
  static String _preprocessHtml(String htmlText) {
    String result = htmlText;
    if (result.endsWith('</td>')) {
      result = '<tr>$result</tr>';
    }
    if (result.endsWith('</tr>') || result.endsWith('</tbody>')) {
      result = '<table>$result</table>';
    }
    return result;
  }

  /// 解析 XML 文档（保留原始标签，不强制 HTML 语义）。
  ///
  /// 对齐 Android 对 `<?xml` 内容使用 Jsoup xmlParser 的行为。
  /// Dart `html` 包无独立 XML parser，此处用 `parse` 但标注差异（见 D20）。
  static html.Document parseXmlDocument(String xmlText) {
    return html_parser.parse(xmlText);
  }

  @override
  String? getString(String rule) {
    if (rule.isEmpty) return null;

    final RuleSplit split = _splitRule(rule, <String>{_kSplitAnd, _kSplitOr});
    if (split.rules.length == 1) {
      // 单规则：取全部结果节点的字符串，用 \n 拼接。
      // 对应 Kotlin: getResult(rule)?.let { TextUtils.join("\n", it) }
      final List<String> strings = _queryToStrings(rule);
      if (strings.isEmpty) return null;
      return strings.join('\n');
    }

    // 多规则：逐个子规则递归 getString，按分隔符组合。
    final List<String> textList = <String>[];
    for (final String subRule in split.rules) {
      final String? temp = getString(subRule);
      if (temp != null && temp.isNotEmpty) {
        textList.add(temp);
        if (split.separator == _kSplitOr) break; // || 取首个非空
      }
    }
    if (textList.isEmpty) return null;
    return textList.join('\n');
  }

  @override
  List<String> getStringList(String rule) {
    if (rule.isEmpty) return <String>[];

    final RuleSplit split = _splitRule(rule, <String>{
      _kSplitAnd,
      _kSplitOr,
      _kSplitZip,
    });
    if (split.rules.length == 1) {
      // 单规则：映射每个结果节点为字符串。
      // 对应 Kotlin: getResult(xPath)?.map { it.asString() }
      return _queryToStrings(rule);
    }

    // 多规则：逐个子规则递归，按分隔符组合。
    final List<List<String>> results = <List<String>>[];
    for (final String subRule in split.rules) {
      final List<String> temp = getStringList(subRule);
      if (temp.isNotEmpty) {
        results.add(temp);
        if (split.separator == _kSplitOr) break; // || 取首个非空
      }
    }
    if (results.isEmpty) return <String>[];

    if (split.separator == _kSplitZip) {
      // %% 交错合并：按索引取各子结果。
      return _interleave(results);
    }
    // && 拼接：顺序合并。
    return results.expand((List<String> l) => l).toList();
  }

  @override
  List<Object> getElements(String rule) {
    if (rule.isEmpty) return <Object>[];

    final RuleSplit split = _splitRule(rule, <String>{
      _kSplitAnd,
      _kSplitOr,
      _kSplitZip,
    });
    if (split.rules.length == 1) {
      // 单规则：返回原始节点列表。
      // 对应 Kotlin: getResult(rules[0])
      return _queryToNodes(rule);
    }

    // 多规则：逐个子规则递归，按分隔符组合。
    final List<List<Object>> results = <List<Object>>[];
    for (final String subRule in split.rules) {
      final List<Object> temp = getElements(subRule);
      if (temp.isNotEmpty) {
        results.add(temp);
        if (split.separator == _kSplitOr) break; // || 取首个非空
      }
    }
    if (results.isEmpty) return <Object>[];

    if (split.separator == _kSplitZip) {
      // %% 交错合并：按索引取各子结果。
      return _interleave(results);
    }
    // && 拼接：顺序合并。
    return results.expand((List<Object> l) => l).toList();
  }

  /// 执行 XPath 查询，返回结果节点的字符串列表。
  ///
  /// 对齐 JXNode.asString()：
  /// - 属性查询（`/@attr`）：返回属性值列表。
  /// - 元素/文本查询：返回节点文本（concatenated text）。
  ///
  /// 查询失败时返回空列表（对齐 Android 无匹配行为）。
  List<String> _queryToStrings(String xpath) {
    final XPathResult<html.Node> result;
    try {
      result = _htmlXPath.query(xpath);
    } catch (_) {
      // xpath_selector 不支持的方言视为无匹配（见 known_differences D20）。
      return <String>[];
    }

    // 属性查询：attrs 中有非 null 值时，视为属性结果。
    final List<String> attrs = result.attrs
        .where((String? s) => s != null)
        .cast<String>()
        .toList();
    if (attrs.isNotEmpty) return attrs;

    // 元素/文本查询：取节点文本。
    return result.nodes
        .map((XPathNode<html.Node> n) => n.text ?? '')
        .where((String s) => s.isNotEmpty)
        .toList();
  }

  /// 执行 XPath 查询，返回结果节点列表（作为 [Object]）。
  ///
  /// 查询失败时返回空列表（对齐 Android 无匹配行为）。
  List<Object> _queryToNodes(String xpath) {
    final XPathResult<html.Node> result;
    try {
      result = _htmlXPath.query(xpath);
    } catch (_) {
      // xpath_selector 不支持的方言视为无匹配（见 known_differences D20）。
      return <Object>[];
    }
    return result.nodes.toList();
  }

  /// 交错合并多个列表（%% 语义）。
  ///
  /// 对齐 Kotlin：`for (i in results[0].indices) { for (temp in results)
  /// { if (i < temp.size) jxNodes.add(temp[i]) } }`
  /// 即按列优先遍历：第 0 列各取一个，第 1 列各取一个……
  static List<T> _interleave<T>(List<List<T>> lists) {
    if (lists.isEmpty) return <T>[];
    int maxLen = 0;
    for (final List<T> l in lists) {
      if (l.length > maxLen) maxLen = l.length;
    }
    final List<T> out = <T>[];
    for (int i = 0; i < maxLen; i++) {
      for (final List<T> l in lists) {
        if (i < l.length) out.add(l[i]);
      }
    }
    return out;
  }
}

/// 规则分割结果。
class RuleSplit {
  const RuleSplit(this.rules, this.separator);

  /// 分割后的子规则列表。
  final List<String> rules;

  /// 使用的分隔符（`&&` / `||` / `%%`），无分割时为空串。
  final String separator;
}

/// 按分隔符分割规则，尊重引号与平衡括号。
///
/// 对齐 `RuleAnalyzer.splitRule` 的核心语义：
/// - 从左到右扫描，找到**首个**分隔符（在引号/括号外），后续仅按该分隔符切分。
/// - 单引号 `'` / 双引号 `"` 内的内容不分割（引号内转义无效）。
/// - 方括号 `[]` / 圆括号 `()` 内的内容不分割（平衡计数）。
/// - 引号外的反斜杠 `\` 转义下一字符。
///
/// [separators] 允许的分隔符集合。返回 [RuleSplit]。
RuleSplit _splitRule(String rule, Set<String> separators) {
  int i = 0;
  final int len = rule.length;
  bool inSingle = false;
  bool inDouble = false;
  int bracketDepth = 0; // [] 深度
  int parenDepth = 0; // () 深度

  // 第一阶段：找首个分隔符，确定 separator。
  String? foundSep;
  int firstSepEnd = -1; // 分隔符结束位置（ exclusive）
  int firstSepStart = -1;

  outer:
  while (i < len) {
    final String c = rule[i];

    // 引号外转义：跳过下一字符。
    if (!inSingle && !inDouble && c == r'\') {
      i += 2;
      continue;
    }

    // 引号切换（引号内转义无效，对齐 chompRuleBalanced）。
    if (c == "'" && !inDouble) {
      inSingle = !inSingle;
      i++;
      continue;
    }
    if (c == '"' && !inSingle) {
      inDouble = !inDouble;
      i++;
      continue;
    }

    if (inSingle || inDouble) {
      i++;
      continue;
    }

    // 括号平衡。
    if (c == '[') {
      bracketDepth++;
      i++;
      continue;
    }
    if (c == ']') {
      if (bracketDepth > 0) bracketDepth--;
      i++;
      continue;
    }
    if (c == '(') {
      parenDepth++;
      i++;
      continue;
    }
    if (c == ')') {
      if (parenDepth > 0) parenDepth--;
      i++;
      continue;
    }

    // 引号和括号外：检查分隔符。
    if (bracketDepth == 0 && parenDepth == 0) {
      for (final String sep in separators) {
        if (i + sep.length <= len && rule.substring(i, i + sep.length) == sep) {
          foundSep = sep;
          firstSepStart = i;
          firstSepEnd = i + sep.length;
          break outer;
        }
      }
    }

    i++;
  }

  // 未找到分隔符：单规则。
  if (foundSep == null) {
    return RuleSplit(<String>[rule], '');
  }

  // 第二阶段：按 foundSep 切分（尊重引号/括号）。
  final List<String> rules = <String>[];
  // 首段：从开头到 firstSepStart。
  rules.add(rule.substring(0, firstSepStart));

  int segStart = firstSepEnd;
  i = firstSepEnd;
  inSingle = false;
  inDouble = false;
  bracketDepth = 0;
  parenDepth = 0;

  while (i < len) {
    final String c = rule[i];

    if (!inSingle && !inDouble && c == r'\') {
      i += 2;
      continue;
    }
    if (c == "'" && !inDouble) {
      inSingle = !inSingle;
      i++;
      continue;
    }
    if (c == '"' && !inSingle) {
      inDouble = !inDouble;
      i++;
      continue;
    }
    if (inSingle || inDouble) {
      i++;
      continue;
    }
    if (c == '[') {
      bracketDepth++;
      i++;
      continue;
    }
    if (c == ']') {
      if (bracketDepth > 0) bracketDepth--;
      i++;
      continue;
    }
    if (c == '(') {
      parenDepth++;
      i++;
      continue;
    }
    if (c == ')') {
      if (parenDepth > 0) parenDepth--;
      i++;
      continue;
    }

    if (bracketDepth == 0 &&
        parenDepth == 0 &&
        i + foundSep.length <= len &&
        rule.substring(i, i + foundSep.length) == foundSep) {
      rules.add(rule.substring(segStart, i));
      segStart = i + foundSep.length;
      i += foundSep.length;
      continue;
    }

    i++;
  }

  // 末段。
  rules.add(rule.substring(segStart));

  return RuleSplit(rules, foundSep);
}

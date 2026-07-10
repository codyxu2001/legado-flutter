// JSoup / CSS 解析器。
//
// 对应原 Android `AnalyzeByJSoup.kt`。
// 基于 `package:html`（纯 Dart，五平台一致）实现 JSoup CSS 选择器、
// 旧式 `@` 规则、索引过滤、结果提取、规则组合（&&/||/%%）。
//
// 范围 v2：仅文本阅读链路。不实现 XPath/JsonPath/Regex/JS/WebView。
//
// 已知简化（见 known_differences.md [D52]）：
// - 规则拆分不处理引号内的分隔符（&&/||/%%/@），F1 迁移 RuleAnalyzer 后替换。
// - html package CSS selector 方言与 JSoup 差异（见 [D20]）。

import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

import 'parser.dart';

/// `@css:` 前缀识别后的规则。
class SourceRule {
  SourceRule(String ruleStr) {
    final lower = ruleStr.length >= 5
        ? ruleStr.substring(0, 5).toLowerCase()
        : '';
    if (lower == '@css:') {
      isCss = true;
      elementsRule = ruleStr.substring(5).trim();
    } else {
      isCss = false;
      elementsRule = ruleStr;
    }
  }

  /// 是否为 CSS 选择器模式。
  bool isCss = false;

  /// 剥离前缀后的规则体。
  String elementsRule = '';
}

/// 规则组合拆分结果。
class _SplitResult {
  _SplitResult(this.rules, this.type);

  /// 拆分后的子规则列表。
  final List<String> rules;

  /// 组合类型：`&&` / `||` / `%%` / 空字符串（单规则）。
  final String type;
}

/// 按 `&&` / `||` / `%%` 拆分规则。
///
/// 简化版：不处理引号/括号内的分隔符（原 Android RuleAnalyzer 处理）。
/// F1 迁移 RuleAnalyzer 后替换此实现。
_SplitResult _splitRuleCombine(String rule) {
  const separators = <String>['&&', '||', '%%'];
  for (final sep in separators) {
    if (rule.contains(sep)) {
      return _SplitResult(rule.split(sep), sep);
    }
  }
  return _SplitResult(<String>[rule], '');
}

/// 按 `@` 拆分旧式规则，跳过首部多余 `@`。
List<String> _splitRuleAt(String rule) {
  var trimmed = rule;
  while (trimmed.isNotEmpty && trimmed[0] == '@') {
    trimmed = trimmed.substring(1);
  }
  if (trimmed.isEmpty) return <String>[];
  return trimmed.split('@');
}

/// JSoup / CSS 解析器。
///
/// 实现两种规则模式：
/// 1. **CSS 模式**（`@css:` 前缀）：`querySelectorAll(selector)` + 结果提取。
///    规则格式 `selector@result`，`@result` 可省略（默认 `text`）。
/// 2. **旧式规则模式**（无 `@css:` 前缀）：
///    多层 `@` 分隔，每层 `prefix.value` + 可选索引，
///    最后一层为结果提取（`text`/`ownText`/`html`/`all`/`textNodes`/`@attr`）。
///    前缀支持 `tag.` / `class.` / `id.` / `text.` / `children.` / CSS selector。
///    索引支持 `.N` / `.-N` / `.N:M` / `!N` / `[N:M:S]` / `[!N,M]`。
class JSoupParser implements Parser {
  JSoupParser(Object content) : _root = _parseContent(content);

  final dom.Element _root;

  /// 解析内容为 [dom.Element]。
  static dom.Element _parseContent(Object content) {
    if (content is dom.Element) return content;
    final str = content.toString();
    // XML 内容用 xmlParser 等价行为（html package 自动处理）。
    return html_parser.parse(str).documentElement!;
  }

  @override
  String? getString(String rule) {
    if (rule.isEmpty) return null;
    final list = getStringList(rule);
    if (list.isEmpty) return null;
    if (list.length == 1) return list.first;
    return list.join('\n');
  }

  @override
  List<String> getStringList(String ruleStr) {
    if (ruleStr.isEmpty) return <String>[];

    final sourceRule = SourceRule(ruleStr);

    // 空规则 → 返回 data（script/style 内容）。
    if (sourceRule.elementsRule.isEmpty) {
      final data = _rootData(_root);
      return data != null ? <String>[data] : <String>[];
    }

    final split = _splitRuleCombine(sourceRule.elementsRule);

    final results = <List<String>>[];
    for (final subRule in split.rules) {
      final temp = sourceRule.isCss
          ? _cssGetStringList(subRule)
          : _legacyGetStringList(subRule);
      if (temp != null && temp.isNotEmpty) {
        results.add(temp);
        if (split.type == '||') break;
      }
    }

    if (results.isEmpty) return <String>[];

    // %% 并行合并：按索引交错。
    if (split.type == '%%') {
      final merged = <String>[];
      for (var i = 0; i < results[0].length; i++) {
        for (final temp in results) {
          if (i < temp.length) merged.add(temp[i]);
        }
      }
      return merged;
    }

    // && 或单规则：顺序合并。
    return results.expand((it) => it).toList();
  }

  @override
  List<Object> getElements(String rule) {
    if (rule.isEmpty) return <Object>[];

    final sourceRule = SourceRule(rule);
    if (sourceRule.elementsRule.isEmpty) return <Object>[_root];

    final split = _splitRuleCombine(sourceRule.elementsRule);

    final elementsList = <List<dom.Element>>[];
    for (final subRule in split.rules) {
      final els = sourceRule.isCss
          ? _cssGetElements(subRule)
          : _legacyGetElements(subRule);
      elementsList.add(els);
      if (els.isNotEmpty && split.type == '||') break;
    }

    if (elementsList.isEmpty) return <Object>[];

    if (split.type == '%%') {
      final merged = <dom.Element>[];
      for (var i = 0; i < elementsList[0].length; i++) {
        for (final es in elementsList) {
          if (i < es.length) merged.add(es[i]);
        }
      }
      return merged;
    }

    return elementsList.expand((it) => it).toList();
  }

  // ===== CSS 模式 =====

  /// CSS 模式提取字符串列表。
  ///
  /// 规则格式 `selector@result` 或 `selector`（默认 text）。
  List<String>? _cssGetStringList(String rule) {
    final atIndex = rule.lastIndexOf('@');
    final String selector;
    final String lastRule;
    if (atIndex > 0) {
      selector = rule.substring(0, atIndex);
      lastRule = rule.substring(atIndex + 1);
    } else {
      selector = rule;
      lastRule = 'text';
    }
    if (selector.isEmpty) return null;
    final elements = _root.querySelectorAll(selector);
    return _extractResult(elements, lastRule);
  }

  /// CSS 模式获取元素列表。
  List<dom.Element> _cssGetElements(String rule) {
    final elements = _root.querySelectorAll(rule);
    return elements;
  }

  // ===== 旧式规则模式 =====

  /// 旧式规则提取字符串列表。
  List<String>? _legacyGetStringList(String ruleStr) {
    if (ruleStr.isEmpty) return null;

    var elements = <dom.Element>[_root];

    final rules = _splitRuleAt(ruleStr);
    if (rules.isEmpty) return null;

    final last = rules.length - 1;
    for (var i = 0; i < last; i++) {
      final next = <dom.Element>[];
      for (final el in elements) {
        next.addAll(_getElementsSingle(el, rules[i]));
      }
      elements = next;
    }
    if (elements.isEmpty) return null;
    return _extractResult(elements, rules[last]);
  }

  /// 旧式规则获取元素列表。
  List<dom.Element> _legacyGetElements(String ruleStr) {
    final rules = _splitRuleAt(ruleStr);
    if (rules.isEmpty) return <dom.Element>[];

    var elements = <dom.Element>[_root];
    for (final r in rules) {
      final next = <dom.Element>[];
      for (final el in elements) {
        next.addAll(_getElementsSingle(el, r));
      }
      elements = next;
    }
    return elements;
  }

  /// 按单层规则获取元素（含索引过滤）。
  ///
  /// 规则格式 `prefix.value[index]` 或 `prefix.value.N`。
  List<dom.Element> _getElementsSingle(dom.Element temp, String rule) {
    final parsed = _parseSingleRule(rule);
    final elements = _selectByPrefix(temp, parsed.beforeRule);
    return _applyIndex(elements, parsed);
  }

  /// 解析单层规则：分离前缀规则和索引。
  _ParsedRule _parseSingleRule(String rule) {
    final trimmed = rule.trim();
    if (trimmed.isEmpty) {
      return _ParsedRule(
        beforeRule: '',
        split: ' ',
        indexes: <int>[],
        ranges: <_Range>[],
      );
    }

    // [] 式索引：tag.div[0:3] 或 tag.div[!0,2]
    final bracketIndex = trimmed.lastIndexOf('[');
    if (bracketIndex >= 0 && trimmed.endsWith(']')) {
      final beforeRule = trimmed.substring(0, bracketIndex);
      final indexPart = trimmed.substring(bracketIndex + 1, trimmed.length - 1);
      return _parseBracketIndex(indexPart, beforeRule);
    }

    // 旧式索引：.N / .-N / .N:M / !N / :N:M
    return _parseLegacyIndex(trimmed);
  }

  /// 解析 [] 式索引。
  _ParsedRule _parseBracketIndex(String indexPart, String beforeRule) {
    var split = '.';
    var exclude = false;
    var body = indexPart;

    if (body.startsWith('!')) {
      exclude = true;
      split = '!';
      body = body.substring(1);
    }

    final indexes = <int>[];
    final ranges = <_Range>[];

    for (final part in body.split(',')) {
      final seg = part.trim();
      if (seg.isEmpty) continue;
      final colonIdx = seg.indexOf(':');
      if (colonIdx >= 0) {
        // 区间 start:end 或 start:end:step
        final startStr = seg.substring(0, colonIdx);
        final rest = seg.substring(colonIdx + 1);
        final stepStr = rest.contains(':')
            ? rest.substring(rest.indexOf(':') + 1)
            : '1';
        final endStr = rest.contains(':')
            ? rest.substring(0, rest.indexOf(':'))
            : rest;
        final start = startStr.isEmpty ? 0 : int.parse(startStr);
        final end = endStr.isEmpty ? null : int.parse(endStr);
        final step = stepStr.isEmpty ? 1 : int.parse(stepStr);
        ranges.add(_Range(start: start, end: end, step: step));
      } else {
        indexes.add(int.parse(seg));
      }
    }

    return _ParsedRule(
      beforeRule: beforeRule,
      split: exclude ? '!' : split,
      indexes: indexes,
      ranges: ranges,
    );
  }

  /// 解析旧式索引（.N / .-N / .N:M / !N）。
  _ParsedRule _parseLegacyIndex(String rule) {
    // 逆向查找索引部分的起始分隔符（. 或 !）。
    var i = rule.length - 1;
    var foundDigit = false;

    while (i >= 0) {
      final c = rule[i];
      if (c == ' ') {
        break;
      }
      if (_isDigitOrMinus(c)) {
        foundDigit = true;
        i--;
        continue;
      }
      if (c == ':' && foundDigit) {
        i--;
        continue;
      }
      if ((c == '.' || c == '!') && foundDigit) {
        final beforeRule = rule.substring(0, i);
        final indexStr = rule.substring(i + 1);
        return _parseLegacyIndexStr(indexStr, beforeRule, c);
      }
      break;
    }

    // 无索引。
    return _ParsedRule(
      beforeRule: rule,
      split: ' ',
      indexes: <int>[],
      ranges: <_Range>[],
    );
  }

  /// 解析旧式索引字符串。
  _ParsedRule _parseLegacyIndexStr(
    String indexStr,
    String beforeRule,
    String splitChar,
  ) {
    final indexes = <int>[];

    // 旧式写法中 : 分隔多个独立索引（非区间）。
    // 例如 .0:2 选择第 0 和第 2 个元素。
    for (final part in indexStr.split(':')) {
      if (part.isEmpty) continue;
      indexes.add(int.parse(part));
    }
    return _ParsedRule(
      beforeRule: beforeRule,
      split: splitChar,
      indexes: indexes,
      ranges: <_Range>[],
    );
  }

  bool _isDigitOrMinus(String c) =>
      (c.codeUnitAt(0) >= 0x30 && c.codeUnitAt(0) <= 0x39) || c == '-';

  /// 按前缀选择元素。
  List<dom.Element> _selectByPrefix(dom.Element temp, String beforeRule) {
    if (beforeRule.isEmpty) return temp.children;

    if (beforeRule == 'children') {
      return temp.children;
    }

    final dotIdx = beforeRule.indexOf('.');
    if (dotIdx > 0) {
      final prefix = beforeRule.substring(0, dotIdx);
      final value = beforeRule.substring(dotIdx + 1);
      switch (prefix) {
        case 'children':
          return temp.children;
        case 'class':
          return temp.getElementsByClassName(value);
        case 'tag':
          return temp.getElementsByTagName(value);
        case 'id':
          final el = temp.querySelector('#$value');
          return el != null ? <dom.Element>[el] : <dom.Element>[];
        case 'text':
          return temp.querySelectorAll('*').where((e) {
            return e.text.contains(value);
          }).toList();
        default:
          // 其他当作 CSS selector。
          return temp.querySelectorAll(beforeRule);
      }
    }

    // 无前缀分隔符，当作 CSS selector。
    return temp.querySelectorAll(beforeRule);
  }

  /// 应用索引过滤。
  List<dom.Element> _applyIndex(
    List<dom.Element> elements,
    _ParsedRule parsed,
  ) {
    if (parsed.indexes.isEmpty && parsed.ranges.isEmpty) {
      return elements;
    }

    final len = elements.length;
    final indexSet = <int>{};

    for (final idx in parsed.indexes) {
      if (idx >= 0 && idx < len) {
        indexSet.add(idx);
      } else if (idx < 0 && len >= -idx) {
        indexSet.add(idx + len);
      }
    }

    for (final r in parsed.ranges) {
      var start = r.start;
      var end = r.end ?? (len - 1);
      final step = r.step;

      if (start < 0) start += len;
      if (end < 0) end += len;

      if (start < 0) start = 0;
      if (start >= len) start = len - 1;
      if (end < 0) end = 0;
      if (end >= len) end = len - 1;

      if (start == end || step.abs() >= len) {
        indexSet.add(start);
        continue;
      }

      final actualStep = step > 0 ? step : (step + len > 0 ? step + len : 1);
      if (end > start) {
        for (var i = start; i <= end; i += actualStep) {
          indexSet.add(i);
        }
      } else {
        for (var i = start; i >= end; i -= actualStep) {
          indexSet.add(i);
        }
      }
    }

    if (parsed.split == '!') {
      final exclude = indexSet;
      return elements
          .asMap()
          .entries
          .where((e) => !exclude.contains(e.key))
          .map((e) => e.value)
          .toList();
    }

    // 选择模式：保持插入顺序（支持反转等场景）。
    return indexSet.map((i) => elements[i]).toList();
  }

  /// 根据最后一个规则提取内容。
  List<String> _extractResult(List<dom.Element> elements, String lastRule) {
    final result = <String>[];
    switch (lastRule) {
      case 'text':
        for (final el in elements) {
          final text = el.text.trim();
          if (text.isNotEmpty) result.add(text);
        }
      case 'textNodes':
        for (final el in elements) {
          final texts = <String>[];
          for (final node in el.nodes) {
            if (node is dom.Text) {
              final t = node.text.trim();
              if (t.isNotEmpty) texts.add(t);
            }
          }
          if (texts.isNotEmpty) result.add(texts.join('\n'));
        }
      case 'ownText':
        for (final el in elements) {
          final text = _ownText(el);
          if (text.isNotEmpty) result.add(text);
        }
      case 'html':
        for (final el in elements) {
          el.querySelectorAll('script').forEach((s) => s.remove());
          el.querySelectorAll('style').forEach((s) => s.remove());
        }
        final html = elements.map((e) => e.outerHtml).join();
        if (html.isNotEmpty) result.add(html);
      case 'all':
        final html = elements.map((e) => e.outerHtml).join();
        if (html.isNotEmpty) result.add(html);
      default:
        // 属性提取：attr 或 @attr。
        final attrName = lastRule.startsWith('@')
            ? lastRule.substring(1)
            : lastRule;
        for (final el in elements) {
          final url = el.attributes[attrName] ?? '';
          if (url.isNotEmpty && !result.contains(url)) result.add(url);
        }
    }
    return result;
  }

  /// 获取元素自身文本（不含后代）。
  String _ownText(dom.Element el) {
    final buf = StringBuffer();
    for (final node in el.nodes) {
      if (node is dom.Text) {
        buf.write(node.text);
      }
    }
    return buf.toString().trim();
  }

  /// 获取元素 data（script/style 内容）。
  String? _rootData(dom.Element el) {
    final script = el.querySelector('script');
    if (script != null) {
      for (final child in script.nodes) {
        if (child is dom.Text) return child.text;
      }
    }
    final style = el.querySelector('style');
    if (style != null) {
      for (final child in style.nodes) {
        if (child is dom.Text) return child.text;
      }
    }
    return null;
  }
}

/// 单层规则解析结果。
class _ParsedRule {
  _ParsedRule({
    required this.beforeRule,
    required this.split,
    required this.indexes,
    required this.ranges,
  });

  /// 索引前的前置规则。
  final String beforeRule;

  /// 索引分隔符：`.` 选择 / `!` 排除 / ` ` 无索引。
  final String split;

  /// 单个索引列表。
  final List<int> indexes;

  /// 区间索引列表。
  final List<_Range> ranges;
}

/// 索引区间。
class _Range {
  _Range({required this.start, this.end, required this.step});

  final int start;
  final int? end;
  final int step;
}

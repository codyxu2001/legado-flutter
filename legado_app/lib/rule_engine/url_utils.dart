// URL 工具函数。
//
// 对应原 Android `utils/NetworkUtils.kt` 中 URL 处理相关方法：
// - getAbsoluteURL
// - getBaseUrl
// - getSubDomain
// - encodedQuery / encodedForm
//
// 纯 Dart 实现，不依赖 dart:io / package:flutter，
// 满足 rule_engine 模块边界约束。
//
// 范围 v2：仅书源请求构建所需的最小集合；
// PublicSuffixDatabase（Google Guava）暂以简化规则替代，
// 差异见 known_differences.md（D52）。

import 'dart:convert';

import 'legacy_charset.dart';

/// 判断字符串是否为绝对 URL（http/https 开头，大小写不敏感）。
bool isAbsUrl(String url) =>
    url.startsWith('http://') ||
    url.startsWith('https://') ||
    url.startsWith('HTTP://') ||
    url.startsWith('HTTPS://') ||
    url.startsWith('Http://') ||
    url.startsWith('Https://');

/// 判断字符串是否为 data: URL。
bool isDataUrl(String url) =>
    url.startsWith('data:') || url.startsWith('DATA:');

/// 判断字符串是否为 IP 地址（IPv4 简化判断）。
bool isIPAddress(String host) {
  final parts = host.split('.');
  if (parts.length != 4) return false;
  for (final p in parts) {
    final n = int.tryParse(p);
    if (n == null || n < 0 || n > 255) return false;
  }
  return true;
}

/// 判断字符是否为 16 进制字符。
bool _isDigit16Char(String c) {
  return (c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57) || // 0-9
      (c.codeUnitAt(0) >= 65 && c.codeUnitAt(0) <= 70) || // A-F
      (c.codeUnitAt(0) >= 97 && c.codeUnitAt(0) <= 102); // a-f
}

/// query 中无需编码的字符集（对齐 NetworkUtils.notNeedEncodingQuery）。
// 0-9a-zA-Z 以及 !*'();:@&=+$,/?#[]
bool _isQuerySafe(String char) {
  final c = char.codeUnitAt(0);
  if ((c >= 48 && c <= 57) || // 0-9
      (c >= 65 && c <= 90) || // A-Z
      (c >= 97 && c <= 122)) {
    return true;
  }
  return "!*'();:@&=+\$,/?#[]".contains(char);
}

/// form 中无需编码的字符集（对齐 NetworkUtils.notNeedEncodingForm）。
// 0-9a-zA-Z 以及 !*'()-._~（RFC 3986 unreserved）
bool _isFormSafe(String char) {
  final c = char.codeUnitAt(0);
  if ((c >= 48 && c <= 57) || // 0-9
      (c >= 65 && c <= 90) || // A-Z
      (c >= 97 && c <= 122)) {
    return true;
  }
  return "!*'()-._~".contains(char);
}

/// 判断 query 字符串是否已 URL 编码。
///
/// 对应 Kotlin `NetworkUtils.encodedQuery`。
bool encodedQuery(String str) {
  var i = 0;
  while (i < str.length) {
    final c = str[i];
    if (_isQuerySafe(c)) {
      i++;
      continue;
    }
    if (c == '%' && i + 2 < str.length) {
      final c1 = str[i + 1];
      final c2 = str[i + 2];
      if (_isDigit16Char(c1) && _isDigit16Char(c2)) {
        i += 3;
        continue;
      }
    }
    return false;
  }
  return true;
}

/// 判断 form 字段值是否已 URL 编码。
///
/// 对应 Kotlin `NetworkUtils.encodedForm`。
bool encodedForm(String str) {
  var i = 0;
  while (i < str.length) {
    final c = str[i];
    if (_isFormSafe(c)) {
      i++;
      continue;
    }
    if (c == '%' && i + 2 < str.length) {
      final c1 = str[i + 1];
      final c2 = str[i + 2];
      if (_isDigit16Char(c1) && _isDigit16Char(c2)) {
        i += 3;
        continue;
      }
    }
    return false;
  }
  return true;
}

/// 获取绝对 URL。
///
/// 对应 Kotlin `NetworkUtils.getAbsoluteURL(baseURL, relativePath)`。
/// [baseUrl] 基础 URL（可为空）。
/// [relativePath] 相对或绝对路径。
///
/// 规则：
/// - baseUrl 为空 → 返回 relativePath.trim()
/// - relativePath 是绝对 URL → 直接返回
/// - relativePath 是 data: URL → 直接返回
/// - relativePath 以 "javascript" 开头 → 返回空串
/// - 否则用 Uri.resolve 拼接
String getAbsoluteURL(String? baseUrl, String relativePath) {
  final trimmed = relativePath.trim();
  if (baseUrl == null || baseUrl.isEmpty) return trimmed;
  if (isAbsUrl(trimmed)) return trimmed;
  if (isDataUrl(trimmed)) return trimmed;
  if (trimmed.startsWith('javascript')) return '';

  try {
    final base = baseUrl.split(',').first;
    return Uri.parse(base).resolve(trimmed).toString();
  } catch (_) {
    return trimmed;
  }
}

/// 获取 URL 的 base（scheme://host[:port]）。
///
/// 对应 Kotlin `NetworkUtils.getBaseUrl`。
/// 非 http/https 开头返回 null。
String? getBaseUrl(String? url) {
  if (url == null) return null;
  final lower = url.toLowerCase();
  if (!lower.startsWith('http://') && !lower.startsWith('https://')) {
    return null;
  }
  final index = url.indexOf('/', 9);
  return index == -1 ? url : url.substring(0, index);
}

/// 获取子域名（用于 cookie 保存/读取）。
///
/// 对应 Kotlin `NetworkUtils.getSubDomain`。
/// 简化实现：去掉首个 `www.` 前缀；不使用 PublicSuffixDatabase。
/// 差异见 known_differences.md（D52）。
String getSubDomain(String url) {
  final base = getBaseUrl(url);
  if (base == null) return url;
  try {
    final uri = Uri.parse(base);
    final host = uri.host;
    if (isIPAddress(host)) return host;
    // 简化：仅去除 www. 前缀
    if (host.toLowerCase().startsWith('www.')) {
      return host.substring(4);
    }
    return host;
  } catch (_) {
    return base;
  }
}

/// 编码 query 字符串。
///
/// 对应 Kotlin `encodeParams(params, charset, isQuery=true)`。
/// 若已编码则原样返回，否则用 UTF-8 编码。
String encodeQuery(String params, String? charset) {
  if (charset != null && charset.toLowerCase() != 'utf-8') {
    // 非 UTF-8 编码：D6 暂仅支持 UTF-8，差异见 known_differences.md（D53）
    return _encodeParamsGeneric(params, charset, isQuery: true);
  }
  if (encodedQuery(params)) return params;
  return Uri.encodeQueryComponent(params);
}

/// 编码 form 字段。
///
/// 对应 Kotlin `encodeParams(params, charset, isQuery=false)`。
String encodeForm(String params, String? charset) {
  if (charset != null &&
      charset.toLowerCase() != 'utf-8' &&
      charset.toLowerCase() != 'escape') {
    return _encodeParamsGeneric(params, charset, isQuery: false);
  }
  // 逐字段处理
  final result = <String>[];
  for (final pair in params.split('&')) {
    if (pair.isEmpty) continue;
    final eq = pair.indexOf('=');
    String key;
    String? value;
    if (eq == -1) {
      key = pair;
      value = null;
    } else {
      key = pair.substring(0, eq);
      value = pair.substring(eq + 1);
    }
    final encodedKey = encodedForm(key) ? key : Uri.encodeQueryComponent(key);
    if (value != null) {
      final encodedValue = encodedForm(value)
          ? value
          : Uri.encodeQueryComponent(value);
      result.add('$encodedKey=$encodedValue');
    } else {
      result.add(encodedKey);
    }
  }
  return result.join('&');
}

/// 使用 Android AnalyzeUrl 支持的指定 charset 编码 query/form。
String _encodeParamsGeneric(
  String params,
  String? charset, {
  required bool isQuery,
}) {
  if (isQuery) {
    return _percentEncode(params, charset, _isQuerySafe);
  }
  final result = <String>[];
  for (final pair in params.split('&')) {
    if (pair.isEmpty) continue;
    final equals = pair.indexOf('=');
    final key = equals < 0 ? pair : pair.substring(0, equals);
    final value = equals < 0 ? null : pair.substring(equals + 1);
    final encodedKey = _percentEncode(key, charset, _isFormSafe);
    result.add(
      value == null
          ? encodedKey
          : '$encodedKey=${_percentEncode(value, charset, _isFormSafe)}',
    );
  }
  return result.join('&');
}

String _percentEncode(
  String value,
  String? charset,
  bool Function(String character) isSafe,
) {
  final output = StringBuffer();
  for (final rune in value.runes) {
    final character = String.fromCharCode(rune);
    if (rune < 0x80 && isSafe(character)) {
      output.write(character);
      continue;
    }
    if (rune == 0x20) {
      output.write('+');
      continue;
    }
    for (final byte in encodeLegacyCharset(character, charset)) {
      output
        ..write('%')
        ..write(byte.toRadixString(16).toUpperCase().padLeft(2, '0'));
    }
  }
  return output.toString();
}

/// 判断字符串是否为 JSON 对象。
bool isJsonObject(String str) {
  final s = str.trim();
  return s.startsWith('{') && s.endsWith('}');
}

/// 判断字符串是否为 JSON 数组。
bool isJsonArray(String str) {
  final s = str.trim();
  return s.startsWith('[') && s.endsWith(']');
}

/// 判断字符串是否为 JSON。
bool isJson(String str) => isJsonObject(str) || isJsonArray(str);

/// 判断字符串是否为 XML。
bool isXml(String str) {
  final s = str.trim().toLowerCase();
  return s.startsWith('<?xml') || s.startsWith('<!doctype html');
}

/// 将字符串转为 UTF-8 字节列表（供 hex 编码等使用）。
List<int> toUtf8Bytes(String str) => utf8.encode(str);

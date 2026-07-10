// url_utils 单元测试。
//
// 对应原 Android NetworkUtils.kt 的 URL 处理方法。

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/rule_engine/url_utils.dart';

void main() {
  group('isAbsUrl', () {
    test('http/https 绝对 URL', () {
      expect(isAbsUrl('http://example.com'), isTrue);
      expect(isAbsUrl('https://example.com'), isTrue);
      expect(isAbsUrl('HTTP://EXAMPLE.COM'), isTrue);
      expect(isAbsUrl('Https://example.com'), isTrue);
    });

    test('非绝对 URL', () {
      expect(isAbsUrl('/path/to'), isFalse);
      expect(isAbsUrl('relative/path'), isFalse);
      expect(isAbsUrl('ftp://example.com'), isFalse);
    });
  });

  group('isDataUrl', () {
    test('data: URL', () {
      expect(isDataUrl('data:text/plain;base64,SGVsbG8='), isTrue);
      expect(isDataUrl('DATA:text/plain,hello'), isTrue);
    });

    test('非 data: URL', () {
      expect(isDataUrl('http://example.com'), isFalse);
    });
  });

  group('isIPAddress', () {
    test('有效 IPv4', () {
      expect(isIPAddress('192.168.1.1'), isTrue);
      expect(isIPAddress('127.0.0.1'), isTrue);
      expect(isIPAddress('8.8.8.8'), isTrue);
    });

    test('无效 IP', () {
      expect(isIPAddress('example.com'), isFalse);
      expect(isIPAddress('192.168.1.256'), isFalse);
      expect(isIPAddress('192.168.1'), isFalse);
    });
  });

  group('getAbsoluteURL', () {
    test('空 baseUrl 返回 relativePath', () {
      expect(getAbsoluteURL(null, '/path'), '/path');
      expect(getAbsoluteURL('', '/path'), '/path');
    });

    test('relativePath 是绝对 URL 直接返回', () {
      expect(
        getAbsoluteURL('http://example.com', 'https://other.com/page'),
        'https://other.com/page',
      );
    });

    test('relativePath 是 data: URL 直接返回', () {
      expect(
        getAbsoluteURL('http://example.com', 'data:text/plain,hello'),
        'data:text/plain,hello',
      );
    });

    test('javascript: 返回空串', () {
      expect(getAbsoluteURL('http://example.com', 'javascript:void(0)'), '');
    });

    test('相对路径拼接', () {
      expect(
        getAbsoluteURL('http://example.com/base/', '../page'),
        'http://example.com/page',
      );
    });

    test('baseUrl 含逗号取首段', () {
      expect(
        getAbsoluteURL('http://example.com/base,{"method":"POST"}', 'page'),
        'http://example.com/page',
      );
    });
  });

  group('getBaseUrl', () {
    test('标准 http URL', () {
      expect(getBaseUrl('http://example.com/path/to'), 'http://example.com');
      expect(
        getBaseUrl('https://example.com:8080/path'),
        'https://example.com:8080',
      );
    });

    test('无路径的 URL', () {
      expect(getBaseUrl('http://example.com'), 'http://example.com');
    });

    test('非 http/https 返回 null', () {
      expect(getBaseUrl('ftp://example.com'), isNull);
      expect(getBaseUrl(null), isNull);
      expect(getBaseUrl('/path/to'), isNull);
    });
  });

  group('getSubDomain', () {
    test('www 前缀去除', () {
      expect(getSubDomain('http://www.example.com/path'), 'example.com');
    });

    test('IP 直接返回', () {
      expect(getSubDomain('http://192.168.1.1/path'), '192.168.1.1');
    });

    test('非 www 前缀保留', () {
      expect(getSubDomain('http://api.example.com/path'), 'api.example.com');
    });

    test('无效 URL 返回原串', () {
      expect(getSubDomain('not-a-url'), 'not-a-url');
    });
  });

  group('encodedQuery / encodedForm', () {
    test('已编码的 query', () {
      expect(encodedQuery('key=value&foo=bar'), isTrue);
      expect(encodedQuery('name=%E4%B8%AD%E6%96%87'), isTrue);
    });

    test('未编码的 query', () {
      expect(encodedQuery('name=中文'), isFalse);
      expect(encodedQuery('key=a b'), isFalse);
    });

    test('已编码的 form（仅 unreserved 字符）', () {
      // Kotlin notNeedEncodingForm: 0-9a-zA-Z 和 *-._（不含 = &）
      expect(encodedForm('simple'), isTrue);
      expect(encodedForm('a-b_c.d'), isTrue);
    });

    test('未编码的 form', () {
      // = 不在 form safe set 中（与 Kotlin 一致）
      expect(encodedForm('key=value'), isFalse);
      expect(encodedForm('name=中文'), isFalse);
    });
  });

  group('encodeQuery', () {
    test('已编码原样返回', () {
      expect(encodeQuery('key=value', null), 'key=value');
    });

    test('未编码进行编码', () {
      final result = encodeQuery('name=中文', null);
      expect(result.contains('%'), isTrue);
    });
  });

  group('encodeForm', () {
    test('简单 form 编码', () {
      final result = encodeForm('key=value&foo=bar', null);
      expect(result, 'key=value&foo=bar');
    });

    test('中文 form 编码', () {
      final result = encodeForm('name=中文', null);
      expect(result.contains('%'), isTrue);
    });

    test('空值字段', () {
      final result = encodeForm('key=&foo=bar', null);
      expect(result, 'key=&foo=bar');
    });

    test('无等号字段', () {
      final result = encodeForm('flag&foo=bar', null);
      expect(result.contains('flag'), isTrue);
    });
  });

  group('isJson / isJsonObject / isJsonArray / isXml', () {
    test('isJsonObject', () {
      expect(isJsonObject('{"a":1}'), isTrue);
      expect(isJsonObject('{}'), isTrue);
      expect(isJsonObject('[1,2]'), isFalse);
      expect(isJsonObject('  {"a":1}  '), isTrue);
    });

    test('isJsonArray', () {
      expect(isJsonArray('[1,2]'), isTrue);
      expect(isJsonArray('[]'), isTrue);
      expect(isJsonArray('{"a":1}'), isFalse);
    });

    test('isJson', () {
      expect(isJson('{"a":1}'), isTrue);
      expect(isJson('[1,2]'), isTrue);
      expect(isJson('plain text'), isFalse);
    });

    test('isXml', () {
      expect(isXml('<?xml version="1.0"?><root/>'), isTrue);
      expect(isXml('<!DOCTYPE html><html></html>'), isTrue);
      expect(isXml('plain text'), isFalse);
    });
  });
}

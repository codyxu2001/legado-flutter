// AnalyzeUrl 单元测试。
//
// 覆盖 URL 规则解析的各种场景：
// - 纯 URL（无选项）
// - URL + JSON 选项（method/headers/body/charset/retry/webView 等）
// - GET query 编码
// - POST form / json body
// - page 占位替换
// - 绝对/相对 URL 拼接
// - 外部 headerMapF

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/rule_engine/analyze_url.dart';
import 'package:legado_app/rule_engine/request_method.dart';

void main() {
  group('AnalyzeUrl - 纯 URL', () {
    test('无选项的 GET URL', () {
      final result = AnalyzeUrl('http://example.com/search').parse();
      expect(result.url, 'http://example.com/search');
      expect(result.urlNoQuery, 'http://example.com/search');
      expect(result.method, RequestMethod.get);
      expect(result.headerMap, isEmpty);
      expect(result.body, isNull);
      expect(result.retry, 0);
      expect(result.useWebView, isFalse);
    });

    test('相对 URL 拼接 baseUrl', () {
      final result = AnalyzeUrl(
        '/search',
        baseUrl: 'http://example.com',
      ).parse();
      expect(result.url, 'http://example.com/search');
    });

    test('绝对 URL 忽略 baseUrl', () {
      final result = AnalyzeUrl(
        'https://other.com/page',
        baseUrl: 'http://example.com',
      ).parse();
      expect(result.url, 'https://other.com/page');
    });
  });

  group('AnalyzeUrl - method 选项', () {
    test('POST 方法', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"method":"POST"}',
      ).parse();
      expect(result.method, RequestMethod.post);
      expect(result.isPost, isTrue);
    });

    test('HEAD 方法', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"method":"HEAD"}',
      ).parse();
      expect(result.method, RequestMethod.head);
      expect(result.isHead, isTrue);
    });

    test('GET 方法（显式）', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"method":"GET"}',
      ).parse();
      expect(result.method, RequestMethod.get);
    });

    test('小写 method 转大写', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"method":"post"}',
      ).parse();
      expect(result.method, RequestMethod.post);
    });

    test('未知 method 回退 GET', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"method":"DELETE"}',
      ).parse();
      expect(result.method, RequestMethod.get);
    });
  });

  group('AnalyzeUrl - headers', () {
    test('JSON 选项中的 headers', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"method":"POST","headers":{"Content-Type":"application/json","Token":"abc"}}',
      ).parse();
      expect(result.headerMap['Content-Type'], 'application/json');
      expect(result.headerMap['Token'], 'abc');
    });

    test('外部 headerMapF 合并', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"method":"POST","headers":{"X-Custom":"1"}}',
        headerMapF: {'User-Agent': 'Test/1.0'},
      ).parse();
      expect(result.headerMap['User-Agent'], 'Test/1.0');
      expect(result.headerMap['X-Custom'], '1');
    });

    test('proxy 字段从 headerMap 中移除', () {
      final result = AnalyzeUrl(
        'http://example.com/api',
        headerMapF: {'proxy': '127.0.0.1:8080', 'X-Test': '1'},
      ).parse();
      expect(result.headerMap.containsKey('proxy'), isFalse);
      expect(result.headerMap['X-Test'], '1');
    });
  });

  group('AnalyzeUrl - body', () {
    test('POST JSON body', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"method":"POST","body":"{\\"key\\":\\"value\\"}","headers":{"Content-Type":"application/json"}}',
      ).parse();
      expect(result.body, isNotNull);
      expect(result.bodyIsJson, isTrue);
      expect(result.encodedForm, isNull);
    });

    test('POST form body（无 Content-Type）', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"method":"POST","body":"key=value&foo=bar"}',
      ).parse();
      expect(result.body, 'key=value&foo=bar');
      expect(result.encodedForm, isNotNull);
      expect(result.bodyIsJson, isFalse);
    });

    test('POST XML body', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"method":"POST","body":"<?xml version=\\"1.0\\"?><root/>"}',
      ).parse();
      expect(result.bodyIsXml, isTrue);
      expect(result.encodedForm, isNull);
    });
  });

  group('AnalyzeUrl - charset', () {
    test('指定 charset', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"charset":"gbk"}',
      ).parse();
      expect(result.charset, 'gbk');
    });

    test('charset 为 null', () {
      final result = AnalyzeUrl('http://example.com/api').parse();
      expect(result.charset, isNull);
    });
  });

  group('AnalyzeUrl - retry', () {
    test('指定 retry', () {
      final result = AnalyzeUrl('http://example.com/api,{"retry":3}').parse();
      expect(result.retry, 3);
    });

    test('retry 字符串形式', () {
      final result = AnalyzeUrl('http://example.com/api,{"retry":"2"}').parse();
      expect(result.retry, 2);
    });

    test('默认 retry 为 0', () {
      final result = AnalyzeUrl('http://example.com/api').parse();
      expect(result.retry, 0);
    });
  });

  group('AnalyzeUrl - webView', () {
    test('webView=true', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"webView":true}',
      ).parse();
      expect(result.useWebView, isTrue);
    });

    test('webView 非空字符串', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"webView":"1"}',
      ).parse();
      expect(result.useWebView, isTrue);
    });

    test('webView=false', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"webView":false}',
      ).parse();
      expect(result.useWebView, isFalse);
    });

    test('webJs', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"webView":true,"webJs":"document.title"}',
      ).parse();
      expect(result.useWebView, isTrue);
      expect(result.webJs, 'document.title');
    });

    test('webViewDelayTime', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"webView":true,"webViewDelayTime":3000}',
      ).parse();
      expect(result.webViewDelayTime, 3000);
    });
  });

  group('AnalyzeUrl - page 替换', () {
    test('<page,page2> 替换为第 1 页', () {
      final result = AnalyzeUrl(
        'http://example.com/search/<1,2,3>',
        page: 1,
      ).parse();
      expect(result.url, 'http://example.com/search/1');
    });

    test('<page,page2> 替换为第 2 页', () {
      final result = AnalyzeUrl(
        'http://example.com/search/<1,2,3>',
        page: 2,
      ).parse();
      expect(result.url, 'http://example.com/search/2');
    });

    test('页码超出范围取最后一页', () {
      final result = AnalyzeUrl(
        'http://example.com/search/<1,2,3>',
        page: 5,
      ).parse();
      expect(result.url, 'http://example.com/search/3');
    });

    test('无 page 参数不替换（保留占位符）', () {
      final result = AnalyzeUrl('http://example.com/search/<1,2,3>').parse();
      // page 为 null 时 Kotlin 的 page?.let 不执行，占位符保留
      expect(result.url, 'http://example.com/search/<1,2,3>');
    });
  });

  group('AnalyzeUrl - 其他选项', () {
    test('type 字段', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"type":"base64"}',
      ).parse();
      expect(result.type, 'base64');
    });

    test('dnsIp 字段', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"dnsIp":"8.8.8.8"}',
      ).parse();
      expect(result.dnsIp, '8.8.8.8');
    });

    test('bodyJs 字段', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"bodyJs":"result.replace(/a/g,\'b\')"}',
      ).parse();
      expect(result.bodyJs, isNotNull);
    });

    test('serverID 字段', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{"serverID":12345}',
      ).parse();
      expect(result.serverID, 12345);
    });
  });

  group('AnalyzeUrl - 选项 JSON 格式', () {
    test('JSON 前后空白容忍', () {
      final result = AnalyzeUrl(
        'http://example.com/api, {"method":"POST"} ',
      ).parse();
      expect(result.method, RequestMethod.post);
    });

    test('非法 JSON 回退默认值', () {
      final result = AnalyzeUrl(
        'http://example.com/api,{invalid json}',
      ).parse();
      expect(result.method, RequestMethod.get);
      expect(result.url, 'http://example.com/api');
    });

    test('完整选项', () {
      final result = AnalyzeUrl(
        'http://example.com/search,{"method":"POST","headers":{"Content-Type":"application/json"},"body":"{\\"q\\":\\"test\\"}","charset":"utf-8","retry":2,"webView":false}',
      ).parse();
      expect(result.method, RequestMethod.post);
      expect(result.headerMap['Content-Type'], 'application/json');
      expect(result.bodyIsJson, isTrue);
      expect(result.charset, 'utf-8');
      expect(result.retry, 2);
      expect(result.useWebView, isFalse);
    });
  });

  group('AnalyzeUrl - GET query', () {
    test('GET URL 含 query', () {
      final result = AnalyzeUrl(
        'http://example.com/search?q=test&page=1',
      ).parse();
      expect(result.urlNoQuery, 'http://example.com/search');
      expect(result.method, RequestMethod.get);
    });

    test('GET URL 无 query', () {
      final result = AnalyzeUrl('http://example.com/search').parse();
      expect(result.urlNoQuery, 'http://example.com/search');
    });
  });

  group('AnalyzeUrl - baseUrl 更新', () {
    test('解析后 baseUrl 更新为 URL 的 base', () {
      final result = AnalyzeUrl(
        'http://other.com/api',
        baseUrl: 'http://example.com',
      ).parse();
      expect(result.baseUrl, 'http://other.com');
    });

    test('domain 提取', () {
      final result = AnalyzeUrl('http://www.example.com/search').parse();
      expect(result.domain, 'example.com');
    });
  });

  group('AnalyzeUrl - JS stub', () {
    test('@js: 块不执行（保留原字符串）', () {
      // D6 stub: JS 不执行，URL 保留
      final result = AnalyzeUrl(
        'http://example.com/@js:java.get("http://other.com")',
      ).parse();
      // JS 不执行，URL 原样（但会被当作 URL 处理）
      expect(result.url, contains('example.com'));
    });

    test('<js></js> 块不执行', () {
      final result = AnalyzeUrl(
        'http://example.com/search<js>java.baseUrl</js>',
      ).parse();
      // JS 不执行，保留原字符串
      expect(result.url, contains('example.com'));
    });

    test('{{js}} 块不执行', () {
      final result = AnalyzeUrl(
        'http://example.com/{{java.key}}',
        key: 'test',
      ).parse();
      // JS 不执行，{{...}} 保留
      expect(result.url, contains('{{'));
    });
  });

  group('UrlOption', () {
    test('fromJson 解析完整选项', () {
      final option = UrlOption.fromJson({
        'method': 'POST',
        'charset': 'utf-8',
        'headers': {'Content-Type': 'application/json'},
        'body': '{"key":"value"}',
        'retry': 3,
        'webView': true,
        'webJs': 'document.title',
        'dnsIp': '8.8.8.8',
        'js': 'java.ajax(url)',
        'bodyJs': 'result.replace(/a/g,"b")',
        'serverID': 99,
        'webViewDelayTime': 2000,
      });
      expect(option.method, 'POST');
      expect(option.charset, 'utf-8');
      expect(option.headers!['Content-Type'], 'application/json');
      expect(option.body, '{"key":"value"}');
      expect(option.retry, 3);
      expect(option.useWebView(), isTrue);
      expect(option.webJs, 'document.title');
      expect(option.dnsIp, '8.8.8.8');
      expect(option.serverID, 99);
      expect(option.webViewDelayTime, 2000);
    });

    test('useWebView 接受字符串 "1"', () {
      final option = UrlOption(webView: '1');
      expect(option.useWebView(), isTrue);
    });

    test('useWebView 接受字符串 "false" 返回 false', () {
      final option = UrlOption(webView: 'false');
      expect(option.useWebView(), isFalse);
    });

    test('useWebView 空字符串返回 false', () {
      final option = UrlOption(webView: '');
      expect(option.useWebView(), isFalse);
    });

    test('useWebView null 返回 false', () {
      final option = UrlOption();
      expect(option.useWebView(), isFalse);
    });

    test('toJson 往返', () {
      final option = UrlOption(
        method: 'POST',
        charset: 'utf-8',
        retry: 2,
        webView: true,
      );
      final json = option.toJson();
      final restored = UrlOption.fromJson(json);
      expect(restored.method, 'POST');
      expect(restored.charset, 'utf-8');
      expect(restored.retry, 2);
      expect(restored.useWebView(), isTrue);
    });
  });

  group('RequestMethod', () {
    test('fromString POST', () {
      expect(RequestMethod.fromString('POST'), RequestMethod.post);
      expect(RequestMethod.fromString('post'), RequestMethod.post);
    });

    test('fromString HEAD', () {
      expect(RequestMethod.fromString('HEAD'), RequestMethod.head);
    });

    test('fromString GET', () {
      expect(RequestMethod.fromString('GET'), RequestMethod.get);
    });

    test('fromString null 回退 GET', () {
      expect(RequestMethod.fromString(null), RequestMethod.get);
    });

    test('fromString 未知值回退 GET', () {
      expect(RequestMethod.fromString('DELETE'), RequestMethod.get);
    });
  });
}

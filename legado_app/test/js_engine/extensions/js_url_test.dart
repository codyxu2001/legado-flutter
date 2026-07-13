// JsUrl 单元测试（E4）。
//
// 覆盖 toURL 返回的 JsUrl 的字段解析。

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/js_engine/extensions/extensions.dart';

void main() {
  group('JsUrl', () {
    test('简单绝对 URL', () {
      final u = JsUrl('https://www.example.com/path');
      expect(u.host, 'www.example.com');
      expect(u.origin, 'https://www.example.com');
      expect(u.pathname, '/path');
      expect(u.searchParams, isNull);
    });

    test('带端口的 URL', () {
      final u = JsUrl('https://www.example.com:8080/path');
      expect(u.host, 'www.example.com');
      expect(u.origin, 'https://www.example.com:8080');
    });

    test('带 query 的 URL', () {
      final u = JsUrl('https://x.com/p?a=1&b=2');
      expect(u.searchParams, isNotNull);
      expect(u.searchParams!['a'], '1');
      expect(u.searchParams!['b'], '2');
    });

    test('无 = 的 query 参数被忽略（对齐 Android）', () {
      final u = JsUrl('https://x.com/p?novalue&a=1');
      expect(u.searchParams!.containsKey('novalue'), isFalse);
      expect(u.searchParams!['a'], '1');
    });

    test('URL 解码 query 值', () {
      final u = JsUrl('https://x.com/p?q=hello%20world');
      expect(u.searchParams!['q'], 'hello world');
    });

    test('相对 URL + baseUrl', () {
      final u = JsUrl('/rel', 'https://www.example.com/base');
      expect(u.host, 'www.example.com');
      expect(u.pathname, '/rel');
    });

    test('protocol-relative', () {
      final u = JsUrl('//cdn.example.com/asset', 'https://www.example.com/');
      expect(u.host, 'cdn.example.com');
      expect(u.origin, 'https://cdn.example.com');
    });

    test('toMap() 序列化', () {
      final u = JsUrl('https://x.com/p?a=1');
      final m = u.toMap();
      expect(m['host'], 'x.com');
      expect(m['origin'], 'https://x.com');
      expect(m['pathname'], '/p');
      expect(m['searchParams'], isNotNull);
    });

    test('toString 返回 JSON', () {
      final u = JsUrl('https://x.com/p');
      expect(u.toString(), contains('"host":"x.com"'));
    });
  });
}

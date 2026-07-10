import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/rule_engine/parser/rule_prefix.dart';

void main() {
  group('startsWithIgnoreCase', () {
    test('大小写不敏感匹配', () {
      expect(startsWithIgnoreCase('@css:.title', '@css:'), isTrue);
      expect(startsWithIgnoreCase('@CSS:.title', '@css:'), isTrue);
      expect(startsWithIgnoreCase('@Css:.title', '@css:'), isTrue);
      expect(startsWithIgnoreCase('@xpath:/html', '@xpath:'), isTrue);
      expect(startsWithIgnoreCase('@XPath:/html', '@xpath:'), isTrue);
      expect(startsWithIgnoreCase(r'@Json:$.title', '@json:'), isTrue);
      expect(startsWithIgnoreCase(r'@JSON:$.title', '@json:'), isTrue);
    });

    test('不匹配时返回 false', () {
      expect(startsWithIgnoreCase('.title', '@css:'), isFalse);
      expect(startsWithIgnoreCase(r'@json:$.x', '@css:'), isFalse);
    });

    test('前缀长度大于字符串时返回 false', () {
      expect(startsWithIgnoreCase('', '@css:'), isFalse);
      expect(startsWithIgnoreCase('@', '@css:'), isFalse);
    });

    test('大小写敏感前缀（@@）正常匹配', () {
      expect(startsWithIgnoreCase('@@selector', '@@'), isTrue);
      expect(startsWithIgnoreCase('selector', '@@'), isFalse);
    });
  });

  group('isJsonContent', () {
    test('对象 JSON', () {
      expect(isJsonContent('{"key":"value"}'), isTrue);
      expect(isJsonContent('  {"key":"value"}  '), isTrue);
    });

    test('数组 JSON', () {
      expect(isJsonContent('[1,2,3]'), isTrue);
      expect(isJsonContent(' [{"a":1}] '), isTrue);
    });

    test('非 JSON', () {
      expect(isJsonContent('<html></html>'), isFalse);
      expect(isJsonContent('plain text'), isFalse);
      expect(isJsonContent(''), isFalse);
      expect(isJsonContent('   '), isFalse);
      expect(isJsonContent('{incomplete'), isFalse);
      expect(isJsonContent('incomplete}'), isFalse);
    });

    test('仅首尾括号不构成有效 JSON 检测', () {
      // 基础检测仅看首尾；完整校验由 parser 处理
      expect(isJsonContent('{not valid but detected}'), isTrue);
    });
  });

  group('前缀常量', () {
    test('前缀长度正确', () {
      expect(kPrefixCss.length, kPrefixCssLength);
      expect(kPrefixXpath.length, kPrefixXpathLength);
      expect(kPrefixJson.length, kPrefixJsonLength);
      expect(kPrefixForceDefault.length, kPrefixForceDefaultLength);
    });

    test('前缀值正确', () {
      expect(kPrefixCss, '@css:');
      expect(kPrefixXpath, '@xpath:');
      expect(kPrefixJson, '@json:');
      expect(kPrefixForceDefault, '@@');
      expect(kJsonPathPrefix1, r'$.');
      expect(kJsonPathPrefix2, r'$[');
      expect(kXPathPrefix, '/');
    });
  });
}

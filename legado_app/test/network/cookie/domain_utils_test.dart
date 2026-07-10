import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/network/cookie/domain_utils.dart';

void main() {
  group('getBaseUrl', () {
    test('extracts scheme host port from https url', () {
      expect(
        getBaseUrl('https://www.example.com/path?q=1'),
        'https://www.example.com',
      );
    });

    test('extracts from http url with port', () {
      expect(getBaseUrl('http://1.2.3.4:8080/api'), 'http://1.2.3.4:8080');
    });

    test('returns full url when no path', () {
      expect(getBaseUrl('https://example.com'), 'https://example.com');
    });

    test('returns null for non-http scheme', () {
      expect(getBaseUrl('content://x/y'), isNull);
    });

    test('handles mixed case scheme', () {
      expect(getBaseUrl('HTTPS://Example.COM/Path'), 'HTTPS://Example.COM');
    });
  });

  group('isIPAddress', () {
    test('true for valid IPv4', () {
      expect(isIPAddress('1.2.3.4'), isTrue);
      expect(isIPAddress('192.168.0.1'), isTrue);
    });

    test('false for hostname', () {
      expect(isIPAddress('example.com'), isFalse);
    });

    test('false for invalid IPv4', () {
      expect(isIPAddress('1.2.3.999'), isFalse);
      expect(isIPAddress('1.2.3'), isFalse);
    });

    test('true for IPv6', () {
      expect(isIPAddress('::1'), isTrue);
    });
  });

  group('getSubDomain', () {
    test('returns IP as-is', () {
      expect(getSubDomain('http://1.2.3.4/path'), '1.2.3.4');
    });

    test('returns localhost as-is', () {
      expect(getSubDomain('http://localhost:8080/x'), 'localhost');
    });

    test('strips www to second-level domain', () {
      expect(getSubDomain('https://www.example.com/path'), 'example.com');
    });

    test('handles deep subdomain', () {
      expect(getSubDomain('http://www.content.example.com/a'), 'example.com');
    });

    test('handles two-label TLD com.cn', () {
      expect(getSubDomain('http://www.biquge.com.cn/a'), 'biquge.com.cn');
    });

    test('handles two-label TLD co.uk', () {
      expect(getSubDomain('https://api.example.co.uk/x'), 'example.co.uk');
    });

    test('returns host as-is when <=2 labels', () {
      expect(getSubDomain('https://example.com/x'), 'example.com');
    });

    test('falls back to url on parse failure', () {
      expect(getSubDomain('not-a-url'), 'not-a-url');
    });

    test('handles uppercase host (lowercased)', () {
      expect(getSubDomain('https://WWW.Example.COM/x'), 'example.com');
    });
  });
}

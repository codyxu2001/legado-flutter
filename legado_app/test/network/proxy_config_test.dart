import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/network/proxy_config.dart';

void main() {
  group('ProxyType.fromScheme', () {
    test('parses http', () {
      expect(ProxyType.fromScheme('http'), ProxyType.http);
    });

    test('parses socks4 as socks', () {
      expect(ProxyType.fromScheme('socks4'), ProxyType.socks);
    });

    test('parses socks5 as socks', () {
      expect(ProxyType.fromScheme('socks5'), ProxyType.socks);
    });

    test('parses socks as socks', () {
      expect(ProxyType.fromScheme('socks'), ProxyType.socks);
    });

    test('is case-insensitive', () {
      expect(ProxyType.fromScheme('HTTP'), ProxyType.http);
      expect(ProxyType.fromScheme('SOCKS5'), ProxyType.socks);
    });

    test('throws on unsupported scheme', () {
      expect(() => ProxyType.fromScheme('ftp'), throwsArgumentError);
      expect(() => ProxyType.fromScheme(''), throwsArgumentError);
    });
  });

  group('ProxyConfig.tryParse', () {
    test('returns null for null input', () {
      expect(ProxyConfig.tryParse(null), isNull);
    });

    test('returns null for empty string', () {
      expect(ProxyConfig.tryParse(''), isNull);
      expect(ProxyConfig.tryParse('   '), isNull);
    });

    test('parses http proxy without auth', () {
      final config = ProxyConfig.tryParse('http://127.0.0.1:8080');

      expect(config, isNotNull);
      expect(config!.type, ProxyType.http);
      expect(config.host, '127.0.0.1');
      expect(config.port, 8080);
      expect(config.hasAuth, isFalse);
      expect(config.username, '');
      expect(config.password, '');
    });

    test('parses socks5 proxy without auth', () {
      final config = ProxyConfig.tryParse('socks5://127.0.0.1:1080');

      expect(config, isNotNull);
      expect(config!.type, ProxyType.socks);
      expect(config.host, '127.0.0.1');
      expect(config.port, 1080);
      expect(config.hasAuth, isFalse);
    });

    test('parses socks4 proxy without auth', () {
      final config = ProxyConfig.tryParse('socks4://192.168.1.1:1080');

      expect(config, isNotNull);
      expect(config!.type, ProxyType.socks);
      expect(config.host, '192.168.1.1');
      expect(config.port, 1080);
    });

    test('parses http proxy with auth (Android @user@pass format)', () {
      final config = ProxyConfig.tryParse('http://10.0.0.1:8888@alice@secret');

      expect(config, isNotNull);
      expect(config!.type, ProxyType.http);
      expect(config.host, '10.0.0.1');
      expect(config.port, 8888);
      expect(config.hasAuth, isTrue);
      expect(config.username, 'alice');
      expect(config.password, 'secret');
    });

    test('parses socks5 proxy with auth', () {
      final config = ProxyConfig.tryParse(
        'socks5://proxy.example.com:1080@bob@pass123',
      );

      expect(config, isNotNull);
      expect(config!.type, ProxyType.socks);
      expect(config.host, 'proxy.example.com');
      expect(config.port, 1080);
      expect(config.hasAuth, isTrue);
      expect(config.username, 'bob');
      expect(config.password, 'pass123');
    });

    test('trims whitespace', () {
      final config = ProxyConfig.tryParse('  http://127.0.0.1:8080  ');

      expect(config, isNotNull);
      expect(config!.host, '127.0.0.1');
      expect(config.port, 8080);
    });

    test('returns null for invalid format', () {
      expect(ProxyConfig.tryParse('not-a-proxy'), isNull);
      expect(ProxyConfig.tryParse('http://'), isNull);
      expect(ProxyConfig.tryParse('http://host'), isNull);
      expect(ProxyConfig.tryParse('http://host:abc'), isNull);
      expect(ProxyConfig.tryParse('ftp://host:8080'), isNull);
    });

    test('accepts 2-5 digit ports (Android regex \\d{2,5})', () {
      expect(ProxyConfig.tryParse('http://host:80')?.port, 80);
      expect(ProxyConfig.tryParse('http://host:8080')?.port, 8080);
      expect(ProxyConfig.tryParse('http://host:65535')?.port, 65535);
    });

    test('rejects 1-digit ports (Android regex requires \\d{2,5})', () {
      expect(ProxyConfig.tryParse('http://host:1'), isNull);
    });
  });

  group('ProxyConfig properties', () {
    test('proxyString format (PAC PROXY directive)', () {
      const config = ProxyConfig(
        type: ProxyType.http,
        host: '127.0.0.1',
        port: 8080,
      );

      expect(config.proxyString, 'PROXY 127.0.0.1:8080; DIRECT');
    });

    test('url format without auth', () {
      const config = ProxyConfig(
        type: ProxyType.http,
        host: '127.0.0.1',
        port: 8080,
      );

      expect(config.url, 'http://127.0.0.1:8080');
    });

    test('url format with auth', () {
      const config = ProxyConfig(
        type: ProxyType.socks,
        host: '127.0.0.1',
        port: 1080,
        username: 'user',
        password: 'pass',
      );

      expect(config.url, 'socks5://user:pass@127.0.0.1:1080');
    });

    test('url format for http type', () {
      const config = ProxyConfig(
        type: ProxyType.http,
        host: 'proxy.host',
        port: 3128,
        username: 'u',
        password: 'p',
      );

      expect(config.url, 'http://u:p@proxy.host:3128');
    });

    test('hasAuth is false when username empty', () {
      const config = ProxyConfig(
        type: ProxyType.http,
        host: 'h',
        port: 80,
        password: 'pass',
      );

      expect(config.hasAuth, isFalse);
    });

    test('hasAuth is false when password empty', () {
      const config = ProxyConfig(
        type: ProxyType.http,
        host: 'h',
        port: 80,
        username: 'user',
      );

      expect(config.hasAuth, isFalse);
    });

    test('hasAuth is true when both username and password non-empty', () {
      const config = ProxyConfig(
        type: ProxyType.http,
        host: 'h',
        port: 80,
        username: 'user',
        password: 'pass',
      );

      expect(config.hasAuth, isTrue);
    });

    test('equality and hashCode', () {
      const a = ProxyConfig(
        type: ProxyType.http,
        host: 'h',
        port: 80,
        username: 'u',
        password: 'p',
      );
      const b = ProxyConfig(
        type: ProxyType.http,
        host: 'h',
        port: 80,
        username: 'u',
        password: 'p',
      );
      const c = ProxyConfig(
        type: ProxyType.socks,
        host: 'h',
        port: 80,
        username: 'u',
        password: 'p',
      );

      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(c)));
    });

    test('toString includes type, host, port, hasAuth', () {
      const config = ProxyConfig(
        type: ProxyType.socks,
        host: '127.0.0.1',
        port: 1080,
        username: 'u',
        password: 'p',
      );

      final str = config.toString();
      expect(str, contains('socks'));
      expect(str, contains('127.0.0.1'));
      expect(str, contains('1080'));
      expect(str, contains('hasAuth: true'));
    });
  });
}

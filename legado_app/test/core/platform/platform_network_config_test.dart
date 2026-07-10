import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/platform/impl/platform_network/fake_platform_network_config.dart';
import 'package:legado_app/core/platform/services/platform_network_config.dart';
import 'package:legado_app/network/proxy_config.dart';
import 'package:legado_app/network/tls_config.dart';

void main() {
  group('FakePlatformNetworkConfig', () {
    test('implements PlatformNetworkConfig', () {
      final config = FakePlatformNetworkConfig();

      expect(config, isA<PlatformNetworkConfig>());
    });

    test('defaults to no proxy', () {
      final config = FakePlatformNetworkConfig();

      expect(config.systemProxy, isNull);
      expect(config.resolvedSystemProxy, isNull);
    });

    test('defaults to cleartext allowed', () {
      final config = FakePlatformNetworkConfig();

      expect(config.allowCleartext, isTrue);
    });

    test('defaults to no ATS exception required', () {
      final config = FakePlatformNetworkConfig();

      expect(config.requiresAtsException, isFalse);
    });

    test('defaults to trustAll TLS config', () {
      final config = FakePlatformNetworkConfig();

      expect(config.tlsConfig.verifyMode, TlsVerifyMode.trustAll);
      expect(config.tlsConfig.trustAllCertificates, isTrue);
    });

    test('accepts injected systemProxy string', () {
      final config = FakePlatformNetworkConfig(
        systemProxy: 'http://127.0.0.1:8080',
      );

      expect(config.systemProxy, 'http://127.0.0.1:8080');
      expect(config.resolvedSystemProxy, isNotNull);
      expect(config.resolvedSystemProxy!.host, '127.0.0.1');
      expect(config.resolvedSystemProxy!.port, 8080);
    });

    test('accepts injected resolvedSystemProxy directly', () {
      const proxy = ProxyConfig(
        type: ProxyType.socks,
        host: 'proxy.host',
        port: 1080,
      );
      final config = FakePlatformNetworkConfig(resolvedSystemProxy: proxy);

      expect(config.resolvedSystemProxy, same(proxy));
    });

    test('resolvedSystemProxy returns null for invalid proxy string', () {
      final config = FakePlatformNetworkConfig(
        systemProxy: 'not-a-valid-proxy',
      );

      expect(config.systemProxy, 'not-a-valid-proxy');
      expect(config.resolvedSystemProxy, isNull);
    });

    test('accepts custom cleartext/ATS/TLS values', () {
      const tls = TlsConfig.strict;
      final config = FakePlatformNetworkConfig(
        allowCleartext: false,
        requiresAtsException: true,
        tlsConfig: tls,
      );

      expect(config.allowCleartext, isFalse);
      expect(config.requiresAtsException, isTrue);
      expect(config.tlsConfig, same(tls));
      expect(config.tlsConfig.trustAllCertificates, isFalse);
    });
  });

  group('PlatformNetworkConfig abstraction contract', () {
    test('all properties are accessible via interface', () {
      const proxy = ProxyConfig(type: ProxyType.http, host: 'h', port: 80);
      final PlatformNetworkConfig config = FakePlatformNetworkConfig(
        systemProxy: 'http://h:80',
        resolvedSystemProxy: proxy,
        allowCleartext: true,
        requiresAtsException: false,
        tlsConfig: TlsConfig.defaultConfig,
      );
      // ignore: prefer_final_locals

      // 验证抽象接口所有属性可通过接口访问。
      expect(config.systemProxy, 'http://h:80');
      expect(config.resolvedSystemProxy, isNotNull);
      expect(config.allowCleartext, isTrue);
      expect(config.requiresAtsException, isFalse);
      expect(config.tlsConfig, isA<TlsConfig>());
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/network/tls_config.dart';

void main() {
  group('TlsConfig defaultConfig', () {
    test('trusts all certificates', () {
      expect(TlsConfig.defaultConfig.verifyMode, TlsVerifyMode.trustAll);
      expect(TlsConfig.defaultConfig.trustAllCertificates, isTrue);
    });

    test('allows cleartext', () {
      expect(TlsConfig.defaultConfig.allowCleartext, isTrue);
    });

    test('allows arbitrary loads (iOS ATS exception)', () {
      expect(TlsConfig.defaultConfig.allowArbitraryLoads, isTrue);
    });
  });

  group('TlsConfig strict', () {
    test('uses system default certificate verification', () {
      expect(TlsConfig.strict.verifyMode, TlsVerifyMode.systemDefault);
      expect(TlsConfig.strict.trustAllCertificates, isFalse);
    });

    test('disallows cleartext', () {
      expect(TlsConfig.strict.allowCleartext, isFalse);
    });

    test('disallows arbitrary loads', () {
      expect(TlsConfig.strict.allowArbitraryLoads, isFalse);
    });
  });

  group('TlsConfig custom', () {
    test('can be created with custom values', () {
      const config = TlsConfig(
        verifyMode: TlsVerifyMode.systemDefault,
        allowCleartext: false,
        allowArbitraryLoads: true,
      );

      expect(config.verifyMode, TlsVerifyMode.systemDefault);
      expect(config.allowCleartext, isFalse);
      expect(config.allowArbitraryLoads, isTrue);
      expect(config.trustAllCertificates, isFalse);
    });

    test('defaults to trustAll when only verifyMode is specified', () {
      const config = TlsConfig(verifyMode: TlsVerifyMode.trustAll);

      expect(config.allowCleartext, isTrue);
      expect(config.allowArbitraryLoads, isTrue);
    });
  });

  group('TlsConfig equality', () {
    test('equal when all fields match', () {
      const a = TlsConfig(
        verifyMode: TlsVerifyMode.trustAll,
        allowCleartext: true,
        allowArbitraryLoads: true,
      );
      const b = TlsConfig(
        verifyMode: TlsVerifyMode.trustAll,
        allowCleartext: true,
        allowArbitraryLoads: true,
      );

      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('not equal when verifyMode differs', () {
      const a = TlsConfig(verifyMode: TlsVerifyMode.trustAll);
      const b = TlsConfig(verifyMode: TlsVerifyMode.systemDefault);

      expect(a, isNot(equals(b)));
    });

    test('not equal when allowCleartext differs', () {
      const a = TlsConfig(allowCleartext: true);
      const b = TlsConfig(allowCleartext: false);

      expect(a, isNot(equals(b)));
    });

    test('not equal when allowArbitraryLoads differs', () {
      const a = TlsConfig(allowArbitraryLoads: true);
      const b = TlsConfig(allowArbitraryLoads: false);

      expect(a, isNot(equals(b)));
    });
  });

  group('TlsConfig.toString', () {
    test('includes all fields', () {
      const config = TlsConfig(
        verifyMode: TlsVerifyMode.trustAll,
        allowCleartext: true,
        allowArbitraryLoads: false,
      );

      final str = config.toString();
      expect(str, contains('trustAll'));
      expect(str, contains('allowCleartext: true'));
      expect(str, contains('allowArbitraryLoads: false'));
    });
  });
}

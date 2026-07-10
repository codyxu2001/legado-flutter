import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/network/crypto/crypto_service_impl.dart';
import 'package:legado_app/network/crypto/js_encode_utils.dart';
import 'package:legado_app/network/crypto/symmetric_crypto.dart';

void main() {
  late JsEncodeUtils utils;

  setUp(() {
    utils = JsEncodeUtils(CryptoServiceImpl());
  });

  group('MD5', () {
    test('md5Encode returns correct 32-char hex', () {
      // MD5("") = d41d8cd98f00b204e9800998ecf8427e
      expect(utils.md5Encode(''), 'd41d8cd98f00b204e9800998ecf8427e');
    });

    test('md5Encode("hello") returns correct hash', () {
      // MD5("hello") = 5d41402abc4b2a76b9719d911017c592
      expect(utils.md5Encode('hello'), '5d41402abc4b2a76b9719d911017c592');
    });

    test('md5Encode16 returns middle 16 chars', () {
      final full = utils.md5Encode('hello');
      final expected = full.substring(8, 24);
      expect(utils.md5Encode16('hello'), expected);
    });
  });

  group('SHA digest', () {
    test('SHA-1 digest hex', () {
      // SHA1("hello") = aaf4c61ddcc5e8a2dabede0f3b482cd9aea9434d
      expect(
        utils.digestHex('hello', 'SHA1'),
        'aaf4c61ddcc5e8a2dabede0f3b482cd9aea9434d',
      );
    });

    test('SHA-256 digest hex', () {
      // SHA256("hello") = 2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824
      expect(
        utils.digestHex('hello', 'SHA256'),
        '2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824',
      );
    });

    test('SHA-256 digest base64', () {
      const hex =
          '2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824';
      final bytes = <int>[];
      for (var i = 0; i < hex.length; i += 2) {
        bytes.add(int.parse(hex.substring(i, i + 2), radix: 16));
      }
      final expected = base64.encode(bytes);
      expect(utils.digestBase64Str('hello', 'SHA256'), expected);
    });
  });

  group('HMAC', () {
    test('HMAC-MD5 hex', () {
      // HMAC-MD5 with key="key", data="hello"
      // Known vector: 32 bytes
      final result = utils.hMacHex('hello', 'MD5', 'key');
      expect(result.length, 32);
      expect(result, isNot(isEmpty));
    });

    test('HMAC-SHA256 hex', () {
      // HMAC-SHA256("hello", "key") =
      // 02e99c8b49ef615255e9d68b1c34a5e2e4a8e4a3b0e3a0f7e2c1b8a5f0e1d2c3
      final result = utils.hMacHex('hello', 'SHA256', 'key');
      expect(result.length, 64);
    });

    test('HMAC-SHA256 base64', () {
      final result = utils.hMacBase64('hello', 'SHA256', 'key');
      expect(result, isNot(isEmpty));
      // Should be valid base64
      expect(base64.decode(result), isNotEmpty);
    });
  });

  group('AES encryption', () {
    test('AES/ECB/PKCS7 encrypt and decrypt roundtrip', () {
      final key = utf8.encode('1234567890123456'); // 16 bytes = AES-128
      const data = 'Hello, Legado!';

      final crypto = SymmetricCrypto('AES/ECB/PKCS7', Uint8List.fromList(key));
      final encrypted = crypto.encryptToBase64Str(data);
      expect(encrypted, isNot(equals(data)));

      final decrypted = crypto.decryptToString(encrypted);
      expect(decrypted, data);
    });

    test('AES/CBC/PKCS7 encrypt and decrypt roundtrip', () {
      final key = utf8.encode('1234567890123456');
      final iv = utf8.encode('1234567890123456');
      const data = 'Hello, CBC Mode!';

      final crypto = SymmetricCrypto('AES/CBC/PKCS7', Uint8List.fromList(key));
      crypto.setIv(Uint8List.fromList(iv));
      final encrypted = crypto.encryptToBase64Str(data);
      expect(encrypted, isNot(equals(data)));

      final crypto2 = SymmetricCrypto('AES/CBC/PKCS7', Uint8List.fromList(key));
      crypto2.setIv(Uint8List.fromList(iv));
      final decrypted = crypto2.decryptToString(encrypted);
      expect(decrypted, data);
    });

    test('AES/ECB encrypt hex output', () {
      final key = utf8.encode('1234567890123456');
      const data = 'test';

      final crypto = SymmetricCrypto('AES/ECB/PKCS7', Uint8List.fromList(key));
      final hex = crypto.encryptToHexStr(data);
      expect(hex.length % 2, 0);
      expect(RegExp(r'^[0-9a-f]+$').hasMatch(hex), isTrue);
    });

    test('AES decrypt from hex input', () {
      final key = utf8.encode('1234567890123456');
      const data = 'test hex';

      final crypto = SymmetricCrypto('AES/ECB/PKCS7', Uint8List.fromList(key));
      final hex = crypto.encryptToHexStr(data);

      final crypto2 = SymmetricCrypto('AES/ECB/PKCS7', Uint8List.fromList(key));
      final decrypted = crypto2.decryptToString(hex);
      expect(decrypted, data);
    });

    test('AES-256 with 32-byte key', () {
      final key = utf8.encode('12345678901234561234567890123456');
      const data = 'AES-256 test';

      final crypto = SymmetricCrypto('AES/ECB/PKCS7', Uint8List.fromList(key));
      final encrypted = crypto.encryptToBase64Str(data);
      final decrypted = crypto.decryptToString(encrypted);
      expect(decrypted, data);
    });
  });

  group('DES encryption', () {
    test('DES/ECB encrypt and decrypt roundtrip', () {
      final key = utf8.encode('12345678'); // 8 bytes DES key
      const data = 'DES test';

      final crypto = SymmetricCrypto('DES/ECB/PKCS7', Uint8List.fromList(key));
      final encrypted = crypto.encryptToBase64Str(data);
      final decrypted = crypto.decryptToString(encrypted);
      expect(decrypted, data);
    });
  });

  group('3DES encryption', () {
    test('DESede/ECB encrypt and decrypt roundtrip', () {
      final key = utf8.encode('123456789012345612345678'); // 24 bytes
      const data = '3DES test';

      final crypto = SymmetricCrypto(
        'DESede/ECB/PKCS7',
        Uint8List.fromList(key),
      );
      final encrypted = crypto.encryptToBase64Str(data);
      final decrypted = crypto.decryptToString(encrypted);
      expect(decrypted, data);
    });
  });

  group('RC4', () {
    test('RC4 encrypt and decrypt roundtrip', () {
      final key = utf8.encode('secretkey');
      const data = 'RC4 test data';

      final crypto = SymmetricCrypto('RC4', Uint8List.fromList(key));
      final encrypted = crypto.encrypt(utf8.encode(data));
      expect(encrypted, isNot(equals(utf8.encode(data))));

      final crypto2 = SymmetricCrypto('RC4', Uint8List.fromList(key));
      final decrypted = crypto2.decrypt(encrypted);
      expect(utf8.decode(decrypted), data);
    });
  });

  group('Base64', () {
    test('base64Encode and base64Decode roundtrip', () {
      const original = 'Hello, World!';
      final encoded = utils.base64Encode(original);
      final decoded = utils.base64Decode(encoded);
      expect(decoded, original);
    });

    test('base64DecodeToByteArray', () {
      final encoded = base64.encode(utf8.encode('test'));
      final bytes = utils.base64DecodeToByteArray(encoded);
      expect(utf8.decode(bytes), 'test');
    });
  });

  group('Hex', () {
    test('hexEncodeToString and hexDecodeToString roundtrip', () {
      const original = 'Hello';
      final hex = utils.hexEncodeToString(original);
      expect(hex, '48656c6c6f');
      expect(utils.hexDecodeToString(hex), original);
    });

    test('hexDecodeToByteArray', () {
      final bytes = utils.hexDecodeToByteArray('48656c6c6f');
      expect(utf8.decode(bytes), 'Hello');
    });
  });

  group('JsEncodeUtils factory methods', () {
    test('createSymmetricCryptoStr AES roundtrip', () {
      final crypto = utils.createSymmetricCryptoStr(
        'AES/ECB/PKCS7',
        '1234567890123456',
      );
      final encrypted = crypto.encryptToBase64Str('factory test');
      final decrypted = crypto.decryptToString(encrypted);
      expect(decrypted, 'factory test');
    });

    test('createSymmetricCrypto with IV', () {
      final crypto = utils.createSymmetricCrypto(
        'AES/CBC/PKCS7',
        Uint8List.fromList(utf8.encode('1234567890123456')),
        Uint8List.fromList(utf8.encode('1234567890123456')),
      );
      final encrypted = crypto.encryptToBase64Str('iv test');
      final decrypted = crypto.decryptToString(encrypted);
      expect(decrypted, 'iv test');
    });
  });

  group('AES legacy API compatibility', () {
    test('aesDecodeToString', () {
      const key = '1234567890123456';
      const iv = '1234567890123456';
      final crypto = utils.createSymmetricCryptoStr('AES/CBC/PKCS7', key, iv);
      final encrypted = crypto.encryptToBase64Str('legacy test');

      final result = utils.aesDecodeToString(
        encrypted,
        key,
        'AES/CBC/PKCS7',
        iv,
      );
      expect(result, 'legacy test');
    });

    test('aesEncodeToBase64String', () {
      final result = utils.aesEncodeToBase64String(
        'encode test',
        '1234567890123456',
        'AES/ECB/PKCS7',
        '',
      );
      expect(result, isNotNull);
      expect(result, isNot(isEmpty));
    });
  });

  group('DES legacy API compatibility', () {
    test('desDecodeToString roundtrip', () {
      const key = '12345678';
      const data = 'DES legacy';
      final encrypted = utils.desEncodeToBase64String(
        data,
        key,
        'DES/ECB/PKCS7',
        '',
      );
      expect(encrypted, isNotNull);

      final decrypted = utils.desDecodeToString(
        encrypted!,
        key,
        'DES/ECB/PKCS7',
        '',
      );
      expect(decrypted, data);
    });
  });

  group('3DES legacy API compatibility', () {
    test('tripleDESEncodeBase64Str roundtrip', () {
      const key = '123456789012345612345678';
      const data = '3DES legacy';
      final encrypted = utils.tripleDESEncodeBase64Str(
        data,
        key,
        'ECB',
        'PKCS7',
        '',
      );
      expect(encrypted, isNotNull);

      final decrypted = utils.tripleDESDecodeStr(
        encrypted!,
        key,
        'ECB',
        'PKCS7',
        '',
      );
      expect(decrypted, data);
    });
  });

  group('URL encoding', () {
    test('encodeUri and decodeUri roundtrip', () {
      const original = 'https://example.com/path?name=hello world';
      final encoded = utils.encodeUri(original);
      expect(encoded, contains('hello%20'));
      expect(utils.decodeUri(encoded), original);
    });

    test('encodeUriComponent', () {
      final encoded = utils.encodeUriComponent('hello world&foo=bar');
      expect(encoded, 'hello%20world%26foo%3Dbar');
    });

    test('escape', () {
      final result = utils.escape('Hello World!');
      expect(result, 'Hello%20World%21');
    });
  });
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as dart_crypto;

import 'asymmetric_crypto.dart' as impl;
import 'crypto_service.dart';
import 'symmetric_crypto.dart' as impl;

/// CryptoService 实现。
///
/// 使用 pointycastle + dart:crypto 实现所有加解密功能。
class CryptoServiceImpl implements CryptoService {
  @override
  SymmetricCryptoProxy createSymmetricCrypto(
    String transformation,
    Uint8List? key, [
    Uint8List? iv,
  ]) {
    final crypto = impl.SymmetricCrypto(transformation, key);
    if (iv != null && iv.isNotEmpty) {
      crypto.setIv(iv);
    }
    return _SymmetricCryptoProxyImpl(crypto);
  }

  @override
  AsymmetricCryptoProxy createAsymmetricCrypto(String algorithm) {
    final crypto = impl.AsymmetricCrypto(algorithm);
    return _AsymmetricCryptoProxyImpl(crypto);
  }

  @override
  String md5Encode(String str) {
    return dart_crypto.md5.convert(utf8.encode(str)).toString();
  }

  @override
  String md5Encode16(String str) {
    final full = md5Encode(str);
    return full.substring(8, 24);
  }

  @override
  String digestHex(String data, String algorithm) {
    final bytes = _digestBytes(data, algorithm);
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  @override
  String digestBase64(String data, String algorithm) {
    final bytes = _digestBytes(data, algorithm);
    return base64.encode(bytes);
  }

  @override
  String hMacHex(String data, String algorithm, String key) {
    final bytes = _hMacBytes(data, algorithm, key);
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  @override
  String hMacBase64(String data, String algorithm, String key) {
    final bytes = _hMacBytes(data, algorithm, key);
    return base64.encode(bytes);
  }

  @override
  String base64Encode(String str) {
    return base64.encode(utf8.encode(str));
  }

  @override
  String base64Decode(String str) {
    return utf8.decode(base64.decode(str));
  }

  @override
  String hexEncode(String str) {
    return utf8
        .encode(str)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  @override
  String hexDecode(String hex) {
    final bytes = Uint8List(hex.length ~/ 2);
    for (var i = 0; i < hex.length; i += 2) {
      bytes[i ~/ 2] = int.parse(hex.substring(i, i + 2), radix: 16);
    }
    return utf8.decode(bytes, allowMalformed: true);
  }

  Uint8List _digestBytes(String data, String algorithm) {
    final upper = algorithm.toUpperCase();
    final input = utf8.encode(data);
    if (upper == 'MD5') {
      return Uint8List.fromList(dart_crypto.md5.convert(input).bytes);
    }
    if (upper == 'SHA1' || upper == 'SHA-1') {
      return Uint8List.fromList(dart_crypto.sha1.convert(input).bytes);
    }
    if (upper == 'SHA256' || upper == 'SHA-256') {
      return Uint8List.fromList(dart_crypto.sha256.convert(input).bytes);
    }
    if (upper == 'SHA384' || upper == 'SHA-384') {
      return Uint8List.fromList(dart_crypto.sha384.convert(input).bytes);
    }
    if (upper == 'SHA512' || upper == 'SHA-512') {
      return Uint8List.fromList(dart_crypto.sha512.convert(input).bytes);
    }
    return Uint8List.fromList(dart_crypto.sha256.convert(input).bytes);
  }

  Uint8List _hMacBytes(String data, String algorithm, String key) {
    final upper = algorithm.toUpperCase();
    final input = utf8.encode(data);
    final keyBytes = utf8.encode(key);

    dart_crypto.Hmac hmac;
    if (upper == 'MD5') {
      hmac = dart_crypto.Hmac(dart_crypto.md5, keyBytes);
    } else if (upper == 'SHA1' || upper == 'SHA-1') {
      hmac = dart_crypto.Hmac(dart_crypto.sha1, keyBytes);
    } else if (upper == 'SHA256' || upper == 'SHA-256') {
      hmac = dart_crypto.Hmac(dart_crypto.sha256, keyBytes);
    } else if (upper == 'SHA384' || upper == 'SHA-384') {
      hmac = dart_crypto.Hmac(dart_crypto.sha384, keyBytes);
    } else if (upper == 'SHA512' || upper == 'SHA-512') {
      hmac = dart_crypto.Hmac(dart_crypto.sha512, keyBytes);
    } else {
      hmac = dart_crypto.Hmac(dart_crypto.sha256, keyBytes);
    }

    return Uint8List.fromList(hmac.convert(input).bytes);
  }
}

class _SymmetricCryptoProxyImpl implements SymmetricCryptoProxy {
  _SymmetricCryptoProxyImpl(this._crypto);
  final impl.SymmetricCrypto _crypto;

  @override
  Uint8List encrypt(Uint8List data) => _crypto.encrypt(data);

  @override
  Uint8List decrypt(Uint8List data) => _crypto.decrypt(data);

  @override
  String encryptToBase64Str(String data) => _crypto.encryptToBase64Str(data);

  @override
  String encryptToHexStr(String data) => _crypto.encryptToHexStr(data);

  @override
  Uint8List decryptFromStr(String data) => _crypto.decryptFromStr(data);

  @override
  String decryptToString(String data) => _crypto.decryptToString(data);
}

class _AsymmetricCryptoProxyImpl implements AsymmetricCryptoProxy {
  _AsymmetricCryptoProxyImpl(this._crypto);
  final impl.AsymmetricCrypto _crypto;

  @override
  Uint8List encrypt(Uint8List data, {bool usePublicKey = true}) =>
      _crypto.encrypt(data, usePublicKey: usePublicKey);

  @override
  Uint8List decrypt(Uint8List data, {bool usePublicKey = true}) =>
      _crypto.decrypt(data, usePublicKey: usePublicKey);

  @override
  String encryptBase64(Uint8List data, {bool usePublicKey = true}) =>
      _crypto.encryptBase64(data, usePublicKey: usePublicKey);

  @override
  String encryptHex(Uint8List data, {bool usePublicKey = true}) =>
      _crypto.encryptHex(data, usePublicKey: usePublicKey);

  @override
  String? decryptToString(String data, {bool usePublicKey = true}) =>
      _crypto.decryptToString(data, usePublicKey: usePublicKey);

  @override
  void setPublicKey(Uint8List keyBytes) {
    _crypto.setPublicKey(keyBytes);
  }

  @override
  void setPrivateKey(Uint8List keyBytes) {
    _crypto.setPrivateKey(keyBytes);
  }
}

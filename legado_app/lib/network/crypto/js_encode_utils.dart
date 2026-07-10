import 'dart:convert';
import 'dart:typed_data';

import 'crypto_service.dart';
import 'sign.dart';

/// JS 加解密工具类，对齐 Android 端 JsEncodeUtils 接口。
///
/// 作为 JS 引擎桥接适配器，委托给 [CryptoService] 实现。
/// 在 JS 中通过 java 变量调用，与 Android API 一一对应。
class JsEncodeUtils {
  JsEncodeUtils(this._cryptoService);

  final CryptoService _cryptoService;

  // --- MD5 ---

  /// MD5 摘要，返回 32 位小写 hex 字符串。
  String md5Encode(String str) => _cryptoService.md5Encode(str);

  /// MD5 摘要取中间 16 位（8-24 位）。
  String md5Encode16(String str) => _cryptoService.md5Encode16(str);

  // --- SymmetricCrypto 工厂 ---

  /// 创建对称加密实例（transformation, key, iv）。
  SymmetricCryptoProxy createSymmetricCrypto(
    String transformation,
    Uint8List? key, [
    Uint8List? iv,
  ]) {
    return _cryptoService.createSymmetricCrypto(transformation, key, iv);
  }

  /// 创建对称加密实例（transformation, key as string）。
  SymmetricCryptoProxy createSymmetricCryptoStr(
    String transformation,
    String key, [
    String? iv,
  ]) {
    return createSymmetricCrypto(
      transformation,
      Uint8List.fromList(utf8.encode(key)),
      iv != null ? Uint8List.fromList(utf8.encode(iv)) : null,
    );
  }

  // --- AsymmetricCrypto 工厂 ---

  /// 创建非对称加密实例。
  AsymmetricCryptoProxy createAsymmetricCrypto(String transformation) {
    return _cryptoService.createAsymmetricCrypto(transformation);
  }

  // --- Sign 工厂 ---

  /// 创建签名实例。
  CryptoSign createSign(String algorithm) {
    return CryptoSign(algorithm);
  }

  // --- AES 旧接口（兼容 web 调用） ---

  /// AES 解码为字符串。
  String? aesDecodeToString(
    String str,
    String key,
    String transformation,
    String iv,
  ) {
    return createSymmetricCryptoStr(
      transformation,
      key,
      iv,
    ).decryptToString(str);
  }

  /// AES 解码，算法参数 Base64 编码。
  String? aesDecodeArgsBase64Str(
    String data,
    String key,
    String mode,
    String padding,
    String iv,
  ) {
    return createSymmetricCrypto(
      'AES/$mode/$padding',
      base64.decode(key),
      base64.decode(iv),
    ).decryptToString(data);
  }

  /// AES Base64 解码为字符串。
  String? aesBase64DecodeToString(
    String str,
    String key,
    String transformation,
    String iv,
  ) {
    return createSymmetricCryptoStr(
      transformation,
      key,
      iv,
    ).decryptToString(str);
  }

  /// AES 加密为字符串。
  String? aesEncodeToString(
    String data,
    String key,
    String transformation,
    String iv,
  ) {
    return createSymmetricCryptoStr(
      transformation,
      key,
      iv,
    ).encryptToBase64Str(data);
  }

  /// AES 加密为 Base64 字符串。
  String? aesEncodeToBase64String(
    String data,
    String key,
    String transformation,
    String iv,
  ) {
    return createSymmetricCryptoStr(
      transformation,
      key,
      iv,
    ).encryptToBase64Str(data);
  }

  /// AES 加密并转 Base64，算法参数 Base64 编码。
  String? aesEncodeArgsBase64Str(
    String data,
    String key,
    String mode,
    String padding,
    String iv,
  ) {
    return createSymmetricCrypto(
      'AES/$mode/$padding',
      base64.decode(key),
      base64.decode(iv),
    ).encryptToBase64Str(data);
  }

  // --- DES 旧接口 ---

  /// DES 解码为字符串。
  String? desDecodeToString(
    String data,
    String key,
    String transformation,
    String iv,
  ) {
    return createSymmetricCryptoStr(
      transformation,
      key,
      iv,
    ).decryptToString(data);
  }

  /// DES Base64 解码为字符串。
  String? desBase64DecodeToString(
    String data,
    String key,
    String transformation,
    String iv,
  ) {
    return createSymmetricCryptoStr(
      transformation,
      key,
      iv,
    ).decryptToString(data);
  }

  /// DES 加密为字符串。
  String? desEncodeToString(
    String data,
    String key,
    String transformation,
    String iv,
  ) {
    return createSymmetricCryptoStr(
      transformation,
      key,
      iv,
    ).encryptToBase64Str(data);
  }

  /// DES 加密为 Base64 字符串。
  String? desEncodeToBase64String(
    String data,
    String key,
    String transformation,
    String iv,
  ) {
    return createSymmetricCryptoStr(
      transformation,
      key,
      iv,
    ).encryptToBase64Str(data);
  }

  // --- 3DES 旧接口 ---

  /// 3DES 解码。
  String? tripleDESDecodeStr(
    String data,
    String key,
    String mode,
    String padding,
    String iv,
  ) {
    return createSymmetricCryptoStr(
      'DESede/$mode/$padding',
      key,
      iv,
    ).decryptToString(data);
  }

  /// 3DES 解码，算法参数 Base64 编码。
  String? tripleDESDecodeArgsBase64Str(
    String data,
    String key,
    String mode,
    String padding,
    String iv,
  ) {
    return createSymmetricCrypto(
      'DESede/$mode/$padding',
      base64.decode(key),
      utf8.encode(iv),
    ).decryptToString(data);
  }

  /// 3DES 加密为 Base64。
  String? tripleDESEncodeBase64Str(
    String data,
    String key,
    String mode,
    String padding,
    String iv,
  ) {
    return createSymmetricCryptoStr(
      'DESede/$mode/$padding',
      key,
      iv,
    ).encryptToBase64Str(data);
  }

  /// 3DES 加密为 Base64，算法参数 Base64 编码。
  String? tripleDESEncodeArgsBase64Str(
    String data,
    String key,
    String mode,
    String padding,
    String iv,
  ) {
    return createSymmetricCrypto(
      'DESede/$mode/$padding',
      base64.decode(key),
      utf8.encode(iv),
    ).encryptToBase64Str(data);
  }

  // --- Digest ---

  /// 生成摘要 hex 字符串。
  String digestHex(String data, String algorithm) =>
      _cryptoService.digestHex(data, algorithm);

  /// 生成摘要 Base64 字符串。
  String digestBase64Str(String data, String algorithm) =>
      _cryptoService.digestBase64(data, algorithm);

  // --- HMAC ---

  /// 生成 HMAC hex 字符串。
  String hMacHex(String data, String algorithm, String key) =>
      _cryptoService.hMacHex(data, algorithm, key);

  /// 生成 HMAC Base64 字符串。
  String hMacBase64(String data, String algorithm, String key) =>
      _cryptoService.hMacBase64(data, algorithm, key);

  // --- Base64 ---

  /// Base64 解码。
  String base64Decode(String str) => _cryptoService.base64Decode(str);

  /// Base64 编码。
  String base64Encode(String str) => _cryptoService.base64Encode(str);

  /// Base64 解码为字节数组。
  Uint8List base64DecodeToByteArray(String str) {
    return base64.decode(str);
  }

  // --- Hex ---

  /// Hex 解码为字符串。
  String hexDecodeToString(String hex) => _cryptoService.hexDecode(hex);

  /// Hex 编码字符串。
  String hexEncodeToString(String utf8Str) => _cryptoService.hexEncode(utf8Str);

  /// Hex 解码为字节数组。
  Uint8List hexDecodeToByteArray(String hex) {
    final result = Uint8List(hex.length ~/ 2);
    for (var i = 0; i < hex.length; i += 2) {
      result[i ~/ 2] = int.parse(hex.substring(i, i + 2), radix: 16);
    }
    return result;
  }

  // --- URL 编码 ---

  /// JavaScript encodeURI 对应实现。
  String encodeUri(String str) {
    return Uri.encodeFull(str);
  }

  /// JavaScript encodeURIComponent 对应实现。
  String encodeUriComponent(String str) {
    return Uri.encodeComponent(str);
  }

  /// JavaScript decodeURI 对应实现。
  String decodeUri(String str) {
    return Uri.decodeFull(str);
  }

  /// JavaScript decodeURIComponent 对应实现。
  String decodeUriComponent(String str) {
    return Uri.decodeComponent(str);
  }

  /// Escape 函数（对齐 Android EncoderUtils.escape）。
  String escape(String src) {
    final sb = StringBuffer();
    for (final char in src.runes) {
      if ((char >= 48 && char <= 57) ||
          (char >= 65 && char <= 90) ||
          (char >= 97 && char <= 122)) {
        sb.writeCharCode(char);
        continue;
      }
      final prefix = char < 16
          ? '%0'
          : char < 256
          ? '%'
          : '%u';
      sb.write('$prefix${char.toRadixString(16)}');
    }
    return sb.toString();
  }
}

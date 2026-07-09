import 'dart:typed_data';

/// 加解密服务抽象接口。
///
/// 对齐 Android 端 hutool-crypto + JsEncodeUtils 的功能集。
/// 纯 Dart 实现，五平台一致。
abstract class CryptoService {
  // --- Symmetric ---

  /// 创建对称加密实例。
  /// [transformation] 格式: "算法/模式/填充" 或 "算法"。
  /// 支持 AES/DES/DESede/RC4。
  SymmetricCryptoProxy createSymmetricCrypto(
    String transformation,
    Uint8List? key, [
    Uint8List? iv,
  ]);

  // --- Asymmetric ---

  /// 创建非对称加密实例。
  AsymmetricCryptoProxy createAsymmetricCrypto(String algorithm);

  // --- Digest ---

  /// MD5 摘要 hex。
  String md5Encode(String str);

  /// MD5 摘要 16 位。
  String md5Encode16(String str);

  /// 通用摘要 hex。
  String digestHex(String data, String algorithm);

  /// 通用摘要 Base64。
  String digestBase64(String data, String algorithm);

  // --- HMAC ---

  /// HMAC hex。
  String hMacHex(String data, String algorithm, String key);

  /// HMAC Base64。
  String hMacBase64(String data, String algorithm, String key);

  // --- Encoding ---

  /// Base64 编码。
  String base64Encode(String str);

  /// Base64 解码。
  String base64Decode(String str);

  /// Hex 编码。
  String hexEncode(String str);

  /// Hex 解码。
  String hexDecode(String str);
}

/// 对称加密代理接口。
abstract class SymmetricCryptoProxy {
  Uint8List encrypt(Uint8List data);
  Uint8List decrypt(Uint8List data);
  String encryptToBase64Str(String data);
  String encryptToHexStr(String data);
  Uint8List decryptFromStr(String data);
  String decryptToString(String data);
}

/// 非对称加密代理接口。
abstract class AsymmetricCryptoProxy {
  Uint8List encrypt(Uint8List data, {bool usePublicKey});
  Uint8List decrypt(Uint8List data, {bool usePublicKey});
  String encryptBase64(Uint8List data, {bool usePublicKey});
  String encryptHex(Uint8List data, {bool usePublicKey});
  String? decryptToString(String data, {bool usePublicKey});
  void setPublicKey(Uint8List keyBytes);
  void setPrivateKey(Uint8List keyBytes);
}

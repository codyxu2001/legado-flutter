import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/asn1.dart' as asn1;
import 'package:pointycastle/export.dart' as pc;

/// 非对称加密工具，对齐 hutool AsymmetricCrypto。
///
/// 支持 RSA。密钥接受 DER 编码字节。
class AsymmetricCrypto {
  AsymmetricCrypto(this.algorithm);

  final String algorithm;

  pc.RSAPublicKey? _publicKey;
  pc.RSAPrivateKey? _privateKey;

  AsymmetricCrypto setPublicKey(Uint8List keyBytes) {
    _publicKey = parseRSAPublicKeyDer(keyBytes);
    return this;
  }

  AsymmetricCrypto setPrivateKey(Uint8List keyBytes) {
    _privateKey = parseRSAPrivateKeyDer(keyBytes);
    return this;
  }

  /// Parse a SubjectPublicKeyInfo DER-encoded RSA public key.
  static pc.RSAPublicKey? parseRSAPublicKeyDer(Uint8List der) {
    try {
      final seq = asn1.ASN1Sequence.fromBytes(der);
      final subjectPublicKey = seq.elements![1] as asn1.ASN1BitString;
      final keyBytes = Uint8List.fromList(subjectPublicKey.stringValues!);
      final keySeq = asn1.ASN1Sequence.fromBytes(keyBytes);
      final modulus = (keySeq.elements![0] as asn1.ASN1Integer).integer!;
      final exponent = (keySeq.elements![1] as asn1.ASN1Integer).integer!;
      return pc.RSAPublicKey(modulus, exponent);
    } catch (_) {
      return null;
    }
  }

  /// Parse a PKCS#8 DER-encoded RSA private key.
  static pc.RSAPrivateKey? parseRSAPrivateKeyDer(Uint8List der) {
    try {
      final seq = asn1.ASN1Sequence.fromBytes(der);
      final octetString = seq.elements![2] as asn1.ASN1OctetString;
      final keySeq = asn1.ASN1Sequence.fromBytes(octetString.octets!);
      final modulus = (keySeq.elements![1] as asn1.ASN1Integer).integer!;
      final privateExponent =
          (keySeq.elements![3] as asn1.ASN1Integer).integer!;
      final p = (keySeq.elements![4] as asn1.ASN1Integer).integer;
      final q = (keySeq.elements![5] as asn1.ASN1Integer).integer;
      return pc.RSAPrivateKey(modulus, privateExponent, p, q);
    } catch (_) {
      return null;
    }
  }

  Uint8List encrypt(Uint8List data, {bool usePublicKey = true}) {
    final cipher = pc.RSAEngine();
    if (usePublicKey) {
      final key = _publicKey;
      if (key == null) throw StateError('Public key not set');
      cipher.init(true, pc.PublicKeyParameter<pc.RSAPublicKey>(key));
    } else {
      final key = _privateKey;
      if (key == null) throw StateError('Private key not set');
      cipher.init(true, pc.PrivateKeyParameter<pc.RSAPrivateKey>(key));
    }
    return cipher.process(data);
  }

  Uint8List decrypt(Uint8List data, {bool usePublicKey = true}) {
    final cipher = pc.RSAEngine();
    if (usePublicKey) {
      final key = _publicKey;
      if (key == null) throw StateError('Public key not set');
      cipher.init(false, pc.PublicKeyParameter<pc.RSAPublicKey>(key));
    } else {
      final key = _privateKey;
      if (key == null) throw StateError('Private key not set');
      cipher.init(false, pc.PrivateKeyParameter<pc.RSAPrivateKey>(key));
    }
    return cipher.process(data);
  }

  String? decryptToString(String data, {bool usePublicKey = true}) {
    final bytes = base64.decode(data);
    final result = decrypt(bytes, usePublicKey: usePublicKey);
    return utf8.decode(result, allowMalformed: true);
  }

  String encryptHex(Uint8List data, {bool usePublicKey = true}) {
    return bytesToHex(encrypt(data, usePublicKey: usePublicKey));
  }

  String encryptBase64(Uint8List data, {bool usePublicKey = true}) {
    return base64.encode(encrypt(data, usePublicKey: usePublicKey));
  }

  String encryptBase64Str(String data, {bool usePublicKey = true}) {
    return encryptBase64(utf8.encode(data), usePublicKey: usePublicKey);
  }

  static String bytesToHex(Uint8List bytes) {
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}

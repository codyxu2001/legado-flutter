import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/asn1.dart' as asn1;
import 'package:pointycastle/export.dart' as pc;

/// 签名工具，对齐 hutool Sign。
///
/// 支持 SHA256withRSA, SHA1withRSA, MD5withRSA 等 RSA 签名算法。
class CryptoSign {
  CryptoSign(this.algorithm);

  final String algorithm;

  pc.RSAPublicKey? _publicKey;
  pc.RSAPrivateKey? _privateKey;

  CryptoSign setPublicKey(Uint8List keyBytes) {
    _publicKey = parseRSAPublicKeyDer(keyBytes);
    return this;
  }

  CryptoSign setPrivateKey(Uint8List keyBytes) {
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

  Uint8List sign(Uint8List data) {
    final key = _privateKey;
    if (key == null) throw StateError('Private key not set for signing');
    final signer = pc.Signer('$digestName/RSA');
    signer.init(true, pc.PrivateKeyParameter<pc.RSAPrivateKey>(key));
    final sig = signer.generateSignature(data);
    return (sig as pc.RSASignature).bytes;
  }

  bool verify(Uint8List data, Uint8List signature) {
    final key = _publicKey;
    if (key == null) throw StateError('Public key not set for verification');
    final signer = pc.Signer('$digestName/RSA');
    signer.init(false, pc.PublicKeyParameter<pc.RSAPublicKey>(key));
    return signer.verifySignature(data, pc.RSASignature(signature));
  }

  String signHex(Uint8List data) {
    return bytesToHex(sign(data));
  }

  String signBase64(Uint8List data) {
    return base64.encode(sign(data));
  }

  String get digestName {
    final upper = algorithm.toUpperCase();
    if (upper.contains('SHA256') || upper.contains('SHA-256')) return 'SHA-256';
    if (upper.contains('SHA384') || upper.contains('SHA-384')) return 'SHA-384';
    if (upper.contains('SHA512') || upper.contains('SHA-512')) return 'SHA-512';
    if (upper.contains('SHA1') || upper.contains('SHA-1')) return 'SHA-1';
    if (upper.contains('MD5')) return 'MD5';
    return 'SHA-256';
  }

  static String bytesToHex(Uint8List bytes) {
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}

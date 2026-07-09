import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart' as pc;

/// 对称加密工具，对齐 hutool SymmetricCrypto + SymmetricCryptoAndroid。
///
/// 支持 AES/DES/DESede/RC4， transformation 格式: "算法/模式/填充" 或 "算法"。
class SymmetricCrypto {
  SymmetricCrypto(this.transformation, Uint8List? key) {
    _key = key;
    _parseTransformation();
  }

  final String transformation;
  late String _algorithm;
  late String _mode;
  late String _padding;
  Uint8List? _key;
  Uint8List? _iv;

  SymmetricCrypto setIv(Uint8List iv) {
    _iv = iv;
    return this;
  }

  void _parseTransformation() {
    final parts = transformation.split('/');
    _algorithm = parts[0].toUpperCase();
    if (parts.length >= 2) {
      _mode = parts[1].toUpperCase();
    } else {
      _mode = _algorithm == 'RC4' ? 'NONE' : 'ECB';
    }
    if (parts.length >= 3) {
      _padding = parts[2].toUpperCase();
    } else {
      _padding = _algorithm == 'RC4' ? 'NOPADDING' : 'PKCS7';
    }
  }

  // --- Public API ---

  String encryptToBase64Str(String data) {
    return base64Encode(encrypt(utf8.encode(data)));
  }

  String encryptToHexStr(String data) {
    return bytesToHex(encrypt(utf8.encode(data)));
  }

  Uint8List encrypt(Uint8List data) {
    if (_algorithm == 'RC4') return _processRC4(data);
    final cipher = _buildCipher(true);
    if (_padding != 'NOPADDING') {
      data = pkcs7Pad(data, cipher.blockSize);
    }
    return _processBlocks(cipher, data);
  }

  Uint8List decryptFromStr(String data) {
    final bytes = autoDecodeInput(data);
    return decrypt(bytes);
  }

  String decryptToString(String data) {
    final result = decryptFromStr(data);
    return utf8.decode(result, allowMalformed: true);
  }

  Uint8List decrypt(Uint8List data) {
    if (_algorithm == 'RC4') return _processRC4(data);
    final cipher = _buildCipher(false);
    final decrypted = _processBlocks(cipher, data);
    if (_padding != 'NOPADDING') {
      return pkcs7Unpad(decrypted);
    }
    return decrypted;
  }

  // --- Internal ---

  pc.BlockCipher _buildCipher(bool forEncryption) {
    final key = _key;
    if (key == null) throw StateError('Key is required');

    pc.BlockCipher engine;
    switch (_algorithm) {
      case 'AES':
        engine = pc.AESEngine();
      case 'DESEDE':
      case 'DES3':
        engine = pc.DESedeEngine();
      case 'DES':
        // DES → use DESede with 8-byte key padded to 16 bytes
        engine = pc.DESedeEngine();
        if (key.length == 8) {
          _key = Uint8List.fromList([...key, ...key]);
        }
        break;
      default:
        throw ArgumentError('Unsupported symmetric algorithm: $_algorithm');
    }

    if (_mode == 'CBC') {
      final iv = _iv;
      if (iv == null) throw StateError('IV is required for CBC mode');
      final cbc = pc.CBCBlockCipher(engine);
      cbc.init(
        forEncryption,
        pc.ParametersWithIV(pc.KeyParameter(_key!), iv),
      );
      return cbc;
    }

    engine.init(forEncryption, pc.KeyParameter(_key!));
    return engine;
  }

  Uint8List _processBlocks(pc.BlockCipher cipher, Uint8List data) {
    final blockSize = cipher.blockSize;
    final out = Uint8List(data.length);
    for (var offset = 0; offset < data.length; offset += blockSize) {
      cipher.processBlock(data, offset, out, offset);
    }
    return out;
  }

  Uint8List _processRC4(Uint8List data) {
    final key = _key;
    if (key == null) throw StateError('Key is required');
    final rc4 = pc.RC4Engine();
    rc4.init(true, pc.KeyParameter(key));
    return rc4.process(data);
  }

  // --- Utilities ---

  static Uint8List pkcs7Pad(Uint8List data, int blockSize) {
    final padLen = blockSize - (data.length % blockSize);
    return Uint8List.fromList([...data, ...List.filled(padLen, padLen)]);
  }

  static Uint8List pkcs7Unpad(Uint8List data) {
    if (data.isEmpty) return data;
    final padLen = data.last;
    if (padLen > 0 && padLen <= 16 && padLen <= data.length) {
      return Uint8List.fromList(data.sublist(0, data.length - padLen));
    }
    return data;
  }

  static Uint8List autoDecodeInput(String data) {
    if (data.isEmpty) return Uint8List(0);
    if (isHex(data)) return hexToBytes(data);
    try {
      return base64.decode(data);
    } catch (_) {
      return utf8.encode(data);
    }
  }

  static bool isHex(String s) {
    if (s.length % 2 != 0) return false;
    return RegExp(r'^[0-9a-fA-F]+$').hasMatch(s);
  }

  static String bytesToHex(Uint8List bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  static Uint8List hexToBytes(String hex) {
    final result = Uint8List(hex.length ~/ 2);
    for (var i = 0; i < hex.length; i += 2) {
      result[i ~/ 2] = int.parse(hex.substring(i, i + 2), radix: 16);
    }
    return result;
  }
}

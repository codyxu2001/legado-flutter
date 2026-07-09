import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:legado_app/network/crypto/crypto_service.dart';
import 'package:legado_app/network/crypto/crypto_service_impl.dart';

void main() {
  late GetIt getIt;

  setUp(() {
    getIt = GetIt.instance;
    getIt.reset();
  });

  tearDown(() {
    getIt.reset();
  });

  test('DI 能解析 CryptoService', () {
    getIt.registerSingleton<CryptoService>(CryptoServiceImpl());
    final s = getIt<CryptoService>();
    expect(s, isA<CryptoService>());
  });

  test('CryptoService md5Encode 返回正确结果', () {
    getIt.registerSingleton<CryptoService>(CryptoServiceImpl());
    final s = getIt<CryptoService>();
    expect(s.md5Encode(''), 'd41d8cd98f00b204e9800998ecf8427e');
    expect(s.md5Encode('hello'), '5d41402abc4b2a76b9719d911017c592');
  });

  test('CryptoService base64 编码解码', () {
    getIt.registerSingleton<CryptoService>(CryptoServiceImpl());
    final s = getIt<CryptoService>();
    expect(s.base64Decode(s.base64Encode('test')), 'test');
  });

  test('CryptoService hex 编码解码', () {
    getIt.registerSingleton<CryptoService>(CryptoServiceImpl());
    final s = getIt<CryptoService>();
    expect(s.hexDecode(s.hexEncode('Hello')), 'Hello');
  });
}

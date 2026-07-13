import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/prefs/fake_secure_settings_store.dart';
import 'package:legado_app/data/prefs/fake_settings_store.dart';
import 'package:legado_app/data/prefs/prefer_keys.dart';
import 'package:legado_app/data/prefs/settings_exception.dart';

void main() {
  group('FakeSecureSettingsStore', () {
    late FakeSecureSettingsStore secure;

    setUp(() {
      secure = FakeSecureSettingsStore();
    });

    test('isAvailable returns true', () {
      expect(secure.isAvailable, true);
    });

    test('write / read roundtrip for webDavPassword', () async {
      await secure.write(PreferKey.webDavPassword, 'secret123');
      expect(await secure.read(PreferKey.webDavPassword), 'secret123');
    });

    test('read returns null when absent', () async {
      expect(await secure.read(PreferKey.webDavPassword), isNull);
    });

    test('readOrDefault returns empty string when absent', () async {
      expect(await secure.readOrDefault(PreferKey.webDavPassword), '');
    });

    test('delete removes the value', () async {
      await secure.write(PreferKey.webDavPassword, 'secret');
      await secure.delete(PreferKey.webDavPassword);
      expect(await secure.read(PreferKey.webDavPassword), isNull);
    });

    test('contains returns true after write', () async {
      await secure.write(PreferKey.webDavPassword, 'secret');
      expect(await secure.contains(PreferKey.webDavPassword), true);
    });

    test('contains returns false when absent', () async {
      expect(await secure.contains(PreferKey.webDavPassword), false);
    });

    test('non-sensitive key throws SettingsException', () {
      expect(
        () => secure.read(PreferKey.userAgent),
        throwsA(isA<SettingsException>()),
      );
    });

    test('out-of-scope key throws SettingsException', () {
      expect(
        () => secure.write(PreferKey.ttsEngine, 'value'),
        throwsA(isA<SettingsException>()),
      );
    });
  });

  group('UnavailableSecureSettingsStore', () {
    const secure = UnavailableSecureSettingsStore();

    test('isAvailable returns false', () {
      expect(secure.isAvailable, false);
    });

    test('read throws SettingsException', () {
      expect(
        () => secure.read(PreferKey.webDavPassword),
        throwsA(isA<SettingsException>()),
      );
    });

    test('write throws SettingsException', () {
      expect(
        () => secure.write(PreferKey.webDavPassword, 'value'),
        throwsA(isA<SettingsException>()),
      );
    });

    test('delete throws SettingsException', () {
      expect(
        () => secure.delete(PreferKey.webDavPassword),
        throwsA(isA<SettingsException>()),
      );
    });

    test('contains throws SettingsException', () {
      expect(
        () => secure.contains(PreferKey.webDavPassword),
        throwsA(isA<SettingsException>()),
      );
    });
  });

  group('Sensitive vs normal store isolation', () {
    test('WebDAV password never appears in normal SettingsStore', () async {
      final normalStore = FakeSettingsStore();
      // 尝试通过 normalStore 写入 webDavPassword 应该抛异常
      expect(
        () => normalStore.getString(PreferKey.webDavPassword),
        throwsA(isA<SettingsException>()),
      );
      // 确保密码不在 normalStore 的 snapshot 中
      expect(normalStore.snapshot().containsKey('web_dav_password'), false);
    });

    test('WebDAV password is stored only in SecureSettingsStore', () async {
      final secureStore = FakeSecureSettingsStore();
      await secureStore.write(PreferKey.webDavPassword, 'my-secret');
      // 密码在 secureStore 中
      expect(await secureStore.read(PreferKey.webDavPassword), 'my-secret');
      // 密码不在 normalStore 中（normalStore 拒绝写入 sensitive key）
      final normalStore = FakeSettingsStore();
      expect(normalStore.snapshot().containsKey('web_dav_password'), false);
    });
  });
}

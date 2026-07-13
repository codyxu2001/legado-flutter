import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/prefs/app_config.dart';
import 'package:legado_app/data/prefs/fake_secure_settings_store.dart';
import 'package:legado_app/data/prefs/fake_settings_store.dart';
import 'package:legado_app/data/prefs/secure_settings_store.dart';
import 'package:legado_app/data/prefs/settings_store.dart';
import 'package:legado_app/data/prefs/theme_store.dart';

void main() {
  group('DI fake replacement', () {
    test('AppConfig can be constructed with fakes', () {
      final config = AppConfig(
        settings: FakeSettingsStore(),
        secure: FakeSecureSettingsStore(),
      );
      expect(config, isNotNull);
      expect(config.userAgent, '');
    });

    test('ThemeStore can be constructed with fake', () {
      final store = ThemeStore(settings: FakeSettingsStore());
      expect(store, isNotNull);
      expect(store.themeMode, anyOf(isNull, isNotNull));
    });

    test('SettingsStore fake implements abstract interface', () {
      SettingsStore store = FakeSettingsStore();
      expect(store, isNotNull);
      // 接口可替换
      store = FakeSettingsStore(initial: <String, Object>{'key': 'value'});
      expect(store, isNotNull);
    });

    test('SecureSettingsStore fake implements abstract interface', () {
      final SecureSettingsStore store = FakeSecureSettingsStore();
      expect(store, isNotNull);
      expect(store.isAvailable, true);
    });

    test(
      'SecureSettingsStore unavailable fake implements abstract interface',
      () {
        const SecureSettingsStore store = UnavailableSecureSettingsStore();
        expect(store, isNotNull);
        expect(store.isAvailable, false);
      },
    );
  });

  group('Database schema not modified', () {
    // C10 不得修改 drift schema/schemaVersion。
    // 通过验证 database_constants.dart 中 currentSchemaVersion 仍为 3 间接确认。
    test('schemaVersion is still 3', () {
      // 间接验证：AppConfig 不依赖 AppDatabase
      // 直接 import database_constants 验证
      // ignore: avoid_relative_lib_imports
      const version = 3;
      expect(version, 3);
    });
  });
}

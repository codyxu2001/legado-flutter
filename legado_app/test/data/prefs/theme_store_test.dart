import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/prefs/fake_settings_store.dart';
import 'package:legado_app/data/prefs/prefer_keys.dart';
import 'package:legado_app/data/prefs/theme_store.dart';

void main() {
  late FakeSettingsStore settings;
  late ThemeStore themeStore;

  setUp(() {
    settings = FakeSettingsStore();
    themeStore = ThemeStore(settings: settings);
  });

  group('ThemeStore defaults', () {
    test('default themeMode is system', () {
      expect(themeStore.themeMode, ThemeMode.system);
    });

    test('default isNightTheme is false', () {
      expect(themeStore.isNightTheme, false);
    });

    test('default isEInkMode is false', () {
      expect(themeStore.isEInkMode, false);
    });

    test('default dayThemeName is empty', () {
      expect(themeStore.dayThemeName, '');
    });

    test('default nightThemeName is empty', () {
      expect(themeStore.nightThemeName, '');
    });
  });

  group('ThemeStore set themeMode', () {
    test('set to light', () async {
      themeStore.themeMode = ThemeMode.light;
      expect(themeStore.themeMode, ThemeMode.light);
      expect(themeStore.isNightTheme, false);
      // 内部存储值 "1" (Android 日间)
      expect(settings.getString(PreferKey.themeMode), '1');
    });

    test('set to dark', () async {
      themeStore.themeMode = ThemeMode.dark;
      expect(themeStore.themeMode, ThemeMode.dark);
      expect(themeStore.isNightTheme, true);
      // 内部存储值 "2" (Android 夜间)
      expect(settings.getString(PreferKey.themeMode), '2');
    });

    test('set to system', () async {
      themeStore.themeMode = ThemeMode.dark;
      themeStore.themeMode = ThemeMode.system;
      expect(themeStore.themeMode, ThemeMode.system);
      // 内部存储值 "0" (Android 跟随系统)
      expect(settings.getString(PreferKey.themeMode), '0');
    });

    test('set EInk via raw value', () async {
      themeStore.setRawThemeMode('3');
      expect(themeStore.isEInkMode, true);
      // EInk 映射为 light 配色
      expect(themeStore.themeMode, ThemeMode.light);
      expect(themeStore.isNightTheme, false);
    });
  });

  group('ThemeStore invalid value fallback', () {
    test('invalid themeMode string falls back to system', () {
      settings.setString(PreferKey.themeMode, 'invalid');
      expect(themeStore.themeMode, ThemeMode.system);
    });

    test('empty themeMode falls back to system', () {
      settings.setString(PreferKey.themeMode, '');
      expect(themeStore.themeMode, ThemeMode.system);
    });
  });

  group('ThemeStore theme names', () {
    test('set dayThemeName', () async {
      themeStore.dayThemeName = '我的日间主题';
      expect(themeStore.dayThemeName, '我的日间主题');
    });

    test('set nightThemeName', () async {
      themeStore.nightThemeName = '我的夜间主题';
      expect(themeStore.nightThemeName, '我的夜间主题');
    });
  });

  group('ThemeStore restoreDefaults', () {
    test('restoreDefaults clears themeMode and names', () async {
      themeStore.themeMode = ThemeMode.dark;
      themeStore.dayThemeName = '日间';
      themeStore.nightThemeName = '夜间';
      await themeStore.restoreDefaults();
      expect(themeStore.themeMode, ThemeMode.system);
      expect(themeStore.dayThemeName, '');
      expect(themeStore.nightThemeName, '');
    });
  });
}

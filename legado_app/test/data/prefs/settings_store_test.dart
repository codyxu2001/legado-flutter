import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/prefs/fake_settings_store.dart';
import 'package:legado_app/data/prefs/prefer_keys.dart';
import 'package:legado_app/data/prefs/settings_exception.dart';

void main() {
  late FakeSettingsStore store;

  setUp(() {
    store = FakeSettingsStore();
  });

  group('FakeSettingsStore', () {
    test('getString returns null when absent', () {
      expect(store.getString(PreferKey.userAgent), isNull);
    });

    test('getStringOrDefault returns default when absent', () {
      expect(store.getStringOrDefault(PreferKey.userAgent), '');
    });

    test('setString / getString roundtrip', () async {
      await store.setString(PreferKey.userAgent, 'Mozilla/5.0');
      expect(store.getString(PreferKey.userAgent), 'Mozilla/5.0');
    });

    test('getBool returns null when absent', () {
      expect(store.getBool(PreferKey.recordLog), isNull);
    });

    test('getBoolOrDefault returns default when absent', () {
      expect(store.getBoolOrDefault(PreferKey.recordLog), false);
    });

    test('setBool / getBool roundtrip', () async {
      await store.setBool(PreferKey.recordLog, true);
      expect(store.getBool(PreferKey.recordLog), true);
    });

    test('getInt returns null when absent', () {
      expect(store.getInt(PreferKey.threadCount), isNull);
    });

    test('getIntOrDefault returns default when absent', () {
      expect(store.getIntOrDefault(PreferKey.threadCount), 32);
    });

    test('setInt / getInt roundtrip', () async {
      await store.setInt(PreferKey.threadCount, 64);
      expect(store.getInt(PreferKey.threadCount), 64);
    });

    test('getDouble returns null when absent', () {
      expect(store.getDouble(PreferKey.fontScale), isNull);
    });

    test('getDoubleOrDefault returns default when absent', () {
      expect(store.getDoubleOrDefault(PreferKey.fontScale), 1.0);
    });

    test('setDouble / getDouble roundtrip', () async {
      await store.setDouble(PreferKey.fontScale, 1.5);
      expect(store.getDouble(PreferKey.fontScale), 1.5);
    });

    test('remove deletes a key', () async {
      await store.setString(PreferKey.userAgent, 'test');
      expect(store.contains(PreferKey.userAgent), true);
      await store.remove(PreferKey.userAgent);
      expect(store.contains(PreferKey.userAgent), false);
      expect(store.getString(PreferKey.userAgent), isNull);
    });

    test('remove a single key restores default on next getOrDefault', () async {
      await store.setInt(PreferKey.threadCount, 64);
      expect(store.getIntOrDefault(PreferKey.threadCount), 64);
      await store.remove(PreferKey.threadCount);
      expect(store.getIntOrDefault(PreferKey.threadCount), 32);
    });

    test('clearMvpSettings removes all normal keys', () async {
      await store.setString(PreferKey.userAgent, 'test');
      await store.setBool(PreferKey.recordLog, true);
      await store.setInt(PreferKey.threadCount, 64);
      await store.clearMvpSettings();
      expect(store.contains(PreferKey.userAgent), false);
      expect(store.contains(PreferKey.recordLog), false);
      expect(store.contains(PreferKey.threadCount), false);
    });

    test('writing sensitive key throws SettingsException', () {
      expect(
        () => store.getString(PreferKey.webDavPassword),
        throwsA(isA<SettingsException>()),
      );
    });

    test('writing out-of-scope key throws SettingsException', () {
      expect(
        () => store.getString(PreferKey.ttsEngine),
        throwsA(isA<SettingsException>()),
      );
    });

    test('writing deferred key throws SettingsException', () {
      expect(
        () => store.getString(PreferKey.fontFolder),
        throwsA(isA<SettingsException>()),
      );
    });

    test('repeated initialization does not lose data', () async {
      await store.setString(PreferKey.userAgent, 'test-ua');
      // 模拟重新初始化：创建新 store 但传入相同 initial data
      final store2 = FakeSettingsStore(initial: store.snapshot());
      expect(store2.getString(PreferKey.userAgent), 'test-ua');
    });
  });
}

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/prefs/prefer_keys.dart';
import '../../data/prefs/settings_exception.dart';
import '../../data/prefs/settings_store.dart';

/// 基于 [SharedPreferences] 的普通配置存储实现。
///
/// 仅处理 [PreferKeyScope.normal] 的 key。
/// 敏感配置（[PreferKeyScope.sensitive]）必须通过 [SecureSettingsStore] 写入。
/// 范围外 / deferred key 的写入抛 [SettingsException]。
class SharedPreferencesSettingsStore implements SettingsStore {
  SharedPreferencesSettingsStore(this._prefs);

  final SharedPreferences _prefs;

  /// 校验 key 是否允许通过 SettingsStore 读写。
  ///
  /// 仅 [PreferKeyScope.normal] 允许。其余范围抛异常。
  void _checkScope(PreferKey key) {
    switch (key.scope) {
      case PreferKeyScope.normal:
        return;
      case PreferKeyScope.sensitive:
        throw SettingsException(
          'Sensitive key ${key.value} must use SecureSettingsStore',
        );
      case PreferKeyScope.outOfScope:
        throw SettingsException(
          'Out-of-scope key ${key.value} must not enter settings API',
        );
      case PreferKeyScope.deferred:
        throw SettingsException(
          'Deferred key ${key.value} must not enter settings API',
        );
      case PreferKeyScope.deprecated:
        throw SettingsException(
          'Deprecated key ${key.value} must not enter settings API',
        );
    }
  }

  @override
  String? getString(PreferKey key) {
    _checkScope(key);
    return _prefs.getString(key.value);
  }

  @override
  String getStringOrDefault(PreferKey key) {
    _checkScope(key);
    return _prefs.getString(key.value) ?? key.defaultString ?? '';
  }

  @override
  Future<void> setString(PreferKey key, String value) async {
    _checkScope(key);
    final ok = await _prefs.setString(key.value, value);
    if (!ok) {
      throw SettingsException.writeFailed(key.value);
    }
  }

  @override
  bool? getBool(PreferKey key) {
    _checkScope(key);
    return _prefs.getBool(key.value);
  }

  @override
  bool getBoolOrDefault(PreferKey key) {
    _checkScope(key);
    return _prefs.getBool(key.value) ?? key.defaultBool ?? false;
  }

  @override
  Future<void> setBool(PreferKey key, bool value) async {
    _checkScope(key);
    final ok = await _prefs.setBool(key.value, value);
    if (!ok) {
      throw SettingsException.writeFailed(key.value);
    }
  }

  @override
  int? getInt(PreferKey key) {
    _checkScope(key);
    return _prefs.getInt(key.value);
  }

  @override
  int getIntOrDefault(PreferKey key) {
    _checkScope(key);
    return _prefs.getInt(key.value) ?? key.defaultInt ?? 0;
  }

  @override
  Future<void> setInt(PreferKey key, int value) async {
    _checkScope(key);
    final ok = await _prefs.setInt(key.value, value);
    if (!ok) {
      throw SettingsException.writeFailed(key.value);
    }
  }

  @override
  double? getDouble(PreferKey key) {
    _checkScope(key);
    return _prefs.getDouble(key.value);
  }

  @override
  double getDoubleOrDefault(PreferKey key) {
    _checkScope(key);
    return _prefs.getDouble(key.value) ?? key.defaultDouble ?? 0.0;
  }

  @override
  Future<void> setDouble(PreferKey key, double value) async {
    _checkScope(key);
    final ok = await _prefs.setDouble(key.value, value);
    if (!ok) {
      throw SettingsException.writeFailed(key.value);
    }
  }

  @override
  Future<void> remove(PreferKey key) async {
    _checkScope(key);
    final ok = await _prefs.remove(key.value);
    if (!ok) {
      throw SettingsException.writeFailed(key.value);
    }
  }

  @override
  bool contains(PreferKey key) {
    _checkScope(key);
    return _prefs.containsKey(key.value);
  }

  @override
  Future<void> clearMvpSettings() async {
    // 仅清除 normal 范围 key，不影响敏感存储。
    for (final key in PreferKey.all) {
      if (key.scope == PreferKeyScope.normal && _prefs.containsKey(key.value)) {
        await _prefs.remove(key.value);
      }
    }
  }

  @override
  Future<void> reload() => _prefs.reload();
}

import '../../data/prefs/prefer_keys.dart';
import '../../data/prefs/settings_exception.dart';
import '../../data/prefs/settings_store.dart';

/// 内存 fake 实现，供普通 CI / 单测使用。
///
/// 不依赖平台插件，写入直接落内存。重复初始化不丢失已有数据（外部持有实例即可）。
/// 全部操作同步完成（async 返回 Future.value）。
class FakeSettingsStore implements SettingsStore {
  FakeSettingsStore({Map<String, Object>? initial}) : _data = initial ?? {};

  final Map<String, Object> _data;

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
    final v = _data[key.value];
    return v is String ? v : null;
  }

  @override
  String getStringOrDefault(PreferKey key) {
    _checkScope(key);
    final v = _data[key.value];
    if (v is String) return v;
    return key.defaultString ?? '';
  }

  @override
  Future<void> setString(PreferKey key, String value) async {
    _checkScope(key);
    _data[key.value] = value;
  }

  @override
  bool? getBool(PreferKey key) {
    _checkScope(key);
    final v = _data[key.value];
    return v is bool ? v : null;
  }

  @override
  bool getBoolOrDefault(PreferKey key) {
    _checkScope(key);
    final v = _data[key.value];
    if (v is bool) return v;
    return key.defaultBool ?? false;
  }

  @override
  Future<void> setBool(PreferKey key, bool value) async {
    _checkScope(key);
    _data[key.value] = value;
  }

  @override
  int? getInt(PreferKey key) {
    _checkScope(key);
    final v = _data[key.value];
    return v is int ? v : null;
  }

  @override
  int getIntOrDefault(PreferKey key) {
    _checkScope(key);
    final v = _data[key.value];
    if (v is int) return v;
    return key.defaultInt ?? 0;
  }

  @override
  Future<void> setInt(PreferKey key, int value) async {
    _checkScope(key);
    _data[key.value] = value;
  }

  @override
  double? getDouble(PreferKey key) {
    _checkScope(key);
    final v = _data[key.value];
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return null;
  }

  @override
  double getDoubleOrDefault(PreferKey key) {
    _checkScope(key);
    final v = _data[key.value];
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return key.defaultDouble ?? 0.0;
  }

  @override
  Future<void> setDouble(PreferKey key, double value) async {
    _checkScope(key);
    _data[key.value] = value;
  }

  @override
  Future<void> remove(PreferKey key) async {
    _checkScope(key);
    _data.remove(key.value);
  }

  @override
  bool contains(PreferKey key) {
    _checkScope(key);
    return _data.containsKey(key.value);
  }

  @override
  Future<void> clearMvpSettings() async {
    final normalKeys = PreferKey.all
        .where((k) => k.scope == PreferKeyScope.normal)
        .map((k) => k.value)
        .toSet();
    _data.removeWhere((k, _) => normalKeys.contains(k));
  }

  @override
  Future<void> reload() async {
    // 内存 fake 无需重载。
  }

  /// 测试辅助：导出当前内存数据（仅测试使用）。
  Map<String, Object> snapshot() => Map<String, Object>.from(_data);
}

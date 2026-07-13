import '../../data/prefs/prefer_keys.dart';
import '../../data/prefs/secure_settings_store.dart';
import '../../data/prefs/settings_exception.dart';

/// 内存 fake 实现，供普通 CI / 单测使用。
///
/// 不依赖平台插件。runtime 始终「可用」（内存可写），不会触发
/// [SettingsException.secureUnavailable]。
class FakeSecureSettingsStore implements SecureSettingsStore {
  FakeSecureSettingsStore({Map<String, String>? initial})
    : _data = initial ?? {};

  final Map<String, String> _data;

  @override
  bool get isAvailable => true;

  @override
  Future<String?> read(PreferKey key) async {
    checkSensitiveScope(key);
    return _data[key.value];
  }

  @override
  Future<String> readOrDefault(PreferKey key) async {
    final v = await read(key);
    return v ?? '';
  }

  @override
  Future<void> write(PreferKey key, String value) async {
    checkSensitiveScope(key);
    _data[key.value] = value;
  }

  @override
  Future<void> delete(PreferKey key) async {
    checkSensitiveScope(key);
    _data.remove(key.value);
  }

  @override
  Future<bool> contains(PreferKey key) async {
    checkSensitiveScope(key);
    return _data.containsKey(key.value);
  }

  /// 测试辅助：导出当前内存数据（仅测试使用）。
  Map<String, String> snapshot() => Map<String, String>.from(_data);
}

/// 不可用 fake 实现，用于测试 secure storage runtime 不可用场景。
///
/// 所有操作抛 [SettingsException.secureUnavailable]，不降级为明文。
class UnavailableSecureSettingsStore implements SecureSettingsStore {
  const UnavailableSecureSettingsStore();

  @override
  bool get isAvailable => false;

  @override
  Future<String?> read(PreferKey key) async {
    checkSensitiveScope(key);
    throw const SettingsException('Unavailable secure store (test fixture)');
  }

  @override
  Future<String> readOrDefault(PreferKey key) async {
    checkSensitiveScope(key);
    throw const SettingsException('Unavailable secure store (test fixture)');
  }

  @override
  Future<void> write(PreferKey key, String value) async {
    checkSensitiveScope(key);
    throw const SettingsException('Unavailable secure store (test fixture)');
  }

  @override
  Future<void> delete(PreferKey key) async {
    checkSensitiveScope(key);
    throw const SettingsException('Unavailable secure store (test fixture)');
  }

  @override
  Future<bool> contains(PreferKey key) async {
    checkSensitiveScope(key);
    throw const SettingsException('Unavailable secure store (test fixture)');
  }
}

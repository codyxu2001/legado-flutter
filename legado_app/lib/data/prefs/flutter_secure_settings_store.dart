import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/prefs/prefer_keys.dart';
import '../../data/prefs/secure_settings_store.dart';
import '../../data/prefs/settings_exception.dart';

/// 基于 [FlutterSecureStorage] 的敏感配置存储实现。
///
/// 五平台支持：
/// - Android: EncryptedSharedPreferences (AES-256, AES-256-GCM).
/// - iOS: Keychain.
/// - Windows: DPAPI.
/// - macOS: Keychain (需要 keychain sharing 启用，或使用 default group).
/// - Linux: libsecret (需要 `libsecret-1-dev` 和 `gnome-keyring` 或兼容服务).
///
/// Linux 系统依赖（不强制安装，仅记录）：
///   - libsecret-1-dev（编译期）
///   - gnome-keyring / kwalletd5（运行期）
///
/// runtime 不支持时所有操作抛 [SettingsException.secureUnavailable]，
/// 不降级为明文 fallback。
class FlutterSecureSettingsStore implements SecureSettingsStore {
  FlutterSecureSettingsStore({
    FlutterSecureStorage? secureStorage,
    AndroidOptions? androidOptions,
    IOSOptions? iosOptions,
    LinuxOptions? linuxOptions,
  }) : _secureStorage =
           secureStorage ??
           FlutterSecureStorage(
             aOptions:
                 androidOptions ??
                 const AndroidOptions(encryptedSharedPreferences: true),
             iOptions: iosOptions ?? const IOSOptions(),
             lOptions: linuxOptions ?? const LinuxOptions(),
           );

  final FlutterSecureStorage _secureStorage;

  bool _availabilityChecked = false;
  bool? _cachedAvailability;

  /// 探测当前 runtime 是否支持 secure storage。
  ///
  /// 通过尝试读取一个已知 key 实现：若 platform plugin 未注册或抛
  /// `MissingPluginException` / `PlatformException`，则视为不可用。
  /// 探测结果会缓存，避免重复 IO。
  @override
  bool get isAvailable {
    if (_availabilityChecked) {
      return _cachedAvailability ?? false;
    }
    // 同步接口无法执行平台调用，这里延迟到首次 read/write 时探测。
    // 调用方应优先捕获 read/write 抛出的 SettingsException.secureUnavailable。
    return true;
  }

  Future<bool> _probeAvailability() async {
    if (_availabilityChecked) {
      return _cachedAvailability ?? false;
    }
    try {
      // 尝试读取探测 key。任何平台异常都视为不可用。
      await _secureStorage.read(
        key: '__legado_secure_probe__',
        aOptions: const AndroidOptions(encryptedSharedPreferences: true),
      );
      _cachedAvailability = true;
    } on Object catch (_) {
      _cachedAvailability = false;
    }
    _availabilityChecked = true;
    return _cachedAvailability ?? false;
  }

  Future<void> _ensureAvailable() async {
    final ok = await _probeAvailability();
    if (!ok) {
      throw const SettingsException(
        'Secure storage is unavailable on this platform.',
      );
    }
  }

  @override
  Future<String?> read(PreferKey key) async {
    checkSensitiveScope(key);
    await _ensureAvailable();
    try {
      return await _secureStorage.read(key: key.value);
    } on Object catch (e) {
      throw SettingsException.secureUnavailable(e.toString());
    }
  }

  @override
  Future<String> readOrDefault(PreferKey key) async {
    final v = await read(key);
    return v ?? '';
  }

  @override
  Future<void> write(PreferKey key, String value) async {
    checkSensitiveScope(key);
    await _ensureAvailable();
    try {
      await _secureStorage.write(key: key.value, value: value);
    } on Object catch (e) {
      throw SettingsException.secureUnavailable(e.toString());
    }
  }

  @override
  Future<void> delete(PreferKey key) async {
    checkSensitiveScope(key);
    await _ensureAvailable();
    try {
      await _secureStorage.delete(key: key.value);
    } on Object catch (e) {
      throw SettingsException.secureUnavailable(e.toString());
    }
  }

  @override
  Future<bool> contains(PreferKey key) async {
    checkSensitiveScope(key);
    await _ensureAvailable();
    try {
      return await _secureStorage.containsKey(key: key.value);
    } on Object catch (e) {
      throw SettingsException.secureUnavailable(e.toString());
    }
  }
}

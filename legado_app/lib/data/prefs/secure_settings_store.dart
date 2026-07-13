import '../../data/prefs/prefer_keys.dart';
import '../../data/prefs/settings_exception.dart';

/// 敏感配置存储抽象。
///
/// 仅处理 [PreferKeyScope.sensitive] 的 key（如 WebDAV 密码）。
/// 不得降级为明文 fallback：runtime 不支持 secure storage 时返回明确错误。
abstract class SecureSettingsStore {
  /// 读取敏感字符串。
  ///
  /// 不存在时返回 null。
  /// runtime 不支持 secure storage 时抛 [SettingsException.secureUnavailable]。
  Future<String?> read(PreferKey key);

  /// 读取敏感字符串，不存在时返回空字符串。
  Future<String> readOrDefault(PreferKey key);

  /// 写入敏感字符串。
  ///
  /// runtime 不支持 secure storage 时抛 [SettingsException.secureUnavailable]。
  Future<void> write(PreferKey key, String value);

  /// 删除敏感字符串。
  Future<void> delete(PreferKey key);

  /// 是否包含敏感字符串。
  Future<bool> contains(PreferKey key);

  /// 当前 runtime 是否支持 secure storage。
  ///
  /// 用于诊断 / UI 提示。调用方在写入前应捕获 [SettingsException]。
  bool get isAvailable;
}

/// 校验 key 是否允许通过 SecureSettingsStore 读写。
///
/// 仅 [PreferKeyScope.sensitive] 允许。其余范围抛 [SettingsException]。
void checkSensitiveScope(PreferKey key) {
  if (key.scope != PreferKeyScope.sensitive) {
    throw SettingsException(
      'Key ${key.value} is not sensitive; must use SettingsStore or be out-of-scope',
    );
  }
}

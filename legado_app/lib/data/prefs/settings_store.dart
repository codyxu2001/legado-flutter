import '../../data/prefs/prefer_keys.dart';
import '../../data/prefs/settings_exception.dart';

/// 普通配置存储抽象。
///
/// 不暴露 shared_preferences 的具体类型给 feature/domain 层。
/// 写入失败抛 [SettingsException]，由调用方捕获。
abstract class SettingsStore {
  /// 读取字符串。
  String? getString(PreferKey key);

  /// 读取字符串，不存在时返回默认值。
  String getStringOrDefault(PreferKey key);

  /// 写入字符串。
  Future<void> setString(PreferKey key, String value);

  /// 读取布尔。
  bool? getBool(PreferKey key);

  /// 读取布尔，不存在时返回默认值。
  bool getBoolOrDefault(PreferKey key);

  /// 写入布尔。
  Future<void> setBool(PreferKey key, bool value);

  /// 读取整数。
  int? getInt(PreferKey key);

  /// 读取整数，不存在时返回默认值。
  int getIntOrDefault(PreferKey key);

  /// 写入整数。
  Future<void> setInt(PreferKey key, int value);

  /// 读取浮点数。
  double? getDouble(PreferKey key);

  /// 读取浮点数，不存在时返回默认值。
  double getDoubleOrDefault(PreferKey key);

  /// 写入浮点数。
  Future<void> setDouble(PreferKey key, double value);

  /// 移除指定 key。
  Future<void> remove(PreferKey key);

  /// 是否包含指定 key。
  bool contains(PreferKey key);

  /// 清理所有 MVP 范围设置（不影响 secure storage）。
  ///
  /// 用于「恢复默认」场景。不得误删 secure storage 中的敏感值。
  Future<void> clearMvpSettings();

  /// 重新加载（仅 SharedPreferences 实现，内存 fake 无操作）。
  Future<void> reload();
}

/// 默认值取值扩展。
extension PreferKeyDefaultExtension on PreferKey {
  /// 取字符串默认值。
  String? get defaultString {
    final v = defaultValue;
    if (v is String) return v;
    return null;
  }

  /// 取布尔默认值。
  bool? get defaultBool {
    final v = defaultValue;
    if (v is bool) return v;
    return null;
  }

  /// 取整数默认值。
  int? get defaultInt {
    final v = defaultValue;
    if (v is int) return v;
    return null;
  }

  /// 取浮点数默认值。
  double? get defaultDouble {
    final v = defaultValue;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return null;
  }
}

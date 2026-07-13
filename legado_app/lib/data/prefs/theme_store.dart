import 'package:flutter/material.dart';

import '../../data/prefs/prefer_keys.dart';
import '../../data/prefs/settings_store.dart';

/// 主题配置持久化服务。
///
/// 对应 Android `AppConfig.themeMode` 与 `ThemeStorePrefKeys`。
/// 仅持久化主题模式标识（light/dark/system/eink），不实现具体主题 UI。
/// 与 Flutter [ThemeMode] 适配，不重复创建第二套主题系统。
/// 无效值回退到 system / default，不导致启动失败。
/// 不把具体 BuildContext 存入 data 层。
class ThemeStore {
  ThemeStore({required SettingsStore settings})
    // ignore: prefer_initializing_formals
    : _settings = settings;

  final SettingsStore _settings;

  /// 主题模式（light/dark/system）。
  ///
  /// 对应 PreferKey.themeMode，但内部转换为 Flutter [ThemeMode]。
  /// 注意：Android "0" 是跟随系统，"1" 日间，"2" 夜间，"3" EInk。
  /// EInk 在 Flutter 端映射为 light（与 Android `AppConfig.isEInkMode` 一致：
  /// EInk 与夜间模式互斥，使用日间配色）。
  ThemeMode get themeMode =>
      _parseThemeMode(_settings.getStringOrDefault(PreferKey.themeMode));

  set themeMode(ThemeMode mode) =>
      _settings.setString(PreferKey.themeMode, _serializeThemeMode(mode));

  /// 当前是否夜间主题。
  ///
  /// 注意：纯 Dart 层无法判定系统夜间模式（需要 MediaQuery）。
  /// 当 themeMode == system 时返回 false，UI 层应自行结合
  /// `MediaQuery.platformBrightness` 解析 system 模式。
  bool get isNightTheme {
    final raw = _settings.getStringOrDefault(PreferKey.themeMode);
    switch (raw) {
      case '1':
        return false;
      case '2':
        return true;
      case '3':
        return false;
      default:
        return false;
    }
  }

  /// 是否 EInk 模式（独立于 light/dark/system）。
  bool get isEInkMode =>
      _settings.getStringOrDefault(PreferKey.themeMode) == '3';

  /// 日间阅读主题名。
  String get dayThemeName => _settings.getStringOrDefault(PreferKey.dThemeName);
  set dayThemeName(String v) => _settings.setString(PreferKey.dThemeName, v);

  /// 夜间阅读主题名。
  String get nightThemeName =>
      _settings.getStringOrDefault(PreferKey.dNThemeName);
  set nightThemeName(String v) => _settings.setString(PreferKey.dNThemeName, v);

  /// 解析存储值到 [ThemeMode]。
  ///
  /// 无效值（包括 null / 空字符串 / 未知整数）回退到 [ThemeMode.system]。
  static ThemeMode _parseThemeMode(String raw) {
    switch (raw) {
      case '1':
        return ThemeMode.light;
      case '2':
        return ThemeMode.dark;
      case '3':
        // EInk 使用 light 配色（与 AppConfig.isEInkMode 语义一致）。
        return ThemeMode.light;
      case '0':
      default:
        return ThemeMode.system;
    }
  }

  /// 序列化 [ThemeMode] 到存储值。
  ///
  /// 注意：[ThemeMode.light] 序列化为 "1"（日间），与 AppConfig "1" 一致。
  /// EInk ("3") 只能通过直接 set themeMode 字符串设置，
  /// Flutter [ThemeMode] 没有 EInk 概念。
  static String _serializeThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return '1';
      case ThemeMode.dark:
        return '2';
      case ThemeMode.system:
        return '0';
    }
  }

  /// 直接设置原始字符串值（用于设置 EInk = "3"）。
  void setRawThemeMode(String raw) =>
      _settings.setString(PreferKey.themeMode, raw);

  /// 恢复主题设置为默认（system + 清空日间/夜间主题名）。
  Future<void> restoreDefaults() async {
    await _settings.remove(PreferKey.themeMode);
    await _settings.remove(PreferKey.dThemeName);
    await _settings.remove(PreferKey.dNThemeName);
  }
}

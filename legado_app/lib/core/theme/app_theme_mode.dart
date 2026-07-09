import 'package:flutter/material.dart';

/// 应用主题模式封装。
///
/// 对应 Android `AppTheme.Light` / `AppTheme.Dark`。
/// 自定义阅读主题（背景图/配色）由 ReadBookConfig 驱动，后续 batch 接入。
class AppThemeMode {
  const AppThemeMode._();

  /// 默认亮色。
  static ThemeMode defaultMode = ThemeMode.system;

  /// 解析存储值（int）到 ThemeMode。
  static ThemeMode fromIndex(int? index) {
    switch (index) {
      case 0:
        return ThemeMode.light;
      case 1:
        return ThemeMode.dark;
      case 2:
      default:
        return ThemeMode.system;
    }
  }

  /// 序列化。
  static int toIndex(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 0;
      case ThemeMode.dark:
        return 1;
      case ThemeMode.system:
        return 2;
    }
  }
}

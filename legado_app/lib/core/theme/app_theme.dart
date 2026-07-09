import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimens.dart';

/// 应用主题。
///
/// 对应 Android `AppTheme.Light` / `AppTheme.Dark`（含 values-night）。
/// 提供 light/dark 两个 [ThemeData]，覆盖 ColorScheme/AppBar/分割线/elevation。
/// 自定义阅读主题（背景图/独立配色）后续 batch 经 ThemeExtension + ReadBookConfig 接入。
abstract final class AppTheme {
  /// 亮色主题。
  static ThemeData get light => _buildTheme(Brightness.light);

  /// 暗色主题。
  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final bool isLight = brightness == Brightness.light;
    final ColorScheme colorScheme = ColorScheme(
      brightness: brightness,
      primary: isLight ? AppColors.lightPrimary : AppColors.darkPrimary,
      onPrimary: AppColors.white,
      primaryContainer: isLight
          ? AppColors.lightPrimaryDark
          : AppColors.darkPrimaryDark,
      onPrimaryContainer: AppColors.white,
      secondary: isLight ? AppColors.lightAccent : AppColors.darkAccent,
      onSecondary: AppColors.white,
      surface: isLight
          ? AppColors.lightBackgroundCard
          : AppColors.darkBackgroundCard,
      onSurface: isLight
          ? AppColors.lightPrimaryText
          : AppColors.darkPrimaryText,
      error: AppColors.error,
      onError: AppColors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: isLight
          ? AppColors.lightBackground
          : AppColors.darkBackground,
      dividerColor: isLight ? AppColors.lightDivider : AppColors.darkDivider,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: AppDimens.toolbarElevation,
        backgroundColor: isLight
            ? AppColors.lightBackgroundMenu
            : AppColors.darkBackgroundMenu,
        foregroundColor: isLight
            ? AppColors.lightPrimaryText
            : AppColors.darkPrimaryText,
      ),
      textTheme: TextTheme(
        bodySmall: TextStyle(
          color: isLight
              ? AppColors.lightSecondaryText
              : AppColors.darkSecondaryText,
        ),
        bodyMedium: TextStyle(
          color: isLight
              ? AppColors.lightPrimaryText
              : AppColors.darkPrimaryText,
        ),
      ),
    );
  }
}

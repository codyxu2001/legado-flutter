import 'package:flutter/material.dart';

import 'app_colors.dart';

/// 阅读主题扩展（ThemeExtension）。
///
/// 承载文本阅读相关语义色（高亮/夜间遮罩/背景图引用等），
/// 由 ReadBookConfig 在后续 batch 注入到 ThemeData.extensions。
/// 当前为骨架占位。
@immutable
class ReadThemeExtension extends ThemeExtension<ReadThemeExtension> {
  const ReadThemeExtension({
    this.highlight = AppColors.highlight,
    this.nightMask = AppColors.nightMask,
    this.backgroundImagePath,
  });

  /// 搜索定位/书签高亮色（非 TTS）。
  final Color highlight;

  /// 夜间遮罩色。
  final Color nightMask;

  /// 阅读背景图 asset 路径（assets/backgrounds/ 下的文件名）。
  final String? backgroundImagePath;

  @override
  ReadThemeExtension copyWith({
    Color? highlight,
    Color? nightMask,
    String? backgroundImagePath,
  }) => ReadThemeExtension(
    highlight: highlight ?? this.highlight,
    nightMask: nightMask ?? this.nightMask,
    backgroundImagePath: backgroundImagePath ?? this.backgroundImagePath,
  );

  @override
  ReadThemeExtension lerp(ReadThemeExtension? other, double t) {
    if (other == null) return this;
    return ReadThemeExtension(
      highlight: Color.lerp(highlight, other.highlight, t)!,
      nightMask: Color.lerp(nightMask, other.nightMask, t)!,
      backgroundImagePath: t < 0.5
          ? backgroundImagePath
          : other.backgroundImagePath,
    );
  }
}

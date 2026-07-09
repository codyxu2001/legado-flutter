import 'package:flutter/material.dart';

/// 应用颜色常量。
///
/// 提取自 Android `res/values/colors.xml` 与 `res/values-night/colors.xml`，
/// 仅保留与「找书 → 管理书 → 文本阅读」链路相关的语义色。
/// 部分引用了 `colors_material_design.xml` 的 md_* 色值（Material Design 标准值），
/// 精确值待确认（见 docs/resource_mapping.md）。
abstract final class AppColors {
  // ---- 通用色 ----
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);

  /// 朗读/搜索高亮色（非 TTS：搜索定位/书签高亮也使用）。
  static const Color highlight = Color(0xFFD3321B);

  static const Color error = Color(0xFFEB4333);
  static const Color success = Color(0xFF439B53);

  // ---- Light 语义色 ----
  // primary = md_light_blue_600, accent = md_pink_800, background = md_grey_50...
  static const Color lightPrimary = Color(0xFF039BE5); // md_light_blue_600 待确认
  static const Color lightPrimaryDark = Color(
    0xFF0288D1,
  ); // md_light_blue_700 待确认
  static const Color lightAccent = Color(0xFFAD1457); // md_pink_800 待确认
  static const Color lightBackground = Color(0xFFFAFAFA); // md_grey_50
  static const Color lightBackgroundCard = Color(0xFFF5F5F5); // md_grey_100
  static const Color lightBackgroundMenu = Color(0xFFEEEEEE); // md_grey_200
  static const Color lightPrimaryText = Color(0xDE000000); // #de000000
  static const Color lightSecondaryText = Color(0x8A000000); // #8a000000
  static const Color lightDivider = Color(0x66666666);
  static const Color lightStatusBar = Color(0x19000000);
  static const Color lightNavBar = Color(0xFFF4F4F4);

  // ---- Dark 语义色 ----
  // primary = md_blue_grey_600, accent = md_deep_orange_800, background = md_grey_900...
  static const Color darkPrimary = Color(0xFF546E7A); // md_blue_grey_600 待确认
  static const Color darkPrimaryDark = Color(
    0xFF455A64,
  ); // md_blue_grey_700 待确认
  static const Color darkAccent = Color(0xFFD84315); // md_deep_orange_800 待确认
  static const Color darkBackground = Color(0xFF212121); // md_grey_900
  static const Color darkBackgroundCard = Color(0xFF303030); // md_grey_850
  static const Color darkBackgroundMenu = Color(0xFF424242); // md_grey_800
  static const Color darkPrimaryText = Color(0xFFFFFFFF);
  static const Color darkSecondaryText = Color(0xB3FFFFFF);
  static const Color darkDivider = Color(0xFF363636);
  static const Color darkStatusBar = Color(0x19000000);
  static const Color darkNavBar = Color(0xFF222222);

  /// 夜间遮罩（阅读夜间模式叠加）。
  static const Color nightMask = Color(0x69000000);

  // ---- 透明度阶梯 ----
  static const Color transparent10Light = Color(0x10000000);
  static const Color transparent20Light = Color(0x20000000);
  static const Color transparent30Light = Color(0x30000000);
  static const Color transparent50Light = Color(0x50000000);
}

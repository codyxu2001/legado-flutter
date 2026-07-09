import 'package:flutter/material.dart';

import 'app_dimens.dart';

/// 应用通用文字样式。
///
/// 基于 dimens 的通用字号（14/16/18sp）。阅读器正文样式由 reader_engine 自绘管理。
class AppTextStyles {
  const AppTextStyles._();

  static TextStyle normal(BuildContext context) =>
      Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(fontSize: AppDimens.fontSizeNormal) ??
      const TextStyle(fontSize: AppDimens.fontSizeNormal);

  static TextStyle middle(BuildContext context) =>
      Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontSize: AppDimens.fontSizeMiddle) ??
      const TextStyle(fontSize: AppDimens.fontSizeMiddle);

  static TextStyle large(BuildContext context) =>
      Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontSize: AppDimens.fontSizeLarge) ??
      const TextStyle(fontSize: AppDimens.fontSizeLarge);
}

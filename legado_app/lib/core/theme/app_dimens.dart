/// 应用基础尺寸常量。
///
/// 提取自 Android `res/values/dimens.xml`，仅保留通用间距/字号/圆角/分割线/高度。
/// 阅读器排版尺寸（字号/行距/段距）由 ReadBookConfig 驱动，不在本文件。
abstract final class AppDimens {
  // ---- 间距 ----
  static const double activityHorizontalMargin = 16;
  static const double activityVerticalMargin = 16;
  static const double fabMargin = 16;
  static const double navHeaderVerticalSpacing = 8;
  static const double navHeaderHeight = 176;
  static const double fixedHeightBottomPadding = 8;

  // ---- 字号（通用 UI，非阅读器）----
  static const double fontSizeNormal = 14;
  static const double fontSizeMiddle = 16;
  static const double fontSizeLarge = 18;
  static const double descIconSize = 18;

  // ---- 线/阴影/elevation ----
  static const double lineHeight = 0.8;
  static const double shadowHeight = 10;
  static const double toolbarElevation = 4;

  // ---- FastScroll（待确认是否迁移，先保留值）----
  static const double fastScrollMinThumbHeight = 24;
  static const double fastScrollBubbleRadius = 44;
  static const double fastScrollBubbleSize = 88;
  static const double fastScrollBubbleTextSize = 48;
  static const double fastScrollBubblePadding = 16;
  static const double fastScrollHandleHeight = 40;
  static const double fastScrollHandleWidth = 8;
  static const double fastScrollTrackWidth = 2;
}

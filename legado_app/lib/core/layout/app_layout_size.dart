import 'app_breakpoints.dart';

/// 响应式布局尺寸分级（对应 Material 3 窗口尺寸类）。
enum LayoutSize { compact, medium, expanded, large }

/// 由宽度推断 [LayoutSize]。
LayoutSize layoutSizeFromWidth(double width) {
  if (width < AppBreakpoints.compactUpper) return LayoutSize.compact;
  if (width < AppBreakpoints.mediumUpper) return LayoutSize.medium;
  if (width < AppBreakpoints.expandedUpper) return LayoutSize.expanded;
  return LayoutSize.large;
}

/// [LayoutSize] 便捷属性。
extension LayoutSizeX on LayoutSize {
  bool get isCompact => this == LayoutSize.compact;
  bool get isMedium => this == LayoutSize.medium;
  bool get isExpanded => this == LayoutSize.expanded;
  bool get isLarge => this == LayoutSize.large;

  /// 手机形态（compact / medium）。
  bool get isMobileLike => isCompact || isMedium;

  /// 桌面形态（expanded / large）。
  bool get isDesktopLike => isExpanded || isLarge;

  /// compact 使用底部导航。
  bool get useBottomNav => isCompact;

  /// medium / expanded 使用 NavigationRail。
  bool get useNavigationRail => isMedium || isExpanded;

  /// large 使用永久侧栏 / Drawer。
  bool get usePermanentDrawer => isLarge;

  /// 该尺寸下的内容最大宽度（compact/medium 铺满；expanded/large 限宽居中）。
  double get maxContentWidth => switch (this) {
    LayoutSize.compact => double.infinity,
    LayoutSize.medium => double.infinity,
    LayoutSize.expanded => AppBreakpoints.contentMaxWidth,
    LayoutSize.large => AppBreakpoints.contentMaxWidth,
  };
}

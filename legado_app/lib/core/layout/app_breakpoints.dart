/// 响应式断点常量。
///
/// 依据 `migration_docs/responsive_layout_rules.md §1`。
abstract final class AppBreakpoints {
  /// compact 上界（< 600 为 compact）。
  static const double compactUpper = 600;

  /// medium 上界（600–839 为 medium）。
  static const double mediumUpper = 840;

  /// expanded 上界（840–1199 为 expanded）。
  static const double expandedUpper = 1200;

  // ---- 桌面窗口推荐（A7 接入 window_manager 时使用）----
  /// 桌面最小推荐宽度。
  static const double desktopMinWidth = 480;

  /// 桌面默认宽度。
  static const double desktopDefaultWidth = 1024;

  /// 桌面默认高度。
  static const double desktopDefaultHeight = 720;

  // ---- 最大内容宽度 ----
  /// 通用内容最大宽度（列表/编辑页等，expanded/large 居中约束）。
  static const double contentMaxWidth = 1100;

  /// 阅读器正文最大宽度（桌面窗口缩放时居中限宽）。
  static const double readerMaxWidth = 1100;
}

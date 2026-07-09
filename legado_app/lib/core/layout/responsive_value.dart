import 'app_layout_size.dart';

/// 响应式取值工具。
///
/// 按 [LayoutSize] 返回不同值（padding/gap/columnCount/maxWidth 等），
/// 未指定的尺寸向上回退到更小尺寸，最终回退到 [fallback]。
class ResponsiveValue<T> {
  const ResponsiveValue({
    this.compact,
    this.medium,
    this.expanded,
    this.large,
    required this.fallback,
  });

  final T? compact;
  final T? medium;
  final T? expanded;
  final T? large;
  final T fallback;

  /// 取当前 [LayoutSize] 对应值（向上回退）。
  T value(LayoutSize size) {
    switch (size) {
      case LayoutSize.compact:
        return compact ?? fallback;
      case LayoutSize.medium:
        return medium ?? compact ?? fallback;
      case LayoutSize.expanded:
        return expanded ?? medium ?? compact ?? fallback;
      case LayoutSize.large:
        return large ?? expanded ?? medium ?? compact ?? fallback;
    }
  }
}

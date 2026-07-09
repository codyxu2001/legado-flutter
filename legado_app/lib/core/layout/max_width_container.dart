import 'package:flutter/widgets.dart';

import 'app_layout_size.dart';

/// 最大内容宽度容器。
///
/// 桌面端（expanded/large）避免内容无限拉伸，居中约束到 [maxWidth]；
/// compact/medium 默认铺满。阅读器/书架/搜索/书源编辑等页面后续可复用。
class MaxWidthContainer extends StatelessWidget {
  const MaxWidthContainer({
    super.key,
    required this.child,
    this.maxWidth,
    this.alignment = Alignment.center,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;

  /// 最大宽度；默认取当前 [LayoutSize] 的 maxContentWidth。
  final double? maxWidth;

  final Alignment alignment;

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final LayoutSize size = layoutSizeFromWidth(constraints.maxWidth);
        final double w = maxWidth ?? size.maxContentWidth;
        // compact/medium 铺满；expanded/large 且窗口更宽时居中限宽。
        final bool limit =
            size.isDesktopLike && w.isFinite && constraints.maxWidth > w;
        return Padding(
          padding: padding,
          child: Align(
            alignment: alignment,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: limit ? w : double.infinity,
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

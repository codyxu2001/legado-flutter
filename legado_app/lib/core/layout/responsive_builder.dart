import 'package:flutter/widgets.dart';

import 'app_layout_size.dart';

/// 按 [LayoutSize] 构建子树的 Builder。
typedef ResponsiveWidgetBuilder =
    Widget Function(
      BuildContext context,
      LayoutSize size,
      double width,
      double height,
    );

/// 基于 [LayoutBuilder] 的响应式构建器。
///
/// 调用方可按 compact / medium / expanded / large 返回不同 widget。
/// 不绑定业务页面。
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({super.key, required this.builder});

  final ResponsiveWidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final LayoutSize size = layoutSizeFromWidth(constraints.maxWidth);
        return builder(
          context,
          size,
          constraints.maxWidth,
          constraints.maxHeight,
        );
      },
    );
  }
}

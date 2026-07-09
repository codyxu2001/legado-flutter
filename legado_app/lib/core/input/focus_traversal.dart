import 'package:flutter/widgets.dart';

/// 应用 focus traversal 策略（Widget 顺序）。
class AppFocusTraversalPolicy extends WidgetOrderTraversalPolicy {
  AppFocusTraversalPolicy();
}

/// 应用 focus traversal 包装组件。
///
/// 桌面端 Tab/Shift+Tab 按视觉顺序遍历；移动端不受影响。
class AppFocusTraversalGroup extends StatelessWidget {
  const AppFocusTraversalGroup({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FocusTraversalGroup(policy: AppFocusTraversalPolicy(), child: child);
  }
}

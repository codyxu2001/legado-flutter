import 'package:flutter/material.dart';

import 'app_layout_size.dart';
import 'responsive_builder.dart';

/// 占位导航项（后续 I1 App shell 接入真实路由与业务项）。
class AdaptiveNavItem {
  const AdaptiveNavItem({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

/// 通用响应式 Scaffold 骨架。
///
/// - compact：底部导航（BottomNavigationBar）
/// - medium / expanded：NavigationRail
/// - large：永久侧栏（永久 Drawer）
///
/// 仅基础组件，不接业务路由；后续 I1 batch 正式接入路由与真实页面。
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.body,
    this.onTap,
    this.appBar,
  });

  final List<AdaptiveNavItem> items;
  final int currentIndex;
  final Widget body;
  final ValueChanged<int>? onTap;
  final PreferredSizeWidget? appBar;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, size, width, height) {
        if (size.usePermanentDrawer) {
          return _buildWithSideBar(context, expanded: true);
        }
        if (size.useNavigationRail) {
          return _buildWithSideBar(context, expanded: false);
        }
        return _buildWithBottomNav(context);
      },
    );
  }

  Widget _buildWithBottomNav(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: body,
      bottomNavigationBar: items.length <= 1
          ? null
          : BottomNavigationBar(
              items: [
                for (final item in items)
                  BottomNavigationBarItem(
                    icon: Icon(item.icon),
                    label: item.label,
                  ),
              ],
              currentIndex: currentIndex,
              onTap: onTap,
              type: BottomNavigationBarType.fixed,
            ),
    );
  }

  Widget _buildWithSideBar(BuildContext context, {required bool expanded}) {
    return Scaffold(
      appBar: appBar,
      body: Row(
        children: [
          NavigationRail(
            extended: expanded,
            selectedIndex: currentIndex,
            onDestinationSelected: onTap,
            destinations: [
              for (final item in items)
                NavigationRailDestination(
                  icon: Icon(item.icon),
                  label: Text(item.label),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: body),
        ],
      ),
    );
  }
}

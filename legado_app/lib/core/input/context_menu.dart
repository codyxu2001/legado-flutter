import 'package:flutter/material.dart';

/// 右键菜单项。
class ContextMenuItem {
  const ContextMenuItem({required this.label, this.onSelected});

  final String label;
  final VoidCallback? onSelected;
}

/// 在指定位置显示右键上下文菜单。
///
/// 封装 [showMenu]；后续书架/搜索结果/阅读选区/书源编辑器可复用。
Future<ContextMenuItem?> showAppContextMenu(
  BuildContext context,
  Offset position,
  List<ContextMenuItem> items,
) {
  return showMenu<ContextMenuItem>(
    context: context,
    position: RelativeRect.fromLTRB(
      position.dx,
      position.dy,
      position.dx,
      position.dy,
    ),
    items: [
      for (final item in items)
        PopupMenuItem<ContextMenuItem>(value: item, child: Text(item.label)),
    ],
  );
}

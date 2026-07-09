import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'shortcut_intents.dart';

/// 默认快捷键映射。
///
/// 注：control 对应 Ctrl；macOS 建议用 meta（Cmd），后续页面按平台细化。
Map<ShortcutActivator, Intent>
defaultShortcuts() => <ShortcutActivator, Intent>{
  const SingleActivator(LogicalKeyboardKey.keyS, control: true):
      const SaveIntent(),
  const SingleActivator(LogicalKeyboardKey.keyF, control: true):
      const SearchIntent(),
  const SingleActivator(LogicalKeyboardKey.keyR, control: true):
      const RefreshIntent(),
  const SingleActivator(LogicalKeyboardKey.comma, control: true):
      const SettingsIntent(),
  const SingleActivator(LogicalKeyboardKey.escape): const EscapeIntent(),
  const SingleActivator(LogicalKeyboardKey.arrowLeft):
      const PreviousPageIntent(),
  const SingleActivator(LogicalKeyboardKey.arrowRight): const NextPageIntent(),
  const SingleActivator(LogicalKeyboardKey.pageUp): const PageUpIntent(),
  const SingleActivator(LogicalKeyboardKey.pageDown): const PageDownIntent(),
  const SingleActivator(LogicalKeyboardKey.home): const GoTopIntent(),
  const SingleActivator(LogicalKeyboardKey.end): const GoBottomIntent(),
};

/// 应用快捷键包装组件。
///
/// 在子树注入 [Shortcuts]（+可选 [Actions]）。不绑定业务逻辑。
class AppShortcuts extends StatelessWidget {
  const AppShortcuts({super.key, required this.child, this.actions});

  final Widget child;

  /// 可选 Actions；未提供时仅注册 Shortcuts（intent 无处理器）。
  final Map<Type, Action<Intent>>? actions;

  @override
  Widget build(BuildContext context) {
    Widget result = Shortcuts(shortcuts: defaultShortcuts(), child: child);
    if (actions != null) {
      result = Actions(actions: actions!, child: result);
    }
    return result;
  }
}

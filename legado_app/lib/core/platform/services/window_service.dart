import 'dart:ui';

import '../impl/window/noop_window_service.dart'
    if (dart.library.io) '../impl/window/desktop_window_service.dart';
import 'tray_service.dart';

/// 桌面窗口服务抽象。
///
/// Windows/macOS/Linux 由 window_manager 实现；Android/iOS 为 no-op。
abstract class WindowService {
  /// 初始化窗口（标题/默认尺寸/最小尺寸/居中/显示）。
  Future<void> initialize({
    Size defaultSize = const Size(1024, 720),
    Size minSize = const Size(480, 360),
  });

  /// 设置最小尺寸。
  Future<void> setMinSize(Size size);

  /// 设置默认尺寸。
  Future<void> setSize(Size size);

  /// 居中窗口。
  Future<void> center();

  /// 保存窗口尺寸与位置（持久化）。
  Future<void> saveState();

  /// 恢复窗口尺寸与位置。
  Future<void> restoreState();

  /// 进入/退出全屏。
  Future<void> setFullScreen(bool flag);

  /// 是否全屏。
  Future<bool> isFullScreen();

  /// 置顶/取消置顶。
  Future<void> setAlwaysOnTop(bool flag);

  /// 是否置顶。
  Future<bool> isAlwaysOnTop();

  /// 设置关闭确认钩子；返回 true 允许关闭，false 拦截（B4 接最小化到托盘）。
  void setCloseHandler(Future<bool> Function()? handler);

  /// 设置托盘服务，用于托盘点击恢复窗口。
  void setTrayService(TrayService? trayService);

  /// 最小化到托盘（桌面隐藏窗口；移动端 no-op）。
  Future<void> minimizeToTray();

  /// 从托盘恢复窗口。
  Future<void> restoreFromTray();

  /// 是否启用关闭到托盘。
  Future<bool> isCloseToTrayEnabled();

  /// 启用/关闭关闭到托盘。
  Future<void> setCloseToTrayEnabled(bool enabled);
}

/// 工厂：按平台选择实现（conditional import）。
WindowService createWindowService() => createWindowServiceImpl();

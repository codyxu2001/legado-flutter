import 'dart:io' show Platform;
import 'dart:ui';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

import '../../services/window_service.dart';

/// 桌面窗口服务实现（window_manager）。
///
/// 内部以 [Platform] 判断桌面：非桌面平台所有方法 no-op（移动端安全）。
/// 窗口状态（尺寸/位置）经 SharedPreferences 持久化（仅基础窗口状态，非业务设置）。
///
/// 关闭确认钩子（setCloseHandler）当前仅存储 handler；
/// 接入 window_manager 关闭事件拦截（setPreventClose + WindowListener）留待 B4
/// （与"关闭到托盘"一并实现）。
class DesktopWindowService implements WindowService {
  DesktopWindowService();

  static const String _keyWidth = 'window.width';
  static const String _keyHeight = 'window.height';
  static const String _keyX = 'window.x';
  static const String _keyY = 'window.y';

  Future<bool> Function()? _closeHandler;

  bool get _isDesktop =>
      Platform.isWindows || Platform.isMacOS || Platform.isLinux;

  @override
  Future<void> initialize({
    Size defaultSize = const Size(1024, 720),
    Size minSize = const Size(480, 360),
  }) async {
    if (!_isDesktop) return;
    await windowManager.ensureInitialized();
    await windowManager.waitUntilReadyToShow();
    await windowManager.setTitle('Legado');
    await windowManager.setMinimumSize(minSize);
    await restoreState();
    await windowManager.setSize(defaultSize);
    await windowManager.center();
    await windowManager.show();
  }

  @override
  Future<void> setMinSize(Size size) async {
    if (!_isDesktop) return;
    await windowManager.setMinimumSize(size);
  }

  @override
  Future<void> setSize(Size size) async {
    if (!_isDesktop) return;
    await windowManager.setSize(size);
  }

  @override
  Future<void> center() async {
    if (!_isDesktop) return;
    await windowManager.center();
  }

  @override
  Future<void> saveState() async {
    if (!_isDesktop) return;
    final prefs = await SharedPreferences.getInstance();
    final size = await windowManager.getSize();
    final pos = await windowManager.getPosition();
    await prefs.setDouble(_keyWidth, size.width);
    await prefs.setDouble(_keyHeight, size.height);
    await prefs.setDouble(_keyX, pos.dx);
    await prefs.setDouble(_keyY, pos.dy);
  }

  @override
  Future<void> restoreState() async {
    if (!_isDesktop) return;
    final prefs = await SharedPreferences.getInstance();
    final w = prefs.getDouble(_keyWidth);
    final h = prefs.getDouble(_keyHeight);
    if (w != null && h != null) {
      await windowManager.setSize(Size(w, h));
    }
    final x = prefs.getDouble(_keyX);
    final y = prefs.getDouble(_keyY);
    if (x != null && y != null) {
      await windowManager.setPosition(Offset(x, y));
    }
  }

  @override
  Future<void> setFullScreen(bool flag) async {
    if (!_isDesktop) return;
    await windowManager.setFullScreen(flag);
  }

  @override
  Future<bool> isFullScreen() async {
    if (!_isDesktop) return false;
    return windowManager.isFullScreen();
  }

  @override
  Future<void> setAlwaysOnTop(bool flag) async {
    if (!_isDesktop) return;
    await windowManager.setAlwaysOnTop(flag);
  }

  @override
  Future<bool> isAlwaysOnTop() async {
    if (!_isDesktop) return false;
    return windowManager.isAlwaysOnTop();
  }

  @override
  void setCloseHandler(Future<bool> Function()? handler) {
    _closeHandler = handler;
  }

  /// 当前关闭钩子（B4 接入 window_manager 关闭事件时使用）。
  Future<bool> Function()? get closeHandler => _closeHandler;
}

/// conditional import 工厂（dart:io 环境）。
WindowService createWindowServiceImpl() => DesktopWindowService();

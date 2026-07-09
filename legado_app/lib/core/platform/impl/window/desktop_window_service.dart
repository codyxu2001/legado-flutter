import 'dart:async';
import 'dart:io' show Platform;
import 'dart:ui';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

import '../../services/tray_service.dart';
import '../../services/window_service.dart';

/// 桌面窗口服务实现（window_manager）。
///
/// 内部以 [Platform] 判断桌面：非桌面平台所有方法 no-op（移动端安全）。
/// 窗口状态（尺寸/位置）经 SharedPreferences 持久化（仅基础窗口状态，非业务设置）。
///
class DesktopWindowService with WindowListener implements WindowService {
  DesktopWindowService();

  static const String _keyWidth = 'window.width';
  static const String _keyHeight = 'window.height';
  static const String _keyX = 'window.x';
  static const String _keyY = 'window.y';
  static const String _keyCloseToTray = 'window.close_to_tray';

  Future<bool> Function()? _closeHandler;
  StreamSubscription<void>? _trayIconClickedSubscription;
  bool _isListening = false;
  bool _isClosing = false;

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
    _ensureListening();
    await windowManager.setTitle('Legado');
    await windowManager.setMinimumSize(minSize);
    await windowManager.setPreventClose(true);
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

  @override
  void setTrayService(TrayService? trayService) {
    unawaited(_trayIconClickedSubscription?.cancel());
    _trayIconClickedSubscription = trayService?.onTrayIconClicked.listen((_) {
      unawaited(restoreFromTray());
    });
  }

  @override
  Future<void> minimizeToTray() async {
    if (!_isDesktop) return;
    await saveState();
    await windowManager.hide();
  }

  @override
  Future<void> restoreFromTray() async {
    if (!_isDesktop) return;
    await windowManager.show();
    await windowManager.focus();
  }

  @override
  Future<bool> isCloseToTrayEnabled() async {
    if (!_isDesktop) return false;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyCloseToTray) ?? false;
  }

  @override
  Future<void> setCloseToTrayEnabled(bool enabled) async {
    if (!_isDesktop) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyCloseToTray, enabled);
  }

  @override
  void onWindowClose() {
    unawaited(_handleWindowClose());
  }

  /// 当前关闭钩子（B4 接入 window_manager 关闭事件时使用）。
  Future<bool> Function()? get closeHandler => _closeHandler;

  void _ensureListening() {
    if (_isListening) return;
    windowManager.addListener(this);
    _isListening = true;
  }

  Future<void> _handleWindowClose() async {
    if (!_isDesktop || _isClosing) return;
    final handler = _closeHandler;
    if (handler != null && !await handler()) {
      return;
    }
    if (await isCloseToTrayEnabled()) {
      await minimizeToTray();
      return;
    }
    _isClosing = true;
    await saveState();
    await windowManager.setPreventClose(false);
    await windowManager.close();
  }
}

/// conditional import 工厂（dart:io 环境）。
WindowService createWindowServiceImpl() => DesktopWindowService();

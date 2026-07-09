import 'dart:ui';

import '../../services/window_service.dart';

/// 移动端 / 无 dart:io 环境的 no-op 实现。
class NoopWindowService implements WindowService {
  @override
  Future<void> initialize({
    Size defaultSize = const Size(1024, 720),
    Size minSize = const Size(480, 360),
  }) async {}

  @override
  Future<void> setMinSize(Size size) async {}

  @override
  Future<void> setSize(Size size) async {}

  @override
  Future<void> center() async {}

  @override
  Future<void> saveState() async {}

  @override
  Future<void> restoreState() async {}

  @override
  Future<void> setFullScreen(bool flag) async {}

  @override
  Future<bool> isFullScreen() async => false;

  @override
  Future<void> setAlwaysOnTop(bool flag) async {}

  @override
  Future<bool> isAlwaysOnTop() async => false;

  @override
  void setCloseHandler(Future<bool> Function()? handler) {}
}

/// conditional import 工厂（fallback）。
WindowService createWindowServiceImpl() => NoopWindowService();

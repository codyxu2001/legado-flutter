import '../platform/services/path_service.dart';
import '../platform/services/window_service.dart';
import 'service_locator.dart';

/// 应用依赖初始化入口。
///
/// 在 `main()` 中 `runApp` 之前调用：配置 DI、初始化窗口服务、确保核心目录存在。
/// 仅桌面端执行窗口配置；移动端 WindowService 为 no-op。
Future<void> initializeAppDependencies() async {
  await configureDependencies();
  await getIt<WindowService>().initialize();
  await getIt<PathService>().ensureCoreDirectories();
}

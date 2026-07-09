import '../platform/services/background_task_service.dart';
import '../platform/services/notification_service.dart';
import '../platform/services/path_service.dart';
import '../platform/services/tray_service.dart';
import '../platform/services/window_service.dart';
import 'service_locator.dart';

/// 应用依赖初始化入口。
///
/// 在 `main()` 中 `runApp` 之前调用：配置 DI、初始化窗口服务、确保核心目录存在。
/// 仅桌面端执行窗口/托盘配置；移动端 WindowService/TrayService 为 no-op。
/// DeepLink/FileAssociation/ProcessText 只注册入口 service，不消费事件或执行业务。
/// 数据库在 DI 中 lazy 注册；启动阶段不写业务数据、不导入旧库、不创建长任务。
Future<void> initializeAppDependencies() async {
  await configureDependencies();
  await getIt<WindowService>().initialize();
  await getIt<TrayService>().initializeTray();
  await getIt<NotificationService>().initialize();
  await getIt<BackgroundTaskService>().initialize();
  await getIt<PathService>().ensureCoreDirectories();
}

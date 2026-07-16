import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/backup/backup_service.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_connection.dart';
import '../../data/prefs/app_config.dart';
import '../../data/prefs/flutter_secure_settings_store.dart';
import '../../data/prefs/secure_settings_store.dart';
import '../../data/prefs/settings_store.dart';
import '../../data/prefs/shared_preferences_settings_store.dart';
import '../../data/prefs/theme_store.dart';
import '../../js_engine/script_engine.dart';
import '../../js_engine/script_engine_factory.dart';
import '../../network/cookie/cookie.dart';
import '../../network/crypto/crypto_service.dart';
import '../../network/crypto/crypto_service_impl.dart';
import '../../network/dio_client.dart';
import '../platform/impl/clipboard/clipboard_service_impl.dart';
import '../platform/impl/file/file_service_impl.dart';
import '../platform/impl/path/path_service_impl.dart';
import '../platform/impl/permission/permission_service_impl.dart';
import '../platform/impl/platform_info/platform_info_service_impl.dart';
import '../platform/impl/platform_network/platform_network_config_impl.dart';
import '../platform/impl/share/share_service_impl.dart';
import '../platform/services/background_task_service.dart';
import '../platform/services/clipboard_service.dart';
import '../platform/services/deep_link_service.dart';
import '../platform/services/file_association_service.dart';
import '../platform/services/file_service.dart';
import '../platform/services/notification_service.dart';
import '../platform/services/path_service.dart';
import '../platform/services/permission_service.dart';
import '../platform/services/platform_info_service.dart';
import '../platform/services/platform_network_config.dart';
import '../platform/services/process_text_service.dart';
import '../platform/services/share_service.dart';
import '../platform/services/tray_service.dart';
import '../platform/services/window_service.dart';

/// 全局服务定位器。
///
/// 用于注册生命周期较长、无 BuildContext 依赖的引擎单例
/// （数据库、网络、JS 引擎、平台服务等），后续 batch 逐步接入。
/// 业务状态与 UI 依赖使用 Riverpod provider（见 app_providers.dart）。
final GetIt getIt = GetIt.instance;

/// 配置依赖。
///
/// 当前注册：WindowService（A7）、PlatformInfoService/PathService（B1）、
/// FileService/PermissionService（B2）、ClipboardService/ShareService（B3）、
/// TrayService（B4）、DeepLink/FileAssociation/ProcessText（B5）、
/// NotificationService（B6）、BackgroundTaskService（B7）、数据库骨架（C1）。
/// 后续 batch 接入网络/JS 引擎/业务 repository。
Future<void> configureDependencies() async {
  if (!getIt.isRegistered<WindowService>()) {
    getIt.registerSingleton<WindowService>(createWindowService());
  }
  if (!getIt.isRegistered<TrayService>()) {
    getIt.registerSingleton<TrayService>(createTrayService());
  }
  getIt<WindowService>().setTrayService(getIt<TrayService>());
  if (!getIt.isRegistered<PlatformInfoService>()) {
    getIt.registerSingleton<PlatformInfoService>(PlatformInfoServiceImpl());
  }
  if (!getIt.isRegistered<PathService>()) {
    getIt.registerSingleton<PathService>(PathServiceImpl());
  }
  if (!getIt.isRegistered<DatabaseConnectionFactory>()) {
    getIt.registerSingleton<DatabaseConnectionFactory>(
      DatabaseConnectionFactory(pathService: getIt<PathService>()),
    );
  }
  if (!getIt.isRegistered<AppDatabase>()) {
    getIt.registerLazySingleton<AppDatabase>(
      () => AppDatabase(
        getIt<DatabaseConnectionFactory>().openAppDatabaseConnection(),
      ),
    );
  }
  if (!getIt.isRegistered<PlatformNetworkConfig>()) {
    getIt.registerSingleton<PlatformNetworkConfig>(PlatformNetworkConfigImpl());
  }
  if (!getIt.isRegistered<CookieStore>()) {
    getIt.registerLazySingleton<CookieStore>(
      () => CookieStore(getIt<AppDatabase>().cookieDao),
    );
  }
  if (!getIt.isRegistered<Dio>()) {
    final networkConfig = getIt<PlatformNetworkConfig>();
    getIt.registerLazySingleton<Dio>(
      () => createDio(
        proxyConfig: networkConfig.resolvedSystemProxy,
        tlsConfig: networkConfig.tlsConfig,
        cookieStore: getIt<CookieStore>(),
      ),
    );
  }
  if (!getIt.isRegistered<FileService>()) {
    getIt.registerSingleton<FileService>(FileServiceImpl(getIt<PathService>()));
  }
  if (!getIt.isRegistered<PermissionService>()) {
    getIt.registerSingleton<PermissionService>(PermissionServiceImpl());
  }
  if (!getIt.isRegistered<NotificationService>()) {
    getIt.registerSingleton<NotificationService>(
      createNotificationService(getIt<PermissionService>()),
    );
  }
  if (!getIt.isRegistered<BackgroundTaskService>()) {
    getIt.registerSingleton<BackgroundTaskService>(
      createBackgroundTaskService(
        notificationService: getIt<NotificationService>(),
      ),
    );
  }
  if (!getIt.isRegistered<ClipboardService>()) {
    getIt.registerSingleton<ClipboardService>(ClipboardServiceImpl());
  }
  if (!getIt.isRegistered<ShareService>()) {
    getIt.registerSingleton<ShareService>(
      ShareServiceImpl(getIt<FileService>()),
    );
  }
  if (!getIt.isRegistered<DeepLinkService>()) {
    getIt.registerSingleton<DeepLinkService>(createDeepLinkService());
  }
  if (!getIt.isRegistered<FileAssociationService>()) {
    getIt.registerSingleton<FileAssociationService>(
      createFileAssociationService(),
    );
  }
  if (!getIt.isRegistered<ProcessTextService>()) {
    getIt.registerSingleton<ProcessTextService>(createProcessTextService());
  }
  if (!getIt.isRegistered<CryptoService>()) {
    getIt.registerSingleton<CryptoService>(CryptoServiceImpl());
  }
  if (!getIt.isRegistered<ScriptEngine>()) {
    const factory = ScriptEngineFactory();
    getIt.registerFactory<ScriptEngine>(
      () => factory.create(mode: ScriptEngineMode.auto),
    );
  }
  // C10: 设置持久化层
  if (!getIt.isRegistered<SettingsStore>()) {
    final prefs = await SharedPreferences.getInstance();
    getIt.registerSingleton<SettingsStore>(
      SharedPreferencesSettingsStore(prefs),
    );
  }
  if (!getIt.isRegistered<SecureSettingsStore>()) {
    getIt.registerSingleton<SecureSettingsStore>(FlutterSecureSettingsStore());
  }
  if (!getIt.isRegistered<AppConfig>()) {
    getIt.registerSingleton<AppConfig>(
      AppConfig(
        settings: getIt<SettingsStore>(),
        secure: getIt<SecureSettingsStore>(),
      ),
    );
  }
  if (!getIt.isRegistered<ThemeStore>()) {
    getIt.registerSingleton<ThemeStore>(
      ThemeStore(settings: getIt<SettingsStore>()),
    );
  }

  // C11: 备份恢复服务
  if (!getIt.isRegistered<BackupService>()) {
    getIt.registerLazySingleton<BackupService>(
      () => BackupService(
        database: getIt<AppDatabase>(),
        settings: getIt<SettingsStore>(),
      ),
    );
  }
}

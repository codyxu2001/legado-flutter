import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';

import '../../data/database/app_database.dart';
import '../../data/database/database_connection.dart';
import '../../data/prefs/app_config.dart';
import '../../data/prefs/secure_settings_store.dart';
import '../../data/prefs/settings_store.dart';
import '../../data/prefs/theme_store.dart';
import '../../network/cookie/cookie.dart';
import '../platform/services/background_task_service.dart';
import '../platform/services/deep_link_service.dart';
import '../platform/services/file_association_service.dart';
import '../platform/services/notification_service.dart';
import '../platform/services/platform_network_config.dart';
import '../platform/services/process_text_service.dart';
import '../platform/services/tray_service.dart';
import '../platform/services/window_service.dart';
import 'service_locator.dart';

/// 暴露全局 [GetIt] 实例给 Riverpod 作用域。
///
/// 需要访问引擎单例的 provider 可经 `ref.read(getItProvider)` 取用。
/// 当前仅为骨架；业务 provider 在各 feature batch 中创建。
final Provider<GetIt> getItProvider = Provider<GetIt>((ref) => getIt);

/// WindowService 抽象 provider。
final Provider<WindowService> windowServiceProvider = Provider<WindowService>(
  (ref) => ref.read(getItProvider)<WindowService>(),
);

/// DatabaseConnectionFactory provider.
final Provider<DatabaseConnectionFactory> databaseConnectionFactoryProvider =
    Provider<DatabaseConnectionFactory>(
      (ref) => ref.read(getItProvider)<DatabaseConnectionFactory>(),
    );

/// AppDatabase provider.
final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>(
  (ref) => ref.read(getItProvider)<AppDatabase>(),
);

/// Dio HTTP 客户端 provider。
final Provider<Dio> dioProvider = Provider<Dio>(
  (ref) => ref.read(getItProvider)<Dio>(),
);

/// PlatformNetworkConfig provider（D4: proxy / TLS / cleartext / ATS）。
final Provider<PlatformNetworkConfig> platformNetworkConfigProvider =
    Provider<PlatformNetworkConfig>(
      (ref) => ref.read(getItProvider)<PlatformNetworkConfig>(),
    );

/// CookieStore 抽象 provider（D3）。
final Provider<CookieStore> cookieStoreProvider = Provider<CookieStore>(
  (ref) => ref.read(getItProvider)<CookieStore>(),
);

/// TrayService 抽象 provider。
final Provider<TrayService> trayServiceProvider = Provider<TrayService>(
  (ref) => ref.read(getItProvider)<TrayService>(),
);

/// NotificationService provider.
final Provider<NotificationService> notificationServiceProvider =
    Provider<NotificationService>(
      (ref) => ref.read(getItProvider)<NotificationService>(),
    );

/// BackgroundTaskService provider.
final Provider<BackgroundTaskService> backgroundTaskServiceProvider =
    Provider<BackgroundTaskService>(
      (ref) => ref.read(getItProvider)<BackgroundTaskService>(),
    );

final Provider<DeepLinkService> deepLinkServiceProvider =
    Provider<DeepLinkService>(
      (ref) => ref.read(getItProvider)<DeepLinkService>(),
    );

/// FileAssociationService 抽象 provider。
final Provider<FileAssociationService> fileAssociationServiceProvider =
    Provider<FileAssociationService>(
      (ref) => ref.read(getItProvider)<FileAssociationService>(),
    );

/// ProcessTextService 抽象 provider。
final Provider<ProcessTextService> processTextServiceProvider =
    Provider<ProcessTextService>(
      (ref) => ref.read(getItProvider)<ProcessTextService>(),
    );

/// SettingsStore 抽象 provider（C10）。
final Provider<SettingsStore> settingsStoreProvider = Provider<SettingsStore>(
  (ref) => ref.read(getItProvider)<SettingsStore>(),
);

/// SecureSettingsStore 抽象 provider（C10）。
final Provider<SecureSettingsStore> secureSettingsStoreProvider =
    Provider<SecureSettingsStore>(
      (ref) => ref.read(getItProvider)<SecureSettingsStore>(),
    );

/// AppConfig 抽象 provider（C10）。
final Provider<AppConfig> appConfigProvider = Provider<AppConfig>(
  (ref) => ref.read(getItProvider)<AppConfig>(),
);

/// ThemeStore 抽象 provider（C10）。
final Provider<ThemeStore> themeStoreProvider = Provider<ThemeStore>(
  (ref) => ref.read(getItProvider)<ThemeStore>(),
);

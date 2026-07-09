import '../impl/notification/noop_notification_service.dart'
    if (dart.library.io) '../impl/notification/notification_service_impl.dart';
import 'permission_service.dart';

/// Notification channels kept in Flutter scope v2.
enum NotificationChannelId { download, webService, taskStatus }

extension NotificationChannelIdInfo on NotificationChannelId {
  String get androidId {
    switch (this) {
      case NotificationChannelId.download:
        return 'legado_download';
      case NotificationChannelId.webService:
        return 'legado_web_service';
      case NotificationChannelId.taskStatus:
        return 'legado_task_status';
    }
  }

  String get displayName {
    switch (this) {
      case NotificationChannelId.download:
        return 'Downloads';
      case NotificationChannelId.webService:
        return 'Web service';
      case NotificationChannelId.taskStatus:
        return 'Task status';
    }
  }

  String get description {
    switch (this) {
      case NotificationChannelId.download:
        return 'Text book download progress and result notifications.';
      case NotificationChannelId.webService:
        return 'Web service running state notifications.';
      case NotificationChannelId.taskStatus:
        return 'Background text task status notifications.';
    }
  }
}

NotificationChannelId? notificationChannelIdFromName(String value) {
  for (final channel in NotificationChannelId.values) {
    if (channel.name == value || channel.androidId == value) {
      return channel;
    }
  }
  return null;
}

enum NotificationEventType { selected, actionSelected }

enum TaskNotificationStatus { running, complete, failed, info }

class NotificationEvent {
  const NotificationEvent({
    required this.id,
    required this.type,
    this.channelId,
    this.actionId,
    this.payload,
  });

  final int? id;
  final NotificationEventType type;
  final NotificationChannelId? channelId;
  final String? actionId;
  final String? payload;
}

class DownloadNotification {
  const DownloadNotification({
    required this.id,
    required this.title,
    required this.body,
    this.progress,
    this.maxProgress = 100,
    this.indeterminate = false,
    this.payload,
  });

  final int id;
  final String title;
  final String body;
  final int? progress;
  final int maxProgress;
  final bool indeterminate;
  final String? payload;

  bool get hasProgress => indeterminate || progress != null;

  int get clampedMaxProgress => maxProgress <= 0 ? 100 : maxProgress;

  int get clampedProgress {
    final value = progress ?? 0;
    if (value < 0) return 0;
    if (value > clampedMaxProgress) return clampedMaxProgress;
    return value;
  }
}

class WebServiceNotification {
  const WebServiceNotification({
    required this.id,
    required this.title,
    required this.body,
    this.url,
    this.payload,
  });

  final int id;
  final String title;
  final String body;
  final Uri? url;
  final String? payload;
}

class TaskNotification {
  const TaskNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.status,
    this.channelId = NotificationChannelId.taskStatus,
    this.progress,
    this.maxProgress = 100,
    this.indeterminate = false,
    this.payload,
  });

  final int id;
  final String title;
  final String body;
  final TaskNotificationStatus status;
  final NotificationChannelId channelId;
  final int? progress;
  final int maxProgress;
  final bool indeterminate;
  final String? payload;

  bool get hasProgress => indeterminate || progress != null;

  int get clampedMaxProgress => maxProgress <= 0 ? 100 : maxProgress;

  int get clampedProgress {
    final value = progress ?? 0;
    if (value < 0) return 0;
    if (value > clampedMaxProgress) return clampedMaxProgress;
    return value;
  }
}

/// Download/Web/task notification facade.
///
/// Initialization creates plugin/channel state only. Runtime permission prompts
/// are delegated to [PermissionService] and must be triggered by an explicit
/// feature flow.
abstract class NotificationService {
  Future<void> initialize();

  Future<bool> requestPermission();

  Future<bool> areNotificationsEnabled();

  Future<void> showDownloadProgress(DownloadNotification notification);

  Future<void> showDownloadComplete(DownloadNotification notification);

  Future<void> showDownloadFailed(DownloadNotification notification);

  Future<void> showWebServiceRunning(WebServiceNotification notification);

  Future<void> showWebServiceStopped(WebServiceNotification notification);

  Future<void> showWebServiceError(WebServiceNotification notification);

  Future<void> showTaskStatus(TaskNotification notification);

  Future<void> cancel(int id);

  Future<void> cancelAll();

  Stream<NotificationEvent> get events;
}

NotificationService createNotificationService(
  PermissionService permissionService,
) => createNotificationServiceImpl(permissionService);

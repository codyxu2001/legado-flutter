import 'dart:async';

import '../../services/notification_service.dart';
import '../../services/permission_service.dart';

class NoopNotificationService implements NotificationService {
  NoopNotificationService() : _controller = StreamController.broadcast();

  final StreamController<NotificationEvent> _controller;

  @override
  Stream<NotificationEvent> get events => _controller.stream;

  @override
  Future<bool> areNotificationsEnabled() async => false;

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> showDownloadComplete(DownloadNotification notification) async {}

  @override
  Future<void> showDownloadFailed(DownloadNotification notification) async {}

  @override
  Future<void> showDownloadProgress(DownloadNotification notification) async {}

  @override
  Future<void> showTaskStatus(TaskNotification notification) async {}

  @override
  Future<void> showWebServiceError(WebServiceNotification notification) async {}

  @override
  Future<void> showWebServiceRunning(
    WebServiceNotification notification,
  ) async {}

  @override
  Future<void> showWebServiceStopped(
    WebServiceNotification notification,
  ) async {}
}

NotificationService createNotificationServiceImpl(
  PermissionService permissionService,
) => NoopNotificationService();

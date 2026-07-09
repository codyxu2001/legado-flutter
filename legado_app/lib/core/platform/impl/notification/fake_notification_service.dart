import 'dart:async';

import '../../services/notification_service.dart';

class FakeNotificationService implements NotificationService {
  FakeNotificationService({this.permissionGranted = true});

  bool permissionGranted;
  bool initialized = false;
  bool permissionRequested = false;
  bool cancelAllCalled = false;
  final List<int> cancelledIds = <int>[];
  final List<DownloadNotification> downloadProgressNotifications =
      <DownloadNotification>[];
  final List<DownloadNotification> downloadCompleteNotifications =
      <DownloadNotification>[];
  final List<DownloadNotification> downloadFailedNotifications =
      <DownloadNotification>[];
  final List<WebServiceNotification> webServiceRunningNotifications =
      <WebServiceNotification>[];
  final List<WebServiceNotification> webServiceStoppedNotifications =
      <WebServiceNotification>[];
  final List<WebServiceNotification> webServiceErrorNotifications =
      <WebServiceNotification>[];
  final List<TaskNotification> taskNotifications = <TaskNotification>[];
  final StreamController<NotificationEvent> _events =
      StreamController<NotificationEvent>.broadcast();

  void emit(NotificationEvent event) {
    _events.add(event);
  }

  @override
  Stream<NotificationEvent> get events => _events.stream;

  @override
  Future<bool> areNotificationsEnabled() async => permissionGranted;

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCalled = true;
  }

  @override
  Future<void> initialize() async {
    initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    permissionRequested = true;
    return permissionGranted;
  }

  @override
  Future<void> showDownloadComplete(DownloadNotification notification) async {
    downloadCompleteNotifications.add(notification);
  }

  @override
  Future<void> showDownloadFailed(DownloadNotification notification) async {
    downloadFailedNotifications.add(notification);
  }

  @override
  Future<void> showDownloadProgress(DownloadNotification notification) async {
    downloadProgressNotifications.add(notification);
  }

  @override
  Future<void> showTaskStatus(TaskNotification notification) async {
    taskNotifications.add(notification);
  }

  @override
  Future<void> showWebServiceError(WebServiceNotification notification) async {
    webServiceErrorNotifications.add(notification);
  }

  @override
  Future<void> showWebServiceRunning(
    WebServiceNotification notification,
  ) async {
    webServiceRunningNotifications.add(notification);
  }

  @override
  Future<void> showWebServiceStopped(
    WebServiceNotification notification,
  ) async {
    webServiceStoppedNotifications.add(notification);
  }
}

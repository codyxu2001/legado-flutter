import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/platform/impl/notification/fake_notification_service.dart';
import 'package:legado_app/core/platform/impl/notification/noop_notification_service.dart';
import 'package:legado_app/core/platform/services/notification_service.dart';

void main() {
  group('Notification models', () {
    test('channel ids are limited to download, webService, taskStatus', () {
      expect(NotificationChannelId.values, hasLength(3));
      expect(NotificationChannelId.download.androidId, 'legado_download');
      expect(NotificationChannelId.webService.androidId, 'legado_web_service');
      expect(NotificationChannelId.taskStatus.androidId, 'legado_task_status');
      expect(
        notificationChannelIdFromName('legado_download'),
        NotificationChannelId.download,
      );
    });

    test('download progress values are clamped', () {
      const notification = DownloadNotification(
        id: 1,
        title: 'Downloading',
        body: 'Book',
        progress: 150,
        maxProgress: 100,
      );

      expect(notification.hasProgress, isTrue);
      expect(notification.clampedProgress, 100);
      expect(notification.clampedMaxProgress, 100);
    });

    test('task progress falls back to sane max value', () {
      const notification = TaskNotification(
        id: 2,
        title: 'Task',
        body: 'Running',
        status: TaskNotificationStatus.running,
        progress: -1,
        maxProgress: 0,
      );

      expect(notification.channelId, NotificationChannelId.taskStatus);
      expect(notification.hasProgress, isTrue);
      expect(notification.clampedProgress, 0);
      expect(notification.clampedMaxProgress, 100);
    });
  });

  group('FakeNotificationService', () {
    test('initialize does not request permission', () async {
      final service = FakeNotificationService();

      await service.initialize();

      expect(service.initialized, isTrue);
      expect(service.permissionRequested, isFalse);
    });

    test('requestPermission is explicit', () async {
      final service = FakeNotificationService(permissionGranted: false);

      final granted = await service.requestPermission();

      expect(granted, isFalse);
      expect(service.permissionRequested, isTrue);
      expect(await service.areNotificationsEnabled(), isFalse);
    });

    test('records download, web service, and task notifications', () async {
      final service = FakeNotificationService();
      const download = DownloadNotification(
        id: 1,
        title: 'Download',
        body: '50%',
        progress: 50,
      );
      final web = WebServiceNotification(
        id: 2,
        title: 'Web',
        body: 'Running',
        url: Uri.parse('http://127.0.0.1:8080'),
      );
      const task = TaskNotification(
        id: 3,
        title: 'Task',
        body: 'Done',
        status: TaskNotificationStatus.complete,
      );

      await service.showDownloadProgress(download);
      await service.showDownloadComplete(download);
      await service.showDownloadFailed(download);
      await service.showWebServiceRunning(web);
      await service.showWebServiceStopped(web);
      await service.showWebServiceError(web);
      await service.showTaskStatus(task);

      expect(service.downloadProgressNotifications.single, download);
      expect(service.downloadCompleteNotifications.single, download);
      expect(service.downloadFailedNotifications.single, download);
      expect(service.webServiceRunningNotifications.single, web);
      expect(service.webServiceStoppedNotifications.single, web);
      expect(service.webServiceErrorNotifications.single, web);
      expect(service.taskNotifications.single, task);
    });

    test('cancel and cancelAll are observable', () async {
      final service = FakeNotificationService();

      await service.cancel(42);
      await service.cancelAll();

      expect(service.cancelledIds, <int>[42]);
      expect(service.cancelAllCalled, isTrue);
    });

    test('events stream emits notification events', () async {
      final service = FakeNotificationService();
      const event = NotificationEvent(
        id: 8,
        type: NotificationEventType.selected,
        channelId: NotificationChannelId.webService,
        payload: 'open-web-service',
      );
      final expected = expectLater(service.events, emits(event));

      service.emit(event);

      await expected;
    });

    test('implements NotificationService', () {
      expect(FakeNotificationService(), isA<NotificationService>());
    });
  });

  group('NoopNotificationService', () {
    test('is safe to call on unsupported platforms', () async {
      final service = NoopNotificationService();

      await service.initialize();
      await service.showDownloadProgress(
        const DownloadNotification(id: 1, title: 'Download', body: 'Body'),
      );
      await service.showWebServiceRunning(
        const WebServiceNotification(id: 2, title: 'Web', body: 'Running'),
      );
      await service.showTaskStatus(
        const TaskNotification(
          id: 3,
          title: 'Task',
          body: 'Body',
          status: TaskNotificationStatus.info,
        ),
      );
      await service.cancel(1);
      await service.cancelAll();

      expect(await service.areNotificationsEnabled(), isFalse);
      expect(await service.requestPermission(), isFalse);
      expect(service, isA<NotificationService>());
    });
  });
}

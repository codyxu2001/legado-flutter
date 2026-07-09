import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/platform/impl/background_task/background_task_service_impl.dart';
import 'package:legado_app/core/platform/impl/background_task/fake_background_task_service.dart';
import 'package:legado_app/core/platform/impl/notification/fake_notification_service.dart';
import 'package:legado_app/core/platform/services/background_task_service.dart';

void main() {
  group('BackgroundTaskProgress', () {
    test('calculates percent and clamps values', () {
      expect(const BackgroundTaskProgress(current: 5, total: 10).percent, 50);
      expect(const BackgroundTaskProgress(current: -1, total: 10).percent, 0);
      expect(const BackgroundTaskProgress(current: 20, total: 10).percent, 100);
    });

    test('returns null percent for unknown or indeterminate progress', () {
      expect(
        const BackgroundTaskProgress(current: 1, total: 0).percent,
        isNull,
      );
      expect(const BackgroundTaskProgress(current: 1).percent, isNull);
      expect(
        const BackgroundTaskProgress(
          current: 1,
          total: 10,
          indeterminate: true,
        ).percent,
        isNull,
      );
    });
  });

  group('BackgroundTaskServiceImpl', () {
    late BackgroundTaskServiceImpl service;
    late FakeNotificationService notifications;

    setUp(() async {
      notifications = FakeNotificationService();
      service = BackgroundTaskServiceImpl(notificationService: notifications);
      await service.initialize();
    });

    test('register/start/update/complete state flow', () async {
      final registered = await service.registerTask(
        const BackgroundTaskRequest(
          taskId: 'cache-1',
          type: BackgroundTaskType.cache,
          title: 'Cache book',
          notificationId: 1,
        ),
      );

      expect(registered.status, BackgroundTaskStatus.pending);
      expect(service.getTask('cache-1'), registered);

      await service.startTask('cache-1');
      expect(service.getTask('cache-1')?.status, BackgroundTaskStatus.running);

      await service.updateProgress(
        'cache-1',
        const BackgroundTaskProgress(current: 1, total: 2, message: 'Half'),
      );
      expect(service.getTask('cache-1')?.progress.percent, 50);
      expect(service.getTask('cache-1')?.message, 'Half');

      await service.completeTask('cache-1', message: 'Done');
      expect(
        service.getTask('cache-1')?.status,
        BackgroundTaskStatus.completed,
      );
      expect(service.getTask('cache-1')?.message, 'Done');
    });

    test('fail keeps error message and stack trace', () async {
      await service.registerTask(
        const BackgroundTaskRequest(
          taskId: 'export-1',
          type: BackgroundTaskType.exportFile,
          title: 'Export',
        ),
      );
      final stackTrace = StackTrace.current;

      await service.failTask(
        'export-1',
        StateError('broken'),
        stackTrace: stackTrace,
      );

      final snapshot = service.getTask('export-1');
      expect(snapshot?.status, BackgroundTaskStatus.failed);
      expect(snapshot?.errorMessage, contains('broken'));
      expect(snapshot?.stackTrace, stackTrace.toString());
    });

    test('cancel and cancelAll update status', () async {
      await service.registerTask(
        const BackgroundTaskRequest(
          taskId: 'download-1',
          type: BackgroundTaskType.download,
          title: 'Download',
          notificationId: 11,
        ),
      );
      await service.registerTask(
        const BackgroundTaskRequest(
          taskId: 'web-1',
          type: BackgroundTaskType.webService,
          title: 'Web service',
          notificationId: 12,
        ),
      );

      await service.cancelTask('download-1');
      expect(
        service.getTask('download-1')?.status,
        BackgroundTaskStatus.cancelled,
      );

      await service.cancelAll();
      expect(service.getTask('web-1')?.status, BackgroundTaskStatus.cancelled);
    });

    test('watchTask, watchTasks, and events emit updates', () async {
      final taskEvent = expectLater(
        service.watchTask('task-1'),
        emitsThrough(
          isA<BackgroundTaskSnapshot>().having(
            (snapshot) => snapshot.status,
            'status',
            BackgroundTaskStatus.running,
          ),
        ),
      );
      final listEvent = expectLater(
        service.watchTasks(),
        emits(
          contains(
            isA<BackgroundTaskSnapshot>().having(
              (snapshot) => snapshot.taskId,
              'taskId',
              'task-1',
            ),
          ),
        ),
      );
      final event = expectLater(
        service.events,
        emits(
          isA<BackgroundTaskEvent>().having(
            (value) => value.type,
            'type',
            BackgroundTaskEventType.registered,
          ),
        ),
      );

      await service.registerTask(
        const BackgroundTaskRequest(
          taskId: 'task-1',
          type: BackgroundTaskType.generic,
          title: 'Task',
        ),
      );
      await service.startTask('task-1');

      await event;
      await taskEvent;
      await listEvent;
    });

    test('runTask completes on success', () async {
      final result = await service.runTask<int>(
        const BackgroundTaskRequest(
          taskId: 'run-success',
          type: BackgroundTaskType.importFile,
          title: 'Import',
        ),
        (controller) async {
          await controller.updateProgress(
            const BackgroundTaskProgress(current: 1, total: 1),
          );
          return 7;
        },
      );

      expect(result, 7);
      expect(
        service.getTask('run-success')?.status,
        BackgroundTaskStatus.completed,
      );
    });

    test('runTask fails and rethrows body errors', () async {
      await expectLater(
        service.runTask<void>(
          const BackgroundTaskRequest(
            taskId: 'run-fail',
            type: BackgroundTaskType.backup,
            title: 'Backup',
          ),
          (_) async => throw StateError('nope'),
        ),
        throwsStateError,
      );

      expect(service.getTask('run-fail')?.status, BackgroundTaskStatus.failed);
      expect(service.getTask('run-fail')?.errorMessage, contains('nope'));
    });

    test('runTask cancellation throws cancellation exception', () async {
      await expectLater(
        service.runTask<void>(
          const BackgroundTaskRequest(
            taskId: 'run-cancel',
            type: BackgroundTaskType.restore,
            title: 'Restore',
          ),
          (controller) async {
            await controller.cancel();
          },
        ),
        throwsA(isA<BackgroundTaskCancelledException>()),
      );

      expect(
        service.getTask('run-cancel')?.status,
        BackgroundTaskStatus.cancelled,
      );
    });

    test('initialize and registerTask do not show notification', () async {
      final localNotifications = FakeNotificationService();
      final localService = BackgroundTaskServiceImpl(
        notificationService: localNotifications,
      );

      await localService.initialize();
      await localService.registerTask(
        const BackgroundTaskRequest(
          taskId: 'quiet',
          type: BackgroundTaskType.download,
          title: 'Quiet',
          notificationId: 9,
        ),
      );

      expect(localNotifications.downloadProgressNotifications, isEmpty);
      expect(localNotifications.permissionRequested, isFalse);
    });

    test(
      'maps download, webService, and generic tasks to notifications',
      () async {
        await service.registerTask(
          const BackgroundTaskRequest(
            taskId: 'download-notify',
            type: BackgroundTaskType.download,
            title: 'Download',
            notificationId: 101,
          ),
        );
        await service.startTask('download-notify');
        await service.updateProgress(
          'download-notify',
          const BackgroundTaskProgress(current: 1, total: 2, message: '50%'),
        );
        await service.completeTask('download-notify', message: 'Done');

        expect(notifications.downloadProgressNotifications, hasLength(2));
        expect(notifications.downloadCompleteNotifications.single.id, 101);

        await service.registerTask(
          const BackgroundTaskRequest(
            taskId: 'web-notify',
            type: BackgroundTaskType.webService,
            title: 'Web',
            notificationId: 102,
          ),
        );
        await service.startTask('web-notify');
        await service.failTask('web-notify', 'port unavailable');

        expect(notifications.webServiceRunningNotifications.single.id, 102);
        expect(notifications.webServiceErrorNotifications.single.id, 102);

        await service.registerTask(
          const BackgroundTaskRequest(
            taskId: 'generic-notify',
            type: BackgroundTaskType.legacyDbImport,
            title: 'Legacy import',
            notificationId: 103,
          ),
        );
        await service.startTask('generic-notify');

        expect(notifications.taskNotifications.single.id, 103);
        expect(notifications.taskNotifications.single.progress, isNull);
      },
    );

    test('duplicate task id throws', () async {
      const request = BackgroundTaskRequest(
        taskId: 'same',
        type: BackgroundTaskType.generic,
        title: 'Same',
      );

      await service.registerTask(request);

      await expectLater(service.registerTask(request), throwsArgumentError);
    });
  });

  group('FakeBackgroundTaskService', () {
    test('uses the same in-memory behavior as the default impl', () async {
      final service = FakeBackgroundTaskService();
      await service.initialize();
      await service.registerTask(
        const BackgroundTaskRequest(
          taskId: 'fake',
          type: BackgroundTaskType.generic,
          title: 'Fake',
        ),
      );

      expect(service.getTask('fake'), isNotNull);
      expect(service, isA<BackgroundTaskService>());
    });
  });
}

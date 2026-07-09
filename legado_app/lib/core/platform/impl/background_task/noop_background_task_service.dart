import '../../services/background_task_service.dart';
import '../../services/notification_service.dart';

class NoopBackgroundTaskService extends BackgroundTaskServiceImplBase {}

abstract class BackgroundTaskServiceImplBase implements BackgroundTaskService {
  const BackgroundTaskServiceImplBase();

  @override
  Stream<BackgroundTaskEvent> get events => const Stream.empty();

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> cancelTask(String taskId) async {}

  @override
  Future<void> completeTask(String taskId, {String? message}) async {}

  @override
  Future<void> failTask(
    String taskId,
    Object error, {
    StackTrace? stackTrace,
  }) async {}

  @override
  List<BackgroundTaskSnapshot> getAllTasks() =>
      const <BackgroundTaskSnapshot>[];

  @override
  BackgroundTaskSnapshot? getTask(String taskId) => null;

  @override
  Future<void> initialize() async {}

  @override
  Future<BackgroundTaskSnapshot> registerTask(
    BackgroundTaskRequest request,
  ) async {
    final now = DateTime.now();
    return BackgroundTaskSnapshot(
      taskId: request.taskId ?? 'noop',
      type: request.type,
      title: request.title,
      status: BackgroundTaskStatus.cancelled,
      priority: request.priority,
      createdAt: now,
      updatedAt: now,
      message: request.message,
      metadata: request.metadata,
      notificationId: request.notificationId,
      showNotification: request.showNotification,
    );
  }

  @override
  Future<T> runTask<T>(
    BackgroundTaskRequest request,
    Future<T> Function(BackgroundTaskController controller) body,
  ) {
    throw UnsupportedError('BackgroundTaskService is not supported.');
  }

  @override
  Future<void> startTask(String taskId) async {}

  @override
  Future<void> updateProgress(
    String taskId,
    BackgroundTaskProgress progress,
  ) async {}

  @override
  Stream<BackgroundTaskSnapshot> watchTask(String taskId) {
    return const Stream<BackgroundTaskSnapshot>.empty();
  }

  @override
  Stream<List<BackgroundTaskSnapshot>> watchTasks() {
    return const Stream<List<BackgroundTaskSnapshot>>.empty();
  }
}

BackgroundTaskService createBackgroundTaskServiceImpl({
  NotificationService? notificationService,
}) => NoopBackgroundTaskService();

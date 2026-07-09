import 'dart:async';

import '../../services/background_task_service.dart';
import '../../services/notification_service.dart';

class BackgroundTaskServiceImpl implements BackgroundTaskService {
  BackgroundTaskServiceImpl({this.notificationService});

  final NotificationService? notificationService;
  final Map<String, BackgroundTaskSnapshot> _tasks =
      <String, BackgroundTaskSnapshot>{};
  final StreamController<BackgroundTaskEvent> _events =
      StreamController<BackgroundTaskEvent>.broadcast();
  final StreamController<List<BackgroundTaskSnapshot>> _taskListEvents =
      StreamController<List<BackgroundTaskSnapshot>>.broadcast();
  int _nextTaskId = 0;
  bool _initialized = false;

  @override
  Stream<BackgroundTaskEvent> get events => _events.stream;

  @override
  Future<void> initialize() async {
    _initialized = true;
  }

  @override
  Future<BackgroundTaskSnapshot> registerTask(
    BackgroundTaskRequest request,
  ) async {
    final taskId = request.taskId ?? _generateTaskId(request.type);
    if (_tasks.containsKey(taskId)) {
      throw ArgumentError.value(taskId, 'taskId', 'Task already exists.');
    }
    final now = DateTime.now();
    final snapshot = BackgroundTaskSnapshot(
      taskId: taskId,
      type: request.type,
      title: request.title,
      status: BackgroundTaskStatus.pending,
      priority: request.priority,
      createdAt: now,
      updatedAt: now,
      message: request.message,
      metadata: Map<String, Object?>.unmodifiable(request.metadata),
      notificationId: request.notificationId,
      showNotification: request.showNotification,
    );
    _setSnapshot(snapshot, BackgroundTaskEventType.registered);
    return snapshot;
  }

  @override
  Future<void> startTask(String taskId) async {
    final current = _requireTask(taskId);
    final snapshot = current.copyWith(
      status: BackgroundTaskStatus.running,
      updatedAt: DateTime.now(),
    );
    _setSnapshot(snapshot, BackgroundTaskEventType.started);
    await _notify(snapshot, _NotificationMoment.started);
  }

  @override
  Future<void> updateProgress(
    String taskId,
    BackgroundTaskProgress progress,
  ) async {
    final current = _requireTask(taskId);
    final snapshot = current.copyWith(
      status: current.status == BackgroundTaskStatus.pending
          ? BackgroundTaskStatus.running
          : current.status,
      progress: progress,
      message: progress.message,
      updatedAt: DateTime.now(),
    );
    _setSnapshot(snapshot, BackgroundTaskEventType.progressUpdated);
    await _notify(snapshot, _NotificationMoment.progress);
  }

  @override
  Future<void> completeTask(String taskId, {String? message}) async {
    final current = _requireTask(taskId);
    final snapshot = current.copyWith(
      status: BackgroundTaskStatus.completed,
      message: message,
      updatedAt: DateTime.now(),
    );
    _setSnapshot(snapshot, BackgroundTaskEventType.completed);
    await _notify(snapshot, _NotificationMoment.completed);
  }

  @override
  Future<void> failTask(
    String taskId,
    Object error, {
    StackTrace? stackTrace,
  }) async {
    final current = _requireTask(taskId);
    final snapshot = current.copyWith(
      status: BackgroundTaskStatus.failed,
      message: error.toString(),
      errorMessage: error.toString(),
      stackTrace: stackTrace?.toString(),
      updatedAt: DateTime.now(),
    );
    _setSnapshot(snapshot, BackgroundTaskEventType.failed);
    await _notify(snapshot, _NotificationMoment.failed);
  }

  @override
  Future<void> cancelTask(String taskId) async {
    final current = _requireTask(taskId);
    final snapshot = current.copyWith(
      status: BackgroundTaskStatus.cancelled,
      updatedAt: DateTime.now(),
    );
    _setSnapshot(snapshot, BackgroundTaskEventType.cancelled);
    await _notify(snapshot, _NotificationMoment.cancelled);
  }

  @override
  Future<void> cancelAll() async {
    final taskIds = List<String>.of(_tasks.keys);
    for (final taskId in taskIds) {
      await cancelTask(taskId);
    }
  }

  @override
  BackgroundTaskSnapshot? getTask(String taskId) => _tasks[taskId];

  @override
  List<BackgroundTaskSnapshot> getAllTasks() {
    return List<BackgroundTaskSnapshot>.unmodifiable(_tasks.values);
  }

  @override
  Stream<BackgroundTaskSnapshot> watchTask(String taskId) {
    return events
        .where((event) => event.taskId == taskId)
        .map((event) => event.snapshot);
  }

  @override
  Stream<List<BackgroundTaskSnapshot>> watchTasks() {
    return _taskListEvents.stream;
  }

  @override
  Future<T> runTask<T>(
    BackgroundTaskRequest request,
    Future<T> Function(BackgroundTaskController controller) body,
  ) async {
    final snapshot = await registerTask(request);
    final controller = _BackgroundTaskController(this, snapshot.taskId);
    await startTask(snapshot.taskId);
    try {
      final result = await body(controller);
      controller.throwIfCancelled();
      final latest = getTask(snapshot.taskId);
      if (latest?.status == BackgroundTaskStatus.cancelled) {
        throw BackgroundTaskCancelledException(snapshot.taskId);
      }
      if (latest?.status == BackgroundTaskStatus.failed) {
        throw StateError('Background task failed: ${snapshot.taskId}');
      }
      if (latest?.status != BackgroundTaskStatus.completed) {
        await completeTask(snapshot.taskId);
      }
      return result;
    } on BackgroundTaskCancelledException {
      if (getTask(snapshot.taskId)?.status != BackgroundTaskStatus.cancelled) {
        await cancelTask(snapshot.taskId);
      }
      rethrow;
    } catch (error, stackTrace) {
      await failTask(snapshot.taskId, error, stackTrace: stackTrace);
      rethrow;
    }
  }

  BackgroundTaskSnapshot _requireTask(String taskId) {
    final snapshot = _tasks[taskId];
    if (snapshot == null) {
      throw ArgumentError.value(taskId, 'taskId', 'Task not found.');
    }
    return snapshot;
  }

  void _setSnapshot(
    BackgroundTaskSnapshot snapshot,
    BackgroundTaskEventType eventType,
  ) {
    _tasks[snapshot.taskId] = snapshot;
    final event = BackgroundTaskEvent(
      type: eventType,
      taskId: snapshot.taskId,
      snapshot: snapshot,
    );
    _events.add(event);
    _taskListEvents.add(getAllTasks());
  }

  String _generateTaskId(BackgroundTaskType type) {
    _nextTaskId += 1;
    return '${type.name}-$_nextTaskId';
  }

  Future<void> _notify(
    BackgroundTaskSnapshot snapshot,
    _NotificationMoment moment,
  ) async {
    final notifications = notificationService;
    if (!_initialized || notifications == null || !snapshot.showNotification) {
      return;
    }

    final id = snapshot.notificationId ?? _notificationIdFor(snapshot.taskId);
    final message = snapshot.message ?? snapshot.progress.message ?? '';
    switch (snapshot.type) {
      case BackgroundTaskType.download:
        await _notifyDownload(notifications, id, snapshot, moment);
      case BackgroundTaskType.webService:
        await _notifyWebService(notifications, id, snapshot, moment);
      case BackgroundTaskType.cache:
      case BackgroundTaskType.check:
      case BackgroundTaskType.importFile:
      case BackgroundTaskType.exportFile:
      case BackgroundTaskType.importExport:
      case BackgroundTaskType.backup:
      case BackgroundTaskType.restore:
      case BackgroundTaskType.legacyDbImport:
      case BackgroundTaskType.generic:
        await notifications.showTaskStatus(
          TaskNotification(
            id: id,
            title: snapshot.title,
            body: message,
            status: _taskNotificationStatus(snapshot.status),
            progress: snapshot.progress.percent,
            indeterminate: snapshot.progress.indeterminate,
            payload: snapshot.taskId,
          ),
        );
    }
  }

  Future<void> _notifyDownload(
    NotificationService notificationService,
    int id,
    BackgroundTaskSnapshot snapshot,
    _NotificationMoment moment,
  ) async {
    final notification = DownloadNotification(
      id: id,
      title: snapshot.title,
      body: snapshot.message ?? snapshot.progress.message ?? '',
      progress: snapshot.progress.percent,
      indeterminate: snapshot.progress.indeterminate,
      payload: snapshot.taskId,
    );
    switch (moment) {
      case _NotificationMoment.started:
      case _NotificationMoment.progress:
        await notificationService.showDownloadProgress(notification);
      case _NotificationMoment.completed:
        await notificationService.showDownloadComplete(notification);
      case _NotificationMoment.failed:
        await notificationService.showDownloadFailed(notification);
      case _NotificationMoment.cancelled:
        await notificationService.cancel(id);
    }
  }

  Future<void> _notifyWebService(
    NotificationService notificationService,
    int id,
    BackgroundTaskSnapshot snapshot,
    _NotificationMoment moment,
  ) async {
    final notification = WebServiceNotification(
      id: id,
      title: snapshot.title,
      body: snapshot.message ?? snapshot.progress.message ?? '',
      payload: snapshot.taskId,
    );
    switch (moment) {
      case _NotificationMoment.started:
      case _NotificationMoment.progress:
        await notificationService.showWebServiceRunning(notification);
      case _NotificationMoment.completed:
      case _NotificationMoment.cancelled:
        await notificationService.showWebServiceStopped(notification);
      case _NotificationMoment.failed:
        await notificationService.showWebServiceError(notification);
    }
  }

  TaskNotificationStatus _taskNotificationStatus(BackgroundTaskStatus status) {
    switch (status) {
      case BackgroundTaskStatus.pending:
      case BackgroundTaskStatus.running:
      case BackgroundTaskStatus.paused:
        return TaskNotificationStatus.running;
      case BackgroundTaskStatus.completed:
        return TaskNotificationStatus.complete;
      case BackgroundTaskStatus.failed:
        return TaskNotificationStatus.failed;
      case BackgroundTaskStatus.cancelled:
        return TaskNotificationStatus.info;
    }
  }

  int _notificationIdFor(String taskId) => taskId.hashCode & 0x7fffffff;
}

class _BackgroundTaskController implements BackgroundTaskController {
  _BackgroundTaskController(this._service, this.taskId);

  final BackgroundTaskService _service;

  @override
  final String taskId;

  @override
  BackgroundTaskSnapshot? get snapshot => _service.getTask(taskId);

  @override
  bool get isCancelled => snapshot?.status == BackgroundTaskStatus.cancelled;

  @override
  void throwIfCancelled() {
    if (isCancelled) {
      throw BackgroundTaskCancelledException(taskId);
    }
  }

  @override
  Future<void> cancel() => _service.cancelTask(taskId);

  @override
  Future<void> complete({String? message}) {
    return _service.completeTask(taskId, message: message);
  }

  @override
  Future<void> fail(Object error, {StackTrace? stackTrace}) {
    return _service.failTask(taskId, error, stackTrace: stackTrace);
  }

  @override
  Future<void> updateProgress(BackgroundTaskProgress progress) {
    return _service.updateProgress(taskId, progress);
  }
}

enum _NotificationMoment { started, progress, completed, failed, cancelled }

BackgroundTaskService createBackgroundTaskServiceImpl({
  NotificationService? notificationService,
}) => BackgroundTaskServiceImpl(notificationService: notificationService);

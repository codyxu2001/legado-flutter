import '../impl/background_task/noop_background_task_service.dart'
    if (dart.library.io) '../impl/background_task/background_task_service_impl.dart';
import 'notification_service.dart';

enum BackgroundTaskType {
  download,
  webService,
  cache,
  check,
  importFile,
  exportFile,
  importExport,
  backup,
  restore,
  legacyDbImport,
  generic,
}

enum BackgroundTaskStatus {
  pending,
  running,
  paused,
  completed,
  failed,
  cancelled,
}

enum BackgroundTaskPriority { low, normal, high }

enum BackgroundTaskEventType {
  registered,
  started,
  progressUpdated,
  completed,
  failed,
  cancelled,
}

class BackgroundTaskProgress {
  const BackgroundTaskProgress({
    this.current,
    this.total,
    this.message,
    this.indeterminate = false,
  });

  final int? current;
  final int? total;
  final String? message;
  final bool indeterminate;

  int? get percent {
    if (indeterminate || current == null || total == null || total! <= 0) {
      return null;
    }
    final value = (current! / total! * 100).round();
    if (value < 0) return 0;
    if (value > 100) return 100;
    return value;
  }

  bool get isComplete => percent == 100;
}

class BackgroundTaskRequest {
  const BackgroundTaskRequest({
    this.taskId,
    required this.type,
    required this.title,
    this.message,
    this.priority = BackgroundTaskPriority.normal,
    this.metadata = const <String, Object?>{},
    this.notificationId,
    this.showNotification = true,
  });

  final String? taskId;
  final BackgroundTaskType type;
  final String title;
  final String? message;
  final BackgroundTaskPriority priority;
  final Map<String, Object?> metadata;
  final int? notificationId;
  final bool showNotification;
}

class BackgroundTaskSnapshot {
  const BackgroundTaskSnapshot({
    required this.taskId,
    required this.type,
    required this.title,
    required this.status,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
    required this.showNotification,
    this.progress = const BackgroundTaskProgress(indeterminate: true),
    this.message,
    this.metadata = const <String, Object?>{},
    this.notificationId,
    this.errorMessage,
    this.stackTrace,
  });

  final String taskId;
  final BackgroundTaskType type;
  final String title;
  final BackgroundTaskStatus status;
  final BackgroundTaskPriority priority;
  final DateTime createdAt;
  final DateTime updatedAt;
  final BackgroundTaskProgress progress;
  final String? message;
  final Map<String, Object?> metadata;
  final int? notificationId;
  final bool showNotification;
  final String? errorMessage;
  final String? stackTrace;

  bool get isFinished =>
      status == BackgroundTaskStatus.completed ||
      status == BackgroundTaskStatus.failed ||
      status == BackgroundTaskStatus.cancelled;

  BackgroundTaskSnapshot copyWith({
    BackgroundTaskStatus? status,
    BackgroundTaskProgress? progress,
    String? message,
    String? errorMessage,
    String? stackTrace,
    DateTime? updatedAt,
  }) {
    return BackgroundTaskSnapshot(
      taskId: taskId,
      type: type,
      title: title,
      status: status ?? this.status,
      priority: priority,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      progress: progress ?? this.progress,
      message: message ?? this.message,
      metadata: metadata,
      notificationId: notificationId,
      showNotification: showNotification,
      errorMessage: errorMessage ?? this.errorMessage,
      stackTrace: stackTrace ?? this.stackTrace,
    );
  }
}

class BackgroundTaskEvent {
  const BackgroundTaskEvent({
    required this.type,
    required this.taskId,
    required this.snapshot,
  });

  final BackgroundTaskEventType type;
  final String taskId;
  final BackgroundTaskSnapshot snapshot;
}

class BackgroundTaskCancelledException implements Exception {
  const BackgroundTaskCancelledException(this.taskId);

  final String taskId;

  @override
  String toString() => 'BackgroundTaskCancelledException($taskId)';
}

abstract class BackgroundTaskController {
  String get taskId;

  BackgroundTaskSnapshot? get snapshot;

  bool get isCancelled;

  void throwIfCancelled();

  Future<void> updateProgress(BackgroundTaskProgress progress);

  Future<void> complete({String? message});

  Future<void> fail(Object error, {StackTrace? stackTrace});

  Future<void> cancel();
}

/// App-local long task registry and state stream.
///
/// This is not a system-level background execution framework. It does not keep
/// work alive after the process exits.
abstract class BackgroundTaskService {
  Future<void> initialize();

  Future<BackgroundTaskSnapshot> registerTask(BackgroundTaskRequest request);

  Future<void> startTask(String taskId);

  Future<void> updateProgress(String taskId, BackgroundTaskProgress progress);

  Future<void> completeTask(String taskId, {String? message});

  Future<void> failTask(String taskId, Object error, {StackTrace? stackTrace});

  Future<void> cancelTask(String taskId);

  Future<void> cancelAll();

  BackgroundTaskSnapshot? getTask(String taskId);

  List<BackgroundTaskSnapshot> getAllTasks();

  Stream<BackgroundTaskSnapshot> watchTask(String taskId);

  Stream<List<BackgroundTaskSnapshot>> watchTasks();

  Stream<BackgroundTaskEvent> get events;

  Future<T> runTask<T>(
    BackgroundTaskRequest request,
    Future<T> Function(BackgroundTaskController controller) body,
  );
}

BackgroundTaskService createBackgroundTaskService({
  NotificationService? notificationService,
}) => createBackgroundTaskServiceImpl(notificationService: notificationService);

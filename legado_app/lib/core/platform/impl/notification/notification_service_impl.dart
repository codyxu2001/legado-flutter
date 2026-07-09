import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../services/notification_service.dart';
import '../../services/permission_service.dart';

class NotificationServiceImpl implements NotificationService {
  NotificationServiceImpl(
    this._permissionService, {
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final PermissionService _permissionService;
  final FlutterLocalNotificationsPlugin _plugin;
  final StreamController<NotificationEvent> _events =
      StreamController<NotificationEvent>.broadcast();
  bool _initialized = false;

  @override
  Stream<NotificationEvent> get events => _events.stream;

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        macOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        linux: LinuxInitializationSettings(defaultActionName: 'Open'),
        windows: WindowsInitializationSettings(
          appName: 'Legado',
          appUserModelId: 'Legado.LegadoApp',
          guid: '5F587B5C-7C46-4DF0-9DEB-9E8FC414C5F0',
        ),
        web: WebInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: _handleNotificationResponse,
    );
    await _createAndroidChannels();
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    final status = await _permissionService.requestNotificationPermission();
    return _isEnabledStatus(status);
  }

  @override
  Future<bool> areNotificationsEnabled() async {
    final status = await _permissionService.checkNotificationPermission();
    return _isEnabledStatus(status);
  }

  @override
  Future<void> showDownloadProgress(DownloadNotification notification) async {
    await _show(
      channelId: NotificationChannelId.download,
      id: notification.id,
      title: notification.title,
      body: notification.body,
      payload: notification.payload,
      ongoing: true,
      onlyAlertOnce: true,
      showProgress: true,
      maxProgress: notification.clampedMaxProgress,
      progress: notification.clampedProgress,
      indeterminate: notification.indeterminate,
    );
  }

  @override
  Future<void> showDownloadComplete(DownloadNotification notification) async {
    await _show(
      channelId: NotificationChannelId.download,
      id: notification.id,
      title: notification.title,
      body: notification.body,
      payload: notification.payload,
    );
  }

  @override
  Future<void> showDownloadFailed(DownloadNotification notification) async {
    await _show(
      channelId: NotificationChannelId.download,
      id: notification.id,
      title: notification.title,
      body: notification.body,
      payload: notification.payload,
      importance: Importance.high,
      priority: Priority.high,
    );
  }

  @override
  Future<void> showWebServiceRunning(
    WebServiceNotification notification,
  ) async {
    await _show(
      channelId: NotificationChannelId.webService,
      id: notification.id,
      title: notification.title,
      body: notification.body,
      payload: notification.payload ?? notification.url?.toString(),
      ongoing: true,
      onlyAlertOnce: true,
    );
  }

  @override
  Future<void> showWebServiceStopped(
    WebServiceNotification notification,
  ) async {
    await _show(
      channelId: NotificationChannelId.webService,
      id: notification.id,
      title: notification.title,
      body: notification.body,
      payload: notification.payload ?? notification.url?.toString(),
    );
  }

  @override
  Future<void> showWebServiceError(WebServiceNotification notification) async {
    await _show(
      channelId: NotificationChannelId.webService,
      id: notification.id,
      title: notification.title,
      body: notification.body,
      payload: notification.payload ?? notification.url?.toString(),
      importance: Importance.high,
      priority: Priority.high,
    );
  }

  @override
  Future<void> showTaskStatus(TaskNotification notification) async {
    await _show(
      channelId: notification.channelId,
      id: notification.id,
      title: notification.title,
      body: notification.body,
      payload: notification.payload,
      ongoing: notification.status == TaskNotificationStatus.running,
      onlyAlertOnce: notification.status == TaskNotificationStatus.running,
      showProgress: notification.hasProgress,
      maxProgress: notification.clampedMaxProgress,
      progress: notification.clampedProgress,
      indeterminate: notification.indeterminate,
      importance: notification.status == TaskNotificationStatus.failed
          ? Importance.high
          : Importance.defaultImportance,
      priority: notification.status == TaskNotificationStatus.failed
          ? Priority.high
          : Priority.defaultPriority,
    );
  }

  @override
  Future<void> cancel(int id) async {
    await _plugin.cancel(id: id);
  }

  @override
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  Future<void> _show({
    required NotificationChannelId channelId,
    required int id,
    required String title,
    required String body,
    String? payload,
    bool ongoing = false,
    bool onlyAlertOnce = false,
    bool showProgress = false,
    int maxProgress = 0,
    int progress = 0,
    bool indeterminate = false,
    Importance importance = Importance.defaultImportance,
    Priority priority = Priority.defaultPriority,
  }) async {
    await initialize();
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      payload: _encodePayload(channelId, payload),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId.androidId,
          channelId.displayName,
          channelDescription: channelId.description,
          importance: importance,
          priority: priority,
          ongoing: ongoing,
          onlyAlertOnce: onlyAlertOnce,
          showProgress: showProgress,
          maxProgress: maxProgress,
          progress: progress,
          indeterminate: indeterminate,
        ),
        iOS: const DarwinNotificationDetails(),
        macOS: const DarwinNotificationDetails(),
        linux: const LinuxNotificationDetails(defaultActionName: 'Open'),
        windows: const WindowsNotificationDetails(),
        web: const WebNotificationDetails(),
      ),
    );
  }

  Future<void> _createAndroidChannels() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return;

    for (final channel in NotificationChannelId.values) {
      await android.createNotificationChannel(
        AndroidNotificationChannel(
          channel.androidId,
          channel.displayName,
          description: channel.description,
        ),
      );
    }
  }

  void _handleNotificationResponse(NotificationResponse response) {
    final payload = response.payload;
    final parsed = _decodePayload(payload);
    final eventType =
        response.notificationResponseType ==
            NotificationResponseType.selectedNotificationAction
        ? NotificationEventType.actionSelected
        : NotificationEventType.selected;

    _events.add(
      NotificationEvent(
        id: response.id,
        type: eventType,
        channelId: parsed.channelId,
        actionId: response.actionId,
        payload: parsed.payload,
      ),
    );
  }

  String _encodePayload(NotificationChannelId channelId, String? payload) {
    return '${channelId.name}\n${payload ?? ''}';
  }

  _DecodedNotificationPayload _decodePayload(String? payload) {
    if (payload == null || payload.isEmpty) {
      return const _DecodedNotificationPayload();
    }
    final separator = payload.indexOf('\n');
    final channelName = separator == -1
        ? payload
        : payload.substring(0, separator);
    final userPayload = separator == -1
        ? null
        : payload.substring(separator + 1);
    return _DecodedNotificationPayload(
      channelId: notificationChannelIdFromName(channelName),
      payload: userPayload?.isEmpty ?? true ? null : userPayload,
    );
  }

  bool _isEnabledStatus(AppPermissionStatus status) {
    return status == AppPermissionStatus.granted ||
        status == AppPermissionStatus.notRequired;
  }
}

class _DecodedNotificationPayload {
  const _DecodedNotificationPayload({this.channelId, this.payload});

  final NotificationChannelId? channelId;
  final String? payload;
}

NotificationService createNotificationServiceImpl(
  PermissionService permissionService,
) => NotificationServiceImpl(permissionService);

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:legado_app/core/core.dart' as core;
import 'package:legado_app/core/di/app_providers.dart';
import 'package:legado_app/core/platform/impl/notification/fake_notification_service.dart';
import 'package:legado_app/core/platform/services/notification_service.dart';

void main() {
  late GetIt getIt;

  setUp(() {
    getIt = GetIt.instance;
    getIt.reset();
  });

  tearDown(() => getIt.reset());

  test('DI resolves NotificationService', () {
    getIt.registerSingleton<NotificationService>(FakeNotificationService());

    expect(getIt<NotificationService>(), isA<NotificationService>());
  });

  test('Riverpod provider resolves NotificationService from GetIt', () {
    final service = FakeNotificationService();
    getIt.registerSingleton<NotificationService>(service);
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(notificationServiceProvider), same(service));
  });

  test('core.dart exports notification abstractions and models', () {
    core.NotificationService? service;
    const event = core.NotificationEvent(
      id: 1,
      type: core.NotificationEventType.selected,
      channelId: core.NotificationChannelId.download,
    );
    const notification = core.DownloadNotification(
      id: 2,
      title: 'Download',
      body: 'Done',
    );

    expect(service, isNull);
    expect(event.channelId, core.NotificationChannelId.download);
    expect(notification.id, 2);
  });
}

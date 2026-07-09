import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:legado_app/core/core.dart' as core;
import 'package:legado_app/core/di/app_providers.dart';
import 'package:legado_app/core/platform/impl/background_task/fake_background_task_service.dart';
import 'package:legado_app/core/platform/services/background_task_service.dart';

void main() {
  late GetIt getIt;

  setUp(() {
    getIt = GetIt.instance;
    getIt.reset();
  });

  tearDown(() => getIt.reset());

  test('DI resolves BackgroundTaskService', () {
    getIt.registerSingleton<BackgroundTaskService>(FakeBackgroundTaskService());

    expect(getIt<BackgroundTaskService>(), isA<BackgroundTaskService>());
  });

  test('Riverpod provider resolves BackgroundTaskService from GetIt', () {
    final service = FakeBackgroundTaskService();
    getIt.registerSingleton<BackgroundTaskService>(service);
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(backgroundTaskServiceProvider), same(service));
  });

  test('core.dart exports background task abstractions and models', () {
    core.BackgroundTaskService? service;
    const request = core.BackgroundTaskRequest(
      taskId: 'core',
      type: core.BackgroundTaskType.cache,
      title: 'Core',
    );
    const progress = core.BackgroundTaskProgress(current: 1, total: 4);

    expect(service, isNull);
    expect(request.type, core.BackgroundTaskType.cache);
    expect(progress.percent, 25);
  });
}

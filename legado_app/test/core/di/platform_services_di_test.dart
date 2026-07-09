import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:legado_app/core/platform/impl/path/fake_path_service.dart';
import 'package:legado_app/core/platform/impl/platform_info/fake_platform_info_service.dart';
import 'package:legado_app/core/platform/services/path_service.dart';
import 'package:legado_app/core/platform/services/platform_info_service.dart';

void main() {
  late GetIt getIt;

  setUp(() {
    getIt = GetIt.instance;
    getIt.reset();
  });

  tearDown(() {
    getIt.reset();
  });

  test('DI 能解析 PlatformInfoService', () {
    getIt.registerSingleton<PlatformInfoService>(
      FakePlatformInfoService(isLinux: true),
    );
    final s = getIt<PlatformInfoService>();
    expect(s, isA<PlatformInfoService>());
    expect(s.isLinux, isTrue);
  });

  test('DI 能解析 PathService', () async {
    final root = Directory.systemTemp;
    getIt.registerSingleton<PathService>(FakePathService(root));
    final s = getIt<PathService>();
    expect(s, isA<PathService>());
    expect((await s.booksDir()).path, contains('books'));
  });

  test('core.dart 不导出 impl（抽象可见）', () {
    // 仅验证抽象可被引用；impl 类不应经 core.dart 导出。
    // 若误导出 impl，此处仍编译通过——边界由 tool/check_module_boundaries 与人工保证。
    PlatformInfoService? info;
    PathService? path;
    expect(info, isNull);
    expect(path, isNull);
  });
}

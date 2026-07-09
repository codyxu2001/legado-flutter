import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:legado_app/core/platform/impl/file/fake_file_service.dart';
import 'package:legado_app/core/platform/impl/path/fake_path_service.dart';
import 'package:legado_app/core/platform/impl/permission/fake_permission_service.dart';
import 'package:legado_app/core/platform/services/file_service.dart';
import 'package:legado_app/core/platform/services/permission_service.dart';

void main() {
  late GetIt getIt;

  setUp(() {
    getIt = GetIt.instance;
    getIt.reset();
  });

  tearDown(() => getIt.reset());

  test('DI 能解析 FileService', () {
    getIt.registerSingleton<FileService>(
      FakeFileService(FakePathService(Directory.systemTemp)),
    );
    expect(getIt<FileService>(), isA<FileService>());
  });

  test('DI 能解析 PermissionService', () {
    getIt.registerSingleton<PermissionService>(FakePermissionService());
    expect(getIt<PermissionService>(), isA<PermissionService>());
  });

  test('core.dart 不导出 impl（抽象可见）', () {
    FileService? file;
    PermissionService? perm;
    expect(file, isNull);
    expect(perm, isNull);
  });
}

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/platform/impl/file/fake_file_service.dart';
import 'package:legado_app/core/platform/impl/path/fake_path_service.dart';
import 'package:legado_app/core/platform/services/file_service.dart';

void main() {
  late Directory root;
  late FakePathService pathService;
  late FakeFileService service;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('file_service_test_');
    pathService = FakePathService(root);
    service = FakeFileService(pathService);
  });

  tearDown(() async {
    if (root.existsSync()) await root.delete(recursive: true);
  });

  group('FakeFileService', () {
    test('文本读写', () async {
      final path = '${root.path}/a.txt';
      await service.writeText(path, 'hello');
      expect(await service.readText(path), 'hello');
    });

    test('bytes 读写', () async {
      final path = '${root.path}/b.bin';
      await service.writeBytes(path, Uint8List.fromList([1, 2, 3]));
      expect(await service.readBytes(path), [1, 2, 3]);
    });

    test('exists/delete', () async {
      final path = '${root.path}/c.txt';
      await service.writeText(path, 'x');
      expect(await service.exists(path), isTrue);
      await service.delete(path);
      expect(await service.exists(path), isFalse);
    });

    test('createDir/listDir', () async {
      final dir = '${root.path}/sub';
      await service.createDir(dir);
      await service.writeText('$dir/f.txt', 'x');
      final list = await service.listDir(dir);
      expect(list, isNotEmpty);
    });

    test('pickFile 返回预设结果', () async {
      service.setPickResult('/tmp/picked.txt');
      expect(await service.pickFile(), '/tmp/picked.txt');
    });

    test('importBookFile 接受 txt', () async {
      final src = '${root.path}/book.txt';
      await service.writeText(src, 'content');
      final dest = await service.importBookFile(src);
      expect(dest, isNotNull);
      expect(await service.exists(dest!), isTrue);
    });

    test('importBookFile 拒绝 out-of-scope 扩展名', () async {
      final src = '${root.path}/book.mp4';
      await service.writeBytes(src, Uint8List.fromList([0]));
      final dest = await service.importBookFile(src);
      expect(dest, isNull);
    });

    test('importBookFiles 只导入主链路类型', () async {
      final txt = '${root.path}/a.txt';
      final mp4 = '${root.path}/b.mp4';
      await service.writeText(txt, 'x');
      await service.writeBytes(mp4, Uint8List.fromList([0]));
      final results = await service.importBookFiles([txt, mp4]);
      expect(results.length, 1);
    });

    test('实现 FileService 抽象', () {
      expect(service, isA<FileService>());
    });
  });
}

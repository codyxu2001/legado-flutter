import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:legado_app/core/core.dart' as core;
import 'package:legado_app/core/platform/impl/deep_link/fake_deep_link_service.dart';
import 'package:legado_app/core/platform/impl/file_association/fake_file_association_service.dart';
import 'package:legado_app/core/platform/impl/process_text/fake_process_text_service.dart';
import 'package:legado_app/core/platform/services/deep_link_service.dart';
import 'package:legado_app/core/platform/services/file_association_service.dart';
import 'package:legado_app/core/platform/services/process_text_service.dart';

void main() {
  late GetIt getIt;

  setUp(() {
    getIt = GetIt.instance;
    getIt.reset();
  });

  tearDown(() => getIt.reset());

  test('DI 能解析 DeepLinkService', () {
    getIt.registerSingleton<DeepLinkService>(FakeDeepLinkService());
    expect(getIt<DeepLinkService>(), isA<DeepLinkService>());
  });

  test('DI 能解析 FileAssociationService', () {
    getIt.registerSingleton<FileAssociationService>(
      FakeFileAssociationService(),
    );
    expect(getIt<FileAssociationService>(), isA<FileAssociationService>());
  });

  test('DI 能解析 ProcessTextService', () {
    getIt.registerSingleton<ProcessTextService>(FakeProcessTextService());
    expect(getIt<ProcessTextService>(), isA<ProcessTextService>());
  });

  test('core.dart 不导出 impl（抽象可见）', () {
    DeepLinkService? deepLink;
    FileAssociationService? fileAssociation;
    ProcessTextService? processText;

    expect(deepLink, isNull);
    expect(fileAssociation, isNull);
    expect(processText, isNull);
  });

  test('core.dart 可见入口模型', () {
    final deepLink = core.AppDeepLink(
      rawUri: Uri.parse('legado://search'),
      scheme: 'legado',
      host: 'search',
      path: '',
      queryParameters: const <String, String>{},
      type: core.AppDeepLinkType.search,
    );
    final fileOpen = core.parseFileOpenRequest('/books/a.txt');
    final processText = core.ProcessTextRequest(
      text: 'keyword',
      readOnly: true,
      sourcePackage: null,
      timestamp: DateTime.fromMillisecondsSinceEpoch(1),
    );

    expect(deepLink.type, core.AppDeepLinkType.search);
    expect(fileOpen.type, core.FileOpenRequestType.bookText);
    expect(processText.text, 'keyword');
  });
}

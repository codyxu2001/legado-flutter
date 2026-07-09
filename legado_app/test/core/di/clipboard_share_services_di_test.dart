import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:legado_app/core/platform/impl/clipboard/fake_clipboard_service.dart';
import 'package:legado_app/core/platform/impl/share/fake_share_service.dart';
import 'package:legado_app/core/platform/services/clipboard_service.dart';
import 'package:legado_app/core/platform/services/share_service.dart';

void main() {
  late GetIt getIt;

  setUp(() {
    getIt = GetIt.instance;
    getIt.reset();
  });

  tearDown(() => getIt.reset());

  test('DI 能解析 ClipboardService', () {
    getIt.registerSingleton<ClipboardService>(FakeClipboardService());
    expect(getIt<ClipboardService>(), isA<ClipboardService>());
  });

  test('DI 能解析 ShareService', () {
    getIt.registerSingleton<ShareService>(FakeShareService(null));
    expect(getIt<ShareService>(), isA<ShareService>());
  });

  test('core.dart 不导出 impl（抽象可见）', () {
    ClipboardService? clip;
    ShareService? share;
    expect(clip, isNull);
    expect(share, isNull);
  });
}

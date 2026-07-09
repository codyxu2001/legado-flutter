import '../../services/clipboard_service.dart';

/// 测试用 fake ClipboardService（内存存储）。
class FakeClipboardService implements ClipboardService {
  String? _content;

  @override
  Future<void> copyText(String text) async {
    _content = text;
  }

  @override
  Future<String?> pasteText() async => _content;

  @override
  Future<bool> hasText() async => (_content?.isNotEmpty ?? false);

  @override
  Future<void> clear() async {
    _content = '';
  }
}

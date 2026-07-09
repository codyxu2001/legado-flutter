/// 剪贴板服务抽象。
///
/// 使用 Flutter 内置 Clipboard 实现（五平台）。
/// 业务层只依赖本抽象，不直接 import impl。
abstract class ClipboardService {
  Future<void> copyText(String text);
  Future<String?> pasteText();
  Future<bool> hasText();
  Future<void> clear();
}

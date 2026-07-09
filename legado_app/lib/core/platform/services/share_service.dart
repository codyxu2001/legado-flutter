import 'dart:typed_data';

/// 分享服务抽象。
///
/// share_plus 实现文本/文件分享；保存到用户选择位置复用 FileService.saveFile。
/// 业务层只依赖本抽象，不直接 import impl。
abstract class ShareService {
  Future<void> shareText(String text);
  Future<void> shareFile(String path);
  Future<void> shareFiles(List<String> paths);
  Future<void> shareUri(Uri uri);

  /// 保存 bytes 到用户选择位置（复用 FileService.saveFile）。
  Future<String?> saveFileToUserSelectedLocation({
    String? suggestedName,
    Uint8List? bytes,
  });
}

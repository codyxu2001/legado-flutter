import 'dart:typed_data';

import '../../services/share_service.dart';

/// 测试用 fake ShareService（记录调用，不触发真实分享面板）。
class FakeShareService implements ShareService {
  FakeShareService(this._saveResult);

  final String? _saveResult;

  String? lastSharedText;
  Uri? lastSharedUri;
  List<String> lastSharedFiles = <String>[];

  @override
  Future<void> shareText(String text) async {
    lastSharedText = text;
  }

  @override
  Future<void> shareFile(String path) async {
    lastSharedFiles = [path];
  }

  @override
  Future<void> shareFiles(List<String> paths) async {
    lastSharedFiles = paths;
  }

  @override
  Future<void> shareUri(Uri uri) async {
    lastSharedUri = uri;
  }

  @override
  Future<String?> saveFileToUserSelectedLocation({
    String? suggestedName,
    Uint8List? bytes,
  }) async => _saveResult;
}

import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

import '../../services/file_service.dart';
import '../../services/share_service.dart';

/// ShareService 默认实现（share_plus 12 SharePlus + FileService.saveFile）。
class ShareServiceImpl implements ShareService {
  ShareServiceImpl(this._fileService);

  final FileService _fileService;

  @override
  Future<void> shareText(String text) =>
      SharePlus.instance.share(ShareParams(text: text));

  @override
  Future<void> shareFile(String path) =>
      SharePlus.instance.share(ShareParams(files: [XFile(path)]));

  @override
  Future<void> shareFiles(List<String> paths) => SharePlus.instance.share(
    ShareParams(files: paths.map(XFile.new).toList()),
  );

  @override
  Future<void> shareUri(Uri uri) =>
      SharePlus.instance.share(ShareParams(uri: uri));

  @override
  Future<String?> saveFileToUserSelectedLocation({
    String? suggestedName,
    Uint8List? bytes,
  }) => _fileService.saveFile(suggestedName: suggestedName, bytes: bytes);
}

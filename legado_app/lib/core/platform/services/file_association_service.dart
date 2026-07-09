import 'package:path/path.dart' as p;

import '../impl/file_association/noop_file_association_service.dart'
    if (dart.library.io) '../impl/file_association/file_association_service_impl.dart';

/// 系统文件打开请求类型。
enum FileOpenRequestType {
  unknown,
  bookText,
  bookEpub,
  bookPdf,
  bookArchive,
  bookSourceJson,
  backup,
  legacyDatabase,
}

/// 系统“用本应用打开文件”的统一事件。
class FileOpenRequest {
  const FileOpenRequest({
    required this.rawValue,
    required this.path,
    required this.uri,
    required this.extension,
    required this.mimeType,
    required this.type,
  });

  final String rawValue;
  final String? path;
  final Uri? uri;
  final String extension;
  final String? mimeType;
  final FileOpenRequestType type;
}

/// 文件关联入口服务。
///
/// 只接收和分类文件打开事件，不复制、导入或解析文件。
abstract class FileAssociationService {
  Future<FileOpenRequest?> getInitialFileOpenRequest();

  Stream<FileOpenRequest> get fileOpenRequests;

  bool get isSupported;

  FileOpenRequest parseUriOrPath(String value);
}

FileOpenRequest parseFileOpenRequest(String value, {String? mimeType}) {
  final isWindowsDrivePath = RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(value);
  final uri = Uri.tryParse(value);
  final hasUriScheme = uri != null && uri.hasScheme && !isWindowsDrivePath;
  final normalizedPath = hasUriScheme && uri.scheme == 'file'
      ? uri.toFilePath()
      : null;
  final rawPath = normalizedPath ?? (hasUriScheme ? null : value);
  final extension = _extensionFromValue(rawPath ?? uri?.path ?? value);

  return FileOpenRequest(
    rawValue: value,
    path: rawPath,
    uri: hasUriScheme ? uri : null,
    extension: extension,
    mimeType: mimeType,
    type: classifyFileOpenRequest(extension, mimeType: mimeType),
  );
}

FileOpenRequestType classifyFileOpenRequest(
  String extension, {
  String? mimeType,
}) {
  final ext = extension.toLowerCase();
  final mime = mimeType?.toLowerCase() ?? '';

  if (ext == 'txt' || ext == 'mobi' || ext == 'azw3' || ext == 'azw') {
    return FileOpenRequestType.bookText;
  }
  if (ext == 'umd') return FileOpenRequestType.bookText;
  if (ext == 'epub') return FileOpenRequestType.bookEpub;
  if (ext == 'pdf') return FileOpenRequestType.bookPdf;
  if (ext == 'zip') return FileOpenRequestType.bookArchive;
  if (ext == 'json' && !mime.contains('rss')) {
    return FileOpenRequestType.bookSourceJson;
  }
  if (ext == 'backup' || ext == 'bak') return FileOpenRequestType.backup;
  if (ext == 'db' || ext == 'sqlite' || ext == 'sqlite3') {
    return FileOpenRequestType.legacyDatabase;
  }
  return FileOpenRequestType.unknown;
}

String _extensionFromValue(String value) {
  final ext = p.extension(value).replaceFirst('.', '').toLowerCase();
  if (ext.isNotEmpty) return ext;
  final lower = value.toLowerCase();
  if (lower.endsWith('backup')) return 'backup';
  return '';
}

FileAssociationService createFileAssociationService() =>
    createFileAssociationServiceImpl();

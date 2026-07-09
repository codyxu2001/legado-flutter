import '../impl/deep_link/noop_deep_link_service.dart'
    if (dart.library.io) '../impl/deep_link/deep_link_service_impl.dart';

/// 统一 deep link 类型。
enum AppDeepLinkType { unknown, bookSource, book, search, backup, webService }

/// 外部 URI 唤起事件解析结果。
class AppDeepLink {
  const AppDeepLink({
    required this.rawUri,
    required this.scheme,
    required this.host,
    required this.path,
    required this.queryParameters,
    required this.type,
  });

  final Uri rawUri;
  final String scheme;
  final String host;
  final String path;
  final Map<String, String> queryParameters;
  final AppDeepLinkType type;
}

/// Deep link / scheme link / 外部 URL 唤起事件服务。
///
/// 只解析和分发事件，不执行业务跳转或导入。
abstract class DeepLinkService {
  Future<Uri?> getInitialUri();

  Stream<Uri> get uriStream;

  bool get isSupported;

  AppDeepLink parse(Uri uri);
}

AppDeepLink parseAppDeepLink(Uri uri) {
  return AppDeepLink(
    rawUri: uri,
    scheme: uri.scheme,
    host: uri.host,
    path: uri.path,
    queryParameters: Map<String, String>.unmodifiable(uri.queryParameters),
    type: classifyAppDeepLink(uri),
  );
}

AppDeepLinkType classifyAppDeepLink(Uri uri) {
  final text = <String>[
    uri.scheme,
    uri.host,
    uri.path,
    ...uri.queryParameters.keys,
  ].join('/').toLowerCase();

  if (text.contains('booksource') ||
      text.contains('book_source') ||
      text.contains('source')) {
    return AppDeepLinkType.bookSource;
  }
  if (text.contains('search') || text.contains('keyword')) {
    return AppDeepLinkType.search;
  }
  if (text.contains('backup') || text.contains('restore')) {
    return AppDeepLinkType.backup;
  }
  if (text.contains('webservice') ||
      text.contains('web_service') ||
      text.contains('server')) {
    return AppDeepLinkType.webService;
  }
  if (text.contains('book')) {
    return AppDeepLinkType.book;
  }
  return AppDeepLinkType.unknown;
}

DeepLinkService createDeepLinkService() => createDeepLinkServiceImpl();

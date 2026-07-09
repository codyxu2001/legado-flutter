import 'dart:async';

import '../../services/deep_link_service.dart';

/// 无 deep link 插件环境的 no-op 实现。
class NoopDeepLinkService implements DeepLinkService {
  final StreamController<Uri> _controller = StreamController<Uri>.broadcast();

  @override
  bool get isSupported => false;

  @override
  Future<Uri?> getInitialUri() async => null;

  @override
  Stream<Uri> get uriStream => _controller.stream;

  @override
  AppDeepLink parse(Uri uri) => parseAppDeepLink(uri);
}

DeepLinkService createDeepLinkServiceImpl() => NoopDeepLinkService();

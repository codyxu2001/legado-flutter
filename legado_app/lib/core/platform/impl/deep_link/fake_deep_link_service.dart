import 'dart:async';

import '../../services/deep_link_service.dart';

/// 测试用 deep link fake。
class FakeDeepLinkService implements DeepLinkService {
  FakeDeepLinkService({this.initialUri, this.supported = true});

  final Uri? initialUri;
  final bool supported;
  final StreamController<Uri> _controller = StreamController<Uri>.broadcast();

  @override
  bool get isSupported => supported;

  @override
  Future<Uri?> getInitialUri() async => initialUri;

  @override
  Stream<Uri> get uriStream => _controller.stream;

  @override
  AppDeepLink parse(Uri uri) => parseAppDeepLink(uri);

  void emit(Uri uri) => _controller.add(uri);
}

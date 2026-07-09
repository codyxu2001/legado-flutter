import 'package:app_links/app_links.dart';
import 'package:flutter/services.dart';

import '../../services/deep_link_service.dart';

/// app_links based deep link service.
class DeepLinkServiceImpl implements DeepLinkService {
  DeepLinkServiceImpl({AppLinks? appLinks})
    : _appLinks = appLinks ?? AppLinks();

  final AppLinks _appLinks;

  @override
  bool get isSupported => true;

  @override
  Future<Uri?> getInitialUri() async {
    try {
      return await _appLinks.getInitialLink();
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Stream<Uri> get uriStream => _appLinks.uriLinkStream;

  @override
  AppDeepLink parse(Uri uri) => parseAppDeepLink(uri);
}

DeepLinkService createDeepLinkServiceImpl() => DeepLinkServiceImpl();

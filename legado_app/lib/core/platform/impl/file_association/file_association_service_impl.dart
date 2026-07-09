import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/services.dart';

import '../../channels/platform_channels.dart';
import '../../services/file_association_service.dart';

/// File association service backed by app_links + legado/app_link events.
class FileAssociationServiceImpl implements FileAssociationService {
  FileAssociationServiceImpl({AppLinks? appLinks})
    : _appLinks = appLinks ?? AppLinks() {
    _listenToPlatformEvents();
    _listenToAppLinks();
  }

  static const MethodChannel _methodChannel = MethodChannel(
    PlatformChannels.appLink,
  );
  static const EventChannel _eventChannel = EventChannel(
    PlatformChannels.appLinkEvents,
  );

  final AppLinks _appLinks;
  final StreamController<FileOpenRequest> _controller =
      StreamController<FileOpenRequest>.broadcast();

  @override
  bool get isSupported => true;

  @override
  Future<FileOpenRequest?> getInitialFileOpenRequest() async {
    final platformRequest = await _getInitialFromPlatformChannel();
    if (platformRequest != null) return platformRequest;

    try {
      final uri = await _appLinks.getInitialLink();
      if (uri == null || !_looksLikeFileUri(uri)) return null;
      return parseUriOrPath(uri.toString());
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Stream<FileOpenRequest> get fileOpenRequests => _controller.stream;

  @override
  FileOpenRequest parseUriOrPath(String value) => parseFileOpenRequest(value);

  Future<FileOpenRequest?> _getInitialFromPlatformChannel() async {
    try {
      final data = await _methodChannel.invokeMapMethod<String, Object?>(
        'getInitialLink',
      );
      return _requestFromMap(data);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  void _listenToPlatformEvents() {
    _eventChannel.receiveBroadcastStream().listen((event) {
      if (event is! Map) return;
      final request = _requestFromDynamicMap(event);
      if (request != null) _controller.add(request);
    }, onError: (_) {});
  }

  void _listenToAppLinks() {
    _appLinks.uriLinkStream.listen((uri) {
      if (!_looksLikeFileUri(uri)) return;
      _controller.add(parseUriOrPath(uri.toString()));
    }, onError: (_) {});
  }

  FileOpenRequest? _requestFromDynamicMap(Map<dynamic, dynamic>? data) {
    if (data == null || data['type'] != 'file') return null;
    final value = data['path']?.toString() ?? data['uri']?.toString();
    if (value == null || value.isEmpty) return null;
    return parseFileOpenRequest(value, mimeType: data['mimeType']?.toString());
  }

  FileOpenRequest? _requestFromMap(Map<String, Object?>? data) {
    if (data == null || data['type'] != 'file') return null;
    final value =
        data['filePath']?.toString() ??
        data['path']?.toString() ??
        data['uri']?.toString();
    if (value == null || value.isEmpty) return null;
    return parseFileOpenRequest(value, mimeType: data['mimeType']?.toString());
  }

  bool _looksLikeFileUri(Uri uri) =>
      uri.scheme == 'file' ||
      uri.scheme == 'content' ||
      classifyFileOpenRequest(parseFileOpenRequest(uri.toString()).extension) !=
          FileOpenRequestType.unknown;
}

FileAssociationService createFileAssociationServiceImpl() =>
    FileAssociationServiceImpl();

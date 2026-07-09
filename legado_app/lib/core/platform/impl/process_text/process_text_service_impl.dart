import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/services.dart' hide ProcessTextService;

import '../../channels/platform_channels.dart';
import '../../services/process_text_service.dart';

/// ACTION_PROCESS_TEXT service backed by legado/app_link events.
class ProcessTextServiceImpl implements ProcessTextService {
  ProcessTextServiceImpl() {
    _listenToPlatformEvents();
  }

  static const MethodChannel _methodChannel = MethodChannel(
    PlatformChannels.appLink,
  );
  static const EventChannel _eventChannel = EventChannel(
    PlatformChannels.appLinkEvents,
  );

  final StreamController<ProcessTextRequest> _controller =
      StreamController<ProcessTextRequest>.broadcast();

  @override
  bool get isSupported => Platform.isAndroid;

  @override
  Future<ProcessTextRequest?> getInitialProcessTextRequest() async {
    if (!Platform.isAndroid) return null;
    try {
      final data = await _methodChannel.invokeMapMethod<String, Object?>(
        'getInitialLink',
      );
      if (data == null || data['type'] != 'text') return null;
      return processTextRequestFromMap(data);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Stream<ProcessTextRequest> get processTextRequests => _controller.stream;

  void _listenToPlatformEvents() {
    if (!Platform.isAndroid) return;
    _eventChannel.receiveBroadcastStream().listen((event) {
      if (event is! Map || event['type'] != 'text') return;
      _controller.add(processTextRequestFromMap(event));
    }, onError: (_) {});
  }
}

ProcessTextService createProcessTextServiceImpl() => ProcessTextServiceImpl();

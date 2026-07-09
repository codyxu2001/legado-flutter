import 'dart:async';

import '../../services/process_text_service.dart';

/// 非 Android / 未接原生桥环境的 no-op 实现。
class NoopProcessTextService implements ProcessTextService {
  final StreamController<ProcessTextRequest> _controller =
      StreamController<ProcessTextRequest>.broadcast();

  @override
  bool get isSupported => false;

  @override
  Future<ProcessTextRequest?> getInitialProcessTextRequest() async => null;

  @override
  Stream<ProcessTextRequest> get processTextRequests => _controller.stream;
}

ProcessTextService createProcessTextServiceImpl() => NoopProcessTextService();

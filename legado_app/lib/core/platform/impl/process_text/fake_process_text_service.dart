import 'dart:async';

import '../../services/process_text_service.dart';

/// 测试用 PROCESS_TEXT fake。
class FakeProcessTextService implements ProcessTextService {
  FakeProcessTextService({this.initialRequest, this.supported = true});

  final ProcessTextRequest? initialRequest;
  final bool supported;
  final StreamController<ProcessTextRequest> _controller =
      StreamController<ProcessTextRequest>.broadcast();

  @override
  bool get isSupported => supported;

  @override
  Future<ProcessTextRequest?> getInitialProcessTextRequest() async =>
      initialRequest;

  @override
  Stream<ProcessTextRequest> get processTextRequests => _controller.stream;

  void emit(ProcessTextRequest request) => _controller.add(request);
}

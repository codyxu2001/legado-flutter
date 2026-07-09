import '../impl/process_text/noop_process_text_service.dart'
    if (dart.library.io) '../impl/process_text/process_text_service_impl.dart';

/// Android ACTION_PROCESS_TEXT 统一请求模型。
class ProcessTextRequest {
  const ProcessTextRequest({
    required this.text,
    required this.readOnly,
    required this.sourcePackage,
    required this.timestamp,
  });

  final String text;
  final bool readOnly;
  final String? sourcePackage;
  final DateTime timestamp;
}

/// 外部文本处理入口服务。
///
/// 只把外部文本事件转为统一请求，不执行搜索、创建书源或打开页面。
abstract class ProcessTextService {
  Future<ProcessTextRequest?> getInitialProcessTextRequest();

  Stream<ProcessTextRequest> get processTextRequests;

  bool get isSupported;
}

ProcessTextRequest processTextRequestFromMap(Map<dynamic, dynamic> data) {
  final millis = data['timestamp'];
  return ProcessTextRequest(
    text: data['text']?.toString() ?? '',
    readOnly: data['readOnly'] == true,
    sourcePackage: data['sourcePackage']?.toString(),
    timestamp: millis is int
        ? DateTime.fromMillisecondsSinceEpoch(millis)
        : DateTime.now(),
  );
}

ProcessTextService createProcessTextService() => createProcessTextServiceImpl();

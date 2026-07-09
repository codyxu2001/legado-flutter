import 'dart:async';

import '../../services/file_association_service.dart';

/// 测试用文件关联 fake。
class FakeFileAssociationService implements FileAssociationService {
  FakeFileAssociationService({this.initialRequest, this.supported = true});

  final FileOpenRequest? initialRequest;
  final bool supported;
  final StreamController<FileOpenRequest> _controller =
      StreamController<FileOpenRequest>.broadcast();

  @override
  bool get isSupported => supported;

  @override
  Future<FileOpenRequest?> getInitialFileOpenRequest() async => initialRequest;

  @override
  Stream<FileOpenRequest> get fileOpenRequests => _controller.stream;

  @override
  FileOpenRequest parseUriOrPath(String value) => parseFileOpenRequest(value);

  void emit(FileOpenRequest request) => _controller.add(request);
}

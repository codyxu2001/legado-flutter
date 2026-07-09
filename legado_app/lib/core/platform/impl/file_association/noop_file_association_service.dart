import 'dart:async';

import '../../services/file_association_service.dart';

/// 无文件关联环境的 no-op 实现。
class NoopFileAssociationService implements FileAssociationService {
  final StreamController<FileOpenRequest> _controller =
      StreamController<FileOpenRequest>.broadcast();

  @override
  bool get isSupported => false;

  @override
  Future<FileOpenRequest?> getInitialFileOpenRequest() async => null;

  @override
  Stream<FileOpenRequest> get fileOpenRequests => _controller.stream;

  @override
  FileOpenRequest parseUriOrPath(String value) => parseFileOpenRequest(value);
}

FileAssociationService createFileAssociationServiceImpl() =>
    NoopFileAssociationService();

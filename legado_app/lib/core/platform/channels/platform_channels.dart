/// 平台 Channel 名常量。
///
/// 依据 `migration_docs/platform_api_contract.md`。
abstract final class PlatformChannels {
  /// Android SAF / 文件服务 MethodChannel。
  static const String fileService = 'legado/file_service';

  /// 桌面文件拖拽 EventChannel。
  static const String fileServiceDrop = 'legado/file_service/drop';
}

/// 文件拖拽事件。
class FileDropEvent {
  const FileDropEvent({required this.paths});

  /// 被拖入的文件/目录绝对路径列表。
  final List<String> paths;
}

import '../channels/platform_channels.dart';

/// 桌面文件拖拽服务抽象。
///
/// 预留 EventChannel `legado/file_service/drop`。本 batch 仅定义抽象，
/// 真实拖拽能力（窗口原生 drop）留到后续 UI/文件导入 batch。
abstract class FileDropService {
  /// 拖拽事件流（每次拖入一个 [FileDropEvent]）。
  Stream<FileDropEvent> get drops;
}

import 'package:flutter/widgets.dart';

/// 占位 Action：invoke 返回 null。
///
/// 后续页面替换为真实 CallbackAction（保存/搜索/翻页等）。
class NoopAction extends Action<Intent> {
  @override
  Object? invoke(Intent intent) => null;
}

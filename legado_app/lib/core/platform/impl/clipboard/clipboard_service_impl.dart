import 'package:flutter/services.dart';

import '../../services/clipboard_service.dart';

/// ClipboardService 默认实现（Flutter Clipboard）。
class ClipboardServiceImpl implements ClipboardService {
  @override
  Future<void> copyText(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  @override
  Future<String?> pasteText() async {
    final data = await Clipboard.getData('text/plain');
    return data?.text;
  }

  @override
  Future<bool> hasText() async => (await pasteText())?.isNotEmpty ?? false;

  @override
  Future<void> clear() async {
    // 多数平台无真实清空 API，写入空字符串实现"清空"。
    await Clipboard.setData(const ClipboardData(text: ''));
  }
}

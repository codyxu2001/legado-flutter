import 'package:flutter/widgets.dart';

/// 应用快捷键语义 Intent 基类。
abstract class AppIntent extends Intent {
  const AppIntent();
}

/// Ctrl/Cmd+S：保存。
class SaveIntent extends AppIntent {
  const SaveIntent();
}

/// Ctrl/Cmd+F：搜索。
class SearchIntent extends AppIntent {
  const SearchIntent();
}

/// Ctrl/Cmd+R：刷新。
class RefreshIntent extends AppIntent {
  const RefreshIntent();
}

/// Ctrl/Cmd+,：设置。
class SettingsIntent extends AppIntent {
  const SettingsIntent();
}

/// Escape：关闭弹层/返回。
class EscapeIntent extends AppIntent {
  const EscapeIntent();
}

/// ←：上一页/后退语义。
class PreviousPageIntent extends AppIntent {
  const PreviousPageIntent();
}

/// →：下一页/前进语义。
class NextPageIntent extends AppIntent {
  const NextPageIntent();
}

/// PageUp：上一页。
class PageUpIntent extends AppIntent {
  const PageUpIntent();
}

/// PageDown：下一页。
class PageDownIntent extends AppIntent {
  const PageDownIntent();
}

/// Home：顶部/章节开始。
class GoTopIntent extends AppIntent {
  const GoTopIntent();
}

/// End：底部/章节结束。
class GoBottomIntent extends AppIntent {
  const GoBottomIntent();
}

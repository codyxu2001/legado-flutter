import 'package:flutter/gestures.dart';

/// 垂直滚动方向。
enum VerticalScrollDirection { up, down, none }

/// 由 [PointerScrollEvent] 推断垂直方向。
///
/// scrollDelta.dy > 0 表示内容上移（用户向下滚）；< 0 向上滚。
/// 供阅读器后续使用（不实现翻页逻辑）。
VerticalScrollDirection verticalDirectionFromScrollEvent(
  PointerScrollEvent event,
) {
  if (event.scrollDelta.dy > 0) return VerticalScrollDirection.down;
  if (event.scrollDelta.dy < 0) return VerticalScrollDirection.up;
  return VerticalScrollDirection.none;
}

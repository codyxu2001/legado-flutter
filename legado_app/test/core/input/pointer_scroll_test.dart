import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/input/pointer_scroll.dart';

PointerScrollEvent _event({double dy = 0}) =>
    PointerScrollEvent(position: Offset.zero, scrollDelta: Offset(0, dy));

void main() {
  group('verticalDirectionFromScrollEvent', () {
    test('dy > 0 向下', () {
      expect(
        verticalDirectionFromScrollEvent(_event(dy: 10)),
        VerticalScrollDirection.down,
      );
    });

    test('dy < 0 向上', () {
      expect(
        verticalDirectionFromScrollEvent(_event(dy: -10)),
        VerticalScrollDirection.up,
      );
    });

    test('dy == 0 无方向', () {
      expect(
        verticalDirectionFromScrollEvent(_event(dy: 0)),
        VerticalScrollDirection.none,
      );
    });
  });
}

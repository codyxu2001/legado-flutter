import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/input/context_menu.dart';

void main() {
  group('ContextMenuItem', () {
    test('可构造', () {
      const item = ContextMenuItem(label: '编辑');
      expect(item.label, '编辑');
      expect(item.onSelected, isNull);
    });

    test('带回调', () {
      var called = false;
      final item = ContextMenuItem(
        label: '删除',
        onSelected: () => called = true,
      );
      item.onSelected?.call();
      expect(called, isTrue);
    });
  });

  testWidgets('showAppContextMenu 可调用（渲染 PopupMenu）', (tester) async {
    const items = [ContextMenuItem(label: 'a'), ContextMenuItem(label: 'b')];
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return GestureDetector(
              onLongPress: () =>
                  showAppContextMenu(context, const Offset(10, 10), items),
              child: const Text('trigger'),
            );
          },
        ),
      ),
    );
    await tester.longPress(find.text('trigger'));
    await tester.pumpAndSettle();
    expect(find.text('a'), findsOneWidget);
  });
}

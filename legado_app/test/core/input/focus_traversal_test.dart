import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/input/focus_traversal.dart';

void main() {
  test('AppFocusTraversalPolicy 可构造', () {
    final policy = AppFocusTraversalPolicy();
    expect(policy, isA<WidgetOrderTraversalPolicy>());
  });

  testWidgets('AppFocusTraversalGroup 包装可渲染', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AppFocusTraversalGroup(child: SizedBox(child: Text('x'))),
      ),
    );
    expect(find.text('x'), findsOneWidget);
    expect(find.byType(FocusTraversalGroup), findsWidgets);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/layout/max_width_container.dart';

Future<void> _pumpAtWidth(
  WidgetTester tester,
  double width,
  Widget child,
) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(textDirection: TextDirection.ltr, child: child),
  );
}

void main() {
  testWidgets('compact 铺满：maxWidth=infinity', (tester) async {
    await _pumpAtWidth(tester, 400, const MaxWidthContainer(child: Text('x')));
    final cb = tester.widget<ConstrainedBox>(find.byType(ConstrainedBox));
    expect(cb.constraints.maxWidth, double.infinity);
  });

  testWidgets('expanded 仍铺满：窗口 < contentMaxWidth', (tester) async {
    await _pumpAtWidth(tester, 1000, const MaxWidthContainer(child: Text('x')));
    final cb = tester.widget<ConstrainedBox>(find.byType(ConstrainedBox));
    expect(cb.constraints.maxWidth, double.infinity);
  });

  testWidgets('large 限宽：maxWidth=1100', (tester) async {
    await _pumpAtWidth(tester, 1400, const MaxWidthContainer(child: Text('x')));
    final cb = tester.widget<ConstrainedBox>(find.byType(ConstrainedBox));
    expect(cb.constraints.maxWidth, 1100);
  });

  testWidgets('自定义 maxWidth 生效', (tester) async {
    await _pumpAtWidth(
      tester,
      1400,
      const MaxWidthContainer(maxWidth: 800, child: Text('x')),
    );
    final cb = tester.widget<ConstrainedBox>(find.byType(ConstrainedBox));
    expect(cb.constraints.maxWidth, 800);
  });
}

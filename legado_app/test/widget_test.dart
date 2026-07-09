// Widget smoke 测试基线。
//
// 仅验证占位 LegadoApp 能渲染，不测试业务功能，不引入业务依赖。

import 'package:flutter_test/flutter_test.dart';

import 'package:legado_app/main.dart';

void main() {
  testWidgets('LegadoApp 渲染占位文本', (tester) async {
    await tester.pumpWidget(const LegadoApp());

    expect(find.text('Legado'), findsOneWidget);
  });
}

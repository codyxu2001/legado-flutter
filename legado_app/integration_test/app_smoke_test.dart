// Integration smoke 测试基线。
//
// 仅验证占位 LegadoApp 能在平台宿主中启动并渲染，不测试业务功能，不引入业务依赖。
// 运行：flutter test integration_test -d <device>

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:legado_app/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('integration smoke: LegadoApp 启动', (tester) async {
    await tester.pumpWidget(const LegadoApp());

    expect(find.text('Legado'), findsOneWidget);
  });
}

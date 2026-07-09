// Dart smoke 测试基线。
//
// 仅验证测试框架可运行，不测试业务功能，不引入业务依赖。

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('smoke: 基础断言通过', () {
    expect(1 + 1, 2);
    expect('legado', isNotEmpty);
  });

  test('smoke: 列表基础操作', () {
    final list = <int>[1, 2, 3];
    expect(list.length, 3);
    expect(list.contains(2), isTrue);
  });
}

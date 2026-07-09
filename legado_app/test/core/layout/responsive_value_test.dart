import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/layout/app_layout_size.dart';
import 'package:legado_app/core/layout/responsive_value.dart';

void main() {
  test('fallback：未指定值时回退', () {
    const v = ResponsiveValue<int>(fallback: 0);
    expect(v.value(LayoutSize.compact), 0);
    expect(v.value(LayoutSize.medium), 0);
    expect(v.value(LayoutSize.expanded), 0);
    expect(v.value(LayoutSize.large), 0);
  });

  test('exact：各尺寸精确值', () {
    const v = ResponsiveValue<int>(
      compact: 1,
      medium: 2,
      expanded: 3,
      large: 4,
      fallback: 0,
    );
    expect(v.value(LayoutSize.compact), 1);
    expect(v.value(LayoutSize.medium), 2);
    expect(v.value(LayoutSize.expanded), 3);
    expect(v.value(LayoutSize.large), 4);
  });

  test('向上回退：仅 compact 时 medium/expanded/large 回退到 compact', () {
    const v = ResponsiveValue<int>(compact: 1, fallback: 0);
    expect(v.value(LayoutSize.compact), 1);
    expect(v.value(LayoutSize.medium), 1);
    expect(v.value(LayoutSize.expanded), 1);
    expect(v.value(LayoutSize.large), 1);
  });

  test('large 回退链：large -> expanded -> medium -> compact -> fallback', () {
    const v = ResponsiveValue<int>(compact: 1, medium: 2, fallback: 0);
    expect(v.value(LayoutSize.large), 2); // large 缺失 -> expanded 缺失 -> medium=2
    expect(v.value(LayoutSize.expanded), 2); // expanded 缺失 -> medium=2
  });
}

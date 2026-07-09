import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/layout/app_layout_size.dart';
import 'package:legado_app/core/layout/responsive_builder.dart';

void main() {
  testWidgets('compact 宽度回调 compact', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    LayoutSize? captured;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ResponsiveBuilder(
          builder: (context, size, w, h) {
            captured = size;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(captured, LayoutSize.compact);
  });

  testWidgets('expanded 宽度回调 expanded', (tester) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    LayoutSize? captured;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ResponsiveBuilder(
          builder: (context, size, w, h) {
            captured = size;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(captured, LayoutSize.expanded);
  });

  testWidgets('large 宽度回调 large', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    LayoutSize? captured;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ResponsiveBuilder(
          builder: (context, size, w, h) {
            captured = size;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(captured, LayoutSize.large);
  });
}

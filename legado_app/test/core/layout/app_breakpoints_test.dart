import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/layout/app_layout_size.dart';

void main() {
  group('layoutSizeFromWidth', () {
    test('compact: < 600', () {
      expect(layoutSizeFromWidth(0), LayoutSize.compact);
      expect(layoutSizeFromWidth(599), LayoutSize.compact);
    });
    test('medium: 600..839', () {
      expect(layoutSizeFromWidth(600), LayoutSize.medium);
      expect(layoutSizeFromWidth(839), LayoutSize.medium);
    });
    test('expanded: 840..1199', () {
      expect(layoutSizeFromWidth(840), LayoutSize.expanded);
      expect(layoutSizeFromWidth(1199), LayoutSize.expanded);
    });
    test('large: >= 1200', () {
      expect(layoutSizeFromWidth(1200), LayoutSize.large);
      expect(layoutSizeFromWidth(2000), LayoutSize.large);
    });
  });

  group('LayoutSizeX', () {
    test('形态与导航策略', () {
      expect(LayoutSize.compact.isMobileLike, isTrue);
      expect(LayoutSize.medium.isMobileLike, isTrue);
      expect(LayoutSize.expanded.isDesktopLike, isTrue);
      expect(LayoutSize.large.isDesktopLike, isTrue);
      expect(LayoutSize.compact.isDesktopLike, isFalse);

      expect(LayoutSize.compact.useBottomNav, isTrue);
      expect(LayoutSize.medium.useBottomNav, isFalse);
      expect(LayoutSize.medium.useNavigationRail, isTrue);
      expect(LayoutSize.expanded.useNavigationRail, isTrue);
      expect(LayoutSize.large.usePermanentDrawer, isTrue);
    });

    test('maxContentWidth', () {
      expect(LayoutSize.compact.maxContentWidth, double.infinity);
      expect(LayoutSize.medium.maxContentWidth, double.infinity);
      expect(LayoutSize.expanded.maxContentWidth, 1100);
      expect(LayoutSize.large.maxContentWidth, 1100);
    });
  });
}

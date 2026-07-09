import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/input/app_actions.dart';
import 'package:legado_app/core/input/app_shortcuts.dart';
import 'package:legado_app/core/input/shortcut_intents.dart';

void main() {
  group('shortcut intents', () {
    test('全部可构造', () {
      expect(const SaveIntent(), isA<AppIntent>());
      expect(const SearchIntent(), isA<AppIntent>());
      expect(const RefreshIntent(), isA<AppIntent>());
      expect(const SettingsIntent(), isA<AppIntent>());
      expect(const EscapeIntent(), isA<AppIntent>());
      expect(const PreviousPageIntent(), isA<AppIntent>());
      expect(const NextPageIntent(), isA<AppIntent>());
      expect(const PageUpIntent(), isA<AppIntent>());
      expect(const PageDownIntent(), isA<AppIntent>());
      expect(const GoTopIntent(), isA<AppIntent>());
      expect(const GoBottomIntent(), isA<AppIntent>());
    });
  });

  group('defaultShortcuts', () {
    test('包含关键快捷键', () {
      final map = defaultShortcuts();
      expect(map.values, contains(const SaveIntent()));
      expect(map.values, contains(const SearchIntent()));
      expect(map.values, contains(const EscapeIntent()));
      expect(map.values, contains(const NextPageIntent()));
      expect(map.length, greaterThanOrEqualTo(11));
    });
  });

  group('NoopAction', () {
    test('invoke 返回 null', () {
      final action = NoopAction();
      expect(action.invoke(const SaveIntent()), isNull);
    });
  });

  testWidgets('AppShortcuts 包装可渲染', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AppShortcuts(child: SizedBox(child: Text('x'))),
      ),
    );
    expect(find.text('x'), findsOneWidget);
  });
}

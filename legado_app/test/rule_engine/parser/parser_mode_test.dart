import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/rule_engine/parser/parser_mode.dart';

void main() {
  group('ParserMode', () {
    test('包含 6 种模式（对应 Kotlin Mode 枚举）', () {
      const List<ParserMode> expected = <ParserMode>[
        ParserMode.defaultMode,
        ParserMode.xpath,
        ParserMode.json,
        ParserMode.regex,
        ParserMode.js,
        ParserMode.webJs,
      ];
      expect(ParserMode.values, containsAll(expected));
      expect(ParserMode.values.length, 6);
    });

    test('name 属性可读', () {
      expect(ParserMode.defaultMode.name, 'defaultMode');
      expect(ParserMode.xpath.name, 'xpath');
      expect(ParserMode.json.name, 'json');
      expect(ParserMode.regex.name, 'regex');
      expect(ParserMode.js.name, 'js');
      expect(ParserMode.webJs.name, 'webJs');
    });

    test('4 种 parser 模式', () {
      const List<ParserMode> parserModes = <ParserMode>[
        ParserMode.defaultMode,
        ParserMode.xpath,
        ParserMode.json,
        ParserMode.regex,
      ];
      for (final ParserMode mode in parserModes) {
        expect(
          mode == ParserMode.js || mode == ParserMode.webJs,
          isFalse,
          reason: '$mode 应为 parser 模式而非 JS 模式',
        );
      }
    });
  });
}

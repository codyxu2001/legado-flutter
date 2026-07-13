import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/prefs/read_book_config.dart';

void main() {
  group('ReadBookConfig defaults', () {
    test('default textSize is 20', () {
      expect(ReadBookConfig.defaultConfig.textSize, 20);
    });

    test('default letterSpacing is 0.1', () {
      expect(ReadBookConfig.defaultConfig.letterSpacing, 0.1);
    });

    test('default lineSpacingExtra is 12', () {
      expect(ReadBookConfig.defaultConfig.lineSpacingExtra, 12);
    });

    test('default paragraphSpacing is 2', () {
      expect(ReadBookConfig.defaultConfig.paragraphSpacing, 2);
    });

    test('default textColor is #3E3D3B', () {
      expect(ReadBookConfig.defaultConfig.textColor, '#3E3D3B');
    });

    test('default textColorNight is #ADADAD', () {
      expect(ReadBookConfig.defaultConfig.textColorNight, '#ADADAD');
    });

    test('default bgStr is #EEEEEE', () {
      expect(ReadBookConfig.defaultConfig.bgStr, '#EEEEEE');
    });

    test('default bgStrNight is #000000', () {
      expect(ReadBookConfig.defaultConfig.bgStrNight, '#000000');
    });

    test('default shareLayout is false', () {
      expect(ReadBookConfig.defaultConfig.shareLayout, false);
    });

    test('default readBodyToLh is true', () {
      expect(ReadBookConfig.defaultConfig.readBodyToLh, true);
    });

    test('default textFullJustify is true', () {
      expect(ReadBookConfig.defaultConfig.textFullJustify, true);
    });

    test('does not contain TTS fields', () {
      // ReadBookConfig 不包含 ttsEngine / readSimulating / openCredits 等字段
      // 通过检查 toMap() keys 不含 TTS 字段
      final json = ReadBookConfig.defaultConfig.toJson();
      expect(json.containsKey('ttsEngine'), false);
      expect(json.containsKey('readSimulating'), false);
      expect(json.containsKey('openCredits'), false);
      expect(json.containsKey('closeCredits'), false);
      expect(json.containsKey('playMode'), false);
      expect(json.containsKey('playSpeed'), false);
    });
  });

  group('ReadBookConfig range validation', () {
    test('textSize clamped to [6, 96]', () {
      final tooSmall = ReadBookConfig.defaultConfig.copyWith(textSize: 1);
      expect(tooSmall.textSize, 6);
      final tooBig = ReadBookConfig.defaultConfig.copyWith(textSize: 200);
      expect(tooBig.textSize, 96);
    });

    test('letterSpacing clamped to [0.0, 2.0]', () {
      final tooSmall = ReadBookConfig.defaultConfig.copyWith(
        letterSpacing: -1.0,
      );
      expect(tooSmall.letterSpacing, 0.0);
      final tooBig = ReadBookConfig.defaultConfig.copyWith(letterSpacing: 5.0);
      expect(tooBig.letterSpacing, 2.0);
    });

    test('lineSpacingExtra clamped to [0, 64]', () {
      final tooSmall = ReadBookConfig.defaultConfig.copyWith(
        lineSpacingExtra: -5,
      );
      expect(tooSmall.lineSpacingExtra, 0);
      final tooBig = ReadBookConfig.defaultConfig.copyWith(
        lineSpacingExtra: 100,
      );
      expect(tooBig.lineSpacingExtra, 64);
    });

    test('paragraphSpacing clamped to [0, 64]', () {
      final tooBig = ReadBookConfig.defaultConfig.copyWith(
        paragraphSpacing: 100,
      );
      expect(tooBig.paragraphSpacing, 64);
    });

    test('bgAlpha clamped to [0, 100]', () {
      final tooBig = ReadBookConfig.defaultConfig.copyWith(bgAlpha: 200);
      expect(tooBig.bgAlpha, 100);
    });

    test('titleMode clamped to [0, 2]', () {
      final tooBig = ReadBookConfig.defaultConfig.copyWith(titleMode: 5);
      expect(tooBig.titleMode, 2);
    });
  });

  group('ReadBookConfig fromJson fallback', () {
    test('invalid textSize falls back to default', () {
      final config = ReadBookConfig.fromJson(const <String, Object?>{
        'textSize': 'not-an-int',
      });
      expect(config.textSize, 20);
    });

    test('invalid letterSpacing falls back to default', () {
      final config = ReadBookConfig.fromJson(const <String, Object?>{
        'letterSpacing': 'not-a-double',
      });
      expect(config.letterSpacing, 0.1);
    });

    test('null values use defaults', () {
      final config = ReadBookConfig.fromJson(const <String, Object?>{});
      expect(config.textSize, 20);
      expect(config.lineSpacingExtra, 12);
      expect(config.textColor, '#3E3D3B');
      expect(config.bgStr, '#EEEEEE');
    });

    test('out-of-range values are clamped', () {
      final config = ReadBookConfig.fromJson(const <String, Object?>{
        'textSize': 1000,
        'lineSpacingExtra': -10,
      });
      expect(config.textSize, 96);
      expect(config.lineSpacingExtra, 0);
    });
  });

  group('ReadBookConfig serialization', () {
    test('toJson / fromJson roundtrip', () {
      final original = ReadBookConfig.defaultConfig.copyWith(
        textSize: 24,
        lineSpacingExtra: 16,
        textColor: '#FF0000',
      );
      final json = original.toJson();
      final restored = ReadBookConfig.fromJson(json);
      expect(restored.textSize, 24);
      expect(restored.lineSpacingExtra, 16);
      expect(restored.textColor, '#FF0000');
    });

    test('copyWith preserves unmodified fields', () {
      final original = ReadBookConfig.defaultConfig.copyWith(textSize: 28);
      final modified = original.copyWith(lineSpacingExtra: 20);
      expect(modified.textSize, 28);
      expect(modified.lineSpacingExtra, 20);
    });
  });

  group('ReadBookConfig equality', () {
    test('same values are equal', () {
      final a = ReadBookConfig.defaultConfig.copyWith(textSize: 24);
      final b = ReadBookConfig.defaultConfig.copyWith(textSize: 24);
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('different values are not equal', () {
      final a = ReadBookConfig.defaultConfig.copyWith(textSize: 24);
      final b = ReadBookConfig.defaultConfig.copyWith(textSize: 28);
      expect(a, isNot(equals(b)));
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/prefs/prefer_keys.dart';

void main() {
  group('PreferKey', () {
    test('all keys have unique value strings', () {
      final values = PreferKey.all.map((k) => k.value).toList();
      final duplicates = <String>[];
      final seen = <String>{};
      for (final v in values) {
        if (seen.contains(v)) {
          duplicates.add(v);
        }
        seen.add(v);
      }
      expect(
        duplicates,
        isEmpty,
        reason: 'Duplicate PreferKey values: $duplicates',
      );
    });

    test('all keys have non-empty value', () {
      for (final key in PreferKey.all) {
        expect(
          key.value,
          isNotEmpty,
          reason: 'PreferKey with empty value: $key',
        );
      }
    });

    test('all keys have a scope', () {
      for (final key in PreferKey.all) {
        expect(key.scope, isNotNull);
      }
    });

    test('sensitive keys are limited to known set', () {
      final sensitive = PreferKey.all
          .where((k) => k.scope == PreferKeyScope.sensitive)
          .map((k) => k.value)
          .toSet();
      expect(sensitive, equals(<String>{'web_dav_password'}));
    });

    test('out-of-scope keys cover TTS / audio / video / manga / RSS', () {
      final outOfScope = PreferKey.all
          .where((k) => k.scope == PreferKeyScope.outOfScope)
          .map((k) => k.value)
          .toList();

      // TTS keys
      expect(
        outOfScope,
        containsAll(<String>[
          'appTtsEngine',
          'ttsFollowSys',
          'ttsSpeechRate',
          'ttsTimer',
          'readAloudByPage',
          'ignoreAudioFocus',
          'readAloudWakeLock',
          'readAloudByMediaButton',
          'pauseReadAloudWhilePhoneCalls',
          'streamReadAloudAudio',
          'contentReadAloudMod',
        ]),
      );

      // Manga keys
      expect(
        outOfScope,
        containsAll(<String>[
          'comicStyleSelect',
          'mangaPreDownloadNum',
          'mangaAutoPageSpeed',
          'mangaFooterConfig',
          'disableClickScroll',
          'enableMangaHorizontalScroll',
          'hideMangaTitle',
          'mangaColorFilter',
          'enableMangaEInk',
          'mangaEInkThreshold',
          'disableHorizontalPageSnap',
          'enableMangaGray',
          'showMangaUi',
          'disableMangaScale',
          'disableMangaPageAnim',
        ]),
      );

      // Video / audio
      expect(
        outOfScope,
        containsAll(<String>['videoSetting', 'audioPlayWakeLock']),
      );

      // RSS
      expect(outOfScope, contains('showRss'));
    });

    test('normal keys do not include TTS / manga / video / RSS keys', () {
      final normal = PreferKey.all
          .where((k) => k.scope == PreferKeyScope.normal)
          .map((k) => k.value)
          .toSet();

      expect(normal, isNot(contains('appTtsEngine')));
      expect(normal, isNot(contains('ttsSpeechRate')));
      expect(normal, isNot(contains('comicStyleSelect')));
      expect(normal, isNot(contains('videoSetting')));
      expect(normal, isNot(contains('showRss')));
      expect(normal, isNot(contains('mangaPreDownloadNum')));
    });

    test('key strings match Android PreferKey constants', () {
      // 抽样校验 key 字符串与 Android PreferKey.kt 一致。
      expect(PreferKey.themeMode.value, 'themeMode');
      expect(PreferKey.userAgent.value, 'userAgent');
      expect(PreferKey.bookshelfLayout.value, 'bookshelfLayout');
      expect(PreferKey.webDavUrl.value, 'web_dav_url');
      expect(PreferKey.webDavPassword.value, 'web_dav_password');
      expect(PreferKey.brightness.value, 'brightness');
      expect(PreferKey.nightBrightness.value, 'nightBrightness');
      expect(PreferKey.textFullJustify.value, 'textFullJustify');
      expect(PreferKey.readBodyToLh.value, 'readBodyToLh');
      expect(PreferKey.readStyleSelect.value, 'readStyleSelect');
      expect(PreferKey.systemTypefaces.value, 'system_typefaces');
      expect(PreferKey.autoReadSpeed.value, 'autoReadSpeed');
    });

    test('default values match Android AppConfig defaults', () {
      expect(PreferKey.themeMode.defaultValue, '0');
      expect(PreferKey.bookshelfMargin.defaultValue, 12);
      expect(PreferKey.threadCount.defaultValue, 32);
      expect(PreferKey.brightness.defaultValue, 100);
      expect(PreferKey.nightBrightness.defaultValue, 100);
      expect(PreferKey.textFullJustify.defaultValue, true);
      expect(PreferKey.readBodyToLh.defaultValue, true);
      expect(PreferKey.exportCharset.defaultValue, 'UTF-8');
      expect(PreferKey.preDownloadNum.defaultValue, 2);
      expect(PreferKey.autoReadSpeed.defaultValue, 10);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/rule_engine/analyze_url.dart';
import 'package:legado_app/rule_engine/legacy_charset.dart';

void main() {
  test('legacy response charsets decode exact byte fixtures', () {
    expect(decodeLegacyCharset(utf8Bytes, 'UTF-8'), '中文');
    expect(decodeLegacyCharset([99, 97, 102, 233], 'ISO-8859-1'), 'café');
    expect(decodeLegacyCharset([214, 208, 206, 196], 'GBK'), '中文');
    expect(decodeLegacyCharset([149, 50, 130, 54], 'GB18030'), '𠀀');
    expect(decodeLegacyCharset([164, 164, 164, 229], 'Big5'), '中文');
    expect(() => decodeLegacyCharset([65], 'x-unknown'), throwsFormatException);
  });

  test('charset detection uses fixed external byte fixtures', () {
    expect(detectLegacyCharset(utf8Bytes), 'utf-8');
    expect(detectLegacyCharset([214, 208, 206, 196]), 'gbk');
    expect(detectLegacyCharset([149, 50, 130, 54]), 'gb18030');
    expect(detectLegacyCharset([164, 164, 164, 229]), 'big5');
    expect(
      detectLegacyCharset('<meta charset=big5>'.codeUnits + [164, 164]),
      'big5',
    );
  });

  test('malformed input uses the Unicode replacement character', () {
    expect(decodeLegacyCharset([0xE4, 0xB8], 'utf-8'), '�');
    expect(decodeLegacyCharset([0x81], 'gbk'), '�');
    expect(decodeLegacyCharset([0x81, 0x30, 0x81], 'gb18030'), '�0�');
    expect(decodeLegacyCharset([0x81], 'big5'), '�');
  });

  test('legacy request charsets percent-encode with exact bytes', () {
    expect(
      AnalyzeUrl('http://example.test/?q=中文,{"charset":"gbk"}').parse().url,
      'http://example.test/?q=%D6%D0%CE%C4',
    );
    expect(
      AnalyzeUrl('http://example.test/?q=𠀀,{"charset":"gb18030"}').parse().url,
      'http://example.test/?q=%95%32%82%36',
    );
    expect(
      AnalyzeUrl(
        'http://example.test/,{"method":"POST","body":"q=中文",'
        '"charset":"big5"}',
      ).parse().encodedForm,
      'q=%A4%A4%A4%E5',
    );
  });
}

const utf8Bytes = <int>[228, 184, 173, 230, 150, 135];

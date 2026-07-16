import 'dart:convert';

import 'package:enough_convert/enough_convert.dart';

String normalizeLegacyCharset(String? value) {
  final normalized = (value ?? '').trim().toLowerCase().replaceAll('_', '-');
  return switch (normalized) {
    '' || 'utf8' || 'utf-8' => 'utf-8',
    'latin1' || 'latin-1' || 'iso8859-1' || 'iso-8859-1' => 'iso-8859-1',
    'gb2312' || 'gb-2312' || 'gbk' || 'cp936' => 'gbk',
    'gb18030' || 'gb-18030' => 'gb18030',
    'big5' || 'big-5' || 'cp950' => 'big5',
    _ => throw FormatException('Unsupported charset: $value'),
  };
}

String decodeLegacyCharset(List<int> bytes, String? charset) {
  return switch (normalizeLegacyCharset(charset)) {
    'utf-8' => utf8.decode(bytes, allowMalformed: true),
    'iso-8859-1' => latin1.decode(bytes),
    'gbk' => const GbkDecoder(allowInvalid: true).convert(bytes),
    'gb18030' => _decodeGb18030(bytes),
    'big5' => const Big5Decoder(allowInvalid: true).convert(bytes),
    _ => throw StateError('unreachable charset'),
  };
}

/// Detects the response charset when neither AnalyzeUrl nor Content-Type
/// specifies one. Android uses ICU CharsetDetector after checking HTML meta.
/// This pure-Dart equivalent is limited to the E5-supported charset set.
String detectLegacyCharset(List<int> bytes) {
  if (bytes.length >= 3 &&
      bytes[0] == 0xEF &&
      bytes[1] == 0xBB &&
      bytes[2] == 0xBF) {
    return 'utf-8';
  }
  final asciiView = latin1.decode(bytes, allowInvalid: true);
  final meta = RegExp(
    r'''<meta[^>]+(?:charset\s*=\s*["']?\s*([^\s"'/>;]+)|content\s*=\s*["'][^"']*charset\s*=\s*([^\s"'/>;]+))''',
    caseSensitive: false,
  ).firstMatch(asciiView);
  final declared = meta?.group(1) ?? meta?.group(2);
  if (declared != null) {
    try {
      return normalizeLegacyCharset(declared);
    } on FormatException {
      // Match Android: an unusable meta declaration falls through to ICU.
    }
  }
  try {
    utf8.decode(bytes);
    return 'utf-8';
  } on FormatException {
    // Continue with the legacy East Asian candidates.
  }
  if (_containsGb18030FourByteSequence(bytes)) return 'gb18030';
  final candidates = <String, String>{
    'gbk': const GbkDecoder(allowInvalid: true).convert(bytes),
    'big5': const Big5Decoder(allowInvalid: true).convert(bytes),
  };
  return candidates.entries.reduce((best, candidate) {
    final bestScore = _decodedTextScore(best.value);
    final candidateScore = _decodedTextScore(candidate.value);
    return candidateScore > bestScore ? candidate : best;
  }).key;
}

bool _containsGb18030FourByteSequence(List<int> bytes) {
  for (var index = 0; index + 3 < bytes.length; index++) {
    if (bytes[index] >= 0x81 &&
        bytes[index] <= 0xFE &&
        bytes[index + 1] >= 0x30 &&
        bytes[index + 1] <= 0x39 &&
        bytes[index + 2] >= 0x81 &&
        bytes[index + 2] <= 0xFE &&
        bytes[index + 3] >= 0x30 &&
        bytes[index + 3] <= 0x39) {
      return true;
    }
  }
  return false;
}

int _decodedTextScore(String value) {
  const frequentHan =
      '的一是不了人我在有他这为之大来以个中上们到说国和地也子时道出而要于就下得可你年生自会那后能对着事其里所去行过家十用发天如然作方成者多日都三小军二无同么经法当起与好看学进种将还分此心前面又定见只主没公从知全工己使情明性长现最间新加话几保开但重被文網頁章書源資料請求繁體網路與為個來會說時後裡這';
  var score = 0;
  for (final rune in value.runes) {
    if (rune == 0xFFFD) {
      score -= 100;
    } else if (rune < 0x20 && rune != 0x09 && rune != 0x0A && rune != 0x0D) {
      score -= 20;
    } else if (rune >= 0x4E00 && rune <= 0x9FFF) {
      score += 2;
      if (frequentHan.contains(String.fromCharCode(rune))) score += 4;
    } else if ((rune >= 0x3040 && rune <= 0x30FF) ||
        (rune >= 0xAC00 && rune <= 0xD7AF)) {
      score -= 3;
    }
  }
  return score;
}

List<int> encodeLegacyCharset(String value, String? charset) {
  return switch (normalizeLegacyCharset(charset)) {
    'utf-8' => utf8.encode(value),
    'iso-8859-1' => latin1.encode(value),
    'gbk' => gbk.encode(value),
    'gb18030' => _encodeGb18030(value),
    'big5' => big5.encode(value),
    _ => throw StateError('unreachable charset'),
  };
}

String _decodeGb18030(List<int> bytes) {
  final output = StringBuffer();
  var index = 0;
  while (index < bytes.length) {
    final first = bytes[index];
    if (first < 0x80) {
      output.writeCharCode(first);
      index++;
      continue;
    }
    if (first < 0x81 || first > 0xFE || index + 1 >= bytes.length) {
      output.writeCharCode(0xFFFD);
      index++;
      continue;
    }
    final second = bytes[index + 1];
    if (second >= 0x30 && second <= 0x39) {
      if (index + 3 >= bytes.length) {
        output.writeCharCode(0xFFFD);
        index++;
        continue;
      }
      final third = bytes[index + 2];
      final fourth = bytes[index + 3];
      if (third < 0x81 || third > 0xFE || fourth < 0x30 || fourth > 0x39) {
        output.writeCharCode(0xFFFD);
        index++;
        continue;
      }
      final pointer =
          (((first - 0x81) * 10 + second - 0x30) * 126 + third - 0x81) * 10 +
          fourth -
          0x30;
      try {
        output.writeCharCode(_pointerToRune(pointer));
        index += 4;
      } on FormatException {
        output.writeCharCode(0xFFFD);
        index++;
      }
      continue;
    }
    output.write(
      const GbkDecoder(
        allowInvalid: true,
      ).convert(bytes.sublist(index, index + 2)),
    );
    index += 2;
  }
  return output.toString();
}

List<int> _encodeGb18030(String value) {
  final output = <int>[];
  for (final rune in value.runes) {
    if (rune < 0x80) {
      output.add(rune);
      continue;
    }
    final text = String.fromCharCode(rune);
    final encodedGbk = gbk.encode(text);
    var isGbk = false;
    try {
      isGbk = gbk.decode(encodedGbk) == text;
    } on FormatException {
      isGbk = false;
    }
    if (isGbk) {
      output.addAll(encodedGbk);
      continue;
    }
    final pointer = _runeToPointer(rune);
    output
      ..add(pointer ~/ 12600 + 0x81)
      ..add(pointer ~/ 1260 % 10 + 0x30)
      ..add(pointer ~/ 10 % 126 + 0x81)
      ..add(pointer % 10 + 0x30);
  }
  return output;
}

int _pointerToRune(int pointer) {
  var low = 0;
  var high = _gb18030Ranges.length - 1;
  while (low <= high) {
    final middle = (low + high) >> 1;
    final range = _gb18030Ranges[middle];
    if (pointer < range.pointerStart) {
      high = middle - 1;
    } else if (pointer > range.pointerEnd) {
      low = middle + 1;
    } else {
      return range.runeStart + pointer - range.pointerStart;
    }
  }
  throw FormatException('Unmapped GB18030 pointer: $pointer');
}

int _runeToPointer(int rune) {
  for (final range in _gb18030Ranges) {
    if (rune >= range.runeStart && rune <= range.runeEnd) {
      return range.pointerStart + rune - range.runeStart;
    }
  }
  throw FormatException(
    'Character U+${rune.toRadixString(16).toUpperCase()} is not GB18030',
  );
}

final class _GbRange {
  const _GbRange(
    this.pointerStart,
    this.runeStart,
    this.pointerEnd,
    this.runeEnd,
  );

  final int pointerStart;
  final int runeStart;
  final int pointerEnd;
  final int runeEnd;
}

const _gb18030Ranges = <_GbRange>[
  _GbRange(0, 128, 35, 163),
  _GbRange(36, 165, 37, 166),
  _GbRange(38, 169, 44, 175),
  _GbRange(45, 178, 49, 182),
  _GbRange(50, 184, 80, 214),
  _GbRange(81, 216, 88, 223),
  _GbRange(89, 226, 94, 231),
  _GbRange(95, 235, 95, 235),
  _GbRange(96, 238, 99, 241),
  _GbRange(100, 244, 102, 246),
  _GbRange(103, 248, 103, 248),
  _GbRange(104, 251, 104, 251),
  _GbRange(105, 253, 108, 256),
  _GbRange(109, 258, 125, 274),
  _GbRange(126, 276, 132, 282),
  _GbRange(133, 284, 147, 298),
  _GbRange(148, 300, 171, 323),
  _GbRange(172, 325, 174, 327),
  _GbRange(175, 329, 178, 332),
  _GbRange(179, 334, 207, 362),
  _GbRange(208, 364, 305, 461),
  _GbRange(306, 463, 306, 463),
  _GbRange(307, 465, 307, 465),
  _GbRange(308, 467, 308, 467),
  _GbRange(309, 469, 309, 469),
  _GbRange(310, 471, 310, 471),
  _GbRange(311, 473, 311, 473),
  _GbRange(312, 475, 312, 475),
  _GbRange(313, 477, 340, 504),
  _GbRange(341, 506, 427, 592),
  _GbRange(428, 594, 442, 608),
  _GbRange(443, 610, 543, 710),
  _GbRange(544, 712, 544, 712),
  _GbRange(545, 716, 557, 728),
  _GbRange(558, 730, 740, 912),
  _GbRange(741, 930, 741, 930),
  _GbRange(742, 938, 748, 944),
  _GbRange(749, 962, 749, 962),
  _GbRange(750, 970, 804, 1024),
  _GbRange(805, 1026, 818, 1039),
  _GbRange(819, 1104, 819, 1104),
  _GbRange(820, 1106, 7921, 8207),
  _GbRange(7922, 8209, 7923, 8210),
  _GbRange(7924, 8215, 7924, 8215),
  _GbRange(7925, 8218, 7926, 8219),
  _GbRange(7927, 8222, 7933, 8228),
  _GbRange(7934, 8231, 7942, 8239),
  _GbRange(7943, 8241, 7943, 8241),
  _GbRange(7944, 8244, 7944, 8244),
  _GbRange(7945, 8246, 7949, 8250),
  _GbRange(7950, 8252, 8061, 8363),
  _GbRange(8062, 8365, 8147, 8450),
  _GbRange(8148, 8452, 8148, 8452),
  _GbRange(8149, 8454, 8151, 8456),
  _GbRange(8152, 8458, 8163, 8469),
  _GbRange(8164, 8471, 8173, 8480),
  _GbRange(8174, 8482, 8235, 8543),
  _GbRange(8236, 8556, 8239, 8559),
  _GbRange(8240, 8570, 8261, 8591),
  _GbRange(8262, 8596, 8263, 8597),
  _GbRange(8264, 8602, 8373, 8711),
  _GbRange(8374, 8713, 8379, 8718),
  _GbRange(8380, 8720, 8380, 8720),
  _GbRange(8381, 8722, 8383, 8724),
  _GbRange(8384, 8726, 8387, 8729),
  _GbRange(8388, 8731, 8389, 8732),
  _GbRange(8390, 8737, 8391, 8738),
  _GbRange(8392, 8740, 8392, 8740),
  _GbRange(8393, 8742, 8393, 8742),
  _GbRange(8394, 8748, 8395, 8749),
  _GbRange(8396, 8751, 8400, 8755),
  _GbRange(8401, 8760, 8405, 8764),
  _GbRange(8406, 8766, 8415, 8775),
  _GbRange(8416, 8777, 8418, 8779),
  _GbRange(8419, 8781, 8423, 8785),
  _GbRange(8424, 8787, 8436, 8799),
  _GbRange(8437, 8802, 8438, 8803),
  _GbRange(8439, 8808, 8444, 8813),
  _GbRange(8445, 8816, 8481, 8852),
  _GbRange(8482, 8854, 8484, 8856),
  _GbRange(8485, 8858, 8495, 8868),
  _GbRange(8496, 8870, 8520, 8894),
  _GbRange(8521, 8896, 8602, 8977),
  _GbRange(8603, 8979, 8935, 9311),
  _GbRange(8936, 9322, 8945, 9331),
  _GbRange(8946, 9372, 9045, 9471),
  _GbRange(9046, 9548, 9049, 9551),
  _GbRange(9050, 9588, 9062, 9600),
  _GbRange(9063, 9616, 9065, 9618),
  _GbRange(9066, 9622, 9075, 9631),
  _GbRange(9076, 9634, 9091, 9649),
  _GbRange(9092, 9652, 9099, 9659),
  _GbRange(9100, 9662, 9107, 9669),
  _GbRange(9108, 9672, 9110, 9674),
  _GbRange(9111, 9676, 9112, 9677),
  _GbRange(9113, 9680, 9130, 9697),
  _GbRange(9131, 9702, 9161, 9732),
  _GbRange(9162, 9735, 9163, 9736),
  _GbRange(9164, 9738, 9217, 9791),
  _GbRange(9218, 9793, 9218, 9793),
  _GbRange(9219, 9795, 11328, 11904),
  _GbRange(11329, 11906, 11330, 11907),
  _GbRange(11331, 11909, 11333, 11911),
  _GbRange(11334, 11913, 11335, 11914),
  _GbRange(11336, 11917, 11345, 11926),
  _GbRange(11346, 11928, 11360, 11942),
  _GbRange(11361, 11944, 11362, 11945),
  _GbRange(11363, 11947, 11365, 11949),
  _GbRange(11366, 11951, 11369, 11954),
  _GbRange(11370, 11956, 11371, 11957),
  _GbRange(11372, 11960, 11374, 11962),
  _GbRange(11375, 11964, 11388, 11977),
  _GbRange(11389, 11979, 11681, 12271),
  _GbRange(11682, 12284, 11685, 12287),
  _GbRange(11686, 12292, 11686, 12292),
  _GbRange(11687, 12312, 11691, 12316),
  _GbRange(11692, 12319, 11693, 12320),
  _GbRange(11694, 12330, 11713, 12349),
  _GbRange(11714, 12351, 11715, 12352),
  _GbRange(11716, 12436, 11722, 12442),
  _GbRange(11723, 12447, 11724, 12448),
  _GbRange(11725, 12535, 11729, 12539),
  _GbRange(11730, 12543, 11735, 12548),
  _GbRange(11736, 12586, 11981, 12831),
  _GbRange(11982, 12842, 11988, 12848),
  _GbRange(11989, 12850, 12101, 12962),
  _GbRange(12102, 12964, 12335, 13197),
  _GbRange(12336, 13200, 12347, 13211),
  _GbRange(12348, 13215, 12349, 13216),
  _GbRange(12350, 13218, 12383, 13251),
  _GbRange(12384, 13253, 12392, 13261),
  _GbRange(12393, 13263, 12394, 13264),
  _GbRange(12395, 13267, 12396, 13268),
  _GbRange(12397, 13270, 12509, 13382),
  _GbRange(12510, 13384, 12552, 13426),
  _GbRange(12553, 13428, 12850, 13725),
  _GbRange(12851, 13727, 12961, 13837),
  _GbRange(12962, 13839, 12972, 13849),
  _GbRange(12973, 13851, 13737, 14615),
  _GbRange(13738, 14617, 13822, 14701),
  _GbRange(13823, 14703, 13918, 14798),
  _GbRange(13919, 14801, 13932, 14814),
  _GbRange(13933, 14816, 14079, 14962),
  _GbRange(14080, 14964, 14297, 15181),
  _GbRange(14298, 15183, 14584, 15469),
  _GbRange(14585, 15471, 14697, 15583),
  _GbRange(14698, 15585, 15582, 16469),
  _GbRange(15583, 16471, 15846, 16734),
  _GbRange(15847, 16736, 16317, 17206),
  _GbRange(16318, 17208, 16433, 17323),
  _GbRange(16434, 17325, 16437, 17328),
  _GbRange(16438, 17330, 16480, 17372),
  _GbRange(16481, 17374, 16728, 17621),
  _GbRange(16729, 17623, 17101, 17995),
  _GbRange(17102, 17997, 17121, 18016),
  _GbRange(17122, 18018, 17314, 18210),
  _GbRange(17315, 18212, 17319, 18216),
  _GbRange(17320, 18218, 17401, 18299),
  _GbRange(17402, 18301, 17417, 18316),
  _GbRange(17418, 18318, 17858, 18758),
  _GbRange(17859, 18760, 17908, 18809),
  _GbRange(17909, 18811, 17910, 18812),
  _GbRange(17911, 18814, 17914, 18817),
  _GbRange(17915, 18820, 17915, 18820),
  _GbRange(17916, 18823, 17935, 18842),
  _GbRange(17936, 18844, 17938, 18846),
  _GbRange(17939, 18848, 17960, 18869),
  _GbRange(17961, 18872, 18663, 19574),
  _GbRange(18664, 19576, 18702, 19614),
  _GbRange(18703, 19620, 18813, 19730),
  _GbRange(18814, 19738, 18961, 19885),
  _GbRange(18962, 19887, 19042, 19967),
  _GbRange(19043, 40870, 33468, 55295),
  _GbRange(33469, 59244, 33469, 59244),
  _GbRange(33470, 59336, 33470, 59336),
  _GbRange(33471, 59367, 33483, 59379),
  _GbRange(33484, 59413, 33484, 59413),
  _GbRange(33485, 59417, 33489, 59421),
  _GbRange(33490, 59423, 33496, 59429),
  _GbRange(33497, 59431, 33500, 59434),
  _GbRange(33501, 59437, 33504, 59440),
  _GbRange(33505, 59443, 33512, 59450),
  _GbRange(33513, 59452, 33519, 59458),
  _GbRange(33520, 59460, 33535, 59475),
  _GbRange(33536, 59478, 33549, 59491),
  _GbRange(33550, 59493, 37844, 63787),
  _GbRange(37845, 63789, 37920, 63864),
  _GbRange(37921, 63866, 37947, 63892),
  _GbRange(37948, 63894, 38028, 63974),
  _GbRange(38029, 63976, 38037, 63984),
  _GbRange(38038, 63986, 38063, 64011),
  _GbRange(38064, 64016, 38064, 64016),
  _GbRange(38065, 64018, 38065, 64018),
  _GbRange(38066, 64021, 38068, 64023),
  _GbRange(38069, 64025, 38074, 64030),
  _GbRange(38075, 64034, 38075, 64034),
  _GbRange(38076, 64037, 38077, 64038),
  _GbRange(38078, 64042, 39107, 65071),
  _GbRange(39108, 65074, 39108, 65074),
  _GbRange(39109, 65093, 39112, 65096),
  _GbRange(39113, 65107, 39113, 65107),
  _GbRange(39114, 65112, 39114, 65112),
  _GbRange(39115, 65127, 39115, 65127),
  _GbRange(39116, 65132, 39264, 65280),
  _GbRange(39265, 65375, 39393, 65503),
  _GbRange(39394, 65510, 39419, 65535),
  _GbRange(189000, 65536, 1237575, 1114111),
];

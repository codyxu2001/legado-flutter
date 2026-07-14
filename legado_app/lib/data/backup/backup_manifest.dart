/// Strict, versioned manifest for C11 backup archives.
library;

import 'dart:convert';

const int backupFormatVersion = 1;
const Set<String> backupManifestFields = <String>{
  'formatVersion',
  'schemaVersion',
  'createdAt',
  'files',
  'platform',
  'appVersion',
};
const Set<String> backupFileEntryFields = <String>{'size', 'sha256'};

class BackupFileEntry {
  const BackupFileEntry({required this.size, required this.sha256});

  final int size;
  final String sha256;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'size': size,
    'sha256': sha256,
  };

  factory BackupFileEntry.fromJson(Map<String, dynamic> json) {
    if (json.length != backupFileEntryFields.length ||
        json.keys.toSet().difference(backupFileEntryFields).isNotEmpty ||
        json['size'] is! int ||
        (json['size'] as int) < 0 ||
        json['sha256'] is! String ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(json['sha256'] as String)) {
      throw const FormatException('Invalid manifest file entry');
    }
    return BackupFileEntry(
      size: json['size'] as int,
      sha256: json['sha256'] as String,
    );
  }
}

class BackupManifest {
  const BackupManifest({
    required this.formatVersion,
    required this.schemaVersion,
    required this.createdAt,
    required this.files,
    this.platform,
    this.appVersion,
  });

  final int formatVersion;
  final int schemaVersion;
  final String createdAt;
  final Map<String, BackupFileEntry> files;
  final String? platform;
  final String? appVersion;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'formatVersion': formatVersion,
    'schemaVersion': schemaVersion,
    'createdAt': createdAt,
    'files': <String, dynamic>{
      for (final entry in files.entries) entry.key: entry.value.toJson(),
    },
    if (platform != null) 'platform': platform,
    if (appVersion != null) 'appVersion': appVersion,
  };

  factory BackupManifest.fromJson(Map<String, dynamic> json) {
    if (json.keys.toSet().difference(backupManifestFields).isNotEmpty ||
        json['formatVersion'] is! int ||
        json['schemaVersion'] is! int ||
        json['createdAt'] is! String ||
        json['files'] is! Map<String, dynamic> ||
        (json.containsKey('platform') && json['platform'] is! String) ||
        (json.containsKey('appVersion') && json['appVersion'] is! String)) {
      throw const FormatException('Invalid backup manifest');
    }
    final createdAt = DateTime.tryParse(json['createdAt'] as String);
    if (createdAt == null || !createdAt.isUtc) {
      throw const FormatException('createdAt must be UTC ISO-8601');
    }
    final filesJson = json['files'] as Map<String, dynamic>;
    return BackupManifest(
      formatVersion: json['formatVersion'] as int,
      schemaVersion: json['schemaVersion'] as int,
      createdAt: json['createdAt'] as String,
      files: <String, BackupFileEntry>{
        for (final entry in filesJson.entries)
          entry.key: BackupFileEntry.fromJson(
            _requireStringMap(entry.value, 'files.${entry.key}'),
          ),
      },
      platform: json['platform'] as String?,
      appVersion: json['appVersion'] as String?,
    );
  }

  String encode() => jsonEncode(toJson());

  static BackupManifest decode(String source) {
    _JsonDuplicateKeyValidator(source).validate();
    final value = jsonDecode(source);
    return BackupManifest.fromJson(_requireStringMap(value, 'manifest'));
  }
}

Map<String, dynamic> _requireStringMap(Object? value, String field) {
  if (value is! Map) throw FormatException('$field must be an object');
  final result = <String, dynamic>{};
  for (final entry in value.entries) {
    if (entry.key is! String) {
      throw FormatException('$field contains a non-string key');
    }
    result[entry.key as String] = entry.value;
  }
  return result;
}

class _JsonDuplicateKeyValidator {
  _JsonDuplicateKeyValidator(this.source);

  final String source;
  var _index = 0;

  void validate() {
    _skipWhitespace();
    _parseValue();
    _skipWhitespace();
    if (_index != source.length) throw const FormatException('Trailing JSON');
  }

  void _parseValue() {
    _skipWhitespace();
    if (_index >= source.length) throw const FormatException('Unexpected end');
    switch (source.codeUnitAt(_index)) {
      case 0x7b:
        _parseObject();
      case 0x5b:
        _parseArray();
      case 0x22:
        _parseString();
      default:
        _parsePrimitive();
    }
  }

  void _parseObject() {
    _index++;
    final keys = <String>{};
    _skipWhitespace();
    if (_consume(0x7d)) return;
    while (true) {
      _skipWhitespace();
      final key = _parseString();
      if (!keys.add(key)) throw FormatException('Duplicate JSON key: $key');
      _skipWhitespace();
      if (!_consume(0x3a)) throw const FormatException('Expected colon');
      _parseValue();
      _skipWhitespace();
      if (_consume(0x7d)) return;
      if (!_consume(0x2c)) throw const FormatException('Expected comma');
    }
  }

  void _parseArray() {
    _index++;
    _skipWhitespace();
    if (_consume(0x5d)) return;
    while (true) {
      _parseValue();
      _skipWhitespace();
      if (_consume(0x5d)) return;
      if (!_consume(0x2c)) throw const FormatException('Expected comma');
    }
  }

  String _parseString() {
    if (!_consume(0x22)) throw const FormatException('Expected string');
    final start = _index - 1;
    var escaped = false;
    while (_index < source.length) {
      final code = source.codeUnitAt(_index++);
      if (escaped) {
        escaped = false;
      } else if (code == 0x5c) {
        escaped = true;
      } else if (code == 0x22) {
        return jsonDecode(source.substring(start, _index)) as String;
      }
    }
    throw const FormatException('Unterminated string');
  }

  void _parsePrimitive() {
    final start = _index;
    while (_index < source.length &&
        !const <int>{
          0x2c,
          0x5d,
          0x7d,
          0x20,
          0x09,
          0x0a,
          0x0d,
        }.contains(source.codeUnitAt(_index))) {
      _index++;
    }
    if (_index == start) throw const FormatException('Invalid JSON value');
    jsonDecode(source.substring(start, _index));
  }

  bool _consume(int code) {
    if (_index < source.length && source.codeUnitAt(_index) == code) {
      _index++;
      return true;
    }
    return false;
  }

  void _skipWhitespace() {
    while (_index < source.length &&
        const <int>{
          0x20,
          0x09,
          0x0a,
          0x0d,
        }.contains(source.codeUnitAt(_index))) {
      _index++;
    }
  }
}

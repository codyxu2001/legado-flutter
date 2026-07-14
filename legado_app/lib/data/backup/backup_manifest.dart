/// 备份 manifest（C11）。
///
/// 记录备份的元数据，用于恢复前的校验。
/// 包含：
/// - formatVersion：备份格式版本（当前为 1）
/// - schemaVersion：Flutter drift 数据库 schemaVersion（当前为 3）
/// - createdAt：备份创建时间
/// - files：备份文件清单（路径 → 大小 + SHA256）
/// - platform：创建备份的平台
/// - appVersion：创建备份的应用版本
library;

import 'dart:convert';

/// 当前备份格式版本。
const int backupFormatVersion = 1;

/// manifest 中记录的单个文件信息。
class BackupFileEntry {
  const BackupFileEntry({required this.size, required this.sha256});

  /// 文件大小（字节）。
  final int size;

  /// 文件 SHA256 校验和。
  final String sha256;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'size': size,
    'sha256': sha256,
  };

  factory BackupFileEntry.fromJson(Map<String, dynamic> json) {
    return BackupFileEntry(
      size: json['size'] as int,
      sha256: json['sha256'] as String,
    );
  }
}

/// 备份 manifest。
class BackupManifest {
  const BackupManifest({
    required this.formatVersion,
    required this.schemaVersion,
    required this.createdAt,
    required this.files,
    this.platform,
    this.appVersion,
  });

  /// 备份格式版本。
  final int formatVersion;

  /// Flutter drift 数据库 schemaVersion。
  final int schemaVersion;

  /// 备份创建时间（UTC ISO 8601）。
  final String createdAt;

  /// 备份文件清单（路径 → 文件信息）。
  final Map<String, BackupFileEntry> files;

  /// 创建备份的平台。
  final String? platform;

  /// 创建备份的应用版本。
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
    final filesJson = json['files'] as Map<String, dynamic>;
    return BackupManifest(
      formatVersion: json['formatVersion'] as int,
      schemaVersion: json['schemaVersion'] as int,
      createdAt: json['createdAt'] as String,
      files: <String, BackupFileEntry>{
        for (final entry in filesJson.entries)
          entry.key: BackupFileEntry.fromJson(
            entry.value as Map<String, dynamic>,
          ),
      },
      platform: json['platform'] as String?,
      appVersion: json['appVersion'] as String?,
    );
  }

  String encode() => jsonEncode(toJson());

  static BackupManifest decode(String json) {
    return BackupManifest.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }
}

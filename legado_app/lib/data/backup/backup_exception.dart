/// 备份恢复异常类型（C11）。
///
/// 所有备份/恢复过程中的错误使用本异常或其子类。
/// 不混用 SettingsException / DriftWrappedException。
class BackupException implements Exception {
  const BackupException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() {
    if (cause != null) {
      return 'BackupException: $message (cause: $cause)';
    }
    return 'BackupException: $message';
  }
}

/// 备份生成失败。
class BackupFailedException extends BackupException {
  const BackupFailedException(super.message, {super.cause});
}

/// 恢复失败。
class RestoreFailedException extends BackupException {
  const RestoreFailedException(super.message, {super.cause});
}

/// manifest 校验失败。
class BackupManifestException extends BackupException {
  const BackupManifestException(super.message, {super.cause});
}

/// 备份格式版本不支持。
class BackupVersionNotSupportedException extends BackupException {
  const BackupVersionNotSupportedException(this.actual, this.supported)
    : super(
        'Backup format version $actual is not supported '
        '(supported: $supported)',
      );

  final int actual;
  final int supported;
}

/// 数据库 schema 版本不匹配。
class BackupSchemaVersionMismatchException extends BackupException {
  const BackupSchemaVersionMismatchException(this.actual, this.expected)
    : super(
        'Database schemaVersion mismatch: '
        'backup=$actual, current=$expected',
      );

  final int actual;
  final int expected;
}

/// 必需文件缺失。
class BackupFileMissingException extends BackupException {
  const BackupFileMissingException(String path)
    : super('Required backup file is missing: $path');
}

/// 文件完整性校验失败。
class BackupFileCorruptedException extends BackupException {
  const BackupFileCorruptedException(String path, {Object? cause})
    : super('Backup file is corrupted (SHA256 mismatch): $path', cause: cause);
}

/// Untrusted ZIP archive violates structural or size constraints.
class BackupArchiveException extends BackupException {
  const BackupArchiveException(super.message, {super.cause});
}

/// Atomic backup replacement failed and may require rollback recovery.
class BackupAtomicReplaceException extends BackupException {
  const BackupAtomicReplaceException(
    super.message, {
    super.cause,
    required this.rollbackCause,
  });

  final Object rollbackCause;
}

/// Settings compensation rollback failed after restore failure.
class RestoreRollbackException extends RestoreFailedException {
  const RestoreRollbackException({
    required Object cause,
    required this.rollbackCause,
  }) : super('Restore failed and settings rollback failed', cause: cause);

  final Object rollbackCause;

  @override
  String toString() => '${super.toString()} (rollbackCause: $rollbackCause)';
}

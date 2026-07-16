/// 备份/恢复结果（C11）。
///
/// 记录备份/恢复操作的结果，包括成功/失败状态、处理的文件数量等。
class BackupResult {
  const BackupResult({
    required this.success,
    this.backupPath,
    this.fileCount = 0,
    this.duration = Duration.zero,
    this.error,
    this.details = const <String>[],
  });

  /// 是否成功。
  final bool success;

  /// 备份文件路径（备份成功时）。
  final String? backupPath;

  /// 处理的文件数量。
  final int fileCount;

  /// 操作耗时。
  final Duration duration;

  /// 错误信息（失败时）。
  final String? error;

  /// 详细信息（每个文件的处理状态）。
  final List<String> details;

  @override
  String toString() {
    if (success) {
      return 'BackupResult(success, $fileCount files, ${duration.inMilliseconds}ms, '
          'path=$backupPath)';
    }
    return 'BackupResult(failed: $error)';
  }
}

/// 恢复结果。
class RestoreResult {
  const RestoreResult({
    required this.success,
    this.databaseRowsRestored = 0,
    this.settingsRestored = 0,
    this.duration = Duration.zero,
    this.error,
    this.warnings = const <String>[],
  });

  /// 是否成功。
  final bool success;

  /// 恢复的数据库行数。
  final int databaseRowsRestored;

  /// 恢复的设置项数量。
  final int settingsRestored;

  /// 操作耗时。
  final Duration duration;

  /// 错误信息（失败时）。
  final String? error;

  /// 警告信息（非致命问题）。
  final List<String> warnings;

  @override
  String toString() {
    if (success) {
      return 'RestoreResult(success, $databaseRowsRestored rows, '
          '$settingsRestored settings, ${duration.inMilliseconds}ms, '
          '${warnings.length} warnings)';
    }
    return 'RestoreResult(failed: $error)';
  }
}

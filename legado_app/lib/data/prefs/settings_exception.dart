/// 设置层异常。
///
/// 区分普通写入失败与敏感存储不可用两种场景：
/// - [SettingsException.writeFailed]：普通配置写入失败（IO / 序列化等）。
/// - [SettingsException.secureUnavailable]：secure storage 运行时不可用，
///   敏感配置不得降级为明文 fallback，调用方必须捕获并给出明确错误。
class SettingsException implements Exception {
  const SettingsException(this.message, {this.cause});

  /// 异常信息。
  final String message;

  /// 原始 cause（可选）。
  final Object? cause;

  /// 敏感存储不可用错误。
  factory SettingsException.secureUnavailable([String? detail]) =>
      SettingsException(
        detail == null
            ? 'Secure storage is unavailable on this platform.'
            : 'Secure storage is unavailable on this platform: $detail',
      );

  /// 普通写入失败。
  factory SettingsException.writeFailed(String key, [Object? cause]) =>
      SettingsException('Failed to write setting: $key', cause: cause);

  @override
  String toString() {
    if (cause != null) {
      return 'SettingsException: $message (cause: $cause)';
    }
    return 'SettingsException: $message';
  }
}

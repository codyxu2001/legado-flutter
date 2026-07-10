/// ScriptEngine runtime 能力检测模型。
///
/// 描述当前环境下 JS runtime 的可用性、运行时类型、平台信息。
/// 用于 E2 flutter_js 接入与五平台可用性验证。
///
/// 设计要点：
/// - runtime 不可用时 [available] = false，并提供 [unavailableReason]。
/// - 不夸大兼容性：只有实际成功创建并执行 eval 的平台才标记 available。
/// - factory / DI 使用此模型决定是否回退到 mock engine。
class ScriptEngineCapability {
  const ScriptEngineCapability({
    required this.available,
    required this.platform,
    required this.runtimeName,
    this.unavailableReason,
    this.probeResult,
  });

  /// runtime 是否可用（已成功创建并 eval 通过）。
  final bool available;

  /// 当前平台标识（Platform.operatingSystem）。
  final String platform;

  /// runtime 实现名称（如 QuickJsRuntime2 / JavascriptCoreRuntime / mock）。
  final String runtimeName;

  /// runtime 不可用时的原因（FFI 库缺失 / dart:ui 不可用 / 构建产物缺失等）。
  final String? unavailableReason;

  /// 探测时的 eval 结果（如 "2"），仅 available 时有值。
  final String? probeResult;

  /// 不可用时的便捷构造。
  const factory ScriptEngineCapability.unavailable({
    required String platform,
    required String runtimeName,
    required String reason,
  }) = _UnavailableCapability;

  /// 可用时的便捷构造。
  const factory ScriptEngineCapability.available({
    required String platform,
    required String runtimeName,
    required String probeResult,
  }) = _AvailableCapability;

  @override
  String toString() => available
      ? 'ScriptEngineCapability(available, $platform, $runtimeName, probe=$probeResult)'
      : 'ScriptEngineCapability(unavailable, $platform, $runtimeName, reason=$unavailableReason)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScriptEngineCapability &&
          runtimeType == other.runtimeType &&
          available == other.available &&
          platform == other.platform &&
          runtimeName == other.runtimeName &&
          unavailableReason == other.unavailableReason &&
          probeResult == other.probeResult;

  @override
  int get hashCode => Object.hash(
    available,
    platform,
    runtimeName,
    unavailableReason,
    probeResult,
  );
}

class _AvailableCapability extends ScriptEngineCapability {
  const _AvailableCapability({
    required super.platform,
    required super.runtimeName,
    required String probeResult,
  }) : super(available: true, probeResult: probeResult);
}

class _UnavailableCapability extends ScriptEngineCapability {
  const _UnavailableCapability({
    required super.platform,
    required super.runtimeName,
    required String reason,
  }) : super(available: false, unavailableReason: reason);
}

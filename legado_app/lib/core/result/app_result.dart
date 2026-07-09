import 'package:freezed_annotation/freezed_annotation.dart';

import '../error/app_exception.dart';

part 'app_result.freezed.dart';

/// 通用结果类型（成功 / 失败）。
///
/// 用于 Repository / UseCase 层返回，避免抛异常控制流。
/// 不绑定业务模型。
@freezed
sealed class AppResult<T> with _$AppResult<T> {
  const factory AppResult.success(T value) = ResultSuccess<T>;

  const factory AppResult.failure(AppException error) = ResultFailure<T>;
}

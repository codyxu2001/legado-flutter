import 'package:freezed_annotation/freezed_annotation.dart';

import '../error/app_exception.dart';

part 'app_async_state.freezed.dart';

/// 通用异步 UI 状态骨架。
///
/// 覆盖：loading / success / empty / error / noNetwork / permissionDenied。
/// 不绑定具体页面；各 feature 用具体 data 类型参数化。
@freezed
sealed class AppAsyncState<T> with _$AppAsyncState<T> {
  const factory AppAsyncState.loading() = StateLoading<T>;

  const factory AppAsyncState.success(T value) = StateSuccess<T>;

  const factory AppAsyncState.empty() = StateEmpty<T>;

  const factory AppAsyncState.error(AppException error) = StateError<T>;

  const factory AppAsyncState.noNetwork() = StateNoNetwork<T>;

  const factory AppAsyncState.permissionDenied() = StatePermissionDenied<T>;
}

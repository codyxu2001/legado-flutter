import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';

import 'service_locator.dart';

/// 暴露全局 [GetIt] 实例给 Riverpod 作用域。
///
/// 需要访问引擎单例的 provider 可经 `ref.read(getItProvider)` 取用。
/// 当前仅为骨架；业务 provider 在各 feature batch 中创建。
final Provider<GetIt> getItProvider = Provider<GetIt>((ref) => getIt);

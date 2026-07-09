import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/di/app_dependencies.dart';
import 'core/input/app_shortcuts.dart';
import 'core/input/focus_traversal.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_theme_mode.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeAppDependencies();

  runApp(const ProviderScope(child: LegadoApp()));
}

/// 应用占位入口。
///
/// 本轮迁移范围：找书 → 管理书 → 文本阅读。
/// 业务 UI / 路由 / 状态管理将在后续 batch 接入；当前接入 AppTheme + 桌面输入框架骨架，
/// 不实现任何业务功能，不接入路由系统。
class LegadoApp extends StatelessWidget {
  const LegadoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Legado',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: AppThemeMode.defaultMode,
      home: const AppShortcuts(
        child: AppFocusTraversalGroup(
          child: Scaffold(body: Center(child: Text('Legado'))),
        ),
      ),
    );
  }
}

# 桌面输入基础（batch A7 + B4）

> 范围 v2：找书 → 管理书 → 文本阅读。平台：Android/iOS/Windows/macOS/Linux。
> 依据：`migration_docs/desktop_behavior_spec.md` §1-§4。

## 1. 桌面窗口规则（lib/core/platform/services/window_service.dart + impl/window/）
- 最小窗口尺寸：480 × 360。
- 默认窗口尺寸：1024 × 720。
- 启动后居中。
- Windows/macOS/Linux 由 `window_manager` 实现；Android/iOS 为 `NoopWindowService`。
- 窗口状态（尺寸/位置）经 SharedPreferences 持久化（仅基础窗口状态，非业务设置）。
- 全屏/置顶支持；关闭确认钩子（setCloseHandler，返回 false 拦截）。

## 2. 移动端 no-op 策略
- `NoopWindowService` 所有方法空实现，`isFullScreen`/`isAlwaysOnTop` 返回 false。
- 工厂 `createWindowService()` 经 conditional import 选择：dart:io → DesktopWindowService（内部 Platform 判断桌面，移动端 no-op 行为），否则 NoopWindowService。
- 移动端不报错；smoke test 不受影响（测试不调用 main 初始化）。

## 3. 快捷键语义表（lib/core/input/shortcut_intents.dart + app_shortcuts.dart）
| 快捷键 | Intent | 语义 |
|---|---|---|
| Ctrl/Cmd+S | SaveIntent | 保存 |
| Ctrl/Cmd+F | SearchIntent | 搜索 |
| Ctrl/Cmd+R | RefreshIntent | 刷新 |
| Ctrl/Cmd+, | SettingsIntent | 设置 |
| Escape | EscapeIntent | 关闭弹层/返回 |
| ← | PreviousPageIntent | 上一页/后退 |
| → | NextPageIntent | 下一页/前进 |
| PageUp | PageUpIntent | 上一页 |
| PageDown | PageDownIntent | 下一页 |
| Home | GoTopIntent | 顶部/章节开始 |
| End | GoBottomIntent | 底部/章节结束 |

注：当前 control 对应 Ctrl；macOS 建议改 meta（Cmd），后续页面按平台细化。Intent 仅定义语义，不绑定业务逻辑；后续书源编辑/阅读器/搜索页提供 Actions。

## 4. 右键菜单（lib/core/input/context_menu.dart）
- `showAppContextMenu(context, position, items)` 封装 `showMenu`。
- `ContextMenuItem`（label + onSelected）。
- 后续书架/搜索结果/阅读选区/书源编辑器复用。当前不实现业务菜单。

## 5. 滚轮事件（lib/core/input/pointer_scroll.dart）
- `verticalDirectionFromScrollEvent(PointerScrollEvent)` → up/down/none。
- 供阅读器后续使用（不实现翻页逻辑）。

## 6. focus traversal 策略（lib/core/input/focus_traversal.dart）
- `AppFocusTraversalPolicy`（WidgetOrderTraversalPolicy）。
- `AppFocusTraversalGroup` 包装 FocusTraversalGroup。
- 桌面 Tab/Shift+Tab 按视觉顺序遍历；移动端不受影响。

## 7. 后续页面如何接入
- 快捷键：页面外层包 `AppShortcuts(actions: {...})`，提供 `CallbackAction<SaveIntent>` 等。
- 右键：`onPointerDown` 检测右键 → `showAppContextMenu`。
- 滚轮：`Listener(onPointerSignal: ...)` → `verticalDirectionFromScrollEvent` → 阅读器翻页/滚动。
- focus：页面根包 `AppFocusTraversalGroup`。

## 8. B4 补充：托盘与关闭到托盘
- 系统托盘由 `TrayService` 抽象，桌面端基于 `tray_manager`，移动端 no-op。
- `TrayService` 提供图标、提示文本、基础菜单模型、弹出菜单和点击事件 stream。
- `WindowService` 补充关闭事件拦截、最小化到托盘、从托盘恢复、关闭到托盘开关。
- 关闭到托盘的语义是隐藏桌面窗口并保留进程；不代表音频/视频/TTS 后台播放，也不启动后台任务。
- app 启动时只初始化托盘能力，不创建业务菜单；真实菜单项留给后续 Web 服务/后台任务/页面 batch。
- Linux/Wayland 托盘可能受桌面环境限制；不可用时降级为普通窗口 + 快捷键 + 应用内入口。

## 9. 留到后续 batch 的能力
- 窗口多实例 / 悬浮窗口 → 后续（视频悬浮已 out-of-scope）。
- 真实桌面 smoke test（窗口/键鼠/路径）→ J5 五平台 smoke。
- macOS Cmd 键映射细化 → 后续页面 batch。
- BackgroundTaskService（下载/缓存/Web/导入导出后台任务）→ B7。

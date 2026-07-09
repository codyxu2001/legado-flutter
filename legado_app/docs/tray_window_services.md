# 托盘与窗口生命周期服务（batch B4）

> 范围 v2：找书 → 管理书 → 文本阅读。平台：Android/iOS/Windows/macOS/Linux。
> 本批仅补平台能力，不实现业务菜单、页面路由、后台任务、音视频/TTS/MediaSession。

## 1. TrayService 职责
- 抽象文件：`lib/core/platform/services/tray_service.dart`。
- 桌面实现：`impl/tray/tray_service_impl.dart`，基于 `tray_manager`。
- 移动端实现：`NoopTrayService`，所有方法可安全调用但不创建系统托盘。
- 测试实现：`FakeTrayService`，用于单测事件和状态，不依赖真实系统托盘。

能力范围：
- `initializeTray`：初始化托盘能力和事件监听；不传图标/菜单时不创建业务菜单。
- `disposeTray` / `destroyTray`：释放监听或销毁托盘图标。
- `setIcon` / `setToolTip` / `setMenu` / `showMenu`：基础托盘控制。
- `onTrayIconClicked` / `onTrayIconRightClicked` / `onTrayMenuItemClicked`：托盘事件 stream。
- `TrayMenuItem`：基础菜单项模型，支持 normal、checkbox、separator、submenu。

## 2. WindowService 与 TrayService 边界
- WindowService 负责窗口生命周期：窗口状态持久化、关闭事件拦截、最小化到托盘、从托盘恢复。
- TrayService 负责系统托盘图标、菜单和托盘点击事件。
- WindowService 可挂接 TrayService；当前只使用托盘左键点击恢复窗口。
- 两者都不负责页面路由、业务状态、下载/缓存/Web 服务任务。

## 3. 关闭到托盘语义
- `setCloseToTrayEnabled(true)` 后，桌面关闭按钮会被 window_manager 拦截。
- 若关闭确认钩子返回 false，则本次关闭被取消。
- 若关闭确认允许且启用关闭到托盘，则保存窗口状态并隐藏窗口。
- 若未启用关闭到托盘，则保存窗口状态并允许进程退出。
- 关闭到托盘仅代表窗口隐藏，不代表音频、视频、TTS 或 MediaSession 后台播放。

## 4. 移动端 no-op
- Android/iOS 无系统托盘和桌面窗口概念。
- `NoopTrayService` / `NoopWindowService` 保证方法可调用，返回安全默认值。
- 移动端不会创建托盘、不会拦截系统关闭、不会改变应用生命周期。

## 5. Linux / Wayland 降级
- Linux 托盘能力依赖桌面环境对 StatusNotifier/AppIndicator 的支持。
- Wayland 下托盘图标和右键菜单可能不可用或行为不一致。
- 降级策略：托盘不可用时不显示托盘，仅保留普通窗口、快捷键和应用内入口。
- 真实桌面 smoke test 留到 J5 五平台 smoke；本批单测只覆盖 fake/no-op。

## 6. 留到后续 BackgroundTaskService 的能力
- 下载、缓存、导入导出、Web 服务的任务生命周期。
- 任务进度、取消、查询、通知联动。
- 桌面常驻进程策略和任务完成后的退出策略。

## 7. 不属于本轮范围
- 音频/视频/TTS 后台播放。
- 完整 MediaSession、系统媒体键、MPRIS/SMTC/NowPlaying。
- 朗读控制托盘菜单项。
- 真实业务菜单、真实页面路由、书架/搜索/阅读器页面。

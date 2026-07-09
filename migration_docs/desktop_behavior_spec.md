# 桌面端行为规范 — Android → Flutter 迁移

> 阶段：第二阶段（flutter-cross-platform-targets）
> 目标：定义 Windows / macOS / Linux/Ubuntu 三桌面端的窗口、键鼠、菜单、文件、权限、关闭等行为，确保桌面端不是“手机 UI 拉伸”。
> 依据：`android_inventory.md`、`platform_capability_inventory.md`。

## 1. 窗口行为

| 项 | 规则 |
|---|---|
| 最小窗口宽度 | 480 逻辑像素（保证基础可用）；推荐默认 1024 |
| 最小窗口高度 | 360 逻辑像素；推荐默认 720 |
| 默认窗口尺寸 | 1024×720，启动居中 |
| 窗口缩放 | 自由缩放，内容按断点重排（见 responsive_layout_rules.md）；禁止固定像素布局 |
| 高 DPI / Retina | Flutter 自动处理；字体/图标用逻辑像素，不假设 1x |
| 最大窗口 | 不设上限；大屏走 large 断点（多栏） |
| 全屏 | 视频播放/阅读支持全屏切换（window_manager） |
| 窗口置顶 | 悬浮播放器/朗读浮窗：桌面用置顶窗口（alwaysOnTop） |
| 多窗口 | 视频 FloatingPlayer、Web 调试、独立编辑器可用多窗口（desktop_multi_window）；默认单窗口 |
| 标题栏 | 自定义标题栏（bitsdojo_window/window_manager）以统一暗色与按钮位置；或用系统原生标题栏（按平台习惯） |

> 实现：window_manager（Windows/macOS/Linux 三平台通用）。

## 2. 鼠标行为

| 项 | 规则 |
|---|---|
| 鼠标 hover | 列表项/按钮/封面显示 hover 态（InkResponse/MouseRegion）；显示工具提示 Tooltip |
| 右键 | 列表项/书架项/编辑区提供上下文菜单（ContextMenuController）：编辑/删除/详情/缓存/导出/复制 |
| 滚轮 | 列表滚动；阅读页滚轮=翻页（可配置）；漫画滚轮=连续浏览 |
| 拖拽 | 文件拖入窗口=导入书籍（DropTarget）；书架项拖拽排序/分组 |
| 光标 | 文本可编辑区显示 I-beam；可点击区显示 pointer；不可用显示 basic |
| 双击 | 列表项双击=打开（替代触屏单击打开的常见误触） |

## 3. 键盘行为

| 项 | 规则 |
|---|---|
| 翻页 | 阅读页：←/→、PageUp/PageDown、Space（下翻）、Shift+Space（上翻） |
| 返回 | Escape=关闭弹层/返回（替代 Android back）；编辑页 Escape 不触发返回（避免丢内容） |
| 保存 | 编辑页 Ctrl+S（macOS Cmd+S）=保存书源/规则 |
| 搜索 | / 或 Ctrl+F=聚焦搜索框；Enter=搜索 |
| 刷新 | Ctrl+R / F5=刷新列表 |
| 删除 | Delete=删除选中项（带确认） |
| 新建 | Ctrl+N=新建书源/规则 |
| 全选/复制/粘贴 | Ctrl+A/C/V（标准文本编辑） |
| 关闭窗口 | Ctrl+W / Ctrl+F4（macOS Cmd+W）=关闭窗口/标签；Alt+F4（Windows）/ Cmd+Q（macOS）=退出 |
| 朗读控制 | Space=播放/暂停（音频/朗读）；←/→=上一段/下一段 |
| 焦点移动 | Tab/Shift+Tab 焦点遍历；阅读页不抢占 Tab |

## 4. 焦点与无障碍

- focus traversal：Tab 顺序按视觉顺序；可聚焦控件显式 focusNode。
- 阅读/列表控件支持键盘选择（上下方向键）。
- 桌面端鼠标 hover 不触发点击；点击需明确 mouseDown+up。
- 文本选择：支持鼠标拖选 + Shift+方向键 + Ctrl+A；剪贴板复制粘贴。

## 5. 系统菜单 / 托盘 / 自启动

| 项 | 规则 |
|---|---|
| 菜单栏 | macOS 必须应用菜单栏（File/Edit/View/Window/Help）；Windows/Linux 可选顶部菜单或仅右键/快捷键 |
| 系统托盘 | 桌面三平台托盘图标（tray_manager）：显示状态、右键菜单（打开/朗读控制/Web 服务/退出）、最小化到托盘 |
| 自启动 | 可选：开机自启（Windows 注册表/ macOS LaunchAgent / Linux .desktop autostart） |
| QS 磁贴替代 | Android WebTileService 在桌面用托盘菜单项替代（切换 Web 服务） |
| Dock 任务栏 | macOS Dock 右键菜单；Windows 任务栏跳转列表（可选） |

## 6. 文件与路径

| 平台 | 书籍缓存 | 下载 | 导出 | 备份 | 配置 | 临时 |
|---|---|---|---|---|---|---|
| Windows | %APPDATA%\legado\cache | 用户\Downloads | 用户\Downloads 或选择 | %APPDATA%\legado\backup | %APPDATA%\legado\prefs | %TEMP% |
| macOS | ~/Library/Application Support/legado/cache | ~/Downloads | ~/Downloads 或选择 | ~/Library/Application Support/legado/backup | ~/Library/Application Support/legado/prefs | $TMPDIR |
| Linux | $XDG_CACHE_HOME/legado 或 ~/.cache/legado | $XDG_DOWNLOAD_DIR 或 ~/Downloads | 选择目录 | $XDG_DATA_HOME/legado/backup 或 ~/.local/share/legado/backup | $XDG_CONFIG_HOME/legado | /tmp |

- 文件选择器：file_picker（五平台）。
- 路径抽象：FileService 接口（见第四阶段 platform_abstraction_plan）。
- 拖拽导入：DropTarget 接收文件路径。
- SAF/DocumentFile：仅 Android；桌面直接用文件系统路径。

## 7. 权限（桌面）

| 平台 | 存储 | 通知 | 麦克风(扫码) | 网络 | 自启动 |
|---|---|---|---|---|---|
| Windows | 基本无限制（可选 FilesystemAccess） | 系统通知（无需运行时申请） | 摄像头访问需能力 | 无限制 | 注册表 Run 键 |
| macOS | 沙盒需 entitlements（文件访问需用户选择或目录书签）；非沙盒较宽松 | 通知需用户授权 | 摄像头 entitlement | App Sandbox network client | LaunchAgent |
| Linux | 文件权限由文件系统决定；portal 文件选择 | libnotify（无需申请） | 摄像头设备权限 | 无限制 | .desktop autostart |

- 桌面无 Android 运行时权限弹窗模型；macOS 沙盒需在 entitlements 声明。
- 电池优化白名单、MANAGE_EXTERNAL_STORAGE：桌面无对应，忽略。

## 8. 网络行为（桌面）

- cleartext：桌面无限制（移动 iOS 需 ATS 例外）。
- 代理：dio 默认不读 HTTP_PROXY 环境变量；需自处理 `http_proxy`/`https_proxy`（桌面端用户常用代理）。
- 本地回环：内置 Web 服务绑定 127.0.0.1 或 0.0.0.0（局域网访问需提示防火墙）。
- 证书：用户证书需平台实现（Windows 证书库 / macOS Keychain / Linux ca-certificates）。

## 9. 关闭与生命周期

| 项 | 规则 |
|---|---|
| 窗口关闭 | 关闭前检查：朗读/缓存/下载/Web 服务进行中→提示“后台任务进行中，确认退出？”；可最小化到托盘继续 |
| 退出 | Alt+F4 / Cmd+Q → 停止所有前台服务（朗读/缓存/Web）→ 保存状态 → 退出 |
| 最小化到托盘 | 关闭按钮可配置为最小化到托盘（朗读/服务继续） |
| 单实例 | 默认单实例（避免多开数据库锁冲突）；文件关联/深链唤醒已有实例 |
| App 生命周期 | Flutter AppLifecycleState：桌面隐藏窗口时不释放播放/服务；resumed 重新渲染 |

## 10. 移动端行为衔接（对照）

| 项 | 移动规则 | 桌面对应 |
|---|---|---|
| Android back | 系统返回键 pop 路由 | Escape 关闭弹层/返回 |
| iOS back gesture | 左边缘滑动返回 | 无；用面包屑/返回按钮 |
| 权限弹窗 | 运行时申请（存储/通知/相机） | 桌面无/平台授权 |
| 文件选择 | SAF/UIDocumentPicker | file_picker 系统对话框 |
| 分享 | ACTION_SEND / UIActivityViewController | share_plus（系统分享面板） |
| deep link | app link / universal link | URL scheme（legado://,yuedu://）+ 文件关联 |
| 通知 | 通知渠道 + 前台服务 | 系统通知中心 + 托盘 |
| 后台 | 前台服务/后台任务 | 托盘常驻进程 |

## 11. 待确认
- macOS 是否走 App Sandbox（影响文件访问模型与 entitlements 复杂度）。
- Linux 发行版对 webkit2gtk / libmpv 的依赖与分发（deb/rpm/AppImage/Flatpak 取舍）。
- 多窗口 plugin 在三桌面的稳定性。
- 自启动各平台实现细节。

## 12. 第三阶段补充：关键页面桌面输入/交互细化（依据 ui_parity_spec.md）

> 每页全平台 UI 规则块见 `ui_parity_spec.md`；本节汇总桌面端输入差异最大的页面。

### 12.1 ReadBookActivity（文本阅读）—— 桌面输入最复杂
- 翻页：←/→、Space(下)/Shift+Space(上)、PageUp/PageDown。
- 滚轮：滚轮翻页（可配为滚动）。
- 鼠标：默认点击中区呼菜单；左右区翻页可关（避免误触）；鼠标不触发触屏式的左右区翻页默认行为。
- 右键：上一页（可配）或上下文菜单。
- Escape：收菜单→再 Esc 退出。
- 朗读中关闭窗口：提示确认。
- 窗口缩放：宽度变化→重新分页。
- 长按选中：桌面用鼠标拖选 + Shift+方向键；浮动菜单（复制/查字典/朗读/搜索）。
- 焦点：正文不抢 Tab；菜单按钮可 Tab。

### 12.2 ReadMangaActivity（漫画）
- 滚轮：连续滚动（纵向）/ 翻页（横向）。
- 键盘：←/→/PageUp/Down（横向模式）。
- 缩放：鼠标滚轮+Ctrl 缩放 / 双击 / 拖拽平移。
- 右键：上下文菜单（保存图片/章节切换）。
- Escape：收菜单→退出。

### 12.3 AudioPlayActivity / VideoPlayerActivity
- Space：播放/暂停。
- ←/→：上一段/下一段（音频）/ 快退快进（视频）。
- ↑/↓：音量（可选）。
- F：全屏（视频）。
- Escape：退出全屏→收菜单→退出。
- MediaSession：系统媒体键（播放/暂停/上下章）经 EventChannel；桌面 SMTC/MPRIS/NowPlaying。
- 悬浮播放：桌面置顶窗口；移动 PiP。

### 12.4 编辑器页（BookSourceEdit / CodeEdit）
- Ctrl+S（macOS Cmd+S）：保存。
- Ctrl+F：搜索；Ctrl+H：替换。
- Ctrl+Z/Y：撤销/重做。
- Ctrl+A/C/V：文本操作。
- 桌面多栏：expanded 基础信息(左)+规则(中)+调试(右)。
- sora→re_editor 差异：textmate 高亮/补全/折叠需自研，详见 known_differences。

### 12.5 列表管理页（书架/书源/订阅源/搜索/缓存）
- 右键：上下文菜单（编辑/删除/详情/校验/导出）。
- Delete：删除选中（带确认）。
- Enter：打开选中。
- Ctrl+A：全选（多选模式）。
- Ctrl+N：新建。
- F5/Ctrl+R：刷新。
- 滚轮：列表滚动。
- 拖拽：书架项排序/分组；文件拖入=导入。
- 双击：打开（桌面）。

### 12.6 WebView 页
- Alt+←/→：后退/前进。
- Ctrl+R：刷新。
- Ctrl+F：页内查找（WebView 内）。
- Escape：停止加载/返回。
- cookie/JS 桥经 MethodChannel。

### 12.7 设置页 / 文件管理
- 设置：左侧分类 + 右侧项；Tab 遍历。
- 文件管理：原生文件对话框 + 路径栏；拖拽导入。

## 13. 触摸与鼠标交互差异汇总（第三阶段）
- hover 态：仅鼠标；移动端无。
- 双击打开：桌面习惯双击；移动单击打开。
- 长按：移动长按呼菜单；桌面用右键呼菜单（长按可选保留）。
- 翻页：移动触屏左右区/滑动；桌面键盘/滚轮/点击中区。
- 选中：移动长按+光标拖动；桌面鼠标拖选+Shift+方向键。
- 缩放：移动双指；鼠标滚轮+Ctrl / 双击。
- 滑动返回：iOS 边缘滑动；桌面无（用面包屑/返回按钮/Escape）。


---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减。桌面行为规范移除音视频/TTS/漫画相关。
- §12.2 漫画桌面输入：**Out of scope**。
- §12.3 音视频桌面输入（Space 播放/弹幕/悬浮/MediaSession）：**Out of scope**（音视频/TTS/MediaSession 不迁移）。
- §12.1 ReadBookActivity 桌面输入：保留（纯文本阅读：键盘翻页/滚轮/鼠标选区/窗口缩放重排），移除朗读相关快捷键。
- §12.4 编辑器、§12.5 列表管理、§12.6 WebView(书源登录)、§12.7 设置/文件：保留。
- §13 触摸与鼠标差异：移除音视频缩放/悬浮项；保留阅读/列表/编辑相关。
- 托盘/窗口关闭到后台：保留（Web 服务/下载/缓存后台）；移除音视频后台。

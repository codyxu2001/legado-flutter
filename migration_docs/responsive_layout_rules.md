# 响应式布局规则 — Android → Flutter 迁移

> 阶段：第二阶段（flutter-cross-platform-targets）
> 目标：把 legado 手机尺寸 View UI 迁移为全平台响应式 Flutter UI，不改变核心产品逻辑，桌面端不得简单拉伸。
> 依据：`android_inventory.md`（42 Activity / 216 layout / 手机尺寸 View 体系）。

## 1. 断点定义

| 断点名 | 宽度区间 | 目标形态 |
|---|---|---|
| compact | < 600 dp | 手机竖屏（单列、底部导航/抽屉） |
| medium | 600–839 dp | 手机横屏 / 小平板（单列加宽或双栏列表-详情） |
| expanded | 840–1199 dp | 平板 / 小桌面窗口（双栏：列表-详情） |
| large | ≥ 1200 dp | 桌面大窗（三栏或多列网格 + 侧栏） |

> 依据 Material 3 窗口尺寸类（`WindowWidthSizeClass`）。Flutter 用 `LayoutBuilder`/`MediaQuery`/`flutter_adaptive_scaffold` 判断。

## 2. 全局响应式原则

1. **核心产品逻辑不变**：阅读流程、书源规则、数据流一比一迁移；仅布局形态随断点变化。
2. **桌面不得拉伸**：手机 UI 直接放大到桌面窗口=禁止。每个页面必须有 medium/expanded/large 的布局变体。
3. **导航自适应**：
   - compact：底部导航栏（BottomNavigationBar）+ 抽屉。
   - medium/expanded：NavigationRail。
   - large：永久侧边 NavigationDrawer + 多栏。
4. **列表-详情模式**：书架、书源管理、订阅源管理、搜索结果在 expanded+ 用双栏（master-detail），compact 用单栏 push。
5. **最大内容宽度**：编辑页、阅读页、设置页在大屏居中并限宽，避免单行过宽（阅读页正文最大宽度约束，保持排版可读性）。
6. **网格自适应**：书架/封面网格列数按宽度计算（`max(2, width ~/ 180)`），而非固定列数。

## 3. 关键页面响应式规则

> 每个 Activity 的逐页细节在第三阶段（android-ui-parity）`ui_parity_spec.md` 细化；本阶段定全局规则。

### 3.1 书架 / MainActivity
- compact：网格 + 底部导航（书架/发现/RSS/我的）。
- expanded：网格 + NavigationRail；侧栏常驻。
- large：三栏（侧导航 / 书架网格 / 选中书快捷信息）。

### 3.2 阅读 ReadBookActivity
- 全平台：正文阅读区固定最大宽度（如 900–1100 逻辑像素）居中，左右留白；不随窗口无限变宽。
- compact：单页翻页/滚动。
- expanded/large：可显示侧边目录抽屉常驻（双栏：目录 + 正文）。
- 翻页方式：触摸滑动（移动）/ 键盘←→Space PageUp/Down（桌面）/ 滚轮（桌面）。

### 3.3 漫画 ReadMangaActivity
- 全平台：图片按窗口宽度自适应缩放，保留原图比例；支持单页/双页（横屏/大屏双页并排）。
- 桌面：滚轮上下滚动浏览，键盘翻页。

### 3.4 书源/订阅源/规则管理（列表页）
- compact：单列列表 + 右上操作。
- expanded：双栏 master-detail（左列表，右编辑/详情）。
- large：左列表 + 中详情 + 右操作面板（可选）。

### 3.5 书源编辑 / 规则编辑 / 代码编辑
- compact：单列垂直表单。
- expanded/large：多列分组表单（基础信息 / 规则 / 调试输出分区）。
- 代码编辑区：expanded+ 横向展开，支持行号+折叠。

### 3.6 搜索 SearchActivity
- compact：搜索框 + 结果列表。
- expanded/large：搜索框 + 多源结果分栏（来源列 + 结果列 + 详情）。

### 3.7 音频/视频播放
- 音频 AudioPlayActivity：compact 单列播放控制；expanded 控制区 + 播放列表/章节双栏。
- 视频 VideoPlayerActivity：全平台全屏/嵌入播放；expanded 支持播放列表侧栏 + 弹幕。

### 3.8 配置 ConfigActivity
- compact：分类列表 push 子页。
- expanded/large：双栏（左分类 + 右设置项），替代 Preference XML 多页跳转。

## 4. 字体与密度

- 使用逻辑像素（dp），不硬编码 px；高 DPI/Retina 由 Flutter 自动处理。
- 桌面端默认字体密度更紧（桌面鼠标交互密度高于触屏）：桌面断点下可适度减小触控目标，但保持最小可点击区域 ≥ 32×32（鼠标）。
- 字体资源放 assets/font，五平台共用；不依赖系统字体以保证排版一致（阅读页尤其重要）。

## 5. 主题与昼夜模式

- `ThemeData`（亮/暗/自定义）替代 `AppTheme.Light` + `ThemeStore`。
- 桌面端跟随系统主题 + 手动切换；窗口标题栏/边框适配系统暗色（window_manager）。
- 阅读页背景图/自定义主题迁移自 `assets/bg` 与 `ThemeConfig`。

## 6. 横屏与大屏行为

- 横屏：阅读页可切双栏（目录+正文）或双页并排（漫画）；不强制重排破坏阅读位置。
- 大屏：网格列数增加；列表页启用 master-detail；编辑页多列。
- 平板/折叠屏：与 expanded/large 断点一致。

## 7. 与桌面行为规范的衔接
窗口缩放/最小尺寸/键鼠/右键/滚轮/焦点/拖拽 → 见 `desktop_behavior_spec.md`。

## 8. 第三阶段补充：关键页面响应式细化（依据 ui_parity_spec.md）

> 每页的完整全平台 UI 规则块见 `ui_parity_spec.md`；本节补充全局响应式决策。

### 8.1 阅读页 ReadBookActivity（核心约束）
- 正文最大宽度约束（≤1100 逻辑像素）居中，左右留白；不随窗口无限变宽，保证排版可读性。
- 桌面窗口缩放→宽度变化→触发 `TextPageFactory` 重新分页（重排）。
- expanded+ 断点：目录可常驻侧栏（双栏：目录 + 正文），compact 用 push TocActivity。
- 横屏：可选双页并排（待 ReadBookConfig 是否支持双页，需截图确认）。
- 阅读菜单浮层按宽度比例缩放，不拉伸。

### 8.2 漫画 ReadMangaActivity
- 图片按窗口宽度自适应缩放，保留原比例。
- expanded/large：双页并排（可配）；compact 单页。
- 横向模式（翻页）vs 纵向模式（webtoon 滚动）由配置决定，断点不强制改变模式。

### 8.3 编辑器页（BookSourceEdit / CodeEdit）
- compact：单列垂直表单 / 单列代码。
- expanded：BookSourceEdit 三栏（基础信息 / 规则编辑 / 调试输出）；CodeEdit 代码区 + 侧栏大纲。
- 代码编辑区横向展开，支持行号/折叠。

### 8.4 列表管理页（书架/书源/订阅源/搜索）
- compact：单列 + 右上操作。
- expanded：master-detail（左列表 + 右编辑/详情）。
- large：书架网格列数自适应 `max(2, width~/180)`；管理页左列表 + 中详情 + 右操作。

### 8.5 音视频页
- 音频：expanded 控制区 + 播放列表/章节双栏。
- 视频：全屏/嵌入；expanded 选集侧栏 + 弹幕。

### 8.6 设置页 ConfigActivity
- compact：分类列表 push 子页（替代 Preference XML 多页）。
- expanded/large：双栏（左分类 + 右设置项）。

### 8.7 WebView 页
- compact：全屏 WebView + 标题栏。
- expanded：ReadRss 可双栏（列表 + 正文）；其他保持全屏。

## 9. 字体与密度补充（第三阶段）
- 阅读页字体必须用 assets/font 打包字体（五平台一致排版），不依赖系统字体。
- 桌面断点下触控目标可降至 ≥32×32（鼠标），移动保持 ≥48dp。
- 代码编辑器用等宽字体（assets 打包）。


---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减。响应式规则仅适用于核心链路页面。
- §8.2 漫画 ReadMangaActivity 响应式规则：**Out of scope**（漫画不迁移）。
- §8.5 音视频页响应式规则：**Out of scope**（音视频不迁移）。
- §8.1 ReadBookActivity：保留（纯文本阅读，正文限宽重排不变）。
- §8.3/8.4/8.6/8.7 编辑器/列表管理/设置/WebView（书源登录）：保留。
- 断点定义与全局原则不变。

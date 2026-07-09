# UI 一比一规格 — Android → Flutter 迁移

> 阶段：第三阶段（android-ui-parity）
> 目标平台：Android、iOS、Windows、macOS、Linux/Ubuntu
> 依据：`android_inventory.md`（42 Activity / 10 页面 Fragment / 30+ Dialog / 216 layout）、`responsive_layout_rules.md`、`desktop_behavior_spec.md`
> 规则：只提取规格与映射建议，不写 Flutter 页面代码；视觉细节无证据处标“需要截图确认”。
> 设计 token 来源：`res/values/colors.xml`、`dimens.xml`、`styles.xml`（AppTheme.Light/Dark/Transparent，文字 Primary/Second，16dp 边距，14/16/18sp 字号，toolbar_elevation 4dp）。

## 0. 全局设计 token 映射建议

| Android 资源 | 值 | Flutter 映射 |
|---|---|---|
| activity_horizontal/vertical_margin | 16dp | 通用 EdgeInsets 16 |
| font_size_normal/middle/large | 14/16/18sp | bodyMedium/titleMedium/titleLarge |
| toolbar_elevation | 4dp | AppBar elevation 4 / shadow |
| line_height | 0.8dp | divider thickness |
| AppTheme.Light/Dark | 亮/暗主题 | ThemeData(brightness) + 自定义 ReadBookConfig 主题 |
| primaryText #de000000 / secondaryText #8a000000 | 主/次文字 | ColorScheme.onSurface / onSurfaceVariant |
| error #eb4333 / success #439b53 | 错误/成功 | ColorScheme.error / 自定义 success |
| highlight #d3321b | 选中高亮 | 朗读/搜索高亮色 |
| transparent10..50 | 各级遮罩 | Color(0xXX000000) |

> 自定义主题（`ThemeStore`/`ThemeConfig`，含背景图 `assets/bg`、自定义配色）需迁移到 Flutter ThemeData + 阅读页独立主题（`ReadBookConfig`）。具体配色值需截图确认。

## 通用全平台 UI 规则块（每页复用，下文每页仅列差异）

```text
移动端布局规则：单列、底部导航/抽屉、触控目标≥48dp
桌面端布局规则：断点重排（见 responsive_layout_rules.md），鼠标交互密度，右键菜单
最小窗口宽度：480（页面可设更大）
最小窗口高度：360
窗口缩放行为：按断点重排，禁止固定像素
横屏行为：阅读/漫画双栏或双页；列表不变
大屏行为：master-detail / 多列网格
鼠标 hover 行为：列表/按钮 hover 态 + Tooltip
右键行为：上下文菜单（编辑/删除/详情）
键盘快捷键：见 desktop_behavior_spec.md §3
焦点移动规则：Tab 顺序按视觉；阅读页不抢 Tab
滚轮行为：列表滚动；阅读/漫画可配为翻页
桌面端返回/关闭行为：Escape 关弹层/返回；窗口关闭确认后台任务
文件拖拽行为：拖入文件=导入书籍（管理类页面）
触摸与鼠标交互差异：hover 仅鼠标；双击打开仅桌面
```

---

# 一、阅读类页面

## 1. ReadBookActivity（文本阅读）—— 最高优先级

- Android 源文件：`ui/book/read/ReadBookActivity.kt`（+ `BaseReadBookActivity.kt`）
- layout/控件源：`activity_book_read.xml`、`view_read_menu.xml`、`view_search_menu.xml`、阅读引擎 `ui/book/read/page/*`
- 页面结构树：
  ```
  FrameLayout
  └─ ReadView (自定义, PageView)            # 正文渲染区
  ├─ cursor_left / cursor_right              # 长按选择光标
  ├─ text_menu_position                      # 选中文本浮动菜单
  ├─ ReadMenu (view_read_menu)               # 顶部+底部菜单浮层
  │  ├─ TitleBar（章名/URL/自定义按钮/源操作）
  │  ├─ 亮度区 ll_brightness（自动亮度 + VerticalSeekBar 垂直进度）
  │  ├─ 底部菜单 bottom_menu
  │  │  ├─ 上一章 tv_pre / 章节进度 ThemeSeekBar seek_read_page / 下一章 tv_next
  │  └─ 悬浮按钮组 ll_floating_button：fabSearch/fabAutoPage/fabReplaceRule/fabNightTheme
  ├─ SearchMenu (view_search_menu)           # 正文搜索菜单
  └─ navigation_bar                          # 系统导航栏适配
  ```
- 控件清单：ReadView、PageView、PageDelegate、VerticalSeekBar、ThemeSeekBar、FloatingActionButton×4、TitleBar、SearchView。
- 颜色/字体/字号：正文由 `ReadBookConfig`（字体/字号/行距/段距/颜色/背景）驱动，非全局 token；菜单用 AppTheme。“需要截图确认”具体阅读配色与默认字号。
- margin/padding/宽高：ReadView 全屏；菜单浮层全宽覆盖顶部/底部；亮度条贴左侧。具体 dp 需截图确认。
- 圆角/阴影/elevation：菜单浮层顶部阴影 `Style.Shadow.Top/Bottom`（shadow_height 10dp）。
- 图片/icon/drawable：返回/目录/搜索/朗读/自动翻页/替换规则/夜间 等 icon（drawable）。
- 复杂控件：PageView（自定义翻页引擎，非 RecyclerView）。
- 资源：翻页动画 anim（待确认）、阅读背景图 `assets/bg`、字体 `assets/font`。

### 阅读引擎结构（核心，须自研）
- `ReadView` → `PageView` → `PageDelegate`（6 种翻页模式）：
  - `NoAnimPageDelegate`（无动画）
  - `HorizontalPageDelegate`（左右平移）
  - `ScrollPageDelegate`（上下滚动）
  - `SimulationPageDelegate`（仿真翻页，曲线阴影）
  - `CoverPageDelegate`（覆盖翻页）
  - `SlidePageDelegate`（滑动翻页）
- 排版 provider：`ZhLayout`（中文避头尾/标点压缩）、`TextChapterLayout`、`ChapterProvider`、`TextPageFactory`、`TextMeasure`（字体度量）。
- 实体：TextChapter→TextParagraph→TextLine→TextPage→TextPos；列（column）：TextColumn/TextHtmlColumn/ImageColumn/ReviewColumn/ButtonColumn。
- `AutoPager`：自动翻页定时器。

### 页面状态
- 初始态：打开书→加载章节→渲染首页
- loading：章节排版中（`view_loading`）
- success：正文显示
- empty：章节无内容
- error：加载失败（`view_error`，重试）
- no network：网络源断网提示
- permission denied：本地书无存储权限
- disabled：书源禁用
- selected/pressed：长按选中文本高亮 `highlight`；按钮 pressed 态

### 用户交互
- 点击：中间区域呼出/隐藏菜单；左右区域翻页（可配）
- 长按：选中文本→光标+浮动菜单（复制/查字典/朗读/搜索）
- 滑动：翻页（依 delegate）；滚动模式上下滑动
- 翻页：6 种模式（见上）
- 缩放：字号调整（菜单）
- 输入：搜索框（SearchMenu）
- 键盘行为：搜索/翻页快捷
- 返回键：先收菜单→再退出
- Dialog/BottomSheet：目录(TocActivity)、书签、朗读设置(`dialog_read_aloud`)、阅读样式(`dialog_read_book_style`)、边距(`dialog_read_padding`)、背景文字(`dialog_read_bg_text`)、自动阅读(`dialog_auto_read`)、仿真阅读(`dialog_simulated_reading`)、按键配置(`dialog_page_key`)、字典(`dialog_dict`)
- Toast/Snackbar：操作反馈

### 阅读器重点（按 skill 要求）
1. 文本排版：ZhLayout 中文排版（避头尾、标点压缩、行间距、段间距、首行缩进）→ Flutter 须自研排版引擎（dart:ui Canvas + Paragraph + 自定义断行）。
2. 翻页动画：6 种 delegate → Flutter 自绘 PageDelegate（仿真翻页需贝塞尔曲线+阴影着色）。
3. 滚动模式：ScrollPageDelegate → 自定义 ScrollView/ListView，保持章节内位置。
4. 章节切换：上一章/下一章 + 进度条拖动跳章。
5. 目录呼出：菜单→TocActivity（独立 Activity，单列/双列）。
6. 进度条：`seek_read_page` 章节内页进度 + 拖动跳页/章。
7. 亮度调节：`seek_brightness` 垂直进度（系统亮度，需平台 bridge）。
8. 字体/字号/行距/段距：`ReadBookConfig`。
9. 背景/主题/夜间：`fabNightTheme` + `dialog_read_bg_text` + 背景图 + 夜间遮罩 `night_mask`。
10. 长按选中：cursor_left/right + 浮动菜单。
11. 朗读/TTS 联动：菜单→朗读（TTSReadAloudService/HttpReadAloudService），朗读高亮当前句。
12. 桌面键盘翻页：←/→/Space/PageUp/Down。
13. 桌面鼠标滚轮：滚轮翻页（可配滚动）。
14. 桌面窗口缩放重排：宽度变化触发重新分页（TextPageFactory 重排）。
15. Flutter 自研建议：自建 `reader_engine` 包，Canvas 自绘 + TextMeasure 度量 + 6 PageDelegate + ZhLayout；不依赖第三方阅读库。

### 该页全平台 UI 规则（差异）
```text
移动端布局规则：全屏阅读，菜单浮层覆盖顶/底，触控翻页
桌面端布局规则：正文最大宽度约束居中（≤1100px），expanded+ 可常驻目录侧栏（双栏）
最小窗口宽度：360（阅读可更小）
最小窗口高度：360
窗口缩放行为：宽度变化→重新分页；菜单浮层按比例
横屏行为：可选双栏（目录+正文）或双页并排
大屏行为：目录侧栏常驻 + 正文居中限宽
鼠标 hover 行为：菜单区 hover 显示；正文区鼠标不触发翻页（点击区域翻页可关）
右键行为：右键=上一页（可配）或上下文菜单
键盘快捷键：←/→/Space/PageUp/Down 翻页；Esc 收菜单；菜单快捷呼目录/朗读
焦点移动规则：正文不抢 Tab；菜单按钮可 Tab
滚轮行为：滚轮翻页/滚动（可配）
桌面端返回/关闭行为：Esc 收菜单→再 Esc 退出；朗读中关闭提示
文件拖拽行为：阅读页不接收拖拽
触摸与鼠标交互差异：触摸左右区翻页；鼠标默认点击中区呼菜单，翻页用键盘/滚轮
```

## 2. ReadMangaActivity（漫画阅读）

- 源文件：`ui/book/manga/ReadMangaActivity.kt`、`ReadMangaViewModel.kt`、`recyclerview/*`、`entities/*`、`config/*`
- layout/控件：`activity_manga.xml`、`view_manga_menu.xml`、`item_book_manga_page.xml`、`item_book_manga_edge.xml`
- 结构树：
  ```
  WebtoonFrame
  └─ WebtoonRecyclerView (自定义, MangaLayoutManager, MangaAdapter)
  ├─ infobar (ReaderInfoBarView)            # 章节信息条
  ├─ manga_menu (view_manga_menu)           # 菜单浮层
  ├─ fl_loading/ll_loading/pb_loading       # 加载态
  └─ ll_retry/tv_msg/tv_retry               # 失败重试
  ```
- 控件：WebtoonRecyclerView、MangaLayoutManager、MangaAdapter/MangaVH、GestureDetectorWithLongTap、ScrollTimer、ReaderInfoBarView、Transformations(Grayscale/Epaper)。
- 颜色/字体：信息条用 AppTheme；漫画图片按原图。
- 复杂控件：WebtoonRecyclerView（条漫连续滚动，自定义 LayoutManager）。
- 资源：item_book_manga_page（单页）、item_book_manga_edge（章节边界）。

### 漫画重点
1. 图片加载：cached_network_image + 缓存；MangaPage。
2. 图片缩放：双指缩放/双击缩放（Photoview 类）。
3. 双页模式：横屏/大屏双页并排（可配）。
4. 横向/纵向：纵向（webtoon）默认；可配横向翻页。
5. 滚动阅读：WebtoonRecyclerView 连续滚动。
6. 缓存状态：loading/retry。
7. 失败重试：ll_retry。
8. 桌面鼠标滚轮：连续滚动。
9. 桌面拖拽：图片拖拽（缩放/平移）。
10. 桌面键盘翻页：←/→/PageUp/Down（横向模式）。

### 状态/交互
- 状态：loading/pb_loading、error/retry、success、empty(无图)、no network。
- 交互：点击中区呼菜单、长按呼菜单、滑动滚动/翻页、缩放、返回收菜单→退出。
- 菜单 Dialog：颜色滤镜(`dialog_manga_color_filter`)、电子墨水(`dialog_manga_epaper`)、页脚设置(`dialog_manga_footer_setting`)、目录、章节切换。

### 全平台 UI 规则（差异）
```text
移动端布局规则：全屏条漫滚动，信息条浮层
桌面端布局规则：图片按窗口宽度自适应居中，expanded 可双页并排 + 章节侧栏
最小窗口宽度：360
最小窗口高度：360
窗口缩放行为：图片宽度自适应重排
横屏行为：双页并排
大屏行为：双页 + 限宽居中
鼠标 hover 行为：信息条 hover 显示
右键行为：上下文菜单（保存图片/章节切换）
键盘快捷键：←/→/PageUp/Down 翻页（横向模式）；Esc 收菜单
焦点移动规则：不抢 Tab
滚轮行为：连续滚动
桌面端返回/关闭行为：Esc 收菜单→退出
文件拖拽行为：不接收
触摸与鼠标交互差异：触摸双指缩放；鼠标滚轮/拖拽
```

## 3. AudioPlayActivity（音频播放）

- 源文件：`ui/book/audio/AudioPlayActivity.kt`
- layout：`activity_audio_play.xml`
- 结构树：
  ```
  iv_bg/vw_bg (背景图+模糊)
  └─ TitleBar (tv_timer 定时 / tv_speed 倍速)
  ├─ iv_cover (封面)
  ├─ LyricViewX (椒盐歌词)
  ├─ tv_sub_title (章节名)
  ├─ ll_player_progress (ThemeSeekBar player_progress / tv_dur_time / tv_all_time)
  ├─ ll_play_menu (iv_timer / iv_speed_control / iv_skip_previous / fab_play_stop / iv_skip_next / iv_play_mode / iv_chapter)
  └─ progress_loading (ThemeProgressBar)
  ```
- 控件：LyricViewX、ThemeSeekBar、ThemeProgressBar、FloatingActionButton。
- 颜色/字体：背景模糊(`dialog_image_blurring` 同款)，播放控制 icon。
- 复杂控件：LyricViewX（歌词滚动，自研映射）。
- 状态：loading(进度环)、playing/paused、error、no network、empty(无音频)。
- 交互：点击播放/暂停、上下章、倍速(`switch_speed` 见视频)、定时、播放模式、进度拖动、返回。
- 重点：播放控制栏、进度条、倍速、字幕(歌词)、悬浮播放(入口)、后台播放(MediaSession 影响 UI)、桌面窗口模式、桌面快捷键(Space 播放/暂停, ←/→ 上下章)。
- 全平台 UI 规则：移动单列居中；桌面 expanded 控制区+播放列表/章节双栏；窗口可缩；键盘 Space/←/→；MediaSession 锁屏控制（桌面经 bridge）。

## 4. VideoPlayerActivity（视频播放）

- 源文件：`ui/video/VideoPlayerActivity.kt`、`help/gsyVideo/*`
- layout：`activity_video_player.xml`、`video_layout_controller*.xml`、`video_layout_floating.xml`、`floating_video_player.xml`、`switch_episode_video_dialog.xml`、`switch_speed_video_dialog.xml`
- 结构树：
  ```
  TitleBar
  └─ VideoPlayer (GSY custom, io.legado.app.help.gsyVideo.VideoPlayer)
  ├─ info (tv_name / tv_author / iv_cover)
  ├─ tv_intro_container (简介)
  ├─ chapters_container (scroll_view_r)
  │  ├─ volumes (RecyclerView 卷)
  │  └─ chapters (RecyclerView 章节)
  └─ iv_chapter (选集)
  ```
- 控件：VideoPlayer(GSY)、RecyclerView×2、CoverImageView、ImageButton、NestedScrollView、HorizontalScrollView。
- 颜色/字体：播放器暗色控制器。
- 复杂控件：GSYVideoPlayer（视频播放+控制器+弹幕+悬浮）。
- 状态：loading/buffering、playing/paused、error、end。
- 交互：播放/暂停、进度拖动、倍速(`switch_speed_video_dialog`)、选集(`switch_episode_video_dialog`)、弹幕开关、全屏、悬浮播放(`video_layout_floating`)、后台播放。
- 重点：播放控制栏、进度条、倍速、弹幕(DanmakuAdapter/BiliDanmukuParser)、字幕、悬浮播放、后台入口、MediaSession、桌面窗口模式（窗口/全屏）、桌面快捷键(Space/←/→/F 全屏)。
- 弹幕/歌词自研映射：DanmakuWidget（自绘）。
- 全平台 UI 规则：移动全屏/嵌入；桌面窗口可缩+全屏；expanded 选集侧栏；键盘 Space/←/→/F/Esc；视频用 media_kit 替换 GSY。

---

# 二、核心管理页面

## 5. MainActivity（主页外壳）

- 源文件：`ui/main/MainActivity.kt`
- layout：`activity_main.xml`（ViewPager + BottomNavigation）
- 结构：ViewPager(view_pager_main) 承载 4 Fragment + BottomNavigation(bottom_navigation_view)。
- 4 Tab：书架(BooksFragment/BaseBookshelfFragment)、发现(ExploreFragment)、RSS(RssFragment)、我的(MyFragment)。
- 控件：ViewPager2、BottomNavigationView、TitleBar(各 Fragment 内)。
- 状态：各 Tab 独立 loading/empty/error。
- 交互：Tab 切换、书架长按管理、发现/RSS 列表点击。
- Flutter 映射：go_router shell route + NavigationBar(compact)/NavigationRail(expanded)/NavigationDrawer(large)。
- 全平台 UI 规则：compact 底部导航；expanded+ NavigationRail；large NavigationDrawer + master-detail。

## 6. 书架 Fragment（BooksFragment / BaseBookshelfFragment）

- 源文件：`ui/main/bookshelf/`（BooksFragment、BaseBookshelfFragment、style1/books/BooksFragment）
- layout：`fragment_bookshelf1.xml`、`fragment_bookshelf2.xml`、`fragment_books.xml`、`item_bookshelf_grid*.xml`(5)、`item_bookshelf_list*.xml`(3)、`dialog_bookshelf_config.xml`
- 结构：RecyclerView（网格/列表两种风格 bookshelf1/bookshelf2）+ TitleBar + 书架配置 dialog。
- 控件：FastScrollRecyclerView、GridLayoutManager/LinearLayoutManager、item 网格/列表/分组变体。
- 状态：loading、success、empty(空书架)、error、no network。
- 交互：点击打开书、长按多选/管理、下拉刷新、书架配置(网格/列表/分组/排序)、分组(`dialog_book_group_picker`/`dialog_custom_group`)。
- Flutter 映射：GridView/ListView + Sliver + 多选模式。
- 全平台 UI 规则：compact 网格；expanded 网格列数自适应；large master-detail(书架+详情)。

## 7. BookSourceActivity（书源管理）

- 源文件：`ui/book/source/manage/BookSourceActivity.kt`
- layout：`activity_book_source.xml`、`item_book_source.xml`、`item_source_import.xml`、`dialog_check_source_config.xml`
- 结构：TitleBar + FastScrollRecyclerView(recycler_view) + SelectActionBar(select_action_bar)。
- 控件：FastScrollRecyclerView、SelectActionBar（批量操作）、item_book_source（开关/名称/分组/URL）。
- 状态：loading、success、empty(无书源)、error、disabled(书源禁用)。
- 交互：点击编辑、长按多选、开关启用、批量操作(导入/导出/校验/排序/删除)、搜索过滤、校验(`CheckSourceService`)。
- Flutter 映射：ListView + Sliver + 多选 + Switch。
- 全平台 UI 规则：compact 单列；expanded master-detail(列表+编辑)；右键菜单(编辑/校验/导出)。

## 8. BookSourceEditActivity（书源编辑）—— 高优先级

- 源文件：`ui/book/source/edit/BookSourceEditActivity.kt`
- layout：`activity_book_source_edit.xml`、`item_source_edit*.xml`、`dialog_edit_code.xml`、`dialog_code_view.xml`、`dialog_url_option_edit.xml`
- 结构：
  ```
  TitleBar
  ├─ sp_type (类型 spinner: 文本/音频)
  ├─ 基础信息：bookSourceUrl/Name/Group/bookUrlPattern + checkboxes
  │  (cb_is_enable / cb_is_enable_explore / cb_is_enable_cookie / cb_is_enable_review / cb_is_event_listener / cb_is_custom_button)
  ├─ tab_layout + recycler_view (Tab 分组：搜索/发现/详情/目录/正文/加解密 等规则字段)
  └─ 调试入口 (BookSourceDebugActivity)
  ```
- 控件：TabLayout、RecyclerView（每 Tab 一组规则字段表单 item_source_edit）、Spinner、CheckBox、CodeDialog（JS 编辑）。
- 颜色/字体：表单标准；代码区等宽字体。
- 复杂控件：TabLayout + RecyclerView 表单；内嵌代码编辑(`dialog_edit_code`/CodeDialog，sora)。
- 状态：编辑态、保存中、校验中、错误(规则语法)、JS 调试输出。
- 交互：字段编辑、Tab 切换、点击字段呼代码编辑器、保存(Ctrl+S)、调试、变量(`dialog_variable`)、URL 选项(`dialog_url_option_edit`)。

### 书源编辑重点
1. 表单结构：基础信息 + 分 Tab 规则字段。
2. 规则字段：搜索/发现/详情/目录/正文/加解密/登录 等，每字段含规则字符串 + JS。
3. JS 编辑器：CodeDialog（sora-editor）。
4. 代码高亮：textmate 主题(`assets/textmate`)。
5. 搜索/替换：sora 内置（CodeEditActivity 同款）。
6. 调试输出：BookSourceDebugActivity（日志列表）。
7. 错误定位：调试输出高亮错误行。
8. 桌面快捷键：Ctrl+S 保存、Ctrl+F 搜索、Ctrl+Z 撤销。
9. 桌面多栏：expanded 基础信息(左) + 规则编辑(中) + 调试输出(右)。
10. sora→Flutter 差异：sora 的 textmate 高亮/补全/折叠无等价；用 re_editor + 自研 textmate 主题加载，或降级只读高亮。详见 known_differences。

- 全平台 UI 规则：compact 单列垂直表单；expanded 多列(基础信息/规则/调试)；桌面 Ctrl+S；代码编辑器多列。

## 9. RssSourceActivity（订阅源管理）

- 源文件：`ui/rss/source/manage/RssSourceActivity.kt`
- layout：`activity_rss_source.xml`、`item_rss_source.xml`
- 结构：同 BookSourceActivity（TitleBar + FastScrollRecyclerView + SelectActionBar）。
- 状态/交互：同书源管理（导入/导出/排序/删除/启用）。
- Flutter 映射：同 BookSourceActivity。
- 全平台 UI 规则：同 BookSourceActivity。

## 10. SearchActivity（搜索）

- 源文件：`ui/book/search/SearchActivity.kt`
- layout：`activity_book_search.xml`、`view_search.xml`、`view_search_menu.xml`、`item_search*.xml`、`dialog_search_scope.xml`
- 结构：SearchView(view_search) + 搜索结果 RecyclerView(item_search_list/item_search) + 搜索范围 dialog + 历史关键词(item 历史键)。
- 控件：SearchView、RecyclerView、HistoryKeyAdapter。
- 状态：初始(历史关键词)、loading(多源并发搜索)、success(结果分组)、empty(无结果)、error、no network。
- 交互：输入搜索、历史点击、结果点击(进 BookInfoActivity)、多源并发(SearchModel)、搜索范围、长按结果。
- Flutter 映射：SearchBar + ListView + 多源 Stream。
- 全平台 UI 规则：compact 单列；expanded 多源结果分栏(来源/结果/详情)；键盘 Enter 搜索。

## 11. TocActivity（目录）

- 源文件：`ui/book/toc/TocActivity.kt`
- layout：`activity_chapter_list.xml`、`fragment_chapter_list.xml`、`fragment_bookmark.xml`、`item_chapter_list.xml`、`item_bookmark.xml`
- 结构：Tab(目录/书签) → ChapterListFragment(RecyclerView 章节) + BookmarkFragment(RecyclerView 书签)。
- 控件：TabLayout、RecyclerView、FastScrollRecyclerView。
- 状态：loading、success、empty、error。
- 交互：章节点击跳转、书签点击跳转、长按编辑书签、搜索章节、正反向排序。
- Flutter 映射：TabBar + ListView。
- 全平台 UI 规则：compact 单列；expanded 双栏(目录+书签) 或 阅读页侧栏常驻。

## 12. CacheActivity（缓存）

- 源文件：`ui/book/cache/CacheActivity.kt`
- layout：`activity_cache_book.xml`、`item_download.xml`
- 结构：TitleBar + RecyclerView(缓存任务列表 item_download)。
- 控件：RecyclerView、进度条。
- 状态：loading、缓存中(进度)、success、error、paused。
- 交互：开始/暂停/取消缓存、章节选择(`dialog_select_section_export`)、导出。
- Flutter 映射：ListView + 进度 + 后台服务联动(CacheBookService)。
- 全平台 UI 规则：compact 单列；expanded 列表+详情；后台任务进行中关闭提示。

---

# 三、编辑器与调试页面

## 13. CodeEditActivity（代码编辑）

- 源文件：`ui/code/CodeEditActivity.kt`
- layout：`activity_code_edit.xml`
- 结构：
  ```
  TitleBar
  ├─ editText (sora-editor 代码区)
  ├─ search_group (switch_regex / et_find / btn_close_find / tv_search_result)
  └─ replace_group (et_replace / btn_close_replace / btn_previous / btn_next / btn_replace / btn_replace_all)
  ```
- 控件：sora-editor（CodeEditor）、搜索/替换栏、regex 开关。
- 颜色/字体：代码等宽 + textmate 主题高亮。
- 状态：编辑、搜索结果计数、保存。
- 交互：编辑、Ctrl+F 搜索、替换、正则、上/下一处、全部替换、保存。
- 重点：sora→Flutter（re_editor + textmate 主题自研），搜索/替换/错误定位、桌面 Ctrl+S/Ctrl+F/Ctrl+H、多栏可能。
- 全平台 UI 规则：compact 单列；expanded 代码区横向展开 + 侧栏大纲；桌面快捷键。

## 14. 书源调试 BookSourceDebugActivity / RssSourceDebugActivity

- 源文件：`ui/book/source/debug/BookSourceDebugActivity.kt`、`ui/rss/source/debug/RssSourceDebugActivity.kt`
- layout：`activity_source_debug.xml`、`activity_rss_source_debug.xml`、`item_log.xml`、`item_app_log.xml`
- 结构：TitleBar + 日志 RecyclerView(item_log)。
- 状态：运行中(实时日志)、完成、错误。
- 交互：开始调试、清空、复制日志、点击日志定位。
- Flutter 映射：ListView + Stream 日志。
- 全平台 UI 规则：compact 单列；expanded 调试输入+输出双栏。

## 15. Web 服务控制台入口

- 源文件：`service/WebService.kt`、`web/HttpServer.kt`、`assets/web/`（Vue 控制台）
- 入口：WebTileService（QS 磁贴）/ 设置内开关 / 通知。
- 控制台：浏览器访问内置 HTTP 服务（assets/web Vue 页面），书源编辑/上传书籍/书源调试（WebSocket）。
- Flutter 映射：shelf 后端复用；Vue 前端 assets 复用；桌面端可在应用内用 WebView 嵌入控制台（桌面 WebView 自研 PV）。
- 状态：服务运行中/停止、端口、二维码(`QrCodeActivity`)。
- 全平台 UI 规则：移动用浏览器；桌面可内嵌 WebView 窗口 + 托盘开关。

---

# 四、WebView 类页面

## 16. WebViewActivity

- 源文件：`ui/browser/WebViewActivity.kt`、`ui/widget/webview/*`
- layout：`activity_web_view.xml`、`dialog_web_view.xml`、`dialog_login.xml`
- 结构：TitleBar + web_view_container(custom_web_view) + RefreshProgressBar(progress_bar)。
- 控件：CustomWebView（androidx.webkit）、RefreshProgressBar。
- 状态：loading(进度条)、success、error、no network。
- 交互：前进/后退/刷新/分享/源网址、JS 桥、cookie、UA、长按、文件下载。
- Flutter 映射：移动 webview_flutter；桌面自研 PV(WebView2/WKWebView/WebKitGTK)。
- 全平台 UI 规则：五平台全屏 WebView + 标题栏；桌面键盘快捷(后退 Alt+←)；cookie/JS 桥经 MethodChannel。

## 17. ReadRssActivity（RSS 阅读）

- 源文件：`ui/rss/read/ReadRssActivity.kt`
- layout：`activity_rss_read.xml`（与 WebView 同结构：TitleBar + web_view_container + RefreshProgressBar）
- 控件：CustomWebView（RSS 正文 HTML 渲染 + markwon 预处理）。
- 状态：loading、success、error、no network、empty。
- 交互：阅读、收藏、分享、打开原文、字体/背景。
- Flutter 映射：WebView 或 flutter_markdown（依内容）。
- 全平台 UI 规则：同 WebViewActivity；expanded 可双栏(列表+正文)。

## 18. SourceLoginActivity / WebViewLoginFragment / BackstageWebView

- 源文件：`ui/login/SourceLoginActivity.kt`、`ui/login/WebViewLoginFragment.kt`、`help/http/BackstageWebView.kt`、`widget/dialog/BottomWebViewDialog.kt`
- layout：`activity_source_login.xml`、`fragment_web_view_login.xml`、`dialog_web_view.xml`
- 结构：透明 Activity + WebView 登录页 / BottomWebViewDialog（底部 WebView）/ BackstageWebView（无头抓取）。
- 控件：CustomWebView、验证码(`VerificationCodeActivity`/`dialog_verification_code_view`)。
- 状态：登录中、成功(取 cookie)、失败、验证码。
- 交互：表单填写、JS 桥取 cookie、验证码识别、URL 选项。
- Flutter 映射：移动 webview_flutter + JS 桥取 cookie；桌面自研 PV；BackstageWebView 桌面降级（见 known_differences D09）。
- 全平台 UI 规则：移动透明浮层；桌面模态窗口；cookie 经 MethodChannel 同步到 dio。

---

# 五、文件 / 分享 / 深链入口

## 19. FileAssociationActivity（文件关联）

- 源文件：`ui/association/FileAssociationActivity.kt`
- layout：`activity_translucence.xml`（透明）
- 结构：透明 Activity，接收 VIEW intent（txt/epub/pdf/mobi/azw3/zip/rar/7z），解析后导入书架或打开阅读。
- 状态：解析中、成功、失败(不支持的格式)、permission denied。
- 交互：导入/打开/取消。
- Flutter 映射：app_links/文件关联唤醒主实例 → 路由。
- 全平台 UI 规则：五平台文件类型注册（见 build_and_release_plan）；唤醒已有实例。

## 20. OnLineImportActivity（深链导入）

- 源文件：`ui/association/OnLineImportActivity.kt`
- layout：`activity_translucence.xml`
- 结构：透明 Activity，接收 `legado://`/`yuedu://` 深链，导入书源/订阅源/规则。
- 状态：解析中、确认(`OpenUrlConfirmActivity`)、成功、失败。
- 交互：确认导入/取消。
- Flutter 映射：app_links URL scheme → 路由。
- 全平台 UI 规则：五平台 URL scheme 注册。

## 21. SharedReceiverActivity（PROCESS_TEXT/SEND 分享接收）

- 源文件：`receiver/SharedReceiverActivity.kt`
- layout：`activity_translucence.xml`
- 结构：透明 Activity，接收 PROCESS_TEXT/SEND text/plain（文字处理：搜索/翻译/导入）。
- 交互：选择处理方式。
- Flutter 映射：receive_sharing_intent（移动）/ 桌面自研接收。
- 全平台 UI 规则：移动分享面板；桌面经 URL scheme/剪贴板。

## 22. HandleFileActivity / FileManageActivity（文件选择/管理）

- 源文件：`ui/file/HandleFileActivity.kt`、`ui/file/FileManageActivity.kt`
- layout：`activity_file_manage.xml`、`dialog_file_chooser.xml`、`item_file*.xml`、`item_path_picker.xml`、`item_file_picker.xml`
- 结构：文件浏览器（RecyclerView + 路径选择 item_path_picker）+ 文件选择器 dialog。
- 控件：RecyclerView、DocumentFile/SAF。
- 状态：loading、success、empty、permission denied。
- 交互：浏览/选择/新建目录/导入。
- Flutter 映射：file_picker + 自建文件浏览器。
- 全平台 UI 规则：移动 SAF；桌面原生文件对话框 + 路径栏。

---

# 六、其余 Activity 概览（详见 page_mapping_table.md）

AboutActivity、ReadRecordActivity、BookInfoActivity、BookInfoEditActivity、BookshelfManageActivity、ExploreShowActivity、SearchContentActivity、ReplaceRuleActivity、ReplaceEditActivity、TxtTocRuleActivity、DictRuleActivity、RuleSubActivity、RssSortActivity、RssFavoritesActivity、AllBookmarkActivity、ImportBookActivity、RemoteBookActivity、QrCodeActivity、ConfigActivity、WelcomeActivity、VerificationCodeActivity、OpenUrlConfirmActivity、DonateActivity、ArrangeBookActivity。
（每页提取细节留待实现批次；本阶段确保 page_mapping_table 索引齐全。）

## 通用状态组件映射
- `view_loading.xml` → LoadingWidget
- `view_error.xml` → ErrorWidget（含重试）
- `view_load_more.xml` → LoadMoreWidget
- `view_refresh_recycler.xml` → RefreshRecyclerWidget（SwipeRefresh + RecyclerView）
- `view_title_bar.xml`/`view_title_bar_dark.xml` → TitleBar Widget
- `view_toast.xml` → ToastWidget
- `popup_*` → PopupMenu/ContextMenu

## 需要截图确认的视觉细节汇总
- ReadBookActivity 阅读配色/默认字号/行距/段距具体值（ReadBookConfig）。
- 各页面具体 dp 间距、圆角、阴影值（部分在 layout 内硬编码，未全提取）。
- 主题色具体值（ThemeStore 自定义主题）。
- 翻页动画参数（仿真翻页曲线/阴影）。
- 弹幕/歌词渲染样式。
- sora-editor 高亮主题配色（textmate JSON 已有，渲染效果需截图）。

---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减。下列 UI 规格**移出迁移范围**；ReadBookActivity 收敛为纯文本阅读。

## Out of scope 页面/组件（不迁移）
- ReadMangaActivity（漫画）、AudioPlayActivity（音频）、VideoPlayerActivity（视频）及其 §1-2、§3-4 相关规格整体 out-of-scope。
- 漫画缩放/双页/Webtoon、视频弹幕、音频歌词、音视频悬浮播放、独立音视频播放快捷键、TTS 朗读控制、朗读进度高亮、朗读后台通知、朗读 MediaSession 控制——全部移除。

## ReadBookActivity 收敛（仅文本阅读，保留项）
- 文本排版、分页、翻页（6 delegate）、滚动模式、章节切换、目录呼出、进度条、亮度调节、字体/字号/行距/段距、背景/主题/夜间模式。
- 选区/复制/标注（若原功能不依赖 TTS 则保留）。
- **搜索定位高亮 / 书签高亮 / 选区高亮：保留（非 TTS）**。
- **朗读/TTS 联动与朗读句高亮：out-of-scope（移除）**。
- 桌面端键盘翻页、鼠标滚轮、窗口缩放后文本重排：保留。
- 阅读菜单中朗读入口（fabReadAloud 等）：out-of-scope，移除。
- ReadMenu 朗读相关 Dialog（dialog_read_aloud/simulated_reading/auto_read 中纯朗读部分）：out-of-scope。

## 仍保留页面（核心链路）
MainActivity/书架、SearchActivity、BookInfoActivity、TocActivity、BookSourceActivity、BookSourceEditActivity、CodeEditActivity、CacheActivity、ImportBookActivity、WebViewActivity（书源登录/调试）、SourceLoginActivity、ConfigActivity（阅读设置+书源+备份，移除音视频/TTS 设置项）、备份恢复相关。

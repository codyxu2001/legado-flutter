# 页面映射表 — Android → Flutter 迁移

> 阶段：第三阶段（android-ui-parity）
> 覆盖：42 Activity / 10 页面 Fragment / ~30 DialogFragment / 216 XML layout。
> 字段：Android 源 → Flutter 处理（独立页/子页/弹窗/Tab/BottomSheet/组件）→ 状态 → 交互 → 优先级。
> 优先级：P0 核心(阅读/书架/书源/搜索) / P1 管理 / P2 工具/入口 / P3 辅助。

## 1. Activity → Flutter 页面映射

| # | Android Activity | 源路径(ui/) | Flutter 处理 | 关键状态 | 关键交互 | 优先级 |
|---|---|---|---|---|---|---|
| 1 | WelcomeActivity | welcome/ | 独立启动页(splash) | 初始化 | 跳主页 | P2 |
| 2 | MainActivity | main/ | Shell route(NavBar/Rail/Drawer) | 各 Tab 独立 | Tab 切换 | P0 |
| 3 | ReadBookActivity | book/read/ | 独立全屏页(自研阅读引擎) | loading/success/empty/error/no-net/perm | 翻页/菜单/选中/朗读 | P0 |
| 4 | ReadMangaActivity | book/manga/ | 独立全屏页(自研漫画滚动) | loading/error/retry/empty | 滚动/缩放/翻页 | P0 |
| 5 | AudioPlayActivity | book/audio/ | 独立页(MediaSession) | loading/playing/error | 播放/进度/倍速/歌词 | P1 |
| 6 | VideoPlayerActivity | video/ | 独立页(media_kit) | loading/playing/error/end | 播放/弹幕/选集/悬浮 | P1 |
| 7 | BookInfoActivity | book/info/ | 独立页 | loading/empty/error | 加书架/详情/目录 | P0 |
| 8 | BookInfoEditActivity | book/info/edit/ | 独立页(表单) | 编辑/保存 | 编辑书籍信息 | P2 |
| 9 | BookSourceActivity | book/source/manage/ | 独立页(列表+多选) | loading/empty/disabled | 编辑/批量/校验 | P0 |
| 10 | BookSourceEditActivity | book/source/edit/ | 独立页(Tab 表单+代码) | 编辑/保存/调试 | 字段/JS/调试 | P0 |
| 11 | BookSourceDebugActivity | book/source/debug/ | 独立页(日志) | 运行/完成/error | 调试/清空/复制 | P1 |
| 12 | RssSourceActivity | rss/source/manage/ | 独立页(列表+多选) | loading/empty/disabled | 编辑/批量/导入导出 | P1 |
| 13 | RssSourceEditActivity | rss/source/edit/ | 独立页(表单+代码) | 编辑/保存 | 字段/JS | P1 |
| 14 | RssSourceDebugActivity | rss/source/debug/ | 独立页(日志) | 运行/完成 | 调试/清空 | P2 |
| 15 | RuleSubActivity | rss/subscription/ | 独立页(列表) | loading/empty | 订阅/导入 | P2 |
| 16 | SearchActivity | book/search/ | 独立页 | loading/empty/error | 搜索/历史/多源 | P0 |
| 17 | SearchContentActivity | book/searchContent/ | 独立页 | loading/empty | 正文搜索 | P2 |
| 18 | TocActivity | book/toc/ | 独立页(Tab 目录/书签) | loading/empty | 跳章/书签 | P0 |
| 19 | CacheActivity | book/cache/ | 独立页(任务列表) | 缓存中/error/paused | 开始/暂停/导出 | P1 |
| 20 | BookshelfManageActivity | book/manage/ | 独立页(管理) | loading/empty | 批量管理 | P1 |
| 21 | ExploreShowActivity | book/explore/ | 独立页(发现结果) | loading/empty | 列表/详情 | P1 |
| 22 | AllBookmarkActivity | book/bookmark/ | 独立页(书签列表) | loading/empty | 跳转/编辑 | P2 |
| 23 | ImportBookActivity | book/import/local/ | 独立页(文件浏览) | loading/empty/perm | 选择/导入 | P1 |
| 24 | RemoteBookActivity | book/import/remote/ | 独立页(WebDav 浏览) | loading/empty/error | 远程导入 | P2 |
| 25 | TxtTocRuleActivity | book/toc/rule/ | 独立页(列表) | loading/empty | 编辑/导入 | P2 |
| 26 | ReplaceRuleActivity | replace/ | 独立页(列表) | loading/empty/disabled | 编辑/启用 | P2 |
| 27 | ReplaceEditActivity | replace/edit/ | 独立页(表单) | 编辑/保存 | 编辑替换规则 | P2 |
| 28 | DictRuleActivity | dict/rule/ | 独立页(列表) | loading/empty | 编辑字典规则 | P2 |
| 29 | CodeEditActivity | code/ | 独立页(sora 编辑器) | 编辑/搜索 | 编辑/搜索替换 | P1 |
| 30 | WebViewActivity | browser/ | 独立页(WebView) | loading/error/no-net | 浏览/分享/JS桥 | P1 |
| 31 | ReadRssActivity | rss/read/ | 独立页(WebView/Markdown) | loading/empty/error | 阅读/收藏/分享 | P1 |
| 32 | SourceLoginActivity | login/ | 模态页(WebView 登录) | 登录/验证码/error | 登录/取cookie | P1 |
| 33 | QrCodeActivity | qrcode/ | 独立页(扫码) | 扫描/识别 | 扫码/生成 | P2 |
| 34 | ConfigActivity | config/ | 独立页(设置) | — | Preference 配置 | P1 |
| 35 | AboutActivity | about/ | 独立页 | — | 关于/更新/捐赠 | P3 |
| 36 | ReadRecordActivity | about/ | 独立页(阅读记录图表) | loading/empty | 记录展示 | P3 |
| 37 | FileManageActivity | file/ | 独立页(文件浏览) | loading/empty/perm | 浏览/选择 | P2 |
| 38 | HandleFileActivity | file/ | 透明页(文件选择) | — | 选择文件 | P2 |
| 39 | FileAssociationActivity | association/ | 透明页(文件关联入口) | 解析/error/perm | 导入/打开 | P2 |
| 40 | OnLineImportActivity | association/ | 透明页(深链入口) | 解析/确认/error | 确认导入 | P2 |
| 41 | VerificationCodeActivity | association/ | 透明页(验证码) | 输入 | 验证码输入 | P3 |
| 42 | OpenUrlConfirmActivity | association/ | 透明页(跳转确认) | 确认 | 确认打开URL | P3 |
| — | SharedReceiverActivity | receiver/ | 透明页(分享入口) | — | 文字处理 | P2 |
| — | Launcher1..7 | welcome/ | activity-alias 多图标 | — | 启动入口 | P3 |

> DonateActivity、ArrangeBookActivity 为辅助页（P3）。

## 2. Fragment → Flutter 处理映射

| # | Fragment | 所属 Activity | layout | Flutter 处理 | 优先级 |
|---|---|---|---|---|---|
| 1 | BaseBookshelfFragment | MainActivity(Tab 书架) | fragment_bookshelf1/2 | 组件（书架 Tab 内容） | P0 |
| 2 | BooksFragment(style1) | MainActivity(书架) | fragment_books | 组件（书架列表/网格） | P0 |
| 3 | ExploreFragment | MainActivity(Tab 发现) | fragment_explore | 组件（发现 Tab） | P1 |
| 4 | RssFragment | MainActivity(Tab RSS) | fragment_rss | 组件（RSS Tab） | P1 |
| 5 | MyFragment | MainActivity(Tab 我的) | fragment_my_config | 组件（我的 Tab） | P1 |
| 6 | ChapterListFragment | TocActivity | fragment_chapter_list | 组件（目录 Tab）/ 阅读侧栏 | P0 |
| 7 | BookmarkFragment | TocActivity | fragment_bookmark | 组件（书签 Tab） | P2 |
| 8 | RssArticlesFragment | RssSortActivity | fragment_rss_articles | 组件（RSS 条目列表） | P1 |
| 9 | RssFavoritesFragment | RssFavoritesActivity | fragment_rss_articles | 组件（RSS 收藏） | P2 |
| 10 | WebViewLoginFragment | SourceLoginActivity | fragment_web_view_login | 组件（WebView 登录）/ 模态 | P1 |

> Fragment 在 Flutter 中多数退化为「组件/Tab 内容/侧栏」而非独立路由页；master-detail 时可作子页。

## 3. DialogFragment → Flutter 处理映射（~30）

| Dialog | 源 | layout | Flutter 处理 | 优先级 |
|---|---|---|---|---|
| AddToBookshelfDialog | widget/dialog | dialog_add_to_bookshelf | Dialog(加入书架/分组选择) | P1 |
| BookmarkDialog | book/read | dialog_bookmark | Dialog(添加书签) | P1 |
| BottomWebViewDialog | widget/dialog | dialog_web_view | BottomSheet(WebView) | P1 |
| ChangeBookSourceDialog | book/read | dialog_book_change_source | Dialog(换源) | P0 |
| ChangeChapterSourceDialog | book/read | dialog_chapter_change_source | Dialog(换目录源) | P1 |
| ChangeCoverDialog | book/info | dialog_change_cover | Dialog(换封面) | P2 |
| ChangeThemeDialog | book/read | dialog_edit_change_theme | Dialog(切换主题) | P1 |
| CodeDialog | widget/dialog | dialog_edit_code | Dialog(代码编辑 sora) | P0 |
| DictDialog | book/read | dialog_dict | Dialog(字典) | P2 |
| DictRuleEditDialog | dict | dialog_dict_rule_edit | Dialog(字典规则编辑) | P2 |
| GroupEditDialog | main/bookshelf | dialog_book_group_edit | Dialog(分组编辑) | P1 |
| GroupSelectDialog | main/bookshelf | dialog_book_group_picker | Dialog(分组选择) | P1 |
| HttpTtsEditDialog | widget/dialog | dialog_http_tts_edit | Dialog(HTTP TTS 编辑) | P2 |
| ImportBookSourceDialog | book/source | dialog_check_source_config | Dialog(导入书源) | P1 |
| Import*Dialog(订阅/替换/TTS/字典/Txt规则/主题/直链) | 各 | dialog_* | Dialog(导入) | P2 |
| OpenUrlConfirmDialog | association | dialog_open_url_confirm | Dialog(跳转确认) | P3 |
| PageKeyDialog | book/read | dialog_page_key | Dialog(翻页按键配置) | P2 |
| PhotoDialog | widget/dialog | dialog_photo_view | Dialog(图片查看) | P2 |
| ReadRecordDialog | about | dialog_read_record | Dialog(阅读记录) | P3 |
| RssFavoritesDialog | rss/favorites | dialog_rss_favorite_config | Dialog(RSS 收藏配置) | P2 |
| ServerConfigDialog | web/config | dialog_webdav_server | Dialog(WebDav/服务器配置) | P1 |
| SpeakEngineDialog | book/audio | dialog_read_aloud | Dialog(朗读引擎选择) | P1 |
| TextDialog/TextListDialog/VariableDialog | widget/dialog | dialog_text_view/dialog_recycler_view/dialog_variable | Dialog(文本/列表/变量) | P2 |
| TxtTocRuleDialog/EditDialog | book/toc | dialog_toc_regex* | Dialog(Txt 规则) | P2 |
| UpdateDialog | help/update | dialog_update | Dialog(应用更新) | P2 |
| VerificationCodeDialog | association | dialog_verification_code_view | Dialog(验证码) | P3 |
| WaitDialog | widget/dialog | dialog_wait | Dialog(等待) | P3 |
| 阅读样式/边距/背景/自动/仿真 | book/read | dialog_read_book_style/read_padding/read_bg_text/auto_read/simulated_reading | Dialog(阅读设置组) | P0 |
| 视频设置/选集/倍速 | video | dialog_video_settings/switch_episode_video/switch_speed_video | Dialog(视频设置) | P1 |
| 漫画滤镜/电子墨水/页脚 | book/manga | dialog_manga_* | Dialog(漫画设置) | P1 |
| 书架配置 | main/bookshelf | dialog_bookshelf_config | Dialog(书架配置) | P1 |
| 字体选择 | widget/dialog | dialog_font_select | Dialog(字体选择) | P1 |
| 图片模糊/提示配置/点击动作/封面规则/直链上传/多文本编辑/URL选项/章节选择导出/搜索范围/源选择 | 各 | dialog_* | Dialog(各配置) | P2 |

> 60 个 dialog_ layout 与上述 Dialog 大致一一对应；Flutter 中统一用 showDialog/BottomSheet 组件化。

## 4. 216 XML Layout 分类索引

### 4.1 activity_ (40) — 页面布局
activity_about, activity_all_bookmark, activity_arrange_book, activity_audio_play, activity_book_info_edit, activity_book_info, activity_book_read, activity_book_search, activity_book_source_edit, activity_book_source, activity_cache_book, activity_chapter_list, activity_code_edit, activity_config, activity_dict_rule, activity_donate, activity_explore_show, activity_file_manage, activity_import_book, activity_main, activity_manga, activity_qrcode_capture, activity_read_record, activity_replace_edit, activity_replace_rule, activity_rss_artivles, activity_rss_favorites, activity_rss_read, activity_rss_source_debug, activity_rss_source_edit, activity_rss_source, activity_rule_sub, activity_search_content, activity_source_debug, activity_source_login, activity_translucence(透明入口), activity_txt_toc_rule, activity_video_player, activity_web_view, activity_welcome.

### 4.2 fragment_ (10)
fragment_bookmark, fragment_bookshelf1, fragment_bookshelf2, fragment_books, fragment_chapter_list, fragment_explore, fragment_my_config, fragment_rss_articles, fragment_rss, fragment_web_view_login.

### 4.3 dialog_ (60) — 见 §3 对应 Dialog。

### 4.4 view_ 自定义控件 (25) — 组件化
view_action_button, view_book_intro(书籍简介), view_book_page(阅读页委托), view_detail_seek_bar, view_dynamic, view_error(错误态), view_fastscroller, view_icon, view_loading, view_load_more, view_manga_menu, view_navigation_badge, view_preference(_category/_seekbar)(Preference 项), view_read_menu(阅读菜单), view_refresh_recycler(下拉刷新+列表), view_search(_menu), view_select_action_bar(批量操作栏), view_tab_layout(_min), view_title_bar(_dark), view_toast.

### 4.5 item_ adapter 项 (67) — 列表项组件
书架：item_bookshelf_grid/list(+2/group 变体 共8)；书源：item_book_source, item_source_edit, item_source_edit_check_box, item_source_import；搜索：item_search, item_search_list, item_find_book；章节：item_chapter_list；书签：item_bookmark；RSS：item_rss(_article_1..4/_article/_read_record/_source)；规则：item_replace_rule, item_txt_toc_rule, item_toc_regex, item_dict_rule, item_rule_sub, item_http_tts；书籍：item_book_file_import, item_import_book, item_book_manga_page, item_book_manga_edge, item_cover；通用：item_text(_common), item_1line_text(_and_close/_and_del), item_check_box, item_radio_button, item_selector_single, item_fillet_*(3), item_spinner_dropdown, item_path_picker, item_file(_picker), item_group_*(select/manage), item_server_select, item_theme_config, item_read_record, item_read_style, item_font, item_bg_image, item_arrange_book, item_book_group_manage, item_download, item_log, item_app_log, item_icon_preference, item_video_chapter(_volume).

### 4.6 弹窗/视频/其他
floating_video_player, layout_loading_dialog, popup_action(_menu), popup_keyboard_tool, popup_seek_bar, switch_episode_video_dialog, switch_speed_video_dialog, switch_video_dialog_item, video_layout_controller(_full), video_layout_controller, video_layout_floating, video_player_control.

## 5. 资源到 Flutter asset/theme 映射

| Android 资源 | Flutter 映射 |
|---|---|
| drawable(188) | assets/images + IconTheme（VectorDrawable→SVG/IconFont 逐个转换） |
| mipmap(13, 含 launcher1..7) | flutter_launcher_icons 五平台生成 |
| colors.xml | ColorScheme + 自定义 Color 常量 |
| dimens.xml | 间距/字号常量 |
| styles.xml | ThemeData + TextStyle |
| assets/bg(背景图) | 阅读背景 assets |
| assets/font | 阅读字体 assets |
| assets/textmate | 代码高亮主题 assets（re_editor 加载） |
| assets/web | Web 控制台 assets（复用） |
| assets/defaultData | 内置书源等 assets |
| res/xml/pref_* | Flutter 设置页（自建 Preference 组件） |
| anim(待确认) | Flutter Animation/Transition |

## 6. 待补全（实现批次逐页细化）
- 其余 Activity（§1 P2/P3）的逐页结构树、状态、交互。
- 各 dialog_ layout 内字段细节。
- VectorDrawable → SVG/IconFont 的逐图标转换清单。
- anim 动画资源清单（待确认）。
- 各页具体 dp/颜色硬编码值（需截图确认）。

---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减。下列页面状态改为 **Out of scope / 不迁移**，保留索引便于追踪。原因：本轮 Flutter 全平台版本只保留找书、管理书、文本阅读链路。

| 页面/组件 | 原优先级 | 新状态 | 原因 |
|---|---|---|---|
| ReadMangaActivity | P0 | Out of scope | 漫画不迁移 |
| AudioPlayActivity | P1 | Out of scope | 音频不迁移 |
| VideoPlayerActivity | P1 | Out of scope | 视频不迁移 |
| ReadRecordActivity(朗读记录) | P3 | Out of scope（若纯朗读记录） | TTS/朗读不迁移；阅读时长记录若共享则保留待确认 |
| RssSortActivity/ReadRssActivity/RssFavoritesActivity/RssSourceActivity/Edit/Debug | P1/P2 | Out of scope（RSS 非文本阅读链路，本轮不迁移） | 本轮只保留找书/管理书/文本阅读 |
| DictRuleActivity | P2 | Out of scope | 字典非核心链路 |
| RuleSubActivity | P2 | Out of scope | 规则订阅非核心 |
| 弹幕/歌词 Dialog/组件 | — | Out of scope | 弹幕/歌词不迁移 |
| TTS/朗读 Dialog（dialog_read_aloud/auto_read/simulated_reading 朗读部分） | — | Out of scope | TTS/朗读不迁移 |
| 视频设置/选集/倍速 Dialog | — | Out of scope | 视频不迁移 |
| 漫画 Dialog（dialog_manga_*） | — | Out of scope | 漫画不迁移 |

## 保留页面（核心链路，优先级不变）
MainActivity/书架 Fragment、SearchActivity、BookInfoActivity、BookInfoEditActivity、BookSourceActivity、BookSourceEditActivity、BookSourceDebugActivity、SearchContentActivity、TocActivity、CacheActivity、BookshelfManageActivity、ExploreShowActivity、AllBookmarkActivity、ImportBookActivity、RemoteBookActivity、TxtTocRuleActivity、ReplaceRuleActivity、ReplaceEditActivity、CodeEditActivity、WebViewActivity、SourceLoginActivity、ConfigActivity、WelcomeActivity、FileAssociationActivity、OnLineImportActivity、SharedReceiverActivity、HandleFileActivity、FileManageActivity、AboutActivity、QrCodeActivity(Web服务用)。

> ReadBookActivity：保留，但收敛为纯文本阅读（见 ui_parity_spec v2）。

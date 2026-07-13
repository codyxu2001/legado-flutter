/// PreferKey 常量映射。
///
/// 与原 Android `io.legado.app.constant.PreferKey` 一一对应。
/// 范围 v2：仅「找书 → 书源管理 → 书籍管理 → 文本阅读」。
/// TTS / 音视频 / 漫画 / RSS / 字典 / 规则订阅设置 key 标记为
/// [PreferKeyScope.outOfScope]，不进入正式配置 API。
/// 用途不确定的 key 标记为 [PreferKeyScope.deferred]，不猜测用途。
///
/// 约束：
/// 1. key 字符串必须稳定，后续版本不得随意改名。
/// 2. 每个 key 必须唯一（由 `prefer_keys_test.dart` 验证）。
/// 3. 敏感配置（WebDAV 密码等）必须进入 [SecureSettingsStore]，
///    不得写入普通 [SettingsStore]。
class PreferKey {
  const PreferKey._(this.value, this.scope, {this.defaultValue, this.note});

  /// SharedPreferences 存储键字符串。
  final String value;

  /// 配置范围分类。
  final PreferKeyScope scope;

  /// 默认值（仅普通 / 敏感配置使用）。
  final Object? defaultValue;

  /// 备注。
  final String? note;

  // ===== 通用应用配置（inScope / normal） =====

  /// 语言。
  static const language = PreferKey._(
    'language',
    PreferKeyScope.normal,
    defaultValue: '',
    note: 'AppConfig.language',
  );

  /// 字体缩放。
  static const fontScale = PreferKey._(
    'fontScale',
    PreferKeyScope.normal,
    defaultValue: 1.0,
    note: 'AppConfig.fontScale',
  );

  /// 主题模式 (0/1/2/3, 对应 Android AppConfig.themeMode)。
  static const themeMode = PreferKey._(
    'themeMode',
    PreferKeyScope.normal,
    defaultValue: '0',
    note: 'AppConfig.themeMode',
  );

  /// User-Agent。
  static const userAgent = PreferKey._(
    'userAgent',
    PreferKeyScope.normal,
    defaultValue: '',
    note: 'AppConfig.userAgent',
  );

  /// 自定义 hosts (JSON)。
  static const customHosts = PreferKey._(
    'customHosts',
    PreferKeyScope.normal,
    defaultValue: '',
    note: 'AppConfig.customHosts',
  );

  /// 编辑主题索引（日间）。
  static const editTheme = PreferKey._(
    'editTheme',
    PreferKeyScope.normal,
    defaultValue: 0,
    note: 'AppConfig.editTheme',
  );

  /// 编辑主题索引（夜间）。
  static const editThemeDark = PreferKey._(
    'editThemeDark',
    PreferKeyScope.normal,
    defaultValue: 0,
    note: 'AppConfig.editThemeDark',
  );

  /// 编辑主题跟随系统。
  static const editTemeAuto = PreferKey._(
    'editTemeAuto',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.editTemeAuto',
  );

  /// 是否使用默认封面。
  static const useDefaultCover = PreferKey._(
    'useDefaultCover',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.useDefaultCover',
  );

  /// 是否记录日志。
  static const recordLog = PreferKey._(
    'recordLog',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.recordLog',
  );

  /// 阅读正文两端对齐。
  static const textFullJustify = PreferKey._(
    'textFullJustify',
    PreferKeyScope.normal,
    defaultValue: true,
    note: 'ReadBookConfig.textFullJustify',
  );

  /// 阅读正文底部对齐。
  static const textBottomJustify = PreferKey._(
    'textBottomJustify',
    PreferKeyScope.normal,
    defaultValue: true,
    note: 'ReadBookConfig.textBottomJustify',
  );

  /// 阅读正文转半角/排版优化。
  static const readBodyToLh = PreferKey._(
    'readBodyToLh',
    PreferKeyScope.normal,
    defaultValue: true,
    note: 'ReadBookConfig.readBodyToLh',
  );

  /// 中文排版。
  static const useZhLayout = PreferKey._(
    'useZhLayout',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'ReadBookConfig.useZhLayout',
  );

  /// 系统字体索引。
  static const systemTypefaces = PreferKey._(
    'system_typefaces',
    PreferKeyScope.normal,
    defaultValue: 0,
    note: 'AppConfig.systemTypefaces',
  );

  /// 抗锯齿。
  static const antiAlias = PreferKey._(
    'antiAlias',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.useAntiAlias',
  );

  /// 自动阅读速度（用于自动滚动翻页，非 TTS）。
  static const autoReadSpeed = PreferKey._(
    'autoReadSpeed',
    PreferKeyScope.normal,
    defaultValue: 10,
    note: 'ReadBookConfig.autoReadSpeed（自动滚动，非 TTS）',
  );

  /// 共享排版配置。
  static const shareLayout = PreferKey._(
    'shareLayout',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'ReadBookConfig.shareLayout',
  );

  /// 当前阅读排版样式索引。
  static const readStyleSelect = PreferKey._(
    'readStyleSelect',
    PreferKeyScope.normal,
    defaultValue: 0,
    note: 'ReadBookConfig.readStyleSelect',
  );

  /// 隐藏状态栏。
  static const hideStatusBar = PreferKey._(
    'hideStatusBar',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'ReadBookConfig.hideStatusBar',
  );

  /// 隐藏导航栏。
  static const hideNavigationBar = PreferKey._(
    'hideNavigationBar',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'ReadBookConfig.hideNavigationBar',
  );

  /// 文本可选。
  static const textSelectAble = PreferKey._(
    'selectText',
    PreferKeyScope.normal,
    defaultValue: true,
    note: 'AppConfig.textSelectAble',
  );

  /// 无动画滚动翻页。
  static const noAnimScrollPage = PreferKey._(
    'noAnimScrollPage',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.noAnimScrollPage',
  );

  /// 亮度（日间）。
  static const brightness = PreferKey._(
    'brightness',
    PreferKeyScope.normal,
    defaultValue: 100,
    note: 'AppConfig.readBrightness（日间）',
  );

  /// 亮度（夜间）。
  static const nightBrightness = PreferKey._(
    'nightBrightness',
    PreferKeyScope.normal,
    defaultValue: 100,
    note: 'AppConfig.readBrightness（夜间）',
  );

  /// 显示亮度调节条。
  static const showBrightnessView = PreferKey._(
    'showBrightnessView',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.showBrightnessView',
  );

  /// 双页横向阅读。
  static const doublePageHorizontal = PreferKey._(
    'doubleHorizontalPage',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.doublePageHorizontal',
  );

  /// 阅读时 URL 在浏览器打开。
  static const readUrlOpenInBrowser = PreferKey._(
    'readUrlInBrowser',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.readUrlInBrowser',
  );

  /// 阅读页点击区域：左上。
  static const clickActionTL = PreferKey._(
    'clickActionTopLeft',
    PreferKeyScope.normal,
    defaultValue: 2,
    note: 'AppConfig.clickActionTL',
  );

  /// 阅读页点击区域：上中。
  static const clickActionTC = PreferKey._(
    'clickActionTopCenter',
    PreferKeyScope.normal,
    defaultValue: 2,
    note: 'AppConfig.clickActionTC',
  );

  /// 阅读页点击区域：右上。
  static const clickActionTR = PreferKey._(
    'clickActionTopRight',
    PreferKeyScope.normal,
    defaultValue: 1,
    note: 'AppConfig.clickActionTR',
  );

  /// 阅读页点击区域：左中。
  static const clickActionML = PreferKey._(
    'clickActionMiddleLeft',
    PreferKeyScope.normal,
    defaultValue: 2,
    note: 'AppConfig.clickActionML',
  );

  /// 阅读页点击区域：中间。
  static const clickActionMC = PreferKey._(
    'clickActionMiddleCenter',
    PreferKeyScope.normal,
    defaultValue: 0,
    note: 'AppConfig.clickActionMC',
  );

  /// 阅读页点击区域：右中。
  static const clickActionMR = PreferKey._(
    'clickActionMiddleRight',
    PreferKeyScope.normal,
    defaultValue: 1,
    note: 'AppConfig.clickActionMR',
  );

  /// 阅读页点击区域：左下。
  static const clickActionBL = PreferKey._(
    'clickActionBottomLeft',
    PreferKeyScope.normal,
    defaultValue: 2,
    note: 'AppConfig.clickActionBL',
  );

  /// 阅读页点击区域：下中。
  static const clickActionBC = PreferKey._(
    'clickActionBottomCenter',
    PreferKeyScope.normal,
    defaultValue: 1,
    note: 'AppConfig.clickActionBC',
  );

  /// 阅读页点击区域：右下。
  static const clickActionBR = PreferKey._(
    'clickActionBottomRight',
    PreferKeyScope.normal,
    defaultValue: 1,
    note: 'AppConfig.clickActionBR',
  );

  /// 书架布局。
  static const bookshelfLayout = PreferKey._(
    'bookshelfLayout',
    PreferKeyScope.normal,
    defaultValue: 0,
    note: 'AppConfig.bookshelfLayout',
  );

  /// 书架排序。
  static const bookshelfSort = PreferKey._(
    'bookshelfSort',
    PreferKeyScope.normal,
    defaultValue: 0,
    note: 'AppConfig.bookshelfSort',
  );

  /// 显示未读。
  static const showUnread = PreferKey._(
    'showUnread',
    PreferKeyScope.normal,
    defaultValue: true,
    note: 'AppConfig.showUnread',
  );

  /// 显示书名。
  static const showBooknameLayout = PreferKey._(
    'showBooknameLayout',
    PreferKeyScope.normal,
    defaultValue: 0,
    note: 'AppConfig.showBookname',
  );

  /// 书架边距。
  static const bookshelfMargin = PreferKey._(
    'bookshelfMargin',
    PreferKeyScope.normal,
    defaultValue: 12,
    note: 'AppConfig.bookshelfMargin',
  );

  /// 书架分组样式。
  static const bookGroupStyle = PreferKey._(
    'bookGroupStyle',
    PreferKeyScope.normal,
    defaultValue: 0,
    note: 'AppConfig.bookGroupStyle',
  );

  /// 保存 Tab 位置。
  static const saveTabPosition = PreferKey._(
    'saveTabPosition',
    PreferKeyScope.normal,
    defaultValue: 0,
    note: 'AppConfig.saveTabPosition',
  );

  /// 显示发现页。
  static const showDiscovery = PreferKey._(
    'showDiscovery',
    PreferKeyScope.normal,
    defaultValue: true,
    note: 'AppConfig.showDiscovery',
  );

  /// 线程数。
  static const threadCount = PreferKey._(
    'threadCount',
    PreferKeyScope.normal,
    defaultValue: 32,
    note: 'AppConfig.threadCount',
  );

  /// 同步阅读进度。
  static const syncBookProgress = PreferKey._(
    'syncBookProgress',
    PreferKeyScope.normal,
    defaultValue: true,
    note: 'AppConfig.syncBookProgress',
  );

  /// 增强同步阅读进度。
  static const syncBookProgressPlus = PreferKey._(
    'syncBookProgressPlus',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.syncBookProgressPlus',
  );

  /// 启用阅读记录。
  static const enableReadRecord = PreferKey._(
    'enableReadRecord',
    PreferKeyScope.normal,
    defaultValue: true,
    note: 'AppConfig.enableReadRecord',
  );

  /// 目录 UI 使用净化规则。
  static const tocUiUseReplace = PreferKey._(
    'tocUiUseReplace',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.tocUiUseReplace',
  );

  /// 目录统计字数。
  static const tocCountWords = PreferKey._(
    'tocCountWords',
    PreferKeyScope.normal,
    defaultValue: true,
    note: 'AppConfig.tocCountWords',
  );

  /// 预下载数量。
  static const preDownloadNum = PreferKey._(
    'preDownloadNum',
    PreferKeyScope.normal,
    defaultValue: 2,
    note: 'AppConfig.preDownloadNum',
  );

  /// 换源检查作者。
  static const changeSourceCheckAuthor = PreferKey._(
    'changeSourceCheckAuthor',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.changeSourceCheckAuthor',
  );

  /// 换源加载目录。
  static const changeSourceLoadToc = PreferKey._(
    'changeSourceLoadToc',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.changeSourceLoadToc',
  );

  /// 换源加载详情。
  static const changeSourceLoadInfo = PreferKey._(
    'changeSourceLoadInfo',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.changeSourceLoadInfo',
  );

  /// 换源加载字数。
  static const changeSourceLoadWordCount = PreferKey._(
    'changeSourceLoadWordCount',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.changeSourceLoadWordCount',
  );

  /// 自动换源。
  static const autoChangeSource = PreferKey._(
    'autoChangeSource',
    PreferKeyScope.normal,
    defaultValue: true,
    note: 'AppConfig.autoChangeSource',
  );

  /// 导出字符集。
  static const exportCharset = PreferKey._(
    'exportCharset',
    PreferKeyScope.normal,
    defaultValue: 'UTF-8',
    note: 'AppConfig.exportCharset',
  );

  /// 导出使用净化规则。
  static const exportUseReplace = PreferKey._(
    'exportUseReplace',
    PreferKeyScope.normal,
    defaultValue: true,
    note: 'AppConfig.exportUseReplace',
  );

  /// 导出无章节名。
  static const exportNoChapterName = PreferKey._(
    'exportNoChapterName',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.exportNoChapterName',
  );

  /// 启用自定义导出。
  static const enableCustomExport = PreferKey._(
    'enableCustomExport',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.enableCustomExport',
  );

  /// 导出类型。
  static const exportType = PreferKey._(
    'exportType',
    PreferKeyScope.normal,
    defaultValue: 0,
    note: 'AppConfig.exportType',
  );

  /// 导出图片文件。
  static const exportPictureFile = PreferKey._(
    'exportPictureFile',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.exportPictureFile',
  );

  /// 导出至 WebDAV。
  static const exportToWebDav = PreferKey._(
    'webDavCacheBackup',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.exportToWebDav',
  );

  /// 简繁转换类型。
  static const chineseConverterType = PreferKey._(
    'chineseConverterType',
    PreferKeyScope.normal,
    defaultValue: 0,
    note: 'AppConfig.chineseConverterType',
  );

  /// 精度搜索。
  static const precisionSearch = PreferKey._(
    'precisionSearch',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.precisionSearch',
  );

  /// 屏幕方向。
  static const screenOrientation = PreferKey._(
    'screenOrientation',
    PreferKeyScope.normal,
    defaultValue: '',
    note: 'AppConfig.screenOrientation',
  );

  /// 自动刷新。
  static const autoRefresh = PreferKey._(
    'auto_refresh',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.autoRefreshBook',
  );

  /// 只更新已读。
  static const onlyUpdateRead = PreferKey._(
    'onlyUpdateRead',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.onlyUpdateRead',
  );

  /// 默认阅读。
  static const defaultToRead = PreferKey._(
    'defaultToRead',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.defaultToRead',
  );

  /// 清理缓存。
  static const cleanCache = PreferKey._(
    'cleanCache',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.cleanCache',
  );

  /// 点击标题打开书籍详情。
  static const openBookInfoByClickTitle = PreferKey._(
    'openBookInfoByClickTitle',
    PreferKeyScope.normal,
    defaultValue: true,
    note: 'AppConfig.openBookInfoByClickTitle',
  );

  /// 显示书架快速滚动条。
  static const showBookshelfFastScroller = PreferKey._(
    'showBookshelfFastScroller',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.showBookshelfFastScroller',
  );

  /// 导入保持文件名。
  static const importKeepName = PreferKey._(
    'importKeepName',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.importKeepName',
  );

  /// 导入保持分组。
  static const importKeepGroup = PreferKey._(
    'importKeepGroup',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.importKeepGroup',
  );

  /// 启用导入保持。
  static const importKeepEnable = PreferKey._(
    'importKeepEnable',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.importKeepEnable',
  );

  /// 导入显示注释。
  static const importShowComment = PreferKey._(
    'importShowComment',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.importShowComment',
  );

  /// 卷音键翻页。
  static const volumeKeyPage = PreferKey._(
    'volumeKeyPage',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.volumeKeyPage',
  );

  /// 播放时卷音键翻页（仅文本阅读自动滚动场景，非音频）。
  static const volumeKeyPageOnPlay = PreferKey._(
    'volumeKeyPageOnPlay',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.volumeKeyPageOnPlay（文本自动滚动场景）',
  );

  /// 鼠标滚轮翻页。
  static const mouseWheelPage = PreferKey._(
    'mouseWheelPage',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.mouseWheelPage',
  );

  /// 长按翻页。
  static const keyPageOnLongPress = PreferKey._(
    'keyPageOnLongPress',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.keyPageOnLongPress',
  );

  /// 批量换源延迟。
  static const batchChangeSourceDelay = PreferKey._(
    'batchChangeSourceDelay',
    PreferKeyScope.normal,
    defaultValue: 0,
    note: 'AppConfig.batchChangeSourceDelay',
  );

  /// 自动清理过期。
  static const autoClearExpired = PreferKey._(
    'autoClearExpired',
    PreferKeyScope.normal,
    defaultValue: false,
    note: 'AppConfig.autoClearExpired',
  );

  /// 替换规则默认启用。
  static const replaceEnableDefault = PreferKey._(
    'replaceEnableDefault',
    PreferKeyScope.normal,
    defaultValue: true,
    note: 'AppConfig.replaceEnableDefault',
  );

  // ===== WebDAV（敏感字段：仅 password；其余 url/account/dir 为普通配置） =====

  /// WebDAV URL。
  static const webDavUrl = PreferKey._(
    'web_dav_url',
    PreferKeyScope.normal,
    defaultValue: '',
    note: 'AppWebDav.webDavUrl',
  );

  /// WebDAV 账号。
  static const webDavAccount = PreferKey._(
    'web_dav_account',
    PreferKeyScope.normal,
    defaultValue: '',
    note: 'AppWebDav.webDavAccount',
  );

  /// WebDAV 密码（敏感，仅 SecureSettingsStore）。
  static const webDavPassword = PreferKey._(
    'web_dav_password',
    PreferKeyScope.sensitive,
    note: 'AppWebDav.webDavPassword → SecureSettingsStore',
  );

  /// WebDAV 目录。
  static const webDavDir = PreferKey._(
    'webDavDir',
    PreferKeyScope.normal,
    defaultValue: '',
    note: 'AppConfig.webDavDir',
  );

  /// WebDAV 设备名。
  static const webDavDeviceName = PreferKey._(
    'webDavDeviceName',
    PreferKeyScope.normal,
    defaultValue: '',
    note: 'AppConfig.webDavDeviceName',
  );

  // ===== 阅读主题（ThemeStore 相关） =====

  /// 当前阅读主题名（日间）。
  static const dThemeName = PreferKey._(
    'durThemeName',
    PreferKeyScope.normal,
    defaultValue: '',
    note: 'ReadBookConfig.durThemeName（日间）',
  );

  /// 当前阅读主题名（夜间）。
  static const dNThemeName = PreferKey._(
    'durThemeNameNight',
    PreferKeyScope.normal,
    defaultValue: '',
    note: 'ReadBookConfig.dNThemeName（夜间）',
  );

  // ===== Out-of-scope：TTS / 音视频 / 漫画 / RSS / 字典 / 规则订阅 =====
  // 以下 key 仅为映射记录，不进入正式配置 API。

  /// TTS 引擎（out-of-scope）。
  static const ttsEngine = PreferKey._(
    'appTtsEngine',
    PreferKeyScope.outOfScope,
    note: 'TTS / 听书（范围外）',
  );

  /// TTS 跟随系统（out-of-scope）。
  static const ttsFollowSys = PreferKey._(
    'ttsFollowSys',
    PreferKeyScope.outOfScope,
    note: 'TTS / 听书（范围外）',
  );

  /// TTS 语速（out-of-scope）。
  static const ttsSpeechRate = PreferKey._(
    'ttsSpeechRate',
    PreferKeyScope.outOfScope,
    note: 'TTS / 听书（范围外）',
  );

  /// TTS 定时（out-of-scope）。
  static const ttsTimer = PreferKey._(
    'ttsTimer',
    PreferKeyScope.outOfScope,
    note: 'TTS / 听书（范围外）',
  );

  /// 按页朗读（out-of-scope）。
  static const readAloudByPage = PreferKey._(
    'readAloudByPage',
    PreferKeyScope.outOfScope,
    note: 'TTS / 听书（范围外）',
  );

  /// 朗读时忽略音频焦点（out-of-scope）。
  static const ignoreAudioFocus = PreferKey._(
    'ignoreAudioFocus',
    PreferKeyScope.outOfScope,
    note: 'TTS / 听书（范围外）',
  );

  /// 朗读 WakeLock（out-of-scope）。
  static const readAloudWakeLock = PreferKey._(
    'readAloudWakeLock',
    PreferKeyScope.outOfScope,
    note: 'TTS / 听书（范围外）',
  );

  /// 朗读 MediaButton（out-of-scope）。
  static const readAloudByMediaButton = PreferKey._(
    'readAloudByMediaButton',
    PreferKeyScope.outOfScope,
    note: 'TTS / 听书（范围外）',
  );

  /// 朗读暂停于电话（out-of-scope）。
  static const pauseReadAloudWhilePhoneCalls = PreferKey._(
    'pauseReadAloudWhilePhoneCalls',
    PreferKeyScope.outOfScope,
    note: 'TTS / 听书（范围外）',
  );

  /// 流式朗读音频（out-of-scope）。
  static const streamReadAloudAudio = PreferKey._(
    'streamReadAloudAudio',
    PreferKeyScope.outOfScope,
    note: 'TTS / 听书（范围外）',
  );

  /// 朗读选择模式（out-of-scope）。
  static const contentSelectSpeakMod = PreferKey._(
    'contentReadAloudMod',
    PreferKeyScope.outOfScope,
    note: 'TTS / 听书（范围外）',
  );

  /// 漫画样式索引（out-of-scope）。
  static const comicStyleSelect = PreferKey._(
    'comicStyleSelect',
    PreferKeyScope.outOfScope,
    note: '漫画（范围外）',
  );

  /// 漫画预下载数量（out-of-scope）。
  static const mangaPreDownloadNum = PreferKey._(
    'mangaPreDownloadNum',
    PreferKeyScope.outOfScope,
    note: '漫画（范围外）',
  );

  /// 漫画自动翻页速度（out-of-scope）。
  static const mangaAutoPageSpeed = PreferKey._(
    'mangaAutoPageSpeed',
    PreferKeyScope.outOfScope,
    note: '漫画（范围外）',
  );

  /// 漫画底部配置（out-of-scope）。
  static const mangaFooterConfig = PreferKey._(
    'mangaFooterConfig',
    PreferKeyScope.outOfScope,
    note: '漫画（范围外）',
  );

  /// 禁用点击滚动（out-of-scope，漫画专用）。
  static const disableClickScroll = PreferKey._(
    'disableClickScroll',
    PreferKeyScope.outOfScope,
    note: '漫画（范围外）',
  );

  /// 启用漫画横向滚动（out-of-scope）。
  static const enableMangaHorizontalScroll = PreferKey._(
    'enableMangaHorizontalScroll',
    PreferKeyScope.outOfScope,
    note: '漫画（范围外）',
  );

  /// 隐藏漫画标题（out-of-scope）。
  static const hideMangaTitle = PreferKey._(
    'hideMangaTitle',
    PreferKeyScope.outOfScope,
    note: '漫画（范围外）',
  );

  /// 漫画色彩过滤（out-of-scope）。
  static const mangaColorFilter = PreferKey._(
    'mangaColorFilter',
    PreferKeyScope.outOfScope,
    note: '漫画（范围外）',
  );

  /// 启用漫画 EInk（out-of-scope）。
  static const enableMangaEInk = PreferKey._(
    'enableMangaEInk',
    PreferKeyScope.outOfScope,
    note: '漫画（范围外）',
  );

  /// 漫画 EInk 阈值（out-of-scope）。
  static const mangaEInkThreshold = PreferKey._(
    'mangaEInkThreshold',
    PreferKeyScope.outOfScope,
    note: '漫画（范围外）',
  );

  /// 禁用横向翻页吸附（out-of-scope，漫画专用）。
  static const disableHorizontalPageSnap = PreferKey._(
    'disableHorizontalPageSnap',
    PreferKeyScope.outOfScope,
    note: '漫画（范围外）',
  );

  /// 启用漫画灰度（out-of-scope）。
  static const enableMangaGray = PreferKey._(
    'enableMangaGray',
    PreferKeyScope.outOfScope,
    note: '漫画（范围外）',
  );

  /// 显示漫画 UI（out-of-scope）。
  static const showMangaUi = PreferKey._(
    'showMangaUi',
    PreferKeyScope.outOfScope,
    note: '漫画（范围外）',
  );

  /// 禁用漫画缩放（out-of-scope）。
  static const disableMangaScale = PreferKey._(
    'disableMangaScale',
    PreferKeyScope.outOfScope,
    note: '漫画（范围外）',
  );

  /// 禁用漫画翻页动画（out-of-scope）。
  static const disableMangaPageAnim = PreferKey._(
    'disableMangaPageAnim',
    PreferKeyScope.outOfScope,
    note: '漫画（范围外）',
  );

  /// 视频设置（out-of-scope）。
  static const videoSetting = PreferKey._(
    'videoSetting',
    PreferKeyScope.outOfScope,
    note: '视频（范围外）',
  );

  /// 音频播放 WakeLock（out-of-scope）。
  static const audioPlayWakeLock = PreferKey._(
    'audioPlayWakeLock',
    PreferKeyScope.outOfScope,
    note: '音频（范围外）',
  );

  /// 显示 RSS（out-of-scope）。
  static const showRss = PreferKey._(
    'showRss',
    PreferKeyScope.outOfScope,
    note: 'RSS（范围外）',
  );

  /// 字体目录（deferred：用途待确认，可能涉及漫画/排版）。
  static const fontFolder = PreferKey._(
    'fontFolder',
    PreferKeyScope.deferred,
    note: '字体目录（用途待确认）',
  );

  // ===== 全量 key 列表（供测试验证唯一性） =====

  /// 所有正式注册的 PreferKey。
  static const List<PreferKey> all = <PreferKey>[
    language,
    fontScale,
    themeMode,
    userAgent,
    customHosts,
    editTheme,
    editThemeDark,
    editTemeAuto,
    useDefaultCover,
    recordLog,
    textFullJustify,
    textBottomJustify,
    readBodyToLh,
    useZhLayout,
    systemTypefaces,
    antiAlias,
    autoReadSpeed,
    shareLayout,
    readStyleSelect,
    hideStatusBar,
    hideNavigationBar,
    textSelectAble,
    noAnimScrollPage,
    brightness,
    nightBrightness,
    showBrightnessView,
    doublePageHorizontal,
    readUrlOpenInBrowser,
    clickActionTL,
    clickActionTC,
    clickActionTR,
    clickActionML,
    clickActionMC,
    clickActionMR,
    clickActionBL,
    clickActionBC,
    clickActionBR,
    bookshelfLayout,
    bookshelfSort,
    showUnread,
    showBooknameLayout,
    bookshelfMargin,
    bookGroupStyle,
    saveTabPosition,
    showDiscovery,
    threadCount,
    syncBookProgress,
    syncBookProgressPlus,
    enableReadRecord,
    tocUiUseReplace,
    tocCountWords,
    preDownloadNum,
    changeSourceCheckAuthor,
    changeSourceLoadToc,
    changeSourceLoadInfo,
    changeSourceLoadWordCount,
    autoChangeSource,
    exportCharset,
    exportUseReplace,
    exportNoChapterName,
    enableCustomExport,
    exportType,
    exportPictureFile,
    exportToWebDav,
    chineseConverterType,
    precisionSearch,
    screenOrientation,
    autoRefresh,
    onlyUpdateRead,
    defaultToRead,
    cleanCache,
    openBookInfoByClickTitle,
    showBookshelfFastScroller,
    importKeepName,
    importKeepGroup,
    importKeepEnable,
    importShowComment,
    volumeKeyPage,
    volumeKeyPageOnPlay,
    mouseWheelPage,
    keyPageOnLongPress,
    batchChangeSourceDelay,
    autoClearExpired,
    replaceEnableDefault,
    webDavUrl,
    webDavAccount,
    webDavPassword,
    webDavDir,
    webDavDeviceName,
    dThemeName,
    dNThemeName,
    // out-of-scope（仅记录）
    ttsEngine,
    ttsFollowSys,
    ttsSpeechRate,
    ttsTimer,
    readAloudByPage,
    ignoreAudioFocus,
    readAloudWakeLock,
    readAloudByMediaButton,
    pauseReadAloudWhilePhoneCalls,
    streamReadAloudAudio,
    contentSelectSpeakMod,
    comicStyleSelect,
    mangaPreDownloadNum,
    mangaAutoPageSpeed,
    mangaFooterConfig,
    disableClickScroll,
    enableMangaHorizontalScroll,
    hideMangaTitle,
    mangaColorFilter,
    enableMangaEInk,
    mangaEInkThreshold,
    disableHorizontalPageSnap,
    enableMangaGray,
    showMangaUi,
    disableMangaScale,
    disableMangaPageAnim,
    videoSetting,
    audioPlayWakeLock,
    showRss,
    fontFolder,
  ];
}

/// PreferKey 范围分类。
enum PreferKeyScope {
  /// 普通配置（写入 SettingsStore）。
  normal,

  /// 敏感配置（写入 SecureSettingsStore，不得降级为明文）。
  sensitive,

  /// 范围外（TTS / 音视频 / 漫画 / RSS / 字典 / 规则订阅），
  /// 仅为映射记录，不进入正式配置 API。
  outOfScope,

  /// 用途待确认，不猜用途。
  deferred,

  /// 已废弃。
  deprecated,
}

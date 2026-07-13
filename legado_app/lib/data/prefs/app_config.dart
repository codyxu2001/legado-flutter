import 'dart:convert';

import '../../data/prefs/prefer_keys.dart';
import '../../data/prefs/secure_settings_store.dart';
import '../../data/prefs/settings_exception.dart';
import '../../data/prefs/settings_store.dart';

/// 类型安全的应用配置服务。
///
/// 对应 Android `AppConfig`，仅暴露 MVP 范围字段，
/// 删除所有 TTS / 音视频 / 漫画 / RSS / 字典字段。
/// 读取经 [SettingsStore]；WebDAV 密码等敏感字段经 [SecureSettingsStore]。
///
/// 不直接依赖 UI，不使用全局无约束 mutable map。
/// 写入失败抛 [SettingsException]。
class AppConfig {
  AppConfig({
    required SettingsStore settings,
    required SecureSettingsStore secure,
  })
    // ignore: prefer_initializing_formals
    : _settings = settings,
       // ignore: prefer_initializing_formals
       _secure = secure;

  final SettingsStore _settings;
  final SecureSettingsStore _secure;

  // ===== 通用配置 =====

  /// 语言（空字符串表示跟随系统）。
  String get language => _settings.getStringOrDefault(PreferKey.language);
  set language(String v) => _settings.setString(PreferKey.language, v);

  /// 字体缩放。
  double get fontScale => _settings.getDoubleOrDefault(PreferKey.fontScale);
  set fontScale(double v) => _settings.setDouble(PreferKey.fontScale, v);

  /// User-Agent。
  String get userAgent => _settings.getStringOrDefault(PreferKey.userAgent);
  set userAgent(String v) => _settings.setString(PreferKey.userAgent, v);

  /// 自定义 hosts（JSON 字符串）。
  String get customHosts => _settings.getStringOrDefault(PreferKey.customHosts);
  set customHosts(String v) => _settings.setString(PreferKey.customHosts, v);

  /// 编辑主题索引（日间）。
  int get editTheme => _settings.getIntOrDefault(PreferKey.editTheme);
  set editTheme(int v) => _settings.setInt(PreferKey.editTheme, v);

  /// 编辑主题索引（夜间）。
  int get editThemeDark => _settings.getIntOrDefault(PreferKey.editThemeDark);
  set editThemeDark(int v) => _settings.setInt(PreferKey.editThemeDark, v);

  /// 编辑主题跟随系统。
  bool get editTemeAuto => _settings.getBoolOrDefault(PreferKey.editTemeAuto);
  set editTemeAuto(bool v) => _settings.setBool(PreferKey.editTemeAuto, v);

  /// 是否使用默认封面。
  bool get useDefaultCover =>
      _settings.getBoolOrDefault(PreferKey.useDefaultCover);
  set useDefaultCover(bool v) =>
      _settings.setBool(PreferKey.useDefaultCover, v);

  /// 是否记录日志。
  bool get recordLog => _settings.getBoolOrDefault(PreferKey.recordLog);
  set recordLog(bool v) => _settings.setBool(PreferKey.recordLog, v);

  /// 系统字体索引。
  int get systemTypefaces =>
      _settings.getIntOrDefault(PreferKey.systemTypefaces);
  set systemTypefaces(int v) => _settings.setInt(PreferKey.systemTypefaces, v);

  /// 抗锯齿。
  bool get antiAlias => _settings.getBoolOrDefault(PreferKey.antiAlias);
  set antiAlias(bool v) => _settings.setBool(PreferKey.antiAlias, v);

  /// 文本可选。
  bool get textSelectAble =>
      _settings.getBoolOrDefault(PreferKey.textSelectAble);

  /// 无动画滚动翻页。
  bool get noAnimScrollPage =>
      _settings.getBoolOrDefault(PreferKey.noAnimScrollPage);

  /// 显示亮度调节条。
  bool get showBrightnessView =>
      _settings.getBoolOrDefault(PreferKey.showBrightnessView);

  /// 双页横向阅读。
  bool get doublePageHorizontal =>
      _settings.getBoolOrDefault(PreferKey.doublePageHorizontal);
  set doublePageHorizontal(bool v) =>
      _settings.setBool(PreferKey.doublePageHorizontal, v);

  /// 阅读时 URL 在浏览器打开。
  bool get readUrlOpenInBrowser =>
      _settings.getBoolOrDefault(PreferKey.readUrlOpenInBrowser);
  set readUrlOpenInBrowser(bool v) =>
      _settings.setBool(PreferKey.readUrlOpenInBrowser, v);

  // ===== 阅读页点击区域 =====

  int get clickActionTL => _settings.getIntOrDefault(PreferKey.clickActionTL);
  set clickActionTL(int v) => _settings.setInt(PreferKey.clickActionTL, v);
  int get clickActionTC => _settings.getIntOrDefault(PreferKey.clickActionTC);
  set clickActionTC(int v) => _settings.setInt(PreferKey.clickActionTC, v);
  int get clickActionTR => _settings.getIntOrDefault(PreferKey.clickActionTR);
  set clickActionTR(int v) => _settings.setInt(PreferKey.clickActionTR, v);
  int get clickActionML => _settings.getIntOrDefault(PreferKey.clickActionML);
  set clickActionML(int v) => _settings.setInt(PreferKey.clickActionML, v);
  int get clickActionMC => _settings.getIntOrDefault(PreferKey.clickActionMC);
  set clickActionMC(int v) => _settings.setInt(PreferKey.clickActionMC, v);
  int get clickActionMR => _settings.getIntOrDefault(PreferKey.clickActionMR);
  set clickActionMR(int v) => _settings.setInt(PreferKey.clickActionMR, v);
  int get clickActionBL => _settings.getIntOrDefault(PreferKey.clickActionBL);
  set clickActionBL(int v) => _settings.setInt(PreferKey.clickActionBL, v);
  int get clickActionBC => _settings.getIntOrDefault(PreferKey.clickActionBC);
  set clickActionBC(int v) => _settings.setInt(PreferKey.clickActionBC, v);
  int get clickActionBR => _settings.getIntOrDefault(PreferKey.clickActionBR);
  set clickActionBR(int v) => _settings.setInt(PreferKey.clickActionBR, v);

  // ===== 书架 / Tab =====

  int get bookshelfLayout =>
      _settings.getIntOrDefault(PreferKey.bookshelfLayout);
  set bookshelfLayout(int v) => _settings.setInt(PreferKey.bookshelfLayout, v);

  int get bookshelfSort => _settings.getIntOrDefault(PreferKey.bookshelfSort);
  set bookshelfSort(int v) => _settings.setInt(PreferKey.bookshelfSort, v);

  bool get showUnread => _settings.getBoolOrDefault(PreferKey.showUnread);
  set showUnread(bool v) => _settings.setBool(PreferKey.showUnread, v);

  int get showBooknameLayout =>
      _settings.getIntOrDefault(PreferKey.showBooknameLayout);
  set showBooknameLayout(int v) =>
      _settings.setInt(PreferKey.showBooknameLayout, v);

  int get bookshelfMargin =>
      _settings.getIntOrDefault(PreferKey.bookshelfMargin);
  set bookshelfMargin(int v) => _settings.setInt(PreferKey.bookshelfMargin, v);

  int get bookGroupStyle => _settings.getIntOrDefault(PreferKey.bookGroupStyle);
  set bookGroupStyle(int v) => _settings.setInt(PreferKey.bookGroupStyle, v);

  int get saveTabPosition =>
      _settings.getIntOrDefault(PreferKey.saveTabPosition);
  set saveTabPosition(int v) => _settings.setInt(PreferKey.saveTabPosition, v);

  bool get showDiscovery => _settings.getBoolOrDefault(PreferKey.showDiscovery);

  bool get openBookInfoByClickTitle =>
      _settings.getBoolOrDefault(PreferKey.openBookInfoByClickTitle);
  set openBookInfoByClickTitle(bool v) =>
      _settings.setBool(PreferKey.openBookInfoByClickTitle, v);

  bool get showBookshelfFastScroller =>
      _settings.getBoolOrDefault(PreferKey.showBookshelfFastScroller);
  set showBookshelfFastScroller(bool v) =>
      _settings.setBool(PreferKey.showBookshelfFastScroller, v);

  // ===== 网络 / 同步 =====

  int get threadCount => _settings.getIntOrDefault(PreferKey.threadCount);
  set threadCount(int v) => _settings.setInt(PreferKey.threadCount, v);

  bool get syncBookProgress =>
      _settings.getBoolOrDefault(PreferKey.syncBookProgress);
  set syncBookProgress(bool v) =>
      _settings.setBool(PreferKey.syncBookProgress, v);

  bool get syncBookProgressPlus =>
      _settings.getBoolOrDefault(PreferKey.syncBookProgressPlus);
  set syncBookProgressPlus(bool v) =>
      _settings.setBool(PreferKey.syncBookProgressPlus, v);

  bool get enableReadRecord =>
      _settings.getBoolOrDefault(PreferKey.enableReadRecord);
  set enableReadRecord(bool v) =>
      _settings.setBool(PreferKey.enableReadRecord, v);

  bool get tocUiUseReplace =>
      _settings.getBoolOrDefault(PreferKey.tocUiUseReplace);
  set tocUiUseReplace(bool v) =>
      _settings.setBool(PreferKey.tocUiUseReplace, v);

  bool get tocCountWords => _settings.getBoolOrDefault(PreferKey.tocCountWords);
  set tocCountWords(bool v) => _settings.setBool(PreferKey.tocCountWords, v);

  int get preDownloadNum => _settings.getIntOrDefault(PreferKey.preDownloadNum);
  set preDownloadNum(int v) => _settings.setInt(PreferKey.preDownloadNum, v);

  // ===== 换源 =====

  bool get changeSourceCheckAuthor =>
      _settings.getBoolOrDefault(PreferKey.changeSourceCheckAuthor);
  set changeSourceCheckAuthor(bool v) =>
      _settings.setBool(PreferKey.changeSourceCheckAuthor, v);

  bool get changeSourceLoadToc =>
      _settings.getBoolOrDefault(PreferKey.changeSourceLoadToc);
  set changeSourceLoadToc(bool v) =>
      _settings.setBool(PreferKey.changeSourceLoadToc, v);

  bool get changeSourceLoadInfo =>
      _settings.getBoolOrDefault(PreferKey.changeSourceLoadInfo);
  set changeSourceLoadInfo(bool v) =>
      _settings.setBool(PreferKey.changeSourceLoadInfo, v);

  bool get changeSourceLoadWordCount =>
      _settings.getBoolOrDefault(PreferKey.changeSourceLoadWordCount);
  set changeSourceLoadWordCount(bool v) =>
      _settings.setBool(PreferKey.changeSourceLoadWordCount, v);

  bool get autoChangeSource =>
      _settings.getBoolOrDefault(PreferKey.autoChangeSource);

  int get batchChangeSourceDelay =>
      _settings.getIntOrDefault(PreferKey.batchChangeSourceDelay);
  set batchChangeSourceDelay(int v) =>
      _settings.setInt(PreferKey.batchChangeSourceDelay, v);

  // ===== 导出 =====

  String get exportCharset =>
      _settings.getStringOrDefault(PreferKey.exportCharset);
  set exportCharset(String v) =>
      _settings.setString(PreferKey.exportCharset, v);

  bool get exportUseReplace =>
      _settings.getBoolOrDefault(PreferKey.exportUseReplace);
  set exportUseReplace(bool v) =>
      _settings.setBool(PreferKey.exportUseReplace, v);

  bool get exportNoChapterName =>
      _settings.getBoolOrDefault(PreferKey.exportNoChapterName);
  set exportNoChapterName(bool v) =>
      _settings.setBool(PreferKey.exportNoChapterName, v);

  bool get enableCustomExport =>
      _settings.getBoolOrDefault(PreferKey.enableCustomExport);
  set enableCustomExport(bool v) =>
      _settings.setBool(PreferKey.enableCustomExport, v);

  int get exportType => _settings.getIntOrDefault(PreferKey.exportType);
  set exportType(int v) => _settings.setInt(PreferKey.exportType, v);

  bool get exportPictureFile =>
      _settings.getBoolOrDefault(PreferKey.exportPictureFile);
  set exportPictureFile(bool v) =>
      _settings.setBool(PreferKey.exportPictureFile, v);

  bool get exportToWebDav =>
      _settings.getBoolOrDefault(PreferKey.exportToWebDav);
  set exportToWebDav(bool v) => _settings.setBool(PreferKey.exportToWebDav, v);

  // ===== 杂项 =====

  int get chineseConverterType =>
      _settings.getIntOrDefault(PreferKey.chineseConverterType);
  set chineseConverterType(int v) =>
      _settings.setInt(PreferKey.chineseConverterType, v);

  bool get precisionSearch =>
      _settings.getBoolOrDefault(PreferKey.precisionSearch);
  set precisionSearch(bool v) =>
      _settings.setBool(PreferKey.precisionSearch, v);

  String get screenOrientation =>
      _settings.getStringOrDefault(PreferKey.screenOrientation);
  set screenOrientation(String v) =>
      _settings.setString(PreferKey.screenOrientation, v);

  bool get autoRefresh => _settings.getBoolOrDefault(PreferKey.autoRefresh);
  set autoRefresh(bool v) => _settings.setBool(PreferKey.autoRefresh, v);

  bool get onlyUpdateRead =>
      _settings.getBoolOrDefault(PreferKey.onlyUpdateRead);
  set onlyUpdateRead(bool v) => _settings.setBool(PreferKey.onlyUpdateRead, v);

  bool get defaultToRead => _settings.getBoolOrDefault(PreferKey.defaultToRead);
  set defaultToRead(bool v) => _settings.setBool(PreferKey.defaultToRead, v);

  bool get autoClearExpired =>
      _settings.getBoolOrDefault(PreferKey.autoClearExpired);
  set autoClearExpired(bool v) =>
      _settings.setBool(PreferKey.autoClearExpired, v);

  bool get replaceEnableDefault =>
      _settings.getBoolOrDefault(PreferKey.replaceEnableDefault);
  set replaceEnableDefault(bool v) =>
      _settings.setBool(PreferKey.replaceEnableDefault, v);

  // ===== 亮度 =====

  /// 当前亮度（根据夜间模式自动切换 brightness / nightBrightness）。
  int get readBrightness => isNightTheme
      ? _settings.getIntOrDefault(PreferKey.nightBrightness)
      : _settings.getIntOrDefault(PreferKey.brightness);

  set readBrightness(int v) {
    if (isNightTheme) {
      _settings.setInt(PreferKey.nightBrightness, v);
    } else {
      _settings.setInt(PreferKey.brightness, v);
    }
  }

  // ===== 主题模式 =====

  /// 主题模式字符串（"0" 跟随系统 / "1" 日间 / "2" 夜间 / "3" EInk）。
  String get themeMode => _settings.getStringOrDefault(PreferKey.themeMode);
  set themeMode(String v) => _settings.setString(PreferKey.themeMode, v);

  /// 是否夜间主题。
  bool get isNightTheme {
    switch (themeMode) {
      case '1':
        return false;
      case '2':
        return true;
      case '3':
        return false;
      default:
        // 跟随系统：无法在纯 Dart 层判定，这里返回 false。
        // UI 层应结合 MediaQuery.platformBrightness 解析 "0"。
        return false;
    }
  }

  /// 是否 EInk 模式。
  bool get isEInkMode => themeMode == '3';

  // ===== 导入 =====

  bool get importKeepName =>
      _settings.getBoolOrDefault(PreferKey.importKeepName);

  bool get importKeepGroup =>
      _settings.getBoolOrDefault(PreferKey.importKeepGroup);

  bool get importKeepEnable =>
      _settings.getBoolOrDefault(PreferKey.importKeepEnable);
  set importKeepEnable(bool v) =>
      _settings.setBool(PreferKey.importKeepEnable, v);

  bool get importShowComment =>
      _settings.getBoolOrDefault(PreferKey.importShowComment);
  set importShowComment(bool v) =>
      _settings.setBool(PreferKey.importShowComment, v);

  // ===== 翻页按键 =====

  bool get volumeKeyPage => _settings.getBoolOrDefault(PreferKey.volumeKeyPage);
  set volumeKeyPage(bool v) => _settings.setBool(PreferKey.volumeKeyPage, v);

  bool get mouseWheelPage =>
      _settings.getBoolOrDefault(PreferKey.mouseWheelPage);
  set mouseWheelPage(bool v) => _settings.setBool(PreferKey.mouseWheelPage, v);

  bool get keyPageOnLongPress =>
      _settings.getBoolOrDefault(PreferKey.keyPageOnLongPress);
  set keyPageOnLongPress(bool v) =>
      _settings.setBool(PreferKey.keyPageOnLongPress, v);

  // ===== WebDAV（敏感字段：仅 password） =====

  String get webDavUrl => _settings.getStringOrDefault(PreferKey.webDavUrl);
  set webDavUrl(String v) => _settings.setString(PreferKey.webDavUrl, v);

  String get webDavAccount =>
      _settings.getStringOrDefault(PreferKey.webDavAccount);
  set webDavAccount(String v) =>
      _settings.setString(PreferKey.webDavAccount, v);

  String get webDavDir => _settings.getStringOrDefault(PreferKey.webDavDir);
  set webDavDir(String v) => _settings.setString(PreferKey.webDavDir, v);

  String get webDavDeviceName =>
      _settings.getStringOrDefault(PreferKey.webDavDeviceName);
  set webDavDeviceName(String v) =>
      _settings.setString(PreferKey.webDavDeviceName, v);

  /// WebDAV 密码（敏感，从 SecureSettingsStore 读取）。
  ///
  /// secure storage 不可用时抛 [SettingsException.secureUnavailable]。
  Future<String> getWebDavPassword() =>
      _secure.readOrDefault(PreferKey.webDavPassword);

  /// 写入 WebDAV 密码。
  Future<void> setWebDavPassword(String value) =>
      _secure.write(PreferKey.webDavPassword, value);

  /// 清除 WebDAV 密码。
  Future<void> clearWebDavPassword() =>
      _secure.delete(PreferKey.webDavPassword);

  // ===== 状态恢复 =====

  /// 恢复所有 MVP 范围配置为默认值（不影响敏感存储）。
  Future<void> restoreDefaults() async {
    await _settings.clearMvpSettings();
  }

  /// 持久化当前 AppConfig 关键字段到 JSON 字符串（备份场景）。
  ///
  /// 不包含敏感字段。
  String toJson() {
    final map = <String, Object?>{
      'language': language,
      'fontScale': fontScale,
      'themeMode': themeMode,
      'userAgent': userAgent,
      'customHosts': customHosts,
      'editTheme': editTheme,
      'editThemeDark': editThemeDark,
      'editTemeAuto': editTemeAuto,
      'useDefaultCover': useDefaultCover,
      'recordLog': recordLog,
      'systemTypefaces': systemTypefaces,
      'antiAlias': antiAlias,
    };
    return jsonEncode(map);
  }
}

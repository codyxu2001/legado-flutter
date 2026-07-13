# 设置持久化层（C10）

> 范围 v2：仅「找书 → 书源管理 → 书籍管理 → 文本阅读」。
> 对应 Android `AppConfig` / `ReadBookConfig` / `ThemeStore` / `PreferKey`。
> 本层不实现设置 UI（G8/I14），不修改 drift schema，不读取真实用户 Android SharedPreferences。

## 1. 目录结构

```
lib/data/prefs/
  prefer_keys.dart                      # PreferKey 常量 + PreferKeyScope 枚举
  settings_store.dart                   # 普通配置存储抽象
  shared_preferences_settings_store.dart # SharedPreferences 实现
  fake_settings_store.dart              # 内存 fake（CI/单测）
  secure_settings_store.dart            # 敏感配置存储抽象
  flutter_secure_settings_store.dart    # FlutterSecureStorage 实现
  fake_secure_settings_store.dart       # 内存 fake + UnavailableSecureSettingsStore
  app_config.dart                       # 类型安全应用配置服务
  read_book_config.dart                 # 阅读排版配置（immutable value object）
  theme_store.dart                      # 主题配置持久化
  settings_exception.dart               # 异常（writeFailed / secureUnavailable）
  prefs.dart                            # barrel（仅导出抽象+模型+异常+key，不导出实现/fake）
```

## 2. PreferKey 映射

与原 Android `io.legado.app.constant.PreferKey` 一一对应。每个 key 标记 5 种 scope：

| scope | 含义 | 允许的 store |
|---|---|---|
| `normal` | 普通配置 | `SettingsStore` |
| `sensitive` | 敏感配置（仅 `web_dav_password`） | `SecureSettingsStore` |
| `outOfScope` | TTS/音视频/漫画/RSS（仅映射记录） | 不得进入正式 API |
| `deferred` | 用途待确认 | 不得进入正式 API |
| `deprecated` | 已废弃 | 不得进入正式 API |

- key 字符串稳定，后续版本不得改名。
- 唯一性由 `prefer_keys_test.dart` 验证。
- outOfScope key 清单：
  - TTS：appTtsEngine / ttsFollowSys / ttsSpeechRate / ttsTimer / readAloudByPage / ignoreAudioFocus / readAloudWakeLock / readAloudByMediaButton / pauseReadAloudWhilePhoneCalls / streamReadAloudAudio / contentReadAloudMod
  - 漫画：comicStyleSelect / mangaPreDownloadNum / mangaAutoPageSpeed / mangaFooterConfig / disableClickScroll / enableMangaHorizontalScroll / hideMangaTitle / mangaColorFilter / enableMangaEInk / mangaEInkThreshold / disableHorizontalPageSnap / enableMangaGray / showMangaUi / disableMangaScale / disableMangaPageAnim
  - 音视频：videoSetting / audioPlayWakeLock
  - RSS：showRss

## 3. SettingsStore API

普通配置抽象，不暴露 `SharedPreferences` 类型给 feature/domain 层。

- `getString / getStringOrDefault / setString`
- `getBool / getBoolOrDefault / setBool`
- `getInt / getIntOrDefault / setInt`
- `getDouble / getDoubleOrDefault / setDouble`
- `remove / contains`
- `clearMvpSettings`：仅清除 `normal` 范围 key，不影响 secure storage。
- `reload`

写入失败抛 `SettingsException.writeFailed`。scope 校验在每次读写时执行。

实现：`SharedPreferencesSettingsStore`（生产）、`FakeSettingsStore`（测试）。

## 4. SecureSettingsStore

敏感配置抽象，仅处理 `sensitive` scope。

- `read / readOrDefault / write / delete / contains`
- `isAvailable`

runtime 不支持时抛 `SettingsException.secureUnavailable`，**不降级为明文 fallback**。

实现：`FlutterSecureSettingsStore`（生产）、`FakeSecureSettingsStore`（测试可用）、`UnavailableSecureSettingsStore`（测试不可用场景）。

### 五平台后端

| 平台 | 后端 | 系统依赖 |
|---|---|---|
| Android | EncryptedSharedPreferences (AES-256-GCM) | 无额外 |
| iOS | Keychain | 无额外 |
| Windows | DPAPI | 无额外 |
| macOS | Keychain | 需 keychain sharing 启用或 default group |
| Linux | libsecret | 编译期 `libsecret-1-dev`；运行期 `gnome-keyring` 或 `kwalletd5` |

Linux 系统依赖不擅自 sudo 安装，仅文档记录。runtime 不可用时 UI 层应捕获 `SettingsException` 并提示用户。

## 5. AppConfig

类型安全应用配置服务，对应 Android `AppConfig`，仅暴露 MVP 范围字段。

- 覆盖：language / fontScale / userAgent / themeMode / clickAction* / bookshelf* / threadCount / sync* / export* / import* / 翻页按键 / 亮度 / WebDAV（非敏感字段）
- 不含：TTS / 音视频 / 漫画 / RSS / 字典字段
- WebDAV 密码经 `SecureSettingsStore`：`getWebDavPassword()` / `setWebDavPassword()` / `clearWebDavPassword()`
- `restoreDefaults()`：恢复所有 normal 配置为默认值（不影响 secure storage）
- `toJson()`：持久化关键字段到 JSON（备份场景，不含敏感字段）

## 6. ReadBookConfig

阅读排版配置（`@immutable` value object），对应 Android `ReadBookConfig.Config`，默认值对齐 `DefaultData.readConfigs[0]`。

42 个字段：textSize / letterSpacing / lineSpacingExtra / paragraphSpacing / titleMode / titleSize / titleTopSpacing / titleBottomSpacing / paragraphIndent / underlineMode / padding* / bgStr / bgStrNight / bgAlpha / bgType / bgTypeNight / textColor / textColorNight / textAccentColor / textAccentColorNight / pageAnim / textFont / textBold / showHeaderLine / showFooterLine / shareLayout / readBodyToLh / textFullJustify / textBottomJustify / useZhLayout / name。

- 删除所有 TTS/朗读/漫画专用字段。
- 数值字段范围 clamp：
  - textSize [6, 96]
  - letterSpacing [0.0, 2.0]
  - lineSpacingExtra [0, 64]
  - paragraphSpacing [0, 64]
  - bgAlpha [0, 100]
  - padding* [0, 128]
  - pageAnim [0, 6]
- `fromJson`：非法持久化值回退到默认值，不导致启动失败。
- `copyWith`：自动范围校验。
- `toJson`：序列化到 preferences（JSON 字符串）。

## 7. ThemeStore

主题配置持久化，对应 Android `AppConfig.themeMode` 与 `ThemeStorePrefKeys`。

- themeMode："0"system / "1"light / "2"dark / "3"EInk
- Flutter `ThemeMode` 映射：system / light / dark；"3" EInk 映射为 `ThemeMode.light`
- `isEInkMode`：单独保留 "3" 判定（UI/阅读器层可用于 EInk 专用渲染）
- `isNightTheme`：纯 Dart 层在 "0" 时返回 false（需 BuildContext 才能判定系统夜间）
- `setRawThemeMode("3")`：直接设置 EInk
- 日间/夜间阅读主题名：`dayThemeName` / `nightThemeName`
- `restoreDefaults()`：恢复 system + 清空主题名
- 不实现具体主题 UI，不把 BuildContext 存入 data 层

## 8. DI 集成

在 `lib/core/di/service_locator.dart` 的 `configureDependencies()` 中注册：
- `SettingsStore` → `SharedPreferencesSettingsStore`（singleton，`SharedPreferences.getInstance()`）
- `SecureSettingsStore` → `FlutterSecureSettingsStore`（singleton）
- `AppConfig` → `AppConfig(settings, secure)`（singleton）
- `ThemeStore` → `ThemeStore(settings)`（singleton）

在 `lib/core/di/app_providers.dart` 中暴露 Riverpod provider：
- `settingsStoreProvider` / `secureSettingsStoreProvider` / `appConfigProvider` / `themeStoreProvider`

测试可替换为 `FakeSettingsStore` / `FakeSecureSettingsStore` / `UnavailableSecureSettingsStore`。

## 9. 五平台支持与验证状态

| 平台 | 代码支持 | 实际验证 |
|---|---|---|
| Android | ✅ | 待 J5 smoke |
| iOS | ✅ | 待 J5 smoke |
| Windows | ✅ | 待 J5 smoke |
| macOS | ✅ | 待 J5 smoke |
| Linux | ✅ | `flutter analyze` + `flutter test` 通过（无平台插件调用）；secure storage runtime smoke 待 J5（需 libsecret） |

当前 Linux 环境验证范围：纯 Dart 单测（`FakeSettingsStore` / `FakeSecureSettingsStore`），未触发真实 `SharedPreferences` / `FlutterSecureStorage` 平台调用。

## 10. 明确排除的配置

- TTS / 听书 / 朗读设置（ttsEngine / ttsSpeechRate / readAloud* 等）
- 漫画设置（comicStyleSelect / manga* 等）
- 音频 / 视频设置（videoSetting / audioPlayWakeLock）
- RSS / 字典 / 规则订阅设置（showRss 等）
- 歌词 / 弹幕 / MediaSession 设置

这些 key 在 `PreferKey` 中标记 `outOfScope`，仅作映射记录，不进入正式配置 API。

## 11. 后续依赖

- G8（阅读设置/主题/夜间）：依赖 C10 `ReadBookConfig` + `ThemeStore`
- I14（设置页）：依赖 C10 `AppConfig` + `ReadBookConfig` + `ThemeStore`
- C11（备份恢复）：需处理 `ReadBookConfig` JSON 跨平台格式转换

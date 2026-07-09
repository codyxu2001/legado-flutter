# 数据库（C1-C3）

> 范围 v2：找书 → 管理书 → 文本阅读。目标平台：Android、iOS、Windows、macOS、Linux/Ubuntu。

## 当前边界
C1 建立 Flutter 侧 drift 数据库骨架，C2 新增文本阅读主链路核心表 schema，C3 新增剩余实体表 schema（含 out-of-scope 兼容表）。当前仍不迁移 Room v89 全量表结构，不实现业务 DAO，不实现 Repository，不读取旧 Android 数据库，不执行 LegacyDbImporter，不写入真实业务数据。

## 文件与路径
- 数据库文件名：`legado_flutter.sqlite`
- 路径来源：`PathService.databaseDir()`
- 五平台策略：Android/iOS/Windows/macOS/Linux 均复用 B1 PathService 的 `databaseDir` 语义，即 app support 下的 `databases` 目录。
- 测试数据库：使用 `NativeDatabase.memory()`，不依赖真实用户目录、旧 Android 数据库或原 Android 项目。

## schemaVersion
Flutter 新库的 drift `schemaVersion` 从 `1` 起步。C2 提升为 `2`，C3 提升为 `3`。当前 `DatabaseConstants.currentSchemaVersion = 3`。

Room v89 不等于 drift schemaVersion。Room v89 是原 Android 旧库和后续 LegacyDbImporter / 兼容映射问题，不通过 drift migration 直接升级。

## AppDatabase
`AppDatabase` 位于 `lib/data/database/app_database.dart`，当前包含 25 张表 + 1 个 DAO：

### C1 表（1）
- `AppMetadata`

### C2 核心表（9）
- `BookSources`：书源配置、搜索/详情/目录/正文规则 JSON。
- `Books`：书架书籍和文本阅读入口。
- `BookGroups`：书架分组。
- `BookGroupMembers`：书籍与分组的多对多关系。
- `BookChapters`：目录章节元数据。
- `BookChapterContents`：文本正文缓存 schema。
- `Bookmarks`：文本阅读书签。
- `ReadingProgress`：阅读进度 schema。
- `SearchHistory`：找书搜索关键词历史。

### C3 剩余表（15）
- `ReplaceRules`：文本替换规则。
- `Cookies`：按域名持久化 cookie。
- `CacheEntries`：通用 KV 缓存。
- `TxtTocRules`：TXT 本地书籍目录识别规则。
- `SearchBooks`：搜索结果暂存（FK → BookSources，级联删除）。
- `ReadRecords`：阅读时长记录（composite PK: deviceId + bookName）。
- `HttpTTS`：HTTP TTS 源（保留兼容，UI 不暴露）。
- `Servers`：WebDav 服务器配置。
- `DictRules`：字典规则（out-of-scope，保留 schema 兼容）。
- `KeyboardAssists`：桌面键盘辅助映射（composite PK: type + key）。
- `RuleSubs`：规则订阅源。
- `RssArticles`：RSS 文章（out-of-scope，保留 schema 兼容）。
- `RssReadRecords`：RSS 阅读记录（out-of-scope）。
- `RssSources`：RSS 源（out-of-scope）。
- `RssStars`：RSS 收藏（out-of-scope）。

## MigrationStrategy
当前策略：
- `onCreate`：创建当前 schema（全部 25 张表）。
- `onUpgrade`：C1→C2 创建核心表；C2→C3 创建剩余表。
- `beforeOpen`：启用 `PRAGMA foreign_keys = ON`；新库创建时写入 `schema_version` metadata。

当前不执行业务迁移、不读取 legacyDbPath、不导入旧库、不补 Room v89 表结构。

## Type converters
当前只提供并复用通用基础 converter：
- `DateTimeMillisecondsConverter`
- `StringListConverter`
- `JsonMapConverter`
- `BoolIntConverter`

规则子实体（BookInfoRule/ContentRule/ExploreRule/SearchRule/TocRule/ReviewRule）作为 BookSource 内嵌 JSON TypeConverter（`JsonMapConverter`），与原 Room 一致，不引入独立 rule model。

## DI / Provider
`service_locator.dart` 注册：
- `DatabaseConnectionFactory`
- `AppDatabase` lazy singleton

`app_providers.dart` 暴露：
- `databaseConnectionFactoryProvider`
- `appDatabaseProvider`

## 当前不包含
当前不包含以下内容：
- 21 DAO 的业务查询（C4/C5）
- Repository
- LegacyDbImporter（C9）
- 旧 Android 数据库读取
- 备份恢复（C11）
- 网络 / JS / 规则引擎 / 阅读器
- 漫画、音频、视频、TTS、弹幕、歌词相关业务逻辑

## 测试
新增测试覆盖：
- in-memory AppDatabase 打开
- schemaVersion = 3
- `app_metadata` insert/read/update/delete
- MigrationStrategy 可构造
- DatabaseConnectionFactory 可构造
- fake PathService 下数据库路径解析
- 四个基础 type converter
- GetIt / Riverpod provider 解析 AppDatabase
- `data.dart` 导出数据库公开 API，不导出 generated 文件
- C2 核心表创建、索引存在、每张表基础 insert/read
- C3 剩余表创建、每张表基础 insert/read
- 关键唯一约束与外键级联（含 SearchBooks → BookSources cascade）
- converter-backed 字段 round-trip
- out-of-scope 字段未进入 schema
- 总表数 25 = C1(1) + C2(9) + C3(15)
